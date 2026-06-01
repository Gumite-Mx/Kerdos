# Plan de Mejoras — Pantalla de Perfil

**App:** Kerdos — Educación financiera para México
**Última actualización:** 31/05/2026

---

## Resumen

La pantalla de perfil actual es read-only y los datos de monedas, rachas y fecha de registro nunca se cargan realmente desde la base de datos (siempre muestran valores por defecto). Este plan aborda la corrección de datos, la edición de perfil, y nuevas secciones de configuración y cuenta.

---

## Fase 1 — Corrección de carga de datos

### Problema

`AuthRemoteDataSource.getCurrentSession()` (línea 33 de `auth_remote_datasource.dart`) solo extrae datos de `userMetadata` de Google OAuth (`full_name`, `name`, `email`, `avatar_url`). **Nunca consulta la tabla `perfiles`** de Supabase. Como resultado:

| Campo | Muestra | Debería mostrar |
|-------|---------|-----------------|
| `monedas` | `0` | Valor real de `perfiles.monedas` |
| `rachaActual` | `0` | Valor real de `perfiles.racha_actual` |
| `rachaMaxima` | `0` | Valor real de `perfiles.racha_maxima` |
| `fechaRegistro` | `hoy` | Valor real de `perfiles.fecha_registro` |
| `ultimaFechaActividad` | `null` | Valor real de `perfiles.ultima_fecha_actividad` |

### Solución

Modificar `AuthRemoteDataSource` para que después de obtener la sesión de auth, haga una consulta adicional a la tabla `perfiles` y mergee los datos.

**Archivo:** `lib/features/auth/data/datasources/auth_remote_datasource.dart`

```dart
// Cambiar getCurrentSession() para que también consulte perfiles
Future<UserEntity?> getCurrentSession() async {
  final session = _supabase.auth.currentSession;
  final supabaseUser = _supabase.auth.currentUser;
  if (session == null || supabaseUser == null) return null;

  final metadata = supabaseUser.userMetadata;

  // Consultar datos reales de la tabla perfiles
  final perfilData = await _supabase
      .from('perfiles')
      .select('monedas, racha_actual, racha_maxima, ultima_fecha_actividad, fecha_registro')
      .eq('id', supabaseUser.id)
      .single();

  return UserEntity(
    id: supabaseUser.id,
    nombre: metadata?['full_name'] as String? ?? metadata?['name'] as String? ?? 'Usuario',
    email: supabaseUser.email ?? '',
    avatarUrl: metadata?['avatar_url'] as String?,
    monedas: perfilData['monedas'] as int? ?? 0,
    rachaActual: perfilData['racha_actual'] as int? ?? 0,
    rachaMaxima: perfilData['racha_maxima'] as int? ?? 0,
    ultimaFechaActividad: perfilData['ultima_fecha_actividad'] != null
        ? DateTime.tryParse(perfilData['ultima_fecha_actividad'] as String)
        : null,
    fechaRegistro: perfilData['fecha_registro'] != null
        ? DateTime.tryParse(perfilData['fecha_registro'] as String) ?? DateTime.now()
        : DateTime.now(),
  );
}
```

> **Nota:** Mismo cambio aplicar en el getter `onAuthChange`.

**Archivos modificados:** 1
- `lib/features/auth/data/datasources/auth_remote_datasource.dart`

---

## Fase 2 — Editar perfil (nombre + avatar)

### Arquitectura

Se crea una capa separada de perfil (desacoplada de auth) con su propio repositorio y provider.

### 2.1 Migración SQL

**Archivo nuevo:** `supabase/migrations/00005_profile_features.sql`

