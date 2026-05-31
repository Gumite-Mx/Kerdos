# 015 - Rediseno de Barra de Navegacion, Tabs y Diseno General

## Objetivo

Redisenar la barra de navegacion inferior (`KerdosBottomNav`), unificar la estructura visual de las 4 pantallas principales (Inicio, Lecciones, Logros, Perfil), agregar transiciones animadas entre tabs, y renovar los iconos de navegacion.

## Resumen de cambios

| Archivo | Accion |
|---------|--------|
| `lib/app/router/app_router.dart` | Migrar a `StatefulShellRoute` para tabs |
| `lib/features/shared/widgets/bottom_nav.dart` | Rediseno completo del navbar |
| `lib/features/shared/widgets/kerdos_tab_scaffold.dart` | **Nuevo** — Scaffold compartido para tabs |
| `lib/features/home/presentation/screens/home_screen.dart` | Migrar a `KerdosTabScaffold` |
| `lib/features/lessons/presentation/screens/lessons_screen.dart` | Banner redisenado + scaffold |
| `lib/features/lessons/presentation/screens/achievements_screen.dart` | Banner + datos reales + scaffold |
| `lib/features/profile/presentation/screens/profile_screen.dart` | Avatar redisenado + grid stats + scaffold |
| `lib/app/theme/app_spacing.dart` | Nueva constante `radiusLg` |
| `lib/app/theme/app_theme.dart` | Ajustes de theme para el nuevo navbar |

---

## 1. Arquitectura de navegacion — `StatefulShellRoute`

**Archivo:** `lib/app/router/app_router.dart`

### Cambio

Migrar las 4 rutas principales de `GoRoute` independientes a un `StatefulShellRoute` con un `StatefulShellBranch` por cada tab.

### Estructura actual

```
/splash        (sin shell)
/login         (sin shell)
/home          (GoRoute independiente)
/lecciones     (GoRoute independiente)
/logros        (GoRoute independiente)
/perfil        (GoRoute independiente)
/tema/:id      (GoRoute independiente)
/leccion/:id   (GoRoute independiente)
```

### Estructura propuesta

```
/splash        (GoRoute)
/login         (GoRoute)
/              (StatefulShellRoute — 4 branches)
  Branch 0 — /home
    /home
  Branch 1 — /lecciones
    /lecciones
    /tema/:id      (subruta)
    /leccion/:id   (subruta)
  Branch 2 — /logros
    /logros
  Branch 3 — /perfil
    /perfil
```

### Codigo propuesto

```dart
final routerProvider = GoRouter(
  initialLocation: '/splash',
  debugLogDiagnostics: kDebugMode,
  redirect: (context, state) {
    if (state.uri.scheme == 'com.kerdos.kerdos') {
      return '/splash';
    }
    return null;
  },
  routes: [
    GoRoute(
      path: '/splash',
      name: 'splash',
      pageBuilder: (context, state) => _fadeTransition(const SplashScreen(), state),
    ),
    GoRoute(
      path: '/login',
      name: 'login',
      pageBuilder: (context, state) => _fadeTransition(const LoginScreen(), state),
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return KerdosTabShell(navigationShell: navigationShell);
      },
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/home',
              name: 'home',
              pageBuilder: (context, state) => _tabTransition(const HomeScreen(), state),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/lecciones',
              name: 'lessons',
              pageBuilder: (context, state) => _tabTransition(const LessonsScreen(), state),
              routes: [
                GoRoute(
                  path: 'tema/:id',
                  name: 'modulePath',
                  pageBuilder: (context, state) {
                    final id = state.pathParameters['id'] ?? '';
                    return _slideTransition(ModulePathScreen(moduloId: id), state);
                  },
                ),
                GoRoute(
                  path: 'leccion/:id',
                  name: 'lesson',
                  pageBuilder: (context, state) {
                    final id = state.pathParameters['id'] ?? '';
                    return _slideTransition(LessonScreen(leccionId: id), state);
                  },
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/logros',
              name: 'achievements',
              pageBuilder: (context, state) => _tabTransition(const AchievementsScreen(), state),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/perfil',
              name: 'profile',
              pageBuilder: (context, state) => _tabTransition(const ProfileScreen(), state),
            ),
          ],
        ),
      ],
    ),
  ],
);
```

