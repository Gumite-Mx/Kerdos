# 014 - Rediseño de la pantalla de inicio (Home)

## Objetivo

Mejorar visualmente la pantalla de inicio (`HomeScreen`) unificando la paleta de colores de métricas y badges, compartiendo el diseño de contenedor del panel superior con las estadísticas, y mostrando solo el nombre de pila del usuario.

## Archivos a modificar

| Archivo | Cambios |
|---------|---------|
| `lib/app/theme/app_colors.dart` | +1 constante (`khaki`) |
| `lib/features/home/presentation/screens/home_screen.dart` | 3 secciones: `_HomeHeader`, `_QuickStats`, nuevo `_StatItem` |
| `lib/features/shared/widgets/stat_card.dart` | Sin cambios (se deja intacto) |

---

## 1. Nuevo color: `AppColors.khaki`

**Archivo:** `lib/app/theme/app_colors.dart`

Agregar después de `white`:

```dart
static const Color khaki = Color(0xFFE8E0CD);
```

Color caqui tirando a blanco, usado como color único para todos los iconos de estadísticas y badges del header.

---

## 2. Header — Solo nombre de pila (Punto 4)

**Archivo:** `lib/features/home/presentation/screens/home_screen.dart`
**Clase:** `_HomeHeader` (línea 95)

**Cambio:** Extraer solo el primer nombre del campo `nombre`.

**Antes:**
```dart
final nombre = user?.nombre ?? 'Usuario';
```

**Después:**
```dart
final nombre = (user?.nombre ?? 'Usuario').split(' ').first;
```

---

## 3. Header — Badges color caqui (Punto 2)

**Archivo:** `lib/features/home/presentation/screens/home_screen.dart`
**Clase:** `_HomeHeader`

**Cambio:** Los badges de racha y monedas pasan de usar `bright: true` (icono blanco sobre fondo blanco translúcido) a usar `color: AppColors.khaki` con fondo khaki translúcido.

**Antes:**
```dart
KerdosBadge(bright: true, icon: LucideIcons.flame, value: '$racha'),
KerdosBadge(bright: true, icon: LucideIcons.coins, value: '$monedas'),
```

**Después:**
```dart
KerdosBadge(color: AppColors.khaki, icon: LucideIcons.flame, value: '$racha'),
KerdosBadge(color: AppColors.khaki, icon: LucideIcons.coins, value: '$monedas'),
```

---

## 4. Estadísticas — Contenedor compartido (Puntos 1 y 3)

**Archivo:** `lib/features/home/presentation/screens/home_screen.dart`
**Clase:** `_QuickStats` (línea 533) + nuevo widget `_StatItem`

### 4.1 Eliminar `StatCard` individuales

Las 3 métricas actuales usan `StatCard` con:
- Contenedor blanco individual
- Sombra propia
- Color de icono diferente por tarjeta

### 4.2 Nuevo diseño

| Propiedad | Valor |
|-----------|-------|
| Fondo stats | `AppColors.forest` (mismo que `_TopPanel`) |
| Esquinas inferiores stats | Radius 28 (mismo que `_TopPanel`) |
| Iconos | Todos `AppColors.khaki` |
| Texto de valor | Blanco, bold |
| Texto de label | Blanco con 70% opacidad |
| Contenedores individuales | Eliminados |

### 4.3 Problema de las curvas

El contenedor forest de stats tiene esquinas redondeadas inferiores. Como el fondo del `Scaffold` es `AppColors.forest` (verde), las curvas revelarían verde. Debajo del stats panel va el path de lecciones con fondo blanco, así que las curvas deben revelar **blanco**.

**Solución:** Envolver el contenedor de stats + el path de lecciones en un `Container` con fondo blanco. El contenedor forest se pinta arriba del blanco, y las esquinas redondeadas dejan ver el blanco detrás.

### 4.4 Estructura final del layout (`_DashboardContent`)

