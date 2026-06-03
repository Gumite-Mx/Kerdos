# Kerdos — Estado del Proyecto (MVP)

> Documento de seguimiento — 31 de mayo de 2026
> Próxima actualización: al completar cada módulo del MVP

---

## 1. Resumen Ejecutivo

**App**: Kerdos — Educación financiera para México
**Plataforma**: Flutter 3.29.2 → Android (MVP), iOS post-MVP
**Backend**: Supabase (Auth + PostgreSQL + Storage)
**Estado general**: ⬜ 68% del MVP completado

### Lo que funciona hoy
```
Login con Google → Home con datos reales → 
Lista de lecciones → Pantalla de lección con quizzes →
Validación de quizzes → Marcar como completada → 
Progreso actualizado → Rachas (vía trigger DB) →
Monedas (vía RPC award_coins) → Perfil con datos reales →
Logros (UI + backend check-achievements) → Confetti al completar lección
```

### Lo que falta
```
Personaje Kairo (Rive) → Audios TTS →
Celebración UI de logros nuevos → Modo offline → Ads →
Release Play Store
```

---

## 2. Módulos del MVP — Estado Detallado

### 2.1 ⚙️ Infraestructura

| Componente | Estado | Detalle |
|------------|--------|---------|
| Proyecto Flutter | ✅ | Creado con Clean Architecture |
| GoRouter (7 rutas) | ✅ | splash, login, home, lecciones, leccion/:id, logros, perfil |
| Deep-link redirect | ✅ | Manejo de `com.kerdos.kerdos://login-callback` |
| KerdosTabShell | ✅ | Shell personalizado con navbar inferior redesñada |
| Tema Material 3 | ✅ | Monocromático (negro/gris), tipografía Outfit + Inter |
| Diseño System | ✅ | Documento 007-DISENO-SISTEMA.md |
| Git | ✅ | 2 commits (`b408f2d`, `ba272ca`) |
| AGENTS.md | ✅ | Comandos + convenciones para AI |
| Archivos en lib/ | ✅ | 42-46 archivos Dart |
| Tests unitarios | ✅ | 18 tests (entidades, repos, providers) |

### 2.2 🗄️ Base de Datos + Edge Functions (Supabase)

| Componente | Estado | Detalle |
|------------|--------|---------|
| Proyecto Supabase | ✅ | `bdistkrcwwfxcxubsyfl` |
| Migración 00001 | ✅ | Schema inicial (5 tablas) |
| Migración 00002 | ✅ | TEXT IDs para modulos/lecciones |
| Migración 00003 | ✅ | Seguridad (RLS + políticas) |
| Seed data | ✅ | 4 módulos, 8 lecciones, 8 quizzes con timestamps |
| RLS policies | ✅ | 5 políticas activas |
| Triggers | ✅ | Auto-create perfil + on_progreso_actualizado (streak) |
| Índices | ✅ | 5 índices en FK |
| Edge Function validate-quiz | ✅ | Valida respuestas, registra en respuestas_quiz, feedback |
| Edge Function complete-lesson | ✅ | Marca completada, otorga monedas, llama check-achievements |
| Edge Function check-achievements | ✅ | Evalúa condiciones e inserta logros nuevos |
| Trigger on_progreso_actualizado | ⚠️ | **Faltaba en DB remota — creado manualmente (ver 013-RACHAS-LOGROS.md)** |

### 2.3 🔐 Autenticación

| Componente | Estado | Detalle |
|------------|--------|---------|
| Google Cloud Console | ✅ | Proyecto + OAuth consent + Web Client + Android Client |
| SHA-1 fingerprint | ✅ | `C5:56:1C:CA:8A:B9:70:B6:AA:59:7A:E2:8E:C8:49:6F:28:A3:A3:C1` |
| Supabase Google provider | ✅ | Activado con Web Client ID |
| AuthRemoteDataSource | ✅ | signInWithGoogle, signOut, getCurrentSession, onAuthChange |
| AuthRepository (abstract + impl) | ✅ | |
| AuthNotifier (StateNotifier) | ✅ | 5 estados: Initial, Loading, Authenticated, Unauthenticated, Error |
| SplashScreen | ✅ | Logo animado, detecta sesión activa, redirige automáticamente |
| LoginScreen | ✅ | Botón "Continuar con Google" con OAuth + deep-link callback |
| **Google Sign-In funcional** | ✅ | Flujo completo OAuth + sesión persistente + auto-create perfil |