### NUEVO: Widget `KerdosTabShell`

```dart
class KerdosTabShell extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const KerdosTabShell({super.key, required this.navigationShell});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: KerdosBottomNav(
        currentIndex: navigationShell.currentIndex,
        onTap: (index) {
          navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          );
        },
      ),
    );
  }
}
```

### Transicion entre tabs (`_tabTransition`)

Reemplazar el `_slideTransition` (slide horizontal, parece navegacion hacia adelante) por una transicion que sugiere **cambio de seccion**:

```dart
CustomTransitionPage _tabTransition(Widget child, GoRouterState state) {
  return CustomTransitionPage(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 250),
    reverseTransitionDuration: const Duration(milliseconds: 200),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return FadeTransition(
        opacity: animation,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.92, end: 1.0).animate(
            CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
          ),
          child: child,
        ),
      );
    },
  );
}
```

### Beneficios

- Estado persistente por tab (scroll position, formularios, etc.)
- Transiciones animadas entre tabs (fade + scale)
- Navegacion jerarquica dentro de cada branch (`/lecciones/tema/:id/leccion/:id`)
- Sin reconstruccion de widgets al cambiar de tab

---

## 2. Rediseno del Bottom Nav

**Archivo:** `lib/features/shared/widgets/bottom_nav.dart`

### 2.1 Firma del widget

```dart
class KerdosBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const KerdosBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });
}
```

### 2.2 Diseno visual

| Propiedad | Valor |
|-----------|-------|
| Fondo | `AppColors.forest` con `Border` top sutil (`white` 8% alpha) |
| Layout | `SafeArea` + `Padding` horizontal 8, vertical 6 |
| Altura total | ~64px (56px hit target + padding) |
| Item activo | Chip/pill envolvente con `AppColors.forestLight` de fondo |
| Item inactivo | Sin fondo, icono `white` 50% opacity |
| Iconos activos | Variante "filled" o "check" del icono |
| Labels | 11px, siempre visibles, bold en activo |

### 2.3 Nuevos iconos por tab

| Tab | Icono inactivo | Icono activo |
|-----|----------------|--------------|
| Inicio | `LucideIcons.house` | `LucideIcons.home` |
| Lecciones | `LucideIcons.bookOpen` | `LucideIcons.bookOpenCheck` |
| Logros | `LucideIcons.award` | `LucideIcons.trophy` |
| Perfil | `LucideIcons.user` | `LucideIcons.userCheck` |

### 2.4 Estructura del widget

```dart
@override
Widget build(BuildContext context) {
  final items = _tabItems;

  return Container(
    decoration: BoxDecoration(
      color: AppColors.forest,
      border: Border(
        top: BorderSide(color: AppColors.white.withValues(alpha: 0.08)),
      ),
    ),
    child: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List.generate(items.length, (i) {
            final isActive = currentIndex == i;
            final item = items[i];
            return Expanded(
              child: GestureDetector(
                onTap: () => onTap(i),
                behavior: HitTestBehavior.opaque,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeOutCubic,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: isActive
                        ? AppColors.forestLight.withValues(alpha: 0.5)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isActive ? item.activeIcon : item.icon,
                        size: 22,
                        color: isActive
                            ? AppColors.primaryLight
                            : AppColors.white.withValues(alpha: 0.5),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.label,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                          color: isActive
                              ? AppColors.primaryLight
                              : AppColors.white.withValues(alpha: 0.5),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    ),
  );
}
```

### 2.5 Animacion

- El `AnimatedContainer` se encarga de la transicion suave del background del pill
- Al presionar un tab, se usa un `GestureDetector` con `onTapDown`/`onTapUp` para escalar momentaneamente el icono (1.0 → 0.9 → 1.0)
- No se necesita `AnimationController` porque `AnimatedContainer` + `AnimatedSwitcher` cubren las transiciones

---

## 3. Nuevo: `KerdosTabScaffold`

