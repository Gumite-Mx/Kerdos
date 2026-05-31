# 008 — Flujos de Usuario y Mapa de Pantallas

> **Propósito:** Definir cada pantalla del MVP, su propósito, los elementos clave que contiene y cómo navega el usuario entre ellas. Base para crear mockups en Figma y para la implementación de rutas en Flutter.

---

## 1. Mapa de Navegación (Sitemap)

```
                    ┌─────────────────────┐
                    │   Splash Screen     │
                    │   (carga inicial)   │
                    └─────────┬───────────┘
                              │
                    ┌─────────▼───────────┐
                    │   ¿Sesión activa?   │
                    └──────┬──────┬───────┘
                       No  │      │  Sí
                    ┌──────▼──┐   │
                    │  Login  │   │
                    │  Screen │   │
                    └──────┬──┘   │
                           │      │
                    ┌──────▼──────▼───────┐
                    │    Onboarding*      │
                    │  (solo 1ra vez)     │
                    └──────────┬──────────┘
                               │
                    ┌──────────▼──────────┐
                    │     Home /          │
                    │   Dashboard         │ ◄── Bottom Nav Tab 1
                    │  (progreso, racha,  │
                    │   siguiente lección)│
                    └──────────┬──────────┘
                               │
              ┌────────────────┼────────────────┐
              ▼                ▼                ▼
    ┌─────────────────┐ ┌──────────────┐ ┌──────────────┐
    │  Lista Módulos  │ │   Logros     │ │   Perfil     │
    │  / Lecciones    │ │  (post-MVP)  │ │              │
    │  Bottom Nav 2   │ │  Bottom Nav 3│ │  Bottom Nav 4│
    └────────┬────────┘ └──────────────┘ └──────┬───────┘
             │                                   │
             ▼                                   ▼
    ┌─────────────────┐                  ┌──────────────┐
    │  Pantalla       │                  │  Ver Perfil  │
    │  Lección        │                  │  Cerrar Ses. │
    │  (texto+audio+  │                  │  Estadísticas│
    │   quizzes)      │                  └──────────────┘
    └────────┬────────┘
             │
             ▼
    ┌─────────────────┐
    │  Quiz Feedback  │
    │  (modal overlay)│
    └────────┬────────┘
             │
             ▼
    ┌─────────────────┐
    │  Resumen        │
    │  Lección        │
    │  (completada)   │
    └────────┬────────┘
             │
             ▼
    ┌─────────────────┐
    │  Home / Siguiente│
    └─────────────────┘
```

**\*Onboarding:** Postergado a post-MVP para simplificar el lanzamiento. El MVP muestra directamente el Dashboard tras login.

---

## 2. Flujo Principal (Happy Path del MVP)

```
[Login Google]
    │
    ▼
[Home Dashboard]
    │  Ve su progreso general
    │  Toca "Continuar aprendiendo"
    ▼
[Lista de Lecciones del Módulo actual]
    │  Toca la siguiente lección disponible
    ▼
[Pantalla de Lección]
    │  Lee texto + escucha audio
    │  Responde quizzes incrustados (3-4 por lección)
    │  Recibe feedback inmediato
    ▼
[Resumen de Lección Completada]
    │  Monedas ganadas
    │  Progreso del módulo actualizado
    │  Personaje celebra
    ▼
[Home Dashboard actualizado]
    │  Streak incrementado
    │  Barra de progreso refleja el avance
```

---

## 3. Especificación de Pantallas

---

### 3.1 Splash Screen

| Propiedad | Especificación |
|-----------|----------------|
| **ID** | `SPLASH-01` |
| **Propósito** | Carga inicial de la app y determinación de ruta (login vs dashboard) |
| **Ruta** | `/splash` |
| **Duración** | 1.5-2.5 segundos (mientras se verifica sesión) |

**Elementos en pantalla:**
- Logo de Kerdos (animado, escala suave de 0.8 → 1.0 + fade in)
- Tagline: *"Gana el control de tu dinero"* (Inter Regular 14px, Neutral-600) — aparece 500ms después
- Loading indicator sutil (indicador de progreso lineal delgado en Primary, parte inferior)