```dart
Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    _TopPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: AppSpacing.sp3),
          _HomeHeader(user: user),
          const SizedBox(height: AppSpacing.sp2),
          _TopicSelectorButton(...),
          const SizedBox(height: AppSpacing.sp3),
          AnimatedSwitcher(
            // Solo topic grid cuando está abierto, nada cuando closed
            child: isSelectorOpen
                ? _TopicGridHorizontal(...)
                : const SizedBox.shrink(),
          ),
        ],
      ),
    ),
    // ← El _QuickStats SALE del _TopPanel y se coloca aquí
    Container(
      color: AppColors.white,  // ← fondo blanco detrás de las curvas + path
      child: Column(
        children: [
          _QuickStats(data: data),
          _PathSection(...),
        ],
      ),
    ),
  ],
)
```

### 4.5 Código resultante de `_QuickStats`

```dart
class _QuickStats extends StatelessWidget {
  final DashboardData data;

  const _QuickStats({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
      decoration: const BoxDecoration(
        color: AppColors.forest,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
      ),
      child: Row(
        children: [
          _StatItem(
            icon: LucideIcons.flame,
            value: '${data.rachaActual}',
            label: 'Racha',
          ).animate().fadeIn(duration: 300.ms).slideY(
            begin: 0.1, end: 0, duration: 300.ms,
          ),
          const SizedBox(width: 8),
          _StatItem(
            icon: LucideIcons.bookOpen,
            value: '${data.leccionesCompletadas}/${data.totalLecciones}',
            label: 'Lecc.',
          ).animate(delay: 75.ms).fadeIn(duration: 300.ms).slideY(
            begin: 0.1, end: 0, duration: 300.ms,
          ),
          const SizedBox(width: 8),
          _StatItem(
            icon: LucideIcons.coins,
            value: '${data.monedas}',
            label: 'Monedas',
          ).animate(delay: 150.ms).fadeIn(duration: 300.ms).slideY(
            begin: 0.1, end: 0, duration: 300.ms,
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _StatItem({
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, size: 22, color: AppColors.khaki),
          const SizedBox(height: 4),
          Text(
            value,
            style: AppTypography.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.white,
            ),
          ),
          Text(
            label,
            style: AppTypography.textTheme.labelSmall?.copyWith(
              color: AppColors.white.withValues(alpha: 0.7),
            ),
          ),
        ],
      ),
    );
  }
}
```

---

## 5. Widget `StatCard` — Sin cambios

`lib/features/shared/widgets/stat_card.dart` no se modifica. Ya no se usa en el home pero queda disponible para otras pantallas futuras.

---

## Resumen visual

```
┌──────────────────────────────────┐
│  ¡Hola, Juan!        🔥 5  🪙 42│  ← Header con badges khaki
│  Buenos días                     │
│  ┌──────────────────────────┐    │
│  │  🌿 Tema actual          │    │  ← Selector de tema (dentro _TopPanel)
│  │  Ahorro básico        ▼  │    │
│  └──────────────────────────┘    │
└──────────────────────────────────┘  ← _TopPanel (forest, curva bottom)
┌──────────────────────────────────┐
│  🔥 3/10   📖 3/10   🪙 42     │  ← Stats en contenedor forest
╰──────────────────────────────╯    │  ← Curva bottom (28px) revela BLANCO
├──────────────────────────────────┤  ← Fondo blanco envuelve stats + path
│  ┌──────────────────────────┐    │
│  │  ○ Lección 1            │    │  ← Path de lecciones
│  │  ● Lección 2            │    │
│  │  ● Lección 3            │    │
│  └──────────────────────────┘    │
└──────────────────────────────────┘
```

- **Badges:** Fondo translúcido color khaki, icono khaki
- **Stats:** Contenedor forest independiente, separado del panel superior
- **Stats curvas:** Esquinas inferiores redondeadas (28px) sobre fondo blanco
- **Layout:** `_TopPanel` → `Container(white)` envolviendo `_QuickStats` + `_PathSection`