```sql
-- 1. Storage bucket para avatars (público para lectura)
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES (
  'avatars',
  'avatars',
  true,
  5242880, -- 5MB
  ARRAY['image/png', 'image/jpeg', 'image/webp']::text[]
);

-- 2. RLS policies para storage
CREATE POLICY "Usuarios suben su propio avatar"
ON storage.objects FOR INSERT
TO authenticated
WITH CHECK (
  bucket_id = 'avatars' AND
  (storage.foldername(name))[1] = auth.uid()::text
);

CREATE POLICY "Usuarios actualizan su propio avatar"
ON storage.objects FOR UPDATE
TO authenticated
USING (
  bucket_id = 'avatars' AND
  (storage.foldername(name))[1] = auth.uid()::text
);

CREATE POLICY "Avatares públicos (lectura)"
ON storage.objects FOR SELECT
TO public
USING (bucket_id = 'avatars');

-- 3. RPC para actualizar perfil (seguro, SECURITY DEFINER)
CREATE OR REPLACE FUNCTION public.actualizar_perfil(
  p_nombre TEXT DEFAULT NULL,
  p_avatar_url TEXT DEFAULT NULL
) RETURNS void
LANGUAGE plpgsql SECURITY DEFINER
AS $$
BEGIN
  UPDATE public.perfiles
  SET
    nombre = COALESCE(p_nombre, nombre),
    avatar_url = COALESCE(p_avatar_url, avatar_url)
  WHERE id = auth.uid();
END;
$$;

-- 4. Agregar campo para solicitud de eliminación
ALTER TABLE public.perfiles
ADD COLUMN IF NOT EXISTS eliminacion_solicitada_en TIMESTAMPTZ DEFAULT NULL;

-- 5. RPC para solicitar eliminación de cuenta
CREATE OR REPLACE FUNCTION public.solicitar_eliminacion_cuenta()
RETURNS void
LANGUAGE plpgsql SECURITY DEFINER
AS $$
BEGIN
  UPDATE public.perfiles
  SET eliminacion_solicitada_en = NOW()
  WHERE id = auth.uid();
END;
$$;

-- 6. RPC para verificar si hay eliminación pendiente
CREATE OR REPLACE FUNCTION public.eliminacion_pendiente()
RETURNS JSONB
LANGUAGE plpgsql SECURITY DEFINER
AS $$
DECLARE
  v_fecha TIMESTAMPTZ;
  v_result JSONB;
BEGIN
  SELECT eliminacion_solicitada_en INTO v_fecha
  FROM public.perfiles
  WHERE id = auth.uid();

  IF v_fecha IS NULL THEN
    v_result := jsonb_build_object('pendiente', false);
  ELSE
    v_result := jsonb_build_object(
      'pendiente', true,
      'solicitada_en', v_fecha,
      'eliminacion_en', v_fecha + INTERVAL '7 days'
    );
  END IF;

  RETURN v_result;
END;
$$;
```

### 2.2 Nuevos archivos Dart

#### `lib/features/profile/domain/repositories/profile_repository.dart`

```dart
import 'package:kerdos/features/auth/domain/entities/user.dart';

abstract class ProfileRepository {
  Future<UserEntity> updateName(String nombre);
  Future<String> uploadAvatar(String filePath);
  Future<UserEntity> updateAvatar(String avatarUrl);
  Future<void> requestAccountDeletion();
  Future<Map<String, dynamic>?> checkDeletionStatus();
}
```

#### `lib/features/profile/data/repositories/profile_repository_impl.dart`

Implementación con:
- `supabase.from('perfiles').update(...)` + RPC `actualizar_perfil`
- `supabase.storage.from('avatars').upload(...)` para avatar
- RPC `solicitar_eliminacion_cuenta`

#### `lib/features/profile/presentation/providers/profile_provider.dart`

Providers:
- `profileRepositoryProvider` — instancia del repositorio
- `profileNotifierProvider` — `StateNotifier<ProfileState>` con estados: idle, loading, updating, error
- `profileStateProvider` — expone ProfileState

Métodos del notifier:
- `updateName(String nombre)` → llama repositorio → actualiza `currentUserProvider`
- `updateAvatar(String filePath)` → upload → update URL → refresh
- `requestDeletion()` → llama RPC → logout con mensaje