**Transiciones:**
- Entrada: Fade in (400ms)
- Salida: Fade out (300ms) → redirección a `/login` o `/home`

**Decisión:** Usar indicador de progreso lineal (no spinner circular) para dar sensación de carga medida.

---

### 3.2 Login Screen

| Propiedad | Especificación |
|-----------|----------------|
| **ID** | `LOGIN-01` |
| **Propósito** | Autenticación del usuario vía Google OAuth |
| **Ruta** | `/login` |
| **Acceso** | Usuarios sin sesión activa |

**Elementos en pantalla:**
- Logo de Kerdos (centrado, 80px altura)
- Ilustración decorativa (estilo flat illustration de persona con billete/planta creciendo)
- Título: *"Tu viaje financiero empieza aquí"* (Outfit Bold 26px, centrado)
- Subtítulo: *"Aprende, invierte y cumple tus metas en español"* (Inter Regular 14px, Neutral-600, centrado)
- Botón "Continuar con Google" (especificación en 007)
- Footer: *"Al continuar, aceptas nuestros Términos y Política de Privacidad"* (Inter 11px, Neutral-400)

**Estados visuales:**
| Estado | Comportamiento |
|--------|----------------|
| Inicial | Botón Google + textos visibles |
| Loading Google Auth | Botón muestra CircularProgressIndicator (Primary) + texto "Conectando..." |
| Error Google Auth | SnackBar inferior: "No se pudo conectar con Google. Intenta de nuevo." con botón Reintentar |
| Éxito | Redirección suave a `/home` |

**Nota:** Sin soporte de email/password en el MVP. Solo Google.

---

### 3.3 Home / Dashboard

| Propiedad | Especificación |
|-----------|----------------|
| **ID** | `HOME-01` |
| **Propósito** | Vista principal: estado del usuario, progreso, acceso rápido a la siguiente lección |
| **Ruta** | `/home` |
| **Bottom Nav** | Tab 1 (activo) |

**Layout (orden top-to-bottom):**

```
┌─────────────────────────────────────┐
│  👋 ¡Hola, [nombre]!   🔥 5        │
│  Buenos días                   🪙 120│
│                                     │
│  ┌─────────────────────────────┐   │
│  │  Tu Progreso General        │   │
│  │  ▓▓▓▓▓▓▓▓░░░░░░  40%       │   │
│  │  8/20 lecciones completo     │   │
│  │  ⏱ 45 min de estudio        │   │
│  └─────────────────────────────┘   │
│                                     │
│  ┌─────────────────────────────┐   │
│  │  📚 Siguiente lección       │   │
│  │  "¿Qué es una TDC?"         │   │
│  │  Módulo: Fundamentos        │   │
│  │  ⏱ 8 min      [▶ Continuar] │   │
│  └─────────────────────────────┘   │
│                                     │
│  ┌─────┐ ┌─────┐ ┌─────┐ ┌─────┐ │
│  │ 📊  │ │ 💰  │ │ 🎯  │ │ 📖  │ │
│  │ 40%  │ │ $0   │ │2/5  │ │8/20 │ │
│  │ Gral.│ │Ahorro│ │Metas │ │Lecc.│ │
│  └─────┘ └─────┘ └─────┘ └─────┘ │
│                                     │
│  [Personaje 2D animado - idle]      │
│                                     │
│  ┌─────────────────────────────┐   │
│  │  Módulos rápidos            │   │
│  │  📂 Fundamentos       ▓▓▓40%│   │
│  │  📂 Ahorro            ▓░░10%│   │
│  │  📂 Deudas           🔒     │   │
│  │  📂 Inversión        🔒     │   │
│  └─────────────────────────────┘   │
├─────────────────────────────────────┤
│  🏠 Inicio  📚 Lecciones  🏆 Logros │
│  👤 Perfil                          │
└─────────────────────────────────────┘
```

**Personaje en Home:**
- Estado `idle`: respiración suave, parpadea cada 5s.
- Si hay racha activa: muestra llamas alrededor (estado `streak`).
- Si el usuario toca al personaje: reacción `happy` + frase motivacional aleatoria.