### 2.4 🏠 Home / Dashboard

| Componente | Estado | Detalle |
|------------|--------|---------|
| DashboardData entity | ✅ | nombre, racha, monedas, progreso, módulos, sig. lección |
| Dashboard data source | ✅ | Consulta Supabase: perfiles + modulos + lecciones + progreso |
| Providers | ✅ | `dashboardDataProvider` + `progresoProvider` |
| Header con saludo dinámico | ✅ | Saludo según hora del día + racha + monedas reales |
| TopicSelectorButton | ✅ | Selector animado de módulos con dropdown |
| LessonPath | ✅ | Ruta de lecciones filtrada por módulo seleccionado |
| Shimmer loading | ✅ | Estados de carga animados para todas las secciones |
| QuickStats | ✅ | Progreso, racha, lecciones, monedas reales |
| Module grid | ✅ | Cuadrícula horizontal de módulos con progreso |
| Placeholder Kairo | ⬜ | Sin personaje aún |

### 2.5 📚 Lecciones

| Componente | Estado | Detalle |
|------------|--------|---------|
| Modulo entity | ✅ | Con fromJson |
| Leccion entity | ✅ | contenidoJson como Map, audioUrl, fromJson |
| ContentRemoteDataSource | ✅ | CRUD completo + Edge Functions |
| ContentRepository (abstract + impl) | ✅ | |
| Providers | ✅ | modulos, leccionesPorModulo, modulosConLecciones, leccion, dashboardData, progreso |
| LessonsScreen | ✅ | Lista real de módulos, estado bloqueado/disponible/completado |
| ModulePathScreen | ✅ | Ruta secuencial de lecciones para un módulo |
| LessonScreen | ✅ | Contenido + quizzes + Edge Function validation + completado |
| AchievementsScreen | ⬜ | UI completa, datos hardcoded — sin backend |

### 2.6 🎯 LessonScreen (completa)

| Componente | Estado | Detalle |
|------------|--------|---------|
| Parseo de contenido_json | ✅ | TextBlock + QuizBlock desde array JSON |
| Bloques de texto | ✅ | Cards con texto educativo, audio_timestamp_ms |
| Quizzes interactivos | ✅ | 4 opciones, feedback visual, explicación |
| **Validación con Edge Function** | ✅ | `validate-quiz` — registra en `respuestas_quiz` |
| **Completar con Edge Function** | ✅ | `complete-lesson` — marca completada + monedas |
| Invalidación de providers | ✅ | Refresca dashboard + progreso al completar |
| Confetti al completar | ✅ | Sistema de partículas animado |
| Shake en respuesta incorrecta | ✅ | Animación de vibración en opciones |
| Pulse en botón completar | ✅ | Animación de pulso cuando todo respuestas correctas |
| Banner "Lección completada" | ✅ | Para lecciones ya completadas |
| Diálogo de salida | ✅ | Confirmación con advertencia de pérdida de progreso |
| Reproductor de audio | ⬜ | Botón "Escuchar" visible pero onTap vacío |
| Navegación desde Home | ✅ | "Continuar" va a la lección real |

### 2.7 👤 Perfil

| Componente | Estado | Detalle |
|------------|--------|---------|
| ProfileScreen | ✅ | UI completa con avatar, stats, logout, diseño redesñado |
| **Datos reales** | ✅ | Lee de `currentUserProvider` — avatar, nombre, email, racha, monedas, fecha de registro |
| Stats grid | ✅ | Racha actual, racha máxima, monedas, member desde |
| Logout | ✅ | Confirmación con diálogo |
| Editar perfil | ⬜ | No está en MVP |

### 2.8 🏆 Logros

| Componente | Estado | Detalle |
|------------|--------|---------|
| AchievementsScreen | ✅ | UI completa con datos reales de `logrosProvider` |
| Backend de logros | ✅ | Edge Function `check-achievements` evalúa condiciones e inserta en `logros_usuario` |
| **Celebración UI de logros nuevos** | ⬜ | `_completarLeccion()` no procesa `nuevosLogros` de la respuesta |