**Nuevo archivo:** `lib/features/shared/widgets/kerdos_tab_scaffold.dart`

Widget compartido que unifica la estructura de todas las tab screens.

### Firma

```dart
class KerdosTabScaffold extends StatelessWidget {
  final Widget child;
  final String? title;
  final String? subtitle;
  final List<Widget>? actions;
  final Widget? leading;
  final bool showBanner;
  final Widget? bannerContent;
  final EdgeInsetsGeometry bodyPadding;

  const KerdosTabScaffold({
    super.key,
    required this.child,
    this.title,
    this.subtitle,
    this.actions,
    this.leading,
    this.showBanner = false,
    this.bannerContent,
    this.bodyPadding = const EdgeInsets.fromLTRB(16, 8, 16, 24),
  });
}
```

### Implementacion

```dart
@override
Widget build(BuildContext context) {
  return Scaffold(
    backgroundColor: AppColors.white,
    body: Container(
      color: AppColors.forest,
      child: SafeArea(
        child: Container(
          color: AppColors.white,
          child: ListView(
            padding: bodyPadding,
            children: [
              if (title != null) ...[
                const SizedBox(height: 4),
                KerdosHeader(
                  title: title!,
                  subtitle: subtitle,
                  actions: actions,
                  leading: leading,
                ),
                const SizedBox(height: 16),
              ],
              if (showBanner && bannerContent != null) ...[
                bannerContent!,
                const SizedBox(height: 24),
              ],
              child,
            ],
          ),
        ),
      ),
    ),
  );
}
```

---

## 4. HomeScreen — Migrar a `KerdosTabScaffold`

**Archivo:** `lib/features/home/presentation/screens/home_screen.dart`

- Envolver el contenido existente en `KerdosTabScaffold`
- Mover `_HomeHeader` y `_TopicSelectorButton` al banner del scaffold (opcional)
- Mantener la estructura del rediseno 014 (`_TopPanel` → `Container(white)` → `_QuickStats` + `_PathSection`)
- `KerdosTabShell` ya inyecta el bottom nav, eliminar `bottomNavigationBar` del Scaffold interno

---

## 5. LessonsScreen — Rediseno

**Archivo:** `lib/features/lessons/presentation/screens/lessons_screen.dart`

### 5.1 Banner de progreso

- Cambiar el fondo del `_ForestHeader` de gradient forest a `AppColors.primaryDark` con borde sutil `white` 10% alpha
- Label "Tu progreso" en `white` 70% opacity
- Valor "X de Y lecciones" en `white` bold
- Porcentaje grande a la derecha
- Barra de progreso ya existente, mantener

### 5.2 Tarjetas de modulo

- Mantener el diseno actual con icono + titulo + descripcion + barra de progreso
- Aumentar el icono a 52px
- Reemplazar la barra lineal por un **donut ring** (mini `CircularProgressIndicator`)
- Alinear mejor los elementos

### 5.3 Layout final

```
┌──────────────────────────────────┐
│  El Bosque Financiero           │  ← KerdosHeader
│  ┌──────────────────────────┐    │
│  │  🌳 Tu progreso      42% │    │  ← Banner (forest oscuro)
│  │  5 de 12 lecciones        │    │
│  │  ████████░░░░░░░░░░░░    │    │
│  └──────────────────────────┘    │
│  ┌──────────────────────────┐    │
│  │  🏦 Ahorro    ●●●○○ 60% │    │  ← Tarjeta con donut ring
│  └──────────────────────────┘    │
│  ┌──────────────────────────┐    │
│  │  📈 Inversion  ●●○○○ 40% │    │
│  └──────────────────────────┘    │
└──────────────────────────────────┘
```

---

## 6. AchievementsScreen — Banner + datos reales

**Archivo:** `lib/features/lessons/presentation/screens/achievements_screen.dart`

### 6.1 Datos reales

- Crear provider `achievementsProvider` que obtenga logros desde Supabase o los compute localmente desde `progresoProvider`
- Reemplazar el hardcode de `_achievementGroups`
- Cada logro debe tener: `id`, `titulo`, `descripcion`, `icono`, `desbloqueado`, `fechaDesbloqueo`