**Modelo de datos necesario para esta pantalla:**
```dart
class DashboardData {
  final String nombre;
  final int rachaActual;
  final int monedas;
  final double progresoGeneral; // 0.0 - 1.0
  final int leccionesCompletadas;
  final int totalLecciones;
  final ProximaLectura siguienteLeccion;
  final List<ProgresoModulo> modulos;
}
```

---

### 3.4 Lista de Lecciones por Módulo

| Propiedad | Especificación |
|-----------|----------------|
| **ID** | `LESSONS-01` |
| **Propósito** | Explorar todas las lecciones organizadas por módulo |
| **Ruta** | `/lecciones` |
| **Bottom Nav** | Tab 2 (activo) |

**Layout:**

```
┌─────────────────────────────────────┐
│  ← Atrás        📚 Lecciones       │
│                                     │
│  ┌─────────────────────────────┐   │
│  │  [Barra de búsqueda]        │   │
│  │  (post-MVP) placeholder     │   │
│  └─────────────────────────────┘   │
│                                     │
│  ──── Módulo 1: Fundamentos ────   │
│  ✅ ¿Qué son las finanzas?    ⏱5m  │
│  ✅ Ingresos vs Gastos        ⏱7m  │
│  ▶  La regla 50/30/20        ⏱8m  │
│  🔒 Ahorro de emergencia     ⏱6m  │
│  🔒 Inflación explicada      ⏱4m  │
│                                     │
│  ──── Módulo 2: Ahorro ─────────   │
│  🔒 Introducción al ahorro   ⏱5m  │
│  🔒 Método de sobres         ⏱8m  │
│  ...                              │
└─────────────────────────────────────┘
```

**Estados de lección:**
| Icono | Estado | Comportamiento |
|-------|--------|----------------|
| 🔒 | Bloqueado | Muestra tooltip: "Completa la lección anterior" |
| ▶ | Disponible | Toca → navega a la lección |
| ✅ | Completado | Muestra puntaje del quiz al lado |
| 🔄 | En progreso | Muestra % de avance en barra delgada |

**Transición:** Al tocar una lección disponible, navegación push a `/leccion/:id` con animación slide de derecha a izquierda.

---

### 3.5 Pantalla de Lección (Core)

| Propiedad | Especificación |
|-----------|----------------|
| **ID** | `LESSON-01` |
| **Propósito** | Consumir el contenido educativo: leer, escuchar, responder quizzes |
| **Ruta** | `/leccion/:id` |

**Layout:**

```
┌─────────────────────────────────────┐
│  ← Atrás    La regla 50/30/20  🔥  │
│                                     │
│  ┌─── Controles de Audio ────────┐ │
│  │  ⏪ ‖ ⏩  ▓▓▓▓▓▓▓░░░░  01:23 │ │
│  │  Velocidad: 1x                │ │
│  └───────────────────────────────┘ │
│                                     │
│  ──── Contenido (scroll) ────────  │
│                                     │
│  [Párrafo 1 - texto resaltado       │
│   mientras se narra]               │
│                                     │
│  [Imagen/ilustración opcional]      │
│                                     │
│  [Párrafo 2 - texto normal]        │
│                                     │
│  ┌──── QUIZ INCORPORADO ─────────┐ │
│  │  ❓ ¿Qué porcentaje           │ │
│  │  destina la regla 50/30/20    │ │
│  │  al ahorro?                   │ │
│  │                               │ │
│  │  ○ 10%                       │ │
│  │  ○ 20%  ←                    │ │
│  │  ○ 30%                       │ │
│  │  ○ 50%                       │ │
│  │                               │ │
│  │     [Responder]              │ │
│  └───────────────────────────────┘ │
│                                     │
│  [Párrafo 3 - continúa..]          │
│                                     │
│  ──────── Fin de lección ────────  │
│                                     │
│  [✅ Completar lección]            │
└─────────────────────────────────────┘
```

**Comportamiento del scroll:**
- El audio se sincroniza con el scroll automático (cuando el audio avanza, el scroll sigue al párrafo actual).
- El usuario puede hacer scroll manual sin romper la sincronización (al tocar "Sincronizar" vuelve al punto actual del audio).
- El párrafo actual se resalta con fondo Neutral-100 + borde izquierdo Primary (3px).