### 2.9 🎨 Personaje / Animaciones

| Componente | Estado | Detalle |
|------------|--------|---------|
| Documento de diseño | ✅ | 009-ANIMACIONES-PERSONAJE.md |
| Paquete `rive` en pubspec | ✅ | Declarado pero no importado ni usado |
| Paquete `lottie` en pubspec | ✅ | Declarado pero no importado ni usado |
| Animaciones de UI con FlutterAnimate | ✅ | Micro-interacciones: shimmer, confetti, shake, pulse, bounce |
| Personaje Kairo (Rive) | ⬜ | Pendiente diseñar .riv file |
| Assets rive/ | ⬜ | Directorio vacío |
| Assets lottie/ | ⬜ | Directorio vacío |

### 2.10 🔊 Audio / Voz

| Componente | Estado | Detalle |
|------------|--------|---------|
| Documento de contenido | ✅ | 010-CONTENIDO-VOZ.md |
| Paquete `just_audio` en pubspec | ✅ | Declarado pero no importado ni usado |
| Seed data con timestamps | ✅ | `audio_timestamp_ms` en bloques de texto |
| Botón "Escuchar" en UI | ✅ | Renderizado pero onTap vacío |
| ElevenLabs TTS config | ⬜ | Pendiente generar audios |
| Subir audios a Supabase Storage | ⬜ | |
| Conectar just_audio en lección | ⬜ | Falta pipeline de reproducción |

---

## 3. Documentación (Kerdos-Docs/)

| # | Documento | Estado |
|---|-----------|--------|
| 000 | Índice | ✅ |
| 001 | Visión del Producto | ✅ |
| 002 | Product Backlog | ✅ |
| 003 | Historias de Usuario | ✅ |
| 004 | Arquitectura Técnica | ✅ |
| 005 | Plan de QA | ✅ |
| 006 | Glosario | ✅ |
| 007 | Diseño del Sistema | ✅ |
| 008 | Flujos y Pantallas | ✅ |
| 009 | Animaciones y Personaje | ✅ |
| 010 | Contenido y Voz | ✅ |
| 011 | Google Sign-In Config | ✅ |
| **012** | **Estado del Proyecto** | **⬅️ ESTE DOCUMENTO** |

---

## 4. Siguientes Pasos (Priorizados)

### 🟥 Prioridad Alta (Core funcional)

| # | Tarea | Depende de | Esfuerzo |
|---|-------|-----------|----------|
| 1 | Feedback de logros nuevos al completar lección (modal celebración) | — | 2 horas |
| 2 | Diseñar personaje Kairo en Rive (idle + happy + talking) | — | 1-2 días |
| 3 | Generar audios ElevenLabs para 8 lecciones | — | 2-3 horas |
| 4 | Subir audios a Supabase Storage bucket `audios_lecciones` | (3) | 30 min |
| 5 | Conectar just_audio en LessonScreen | (4) | 2 horas |
| 6 | Feedback háptico en respuestas correctas/incorrectas | — | 30 min |

### 🟧 Prioridad Media (Completar MVP)

| # | Tarea | Depende de | Esfuerzo |
|---|-------|-----------|----------|
| 7 | Animaciones de transición entre pantallas (FlutterAnimate) | — | 1-2 horas |
| 8 | SplashScreen animada con logo Kerdos + Kairo | (1) | 1 hora |
| 9 | Notificaciones locales (recordatorio de estudio diario) | — | 2 horas |
| 10 | Generar keystore de release + SHA-1 de release | — | 30 min |
| 11 | Agregar Android Client ID de release en Google Cloud | (10) | 10 min |
| 12 | Build APK de release firmado | (10) | 15 min |

### 🟨 Prioridad Baja (Post-MVP / Release)

| # | Tarea | Depende de | Esfuerzo |
|---|-------|-----------|----------|
| 13 | Modo offline con caché local (Hive o SQLite) | — | 3-4 días |
| 14 | Detector de conectividad + banner "sin internet" | — | 1 hora |
| 15 | Integrar AdMob en HomeScreen y entre lecciones | — | 2 días |
| 16 | Listados en Google Play Console + pruebas beta | (12) | 1 semana |
| 17 | Modo oscuro | — | 2 horas |
| 18 | Migrar Google Fonts a assets (empaquetado offline) | — | 30 min |