#### `lib/features/profile/presentation/screens/edit_profile_screen.dart`

Pantalla de edición con:
- Avatar actual (tappable) → bottom sheet: "Tomar foto" / "Elegir de galería"
- Campo de texto para nombre
- Botón "Guardar cambios"
- Navegación con `context.go` (ruta `/editar-perfil`)

**Flujo de cambio de avatar:**
1. Tap en avatar → `showModalBottomSheet` con opciones
2. `ImagePicker` → `pickImage(source: ImageSource.camera/gallery)`
3. Comprimir imagen (opcional)
4. Upload a `avatars/{userId}/{timestamp}.jpg`
5. Obtener URL pública de Supabase Storage
6. Llamar RPC `actualizar_perfil(p_avatar_url: url)`
7. Refrescar `currentUserProvider`

### 2.3 Archivos modificados

#### `pubspec.yaml`

Agregar dependencias:
```yaml
image_picker: ^1.1.2
```

#### `lib/app/router/app_router.dart`

Agregar ruta (fuera del StatefulShellRoute, como push):
```dart
GoRoute(
  path: '/editar-perfil',
  name: 'editProfile',
  pageBuilder: (context, state) =>
      _slideTransition(const EditProfileScreen(), state),
),
```

#### `lib/features/profile/presentation/screens/profile_screen.dart`

- Agregar `Positioned` con icono de lápiz/cámara sobre el avatar
- Al tap → `context.push('/editar-perfil')`

---

## Fase 3 — Nuevas secciones y UI

### 3a. Pull-to-refresh + estados de carga

**Archivo:** `lib/features/profile/presentation/screens/profile_screen.dart`

- Envolver contenido en `RefreshIndicator` (se puede usar `KerdosTabScaffold` con `RefreshIndicator` alrededor del `child`)
- Provider expone `isLoading: bool`
- Mientras carga: mostrar shimmer usando `ShimmerLoading.circle()` para avatar, `ShimmerLoading.card()` para stats, `ShimmerLoading.text()` para nombre/email

**Nota:** `ShimmerLoading` ya existe en `lib/features/shared/widgets/shimmer_loading.dart`. Tiene factory methods: `.card()`, `.text()`, `.circle()`, `.dashboard()`.

### 3b. Sección Configuración (notificaciones)

**Widget nuevo:** `_SettingsSection` en `profile_screen.dart`

```
┌─────────────────────────────────────┐
│  ⚙️  Configuración                  │
│                                     │
│  ┌─────────────────────────────────┐│
│  │ 🔔 Notificaciones    [switch]  ││
│  └─────────────────────────────────┘│
└─────────────────────────────────────┘
```

**Comportamiento:**
- Switch controla `flutter_local_notifications` (ya en pubspec pero sin uso)
- Estado persiste en memoria con `StateProvider<bool>`
- Al activar: solicitar permiso de notificaciones
- Al desactivar: cancelar notificaciones programadas

**Provider:**
```dart
final notificacionesActivasProvider = StateProvider<bool>((ref) => false);
```

### 3c. Sección Cuenta

**Widget nuevo:** `_AccountSection` en `profile_screen.dart`

```
┌─────────────────────────────────────┐
│  👤  Cuenta                         │
│                                     │
│  ┌─────────────────────────────────┐│
│  │ 📄 Términos y Condiciones   >  ││ → url_launcher
│  ├─────────────────────────────────┤│
│  │ 🔒 Política de Privacidad   >  ││ → url_launcher
│  ├─────────────────────────────────┤│
│  │ 🗑️  Eliminar cuenta        >  ││ → diálogo + RPC
│  └─────────────────────────────────┘│
└─────────────────────────────────────┘
```

#### Términos y Política de Privacidad

Usar `url_launcher` para abrir URLs externas.

**Agregar a `pubspec.yaml`:**
```yaml
url_launcher: ^6.3.1
```