### 6.2 Banner de progreso

- Mantener `_ProgressHeader` con el ring de progreso circular
- Ajustar colores: fondo `primarySubtle` en vez de `primary` con 10% alpha
- Icono trofeo dorado

### 6.3 Tarjetas de logro

- Icono 48px con fondo circular
- Efecto de brillo en los desbloqueados (gradiente sutil + shadow glow)
- Bloqueados: gris con candado, opacidad reducida
- Agrupar por categoria con titulo de seccion

### 6.4 Layout final

```
┌──────────────────────────────────┐
│  Logros                          │  ← KerdosHeader
│  ┌──────────────────────────┐    │
│  │  ◯ 60%  5 de 8 logros 🏆│    │  ← Banner con ring
│  └──────────────────────────┘    │
│                                  │
│  Progreso                        │  ← Seccion
│  ┌──────────────────────────┐    │
│  │  👣 Primer paso       ✅ │    │  ← Desbloqueado (brillo)
│  └──────────────────────────┘    │
│  ┌──────────────────────────┐    │
│  │  📚 Estudiante        ✅ │    │
│  └──────────────────────────┘    │
│  ┌──────────────────────────┐    │
│  │  🔒 Dedicado            │    │  ← Bloqueado (gris)
│  └──────────────────────────┘    │
│                                  │
│  Rachas                          │  ← Seccion
│  ┌──────────────────────────┐    │
│  │  🔥 Consistente      ✅ │    │
│  └──────────────────────────┘    │
└──────────────────────────────────┘
```

---

## 7. ProfileScreen — Avatar + Grid Stats

**Archivo:** `lib/features/profile/presentation/screens/profile_screen.dart`

### 7.1 Header de avatar redisenado

- `CircleAvatar` radio 56px
- Borde degradado (primary → primaryLight)
- Badge de verificacion (check verde) en la esquina inferior derecha
- Nombre completo + email debajo

### 7.2 Stats en grid 2x2

Reemplazar la lista vertical por un grid:

```dart
GridView.count(
  crossAxisCount: 2,
  shrinkWrap: true,
  physics: const NeverScrollableScrollPhysics(),
  childAspectRatio: 1.5,
  mainAxisSpacing: 10,
  crossAxisSpacing: 10,
  children: [
    _StatGridItem(
      icon: Icons.local_fire_department_rounded,
      label: 'Racha actual',
      value: '${user?.rachaActual ?? 0}',
      color: AppColors.secondary,
    ),
    _StatGridItem(
      icon: Icons.trending_up_rounded,
      label: 'Racha maxima',
      value: '${user?.rachaMaxima ?? 0}',
      color: AppColors.secondary,
    ),
    _StatGridItem(
      icon: Icons.monetization_on_rounded,
      label: 'Monedas',
      value: '${user?.monedas ?? 0}',
      color: AppColors.secondary,
    ),
    _StatGridItem(
      icon: Icons.calendar_month_rounded,
      label: 'Miembro desde',
      value: fechaStr,
      color: AppColors.primary,
    ),
  ],
)
```

### 7.3 Layout final

```
┌──────────────────────────────────┐
│  Perfil                          │  ← KerdosHeader
│                                  │
│        ┌──────────┐              │
│        │  👤      │              │  ← Avatar 56px con borde degradado
│        │   ✅     │              │
│        └──────────┘              │
│       Juan Perez                 │
│       juan@email.com             │
│                                  │
│  ┌─────────┐  ┌─────────┐       │
│  │ 🔥      │  │ 📈      │       │  ← Grid 2x2
│  │ Racha   │  │ Racha   │       │
│  │ 5       │  │ 12      │       │
│  └─────────┘  └─────────┘       │
│  ┌─────────┐  ┌─────────┐       │
│  │ 🪙      │  │ 📅      │       │
│  │ Monedas │  │ Miembro │       │
│  │ 42      │  │ 1/1/25  │       │
│  └─────────┘  └─────────┘       │
│                                  │
│  ┌──────────────────────────┐    │
│  │  🚪 Cerrar sesion        │    │  ← KerdosButton.wine
│  └──────────────────────────┘    │
│  Kerdos v1.0.0                   │
└──────────────────────────────────┘
```