---

## 5. Arquitectura Actual

```
┌────────────────────────────────────────────────────┐
│                   PRESENTATION                      │
│  Screens (ConsumerWidget) ← Providers (Riverpod)   │
│  KerdosTabShell + KerdosTabScaffold                │
└──────────────────────┬─────────────────────────────┘
                       │ calls
┌──────────────────────▼─────────────────────────────┐
│                     DOMAIN                          │
│  Entities (Equatable) + Repositories (abstract)    │
└──────────────────────┬─────────────────────────────┘
                       │ implements
┌──────────────────────▼─────────────────────────────┐
│                      DATA                           │
│  RemoteDataSource (Supabase) + Repositories (impl) │
└──────────────────────┬─────────────────────────────┘
                       │ HTTP + Edge Functions
              ┌────────▼────────┐
              │    Supabase     │
              │  (Auth + PG +   │
              │   Storage + EF) │
              └─────────────────┘
```

### Edge Functions

| Función | Propósito | Estado |
|---------|-----------|--------|
| `validate-quiz` | Valida respuesta, registra en `respuestas_quiz`, retorna feedback | ✅ |
| `complete-lesson` | Marca lección completada, otorga monedas, actualiza racha | ✅ |
| `check-achievements` | Evalúa condiciones de logros, inserta nuevos desbloqueos | ✅ |

### Features implementadas vs planeadas

```
Feature          DataLayer   Providers   Screens   Edge Fn
────────────────────────────────────────────────────────────
Auth             ✅           ✅          ✅        —
Home             ✅           ✅          ✅        —
Lessons          ✅           ✅          ✅        —
Lesson Player    ✅           ✅          ✅        ✅ (3 EF)
Profile          ✅           ✅          ✅        —
Achievements     ✅           ✅          ✅        ✅
```

---

## 6. Datos Clave

### Supabase
- **URL**: `https://bdistkrcwwfxcxubsyfl.supabase.co`
- **DB**: `postgresql://postgres:{password}@db.bdistkrcwwfxcxubsyfl.supabase.co:5432/postgres`
- **Project ref**: `bdistkrcwwfxcxubsyfl`
- **Tablas**: `perfiles`, `modulos`, `lecciones`, `progreso_lecciones`, `respuestas_quiz`, `logros`, `logros_usuario`, `quiz_correctas`, `transacciones_monedas`
- **Seed**: 4 módulos, 8 lecciones, 8 quizzes

### Google Cloud
- **Proyecto**: Kerdos
- **Android package**: `com.kerdos.kerdos`
- **Debug SHA-1**: `C5:56:1C:CA:8A:B9:70:B6:AA:59:7A:E2:8E:C8:49:6F:28:A3:A3:C1`
- **Redirect URI**: `https://bdistkrcwwfxcxubsyfl.supabase.co/auth/v1/callback`

### Flutter
- **SDK**: `^3.7.2`
- **Análisis**: `flutter analyze` — sin issues
- **Build debug**: `flutter build apk --debug` — exitoso
- **Archivos en lib/**: 42 archivos Dart + 4 widgets compartidos
- **Tests**: 3 archivos, 18 tests unitarios
- **Commits**: 2 (`b408f2d` Initial, `ba272ca` Redesign)

---

## 7. Documentos Relacionados

| Documento | Propósito |
|-----------|-----------|
| `Kerdos-Docs/001-VISION-PRODUCTO.md` | Visión, problema, usuarios, MVP scope |
| `Kerdos-Docs/002-PRODUCT-BACKLOG.md` | Prioridades, épicas, sprints |
| `Kerdos-Docs/007-DISENO-SISTEMA.md` | Colores, tipografía, componentes UI |
| `Kerdos-Docs/008-FLUJOS-PANTALLAS.md` | Mapa de navegación, wireflows |
| `Kerdos-Docs/009-ANIMACIONES-PERSONAJE.md` | Especificación de Kairo + animaciones |
| `Kerdos-Docs/010-CONTENIDO-VOZ.md` | Script de narración, ElevenLabs config |
| `Kerdos-Docs/011-GOOGLE-SIGNIN-CONFIG.md` | Pasos completos de configuración |
| `kerdos_app/AGENTS.md` | Comandos y convenciones para AI |