**Comportamiento:**
```dart
// Cada item es un InkWell > ListTile o Container con Row
// Al tap:
await launchUrl(Uri.parse('https://kerdos.com/terminos'));
```

#### Eliminar cuenta

**Flujo completo:**

1. Usuario tap en "Eliminar cuenta"
2. `showDialog` con advertencia:
   ```
   ⚠️ Eliminar cuenta

   Se eliminarán todos tus datos, progreso, monedas y logros.

   Tu cuenta se eliminará automáticamente en 7 días.
   Si deseas recuperarla, contacta a soporte
   antes de esa fecha.

   [Cancelar]  [Solicitar eliminación]
   ```
3. Confirmar → llamar RPC `solicitar_eliminacion_cuenta()`
4. Mostrar `SnackBar`: "Solicitud recibida. Tu cuenta será eliminada en 7 días."
5. Cerrar sesión (`authNotifier.signOut()`)
6. Navegar a `/login`

**Backend (futuro):**
- Proceso diario que consulta `perfiles WHERE eliminacion_solicitada_en < NOW() - INTERVAL '7 days'`
- Elimina el usuario de `auth.users` (cascade eliminará `perfiles` y tablas relacionadas)
- Opciones: Edge Function con pg_cron, o script externo

---

## Resumen de archivos

### Nuevos (8)

| Archivo | Propósito |
|---------|-----------|
| `supabase/migrations/00005_profile_features.sql` | Storage bucket, RPCs, columna eliminación |
| `lib/features/profile/domain/repositories/profile_repository.dart` | Interfaz del repositorio de perfil |
| `lib/features/profile/data/repositories/profile_repository_impl.dart` | Implementación Supabase + Storage |
| `lib/features/profile/presentation/providers/profile_provider.dart` | StateNotifier + providers |
| `lib/features/profile/presentation/screens/edit_profile_screen.dart` | Pantalla de edición de perfil |
| `docs/PLAN_MEJORAS_PERFIL.md` | Este documento |

### Modificados (5)

| Archivo | Cambio |
|---------|--------|
| `pubspec.yaml` | Agregar `image_picker` y `url_launcher` |
| `lib/features/auth/data/datasources/auth_remote_datasource.dart` | Consultar `perfiles` para datos reales |
| `lib/features/profile/presentation/screens/profile_screen.dart` | Botón editar, pull-to-refresh, shimmer, secciones Settings + Account |
| `lib/app/router/app_router.dart` | Ruta `/editar-perfil` |

---

## Dependencias a agregar

```yaml
image_picker: ^1.1.2    # Fase 2 - seleccionar avatar
url_launcher: ^6.3.1    # Fase 3c - abrir términos/privacidad
```

> `shared_preferences` no es necesario porque las preferencias son mínimas (solo notificaciones, se usa `StateProvider`).
> `flutter_local_notifications` ya está en pubspec pero sin usar — se reutiliza para el toggle de notificaciones.

---

## Estados de carga (shimmer) — Fase 3a

Usar `ShimmerLoading` existente:

```dart
// Mientras isLoading:
Column(
  children: [
    ShimmerLoading.circle(radius: 53),       // avatar
    const SizedBox(height: 14),
    ShimmerLoading.text(lines: 1),            // nombre
    const SizedBox(height: 4),
    ShimmerLoading.text(lines: 1),            // email
    const SizedBox(height: 28),
    Row(
      children: [
        ShimmerLoading.card(),                // stat grid (2x2)
        ShimmerLoading.card(),
      ],
    ),
  ],
)
```

---

## Orden de implementación

```
Fase 1 ──► Fase 2 ──► Fase 3a ──► Fase 3b ──► Fase 3c
(corrección) (editar)   (UI)       (notifs)    (cuenta)
```

Cada fase es independiente. Se puede empezar por la 1 (la más crítica) mientras se planifican las demás.

---

## Verificación

Después de cada fase, ejecutar:

```bash
flutter analyze
flutter test
dart format --set-exit-if-changed lib/
```