**Quiz dentro de la lección:**
- Aparece como una card incrustada en el contenido (no como pantalla separada).
- Cuando el usuario llega al quiz, el audio se pausa automáticamente.
- Al responder, se muestra feedback inline (no modal — para no sacar al usuario del flujo de lectura).
- El quiz ocupa su lugar en el scroll, no es un overlay.

**Estados del quiz inline:**
| Momento | UI |
|---------|----|
| Sin responder | Opciones en círculos vacíos, botón "Responder" deshabilitado |
| Opción seleccionada | Círculo relleno (Primary), botón "Responder" habilitado |
| Correcto | Opción se pone verde + icono ✅ + explicación + "Bien hecho" del personaje |
| Incorrecto | Opción se pone roja + se marca la correcta en verde + explicación + "Casi" del personaje |

---

### 3.6 Resumen de Lección Completada

| Propiedad | Especificación |
|-----------|----------------|
| **ID** | `LESSON-SUMMARY-01` |
| **Propósito** | Celebrar el logro, mostrar resultados y motivar a la siguiente |
| **Ruta** | Aparece como overlay después de completar una lección |

**Layout:**

```
┌─────────────────────────────────────┐
│                                     │
│           🎉 ¡Lección               │
│           completada!               │
│                                     │
│    [Personaje animado - happy]      │
│                                     │
│   📊 Puntaje del quiz               │
│   3/4 correctas  ★★★○               │
│                                     │
│   🪙 +30 monedas                    │
│   🔥 Racha: 5 días                  │
│                                     │
│   ┌─────────────────────────┐      │
│   │  📚 Siguiente lección  │      │
│   └─────────────────────────┘      │
│                                     │
│   [ Volver al Dashboard ]          │
│                                     │
└─────────────────────────────────────┘
```

**Animación de entrada:**
1. Overlay aparece con fade + scale (300ms).
2. Monedas caen con animación de conteo (0 → 30, 2s duración).
3. Personaje entra con animación de salto desde abajo.

**Botones:**
| Botón | Acción |
|-------|--------|
| "Siguiente lección" | Navega a la siguiente lección disponible |
| "Volver al Dashboard" | Pop to `/home` |

---

### 3.7 Perfil

| Propiedad | Especificación |
|-----------|----------------|
| **ID** | `PROFILE-01` |
| **Propósito** | Ver datos del usuario, progreso global y cerrar sesión |
| **Ruta** | `/perfil` |
| **Bottom Nav** | Tab 4 (activo) |

**Elementos:**
- Avatar (foto de Google), nombre, email
- Estadísticas: lecciones completadas, racha máxima, total monedas, tiempo total de estudio
- Botón "Cerrar sesión" (Secondary Button, color Error)
- Versión de la app (Inter 12px, Neutral-400, al final)

---

## 4. Matriz de Transiciones

| Transición | Animación | Duración | Curva |
|------------|-----------|----------|-------|
| Splash → Login | Fade out → Fade in | 400ms | easeInOut |
| Splash → Home | Fade out → Slide up | 500ms | easeOut |
| Login → Home | Slide left + Fade | 350ms | easeInOut |
| Tab switch | Fade cross-dissolve | 250ms | easeIn |
| Lección → Lección | Slide right (push) | 350ms | easeInOut |
| Modal lección completada | Scale 0.8→1.0 + Fade | 300ms | spring(0.5, 0.8) |
| Quiz feedback inline | Height animation | 200ms | easeOut |
| Personaje cambio estado | Cross-fade entre animaciones Rive | 200ms | easeInOut |

---

## 5. Pantallas Pospuestas (Post-MVP)

| Pantalla | ID | Razón de diferimiento |
|----------|----|-----------------------|
| Onboarding (3 slides) | `ONBOARD-01` | El MVP puede explicar el valor en la pantalla de login + primer uso guiado |
| Logros detallados | `ACHIEVEMENTS-01` | Tab 3 del Bottom Nav. El MVP muestra logros básicos en Home |
| Rankings / Social | `SOCIAL-01` | Complejidad social, requiere backend adicional |
| Configuración | `SETTINGS-01` | Notificaciones, tema oscuro, idioma | Kerdos |
| Admin CMS | `ADMIN-01` | Panel web para gestionar contenido | Diferido a fase de escalamiento |