---

## 8. Nuevos iconos

### Tabla de reemplazo

| Archivo | Cambio |
|---------|--------|
| `bottom_nav.dart` | `LucideIcons.home` → activo, `LucideIcons.house` → inactivo |
| `bottom_nav.dart` | `LucideIcons.bookOpenCheck` → activo, `LucideIcons.bookOpen` → inactivo |
| `bottom_nav.dart` | `LucideIcons.trophy` → activo, `LucideIcons.award` → inactivo |
| `bottom_nav.dart` | `LucideIcons.userCheck` → activo, `LucideIcons.user` → inactivo |

Los iconos activos usan variantes "check" o "filled" para diferenciarse visualmente de los inactivos.

---

## 9. Ajustes al Design System

### `lib/app/theme/app_spacing.dart`

Agregar:

```dart
static const double radiusLg = 28;
```

### `lib/app/theme/app_theme.dart`

Evaluar estos cambios:

```dart
bottomNavigationBarTheme: BottomNavigationBarThemeData(
  backgroundColor: AppColors.forest,
  selectedItemColor: AppColors.primaryLight,
  unselectedItemColor: AppColors.white.withValues(alpha: 0.5),
  type: BottomNavigationBarType.fixed,
  elevation: 0,
  // Nuevo:
  selectedLabelStyle: AppTypography.textTheme.labelMedium?.copyWith(
    fontWeight: FontWeight.w600,
    color: AppColors.primaryLight,
  ),
  unselectedLabelStyle: AppTypography.textTheme.labelMedium?.copyWith(
    color: AppColors.white.withValues(alpha: 0.5),
  ),
),
```

Si se mantiene el widget custom, el theme de `bottomNavigationBarTheme` queda sin uso (es para `NavigationBar` M3). Decidir si migrar o mantener custom.

---

## 10. Resumen visual del flujo completo

```
┌─────────────────────────────────────────────────────┐
│  Estado previamente autenticado                      │
│                                                      │
│  Splash → Login → [ StatefulShellRoute ]            │
│                                                      │
│  ┌─────────────────────────────────────────────┐    │
│  │  Tab 0: Inicio    (HomeScreen)               │    │
│  │  Tab 1: Lecciones  (LessonsScreen)            │    │
│  │  Tab 2: Logros     (AchievementsScreen)       │    │
│  │  Tab 3: Perfil     (ProfileScreen)            │    │
│  │                                               │    │
│  │  Transicion entre tabs: Fade + Scale (0.92)   │    │
│  │  Barra de navegacion: Pill activo + iconos    │    │
│  └─────────────────────────────────────────────┘    │
│                                                      │
│  Desde Lecciones:                                    │
│    /lecciones → /tema/:id → /leccion/:id            │
│    (slide horizontal, navegacion jerarquica)         │
└─────────────────────────────────────────────────────┘
```

**Nota:** Las pantallas sin navbar (`SplashScreen`, `LoginScreen`, `ModulePathScreen`, `LessonScreen`) quedan fuera de `StatefulShellRoute` y mantienen sus transiciones actuales (fade/slide).

---

## Orden de implementacion sugerido

| Paso | Descripcion | Depende de |
|------|-------------|------------|
| 1 | Crear `KerdosTabShell` y `KerdosTabScaffold` | — |
| 2 | Migrar `app_router.dart` a `StatefulShellRoute` | Paso 1 |
| 3 | Redisenar `bottom_nav.dart` (nuevos iconos + pill) | Paso 2 |
| 4 | Migrar `HomeScreen` a `KerdosTabScaffold` | Paso 1 |
| 5 | Redisenar `LessonsScreen` (banner + cards) | Paso 1 |
| 6 | Redisenar `AchievementsScreen` (provider + banner) | Paso 1 |
| 7 | Redisenar `ProfileScreen` (avatar + grid) | Paso 1 |
| 8 | Ajustes finales de theme y spacing | Pasos 3-7 |
