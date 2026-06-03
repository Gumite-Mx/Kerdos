# Plan de Rediseño — Cards de Selección de Temas (Home Screen)

## Archivos a modificar

| Archivo | Cambio |
|---|---|
| `lib/app/theme/app_colors.dart` | Agregar `AppColors.burgundy` |
| `lib/features/home/presentation/screens/home_screen.dart` | Rediseño de `_TopicCard`, ajustes en `_TopicGridHorizontal` y flujo de datos |

---

## 1. Flujo de datos

**Cambio:** `_HomeScreenState` usa `modulosConLeccionesProvider` en lugar de `modulosProvider`. Este provider ya existe en `content_provider.dart` y retorna `List<(Modulo, List<Leccion>)>`.

Se pasa `Map<String, bool> progreso` (de `progresoProvider`) hacia `_TopicGridHorizontal` para calcular la próxima lección disponible por módulo.

### Función helper nueva (en `home_screen.dart`)

```dart
Leccion? _siguienteLeccion(List<Leccion> lecciones, Map<String, bool> progreso) {
  for (int i = 0; i < lecciones.length; i++) {
    final l = lecciones[i];
    if (progreso[l.id] == true) continue;
    if (i == 0 || progreso[lecciones[i - 1].id] == true) return l;
  }
  return null;
}
```

### Firma nueva de `_TopicGridHorizontal`

```dart
const _TopicGridHorizontal({
  required this.modulosConLeccionesAsync, // AsyncValue<List<(Modulo, List<Leccion>)>>
  required this.selectedModuloId,
  required this.onSelectModulo,
  required this.progreso, // Map<String, bool>
});
```

---

## 2. Rediseño de `_TopicCard`

**Layout (sin icono):**

```
┌──────────────────┐
│                  │
│  Nombre Completo │  ← multilinea, centrado
│  del Tema        │
│                  │
│                  │  ← separación ~28px
│                  │
│    ┌────────┬──┐ │
│    │ 5 min  │▶ │ │  ← pill centrada horizontalmente
│    └────────┴──┘ │
└──────────────────┘
```

### Dimensiones

| Propiedad | Valor |
|---|---|
| `width` | 160 |
| `height` | ~190 |
| `padding` | `EdgeInsets.all(16)` |
| `borderRadius` | `BorderRadius.circular(20)` |

### Colores por estado

| Propiedad | No seleccionado | Seleccionado |
|---|---|---|
| Fondo | `AppColors.white` | `AppColors.primary` (negro) |
| Título | `AppColors.primaryDark` | `AppColors.white` |
| Borde | `AppColors.primary.withValues(alpha: 0.2)` | `AppColors.primary` |

### Título

- `Text` widget con `modulo.titulo`
- `maxLines: null` (multilinea)
- `textAlign: TextAlign.center`
- `overflow: TextOverflow.visible`
- `style`: `labelMedium` o `titleSmall`, `fontWeight: FontWeight.w600`

### Separación

```dart
const Spacer()  // o SizedBox(height: ~28)
```

### Pill de minutos

- `Container` anidado dentro de un `Center`
- `height: 32`, ancho dinámico (con `Padding` horizontal)
- `borderRadius: BorderRadius.circular(16)` (forma de píldora)
- Fondo: `AppColors.primary.withValues(alpha: 0.1)` (no seleccionado) o `AppColors.white.withValues(alpha: 0.2)` (seleccionado)
- Estructura interna: `Stack` con `Row` + `Positioned` para el círculo

```
┌──────────────────────────────┐
│ Row                          │
│ ┌─────────────────────┬────┐ │
│ │ Padding("5 min")    │    │ │  ← el círculo monta sobre el borde
│ └─────────────────────┴────┘ │
│                    ┌────┐    │
│                    │ ▶  │    │  ← Positioned(right: -4, top: -4)
│                    └────┘    │
└──────────────────────────────┘
```

Implementación:

```dart
SizedBox(
  height: 32,
  child: Stack(
    clipBehavior: Clip.none,
    children: [
      Container(
        height: 32,
        padding: const EdgeInsets.only(left: 12, right: 28),
        decoration: BoxDecoration(
          color: /* según contraste */,
          borderRadius: BorderRadius.circular(16),
        ),
        alignment: Alignment.centerLeft,
        child: Text(
          '${duracionMin} min',
          style: AppTypography.textTheme.labelSmall?.copyWith(
            color: /* según contraste */,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      Positioned(
        right: -4,
        top: 0,
        child: Container(
          width: 32,
          height: 32,
          decoration: const BoxDecoration(
            color: AppColors.burgundy,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.play_arrow_rounded,
            color: Colors.white,
            size: 18,
          ),
        ),
      ),
    ],
  ),
)
```

---

## 3. Layout del grid

- Mismo `ListView.builder` horizontal
- `height` del `SizedBox` contenedor: ~210px (antes 120px)
- `padding: EdgeInsets.symmetric(horizontal: 16)`
- Separación entre cards: `EdgeInsets.only(right: 12)`

---

## 4. Comportamiento

- Selector desplegable se mantiene igual
- `AnimatedSize` sigue funcionando igual
- `_TopicSelectorButton` sin cambios
- Shimmer loading se actualiza para reflejar la nueva altura

---

## 5. Nuevo color

```dart
// En app_colors.dart
static const Color burgundy = Color(0xFF8B2252);
```

---

## 6. Resumen de cambios en `home_screen.dart`

| Sección | Cambio |
|---|---|
| `_HomeScreenState.build` (~L57-66) | Cambiar `modulosProvider` → `modulosConLeccionesProvider` |
| `_DashboardContent` (~L141-162) | Nuevo parámetro `modulosConLeccionesAsync` y pasar `progreso` |
| `_TopicGridHorizontal` (~L346-466) | Nueva firma, nuevo builder (usa tuplas), nuevo shimmer |
| `_TopicCard` (~L469-581) | Rediseño completo sin icono, con pill y círculo play |
| Nuevo helper | Función `_siguienteLeccion` |

---

## 7. Orden de ejecución

1. Agregar `AppColors.burgundy` en `app_colors.dart`
2. Agregar función `_siguienteLeccion` en `home_screen.dart`
3. Modificar `_HomeScreenState.build` para usar `modulosConLeccionesProvider`
4. Modificar `_DashboardContent` para pasar nuevos parámetros
5. Rediseñar `_TopicGridHorizontal` con nueva firma
6. Rediseñar `_TopicCard` con nuevo layout
7. Ejecutar `flutter analyze` y `dart format`
