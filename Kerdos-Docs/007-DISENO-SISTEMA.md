# 007 — Sistema de Diseño (Design System)

> **Propósito:** Definir los tokens visuales y componentes reutilizables de Kerdos. Este documento es la fuente de verdad para toda decisión de UI en el MVP y escalable a futuras versiones.

---

## 1. Filosofía de Diseño

```
Educativo  ───  pero  ───  Divertido
Serio       ───  pero  ───  Cálido
Confiable   ───  pero  ───  Cercano
```

Kerdos debe sentirse como un **coach financiero amigable**, no como un libro de texto ni como un juego casual. Cada color, fuente y animación debe reforzar: *"Aprender finanzas no tiene que ser aburrido ni abrumador"*.

---

## 2. Paleta de Colores (Tokens)

### 2.1 Colores Primarios — Confianza y Crecimiento

```
Verde Kerdos (Primary)
  Hex: #2E7D5B
  HSV: 156°, 63%, 49%
  Uso: Botones principales, encabezados, enlaces, barra de progreso

Verde Claro (Primary Light)
  Hex: #4CAF7D
  Uso: Hover/states activos, fondo de tarjetas seleccionadas

Verde Oscuro (Primary Dark)
  Hex: #1B5E3F
  Uso: Texto sobre fondos claros, sombras, estado activo del menú
```

### 2.2 Colores Secundarios — Energía y Gamificación

```
Amarillo Kerdos (Secondary)
  Hex: #F5A623
  Uso: Monedas, estrellas, logros, racha (streak), acentos de gamificación

Naranja (Secondary Dark)
  Hex: #D4891A
  Uso: Badge de notificaciones, warning, streak alto (7+ días)
```

### 2.3 Colores de Feedback

```
Éxito (Quiz correcto)
  Hex: #34C759

Error (Quiz incorrecto)
  Hex: #FF3B30

Info (Tips educativos)
  Hex: #007AFF

Advertencia
  Hex: #FF9500
```

### 2.4 Escala de Neutros

```
Token         Hex       Uso
───           ───       ───
Neutral-900   #1C1C1E   Texto principal (títulos)
Neutral-800   #2C2C2E   Texto secundario (cuerpo)
Neutral-600   #636366   Texto terciario (subtítulos, metadatos)
Neutral-400   #AEAEB2   Texto deshabilitado, placeholders
Neutral-200   #E5E5EA   Bordes, divisores
Neutral-100   #F2F2F7   Fondo de tarjetas, secciones
Neutral-50    #F9F9FB   Fondo de pantalla principal
Blanco        #FFFFFF   Fondos, cards
```

### 2.5 Modo Oscuro (Post-MVP, pero definido desde ahora)

```
Neutral-900   ←→   #FFFFFF
Neutral-100   ←→   #1C1C1E
Neutral-50    ←→   #000000
```

---

## 3. Tipografía

### 3.1 Familia Principal

| Propósito | Fuente | Peso | Tamaños |
|-----------|--------|------|---------|
| Títulos grandes (H1) | `Outfit` o `Sora` | Bold (700) | 28px, 32px |
| Títulos de sección (H2) | `Outfit` o `Sora` | SemiBold (600) | 22px, 24px |
| Subtítulos (H3) | `Outfit` o `Sora` | Medium (500) | 18px, 20px |
| Cuerpo de lección | `Inter` o `Noto Sans` | Regular (400) | 15px, 16px |
| Cuerpo secundario | `Inter` o `Noto Sans` | Regular (400) | 13px, 14px |
| Caption / Etiquetas | `Inter` o `Noto Sans` | Medium (500) | 11px, 12px |
| Quizzes (opciones) | `Inter` o `Noto Sans` | Medium (500) | 15px |

**Regla:** Usar `Outfit` para títulos (personalidad única) e `Inter` para cuerpo (legibilidad máxima). Ambas son gratuitas de Google Fonts con soporte completo de caracteres latinos incluyendo acentos y ñ.

### 3.2 Jerarquía en Pantalla de Lección

```
Título de lección (H2)  →  Outfit SemiBold 22px, color Neutral-900

Introducción (párrafo)  →  Inter Regular 16px, color Neutral-800, leading 1.6

Cuerpo del contenido    →  Inter Regular 15px, color Neutral-800, leading 1.7

Destacado / Tip         →  Inter Medium 15px, color Primary, fondo Neutral-100

Cita / Ejemplo          →  Inter Italic 15px, color Neutral-600, padding izq 16px

Pregunta de Quiz        →  Inter SemiBold 17px, color Neutral-900
Opción de respuesta     →  Inter Medium 15px, color Neutral-800
```

---

## 4. Espaciado y Grid

### 4.1 Escala de Espaciado (8px base)

```
Token       px    Contexto
───         ──    ───────
sp-1        4     Iconos pequeños, separación interna mínima
sp-2        8     Padding interno de botones, gap entre icono y texto
sp-3        12    Padding de inputs, separación entre líneas
sp-4        16    Padding lateral de pantalla, gap entre cards
sp-5        24    Separación entre secciones, margen inferior de títulos
sp-6        32    Separación entre módulos, padding de modales
sp-7        48    2x separación mayor, hero sections
sp-8        64    Separación máxima, top padding de pantallas
```

### 4.2 Layout de Pantalla

```
Margen lateral estándar:  16px (sp-4)
Ancho máximo de contenido: 480px (centrado en tablets)
Gutter entre cards:        12px (sp-3)
Padding de tarjeta:        16px (sp-4)
Radio de esquina (card):   16px
Radio de esquina (botón):  12px
Radio de esquina (input):  10px
```

---

## 5. Componentes Base (Design Tokens Visuales)

### 5.1 Botones

```
Primary Button
  ┌──────────────────────────────┐
  │  Fondo: Primary (#2E7D5B)   │
  │  Texto: Blanco, Inter Med 16 │
  │  Padding: 16px h / 14px v   │
  │  Radio: 12px                │
  │  Sombra: y=2, blur=8,       │
  │    color=Primary al 25%     │
  │  ↑ Estado: opacidad 0.8     │
  └──────────────────────────────┘

Secondary Button
  ┌──────────────────────────────┐
  │  Fondo: Blanco               │
  │  Borde: Neutral-200, 1.5px   │
  │  Texto: Neutral-900, Inter   │
  │  Padding: 16px h / 14px v   │
  │  Radio: 12px                │
  └──────────────────────────────┘

Ghost Button
  ┌──────────────────────────────┐
  │  Sin fondo ni borde          │
  │  Texto: Primary, Inter Med   │
  │  Padding: 8px h / 8px v     │
  └──────────────────────────────┘

Google Sign-In Button
  ┌──────────────────────────────┐
  │  Fondo: Blanco               │
  │  Borde: Neutral-200, 1px     │
  │  Icono: Google logo (SVG)    │
  │  Texto: "Continuar con       │
  │          Google" Inter Med   │
  │  Padding: 14px v            │
  │  Radio: 14px                │
  └──────────────────────────────┘
```

### 5.2 Tarjetas (Cards)

```
Lección Card
  ┌─────────────────────────────────┐
  │  ╔══════════╗                   │
  │  ║ Portada  ║  Título lección   │
  │  ║ imagen   ║  ⏱ 8 min         │
  │  ╚══════════╝  ●●●●○ 80%       │
  │                                 │
  │  [Icono estado]               │
  │  🔒 Bloqueado / ▶ Disponible / │
  │  ✅ Completado                  │
  └─────────────────────────────────┘
  Fondo: Blanco
  Sombra sutil: y=1, blur=4, Neutral-900 al 8%
```

```
Módulo Header
  ┌─────────────────────────────────┐
  │  📂 Fundamentos                 │
  │  3/5 lecciones • 45 min total   │
  │  ▓▓▓▓▓▓▓░░░░░ 60%              │
  └─────────────────────────────────┘
  Padding: 16px
  Borde inferior: 1px Neutral-100
```

### 5.3 Inputs

```
Text Input
  ┌─────────────────────────────────┐
  │  Label (Inter Med 13px, Neutral-600)
  │  ┌─────────────────────────┐    │
  │  │  Placeholder...         │    │
  │  │  Borde: Neutral-300     │    │
  │  │  Radio: 10px            │    │
  │  │  Padding interno: 14px  │    │
  │  └─────────────────────────┘    │
  │  Error text (Inter 12px, Error) │
  └─────────────────────────────────┘
```

### 5.4 Barras de Progreso

```
Lección Progress Bar
  ┌─────────────────────────────────┐
  │  ▓▓▓▓▓▓▓▓▓▓▓▓░░░░░░░░  60%    │
  │  Fondo: Neutral-200             │
  │  Fill: Primary (quiz correcto)  │
  │  Fill: Secondary (en progreso)  │
  │  Altura: 6px, Radio: 3px       │
  └─────────────────────────────────┘

Módulo Progress Ring (circular)
  ╭─────╮
  │ 3/5 │  ← Texto Inter Bold
  ╰─────╯
  Stroke: 4px, Color: Primary
  Track: Neutral-200
```

### 5.5 Navegación Inferior (Bottom Nav)

```
┌──────────┬──────────┬──────────┬──────────┐
│   🏠     │   📚    │   🏆     │   👤     │
│  Inicio  │ Lecciones│ Logros   │ Perfil   │
│ [Active] │          │          │          │
└──────────┴──────────┴──────────┴──────────┘
  Icono activo: Primary
  Icono inactivo: Neutral-400
  Label: Inter Med 10px
  Altura total: 64px
  Fondo: Blanco + sombra superior sutil
```

---

## 6. Iconografía

| Concepto | Icono (Lucide/Lucide-react) | Estilo |
|----------|-----------------------------|--------|
| Inicio | `Home` | Outline, 24px |
| Lecciones | `BookOpen` | Outline, 24px |
| Logros | `Trophy` | Outline, 24px |
| Perfil | `User` | Outline, 24px |
| Monedas | `Coins` | Filled (Amarillo) |
| Racha | `Flame` | Filled (Naranja) |
| Bloqueado | `Lock` | Outline, Neutral-400 |
| Completado | `CheckCircle` | Filled, Primary |
| Audio | `Headphones` | Outline, Primary |
| Play/Pause | `Play` / `Pause` | Filled, Blanco |

**Toolchain:** Usar **Lucide Icons** (open source, 1500+ iconos, paquete oficial para Flutter: `lucide_icons`). Diseñador puede exportar SVG custom si alguno no existe.

---

## 7. Modales y Overlays

### 7.1 Quiz Feedback Modal

```
┌─────────────────────────────────────┐
│                                     │
│            🎉 / 😅                  │
│                                     │
│   "¡Correcto!" / "Casi lo logras"   │
│                                     │
│   [Explicación breve en 2 líneas]   │
│                                     │
│       [ Continuar lección ]         │
│                                     │
└─────────────────────────────────────┘
  Fondo: Blanco + backdrop semitransparente (Neutral-900 al 40%)
  Radio: 20px
  Animación entrada: Scale (0.8 → 1.0) + Fade
```

### 7.2 Streak Celebration Modal

```
┌─────────────────────────────────────┐
│    🔥🔥🔥🔥🔥                        │
│   "¡7 días seguidos! Increíble"     │
│                                     │
│         [Personaje bailando]        │
│                                     │
│   Has ganado 50 monedas extra       │
│                                     │
│       [ ¡Seguir aprendiendo! ]      │
└─────────────────────────────────────┘
```

---

## 8. Sombra y Elevación

| Capa | Uso | y | blur | spread | color |
|------|-----|---|------|--------|-------|
| 0 (sin elevación) | Texto, iconos | — | — | — | — |
| 1 (sutil) | Cards de lección | 1px | 4px | 0 | N900 @8% |
| 2 (media) | Bottom nav, modales | 2px | 8px | -1px | N900 @12% |
| 3 (alta) | FAB, dropdowns | 4px | 16px | -2px | N900 @15% |

---

## 9. Accesibilidad (Definido desde Fase Diseño)

| Requisito | Estándar |
|-----------|----------|
| Contraste mínimo | Relación 4.5:1 para texto normal, 3:1 para texto grande (WCAG AA) |
| Touch targets | Mínimo 44x44px (Apple HIG) / 48x48px (Material) |
| Texto escalable | Soporte para ajuste de fuente del sistema (dynamic type) |
| No solo color | Errores/éxitos usan icono + texto + color (triple codificación) |
| Animaciones reducidas | Respetar prefers-reduced-motion: desactivar transiciones complejas, mantener las esenciales |

---

## 10. Assets y Formatos

| Tipo | Formato | Especificación |
|------|---------|----------------|
| Iconos | SVG | 24x24px, stroke-width=2, viewBox 0 0 24 24 |
| Ilustraciones | SVG / Rive | Vectorial, escalable |
| Personaje animado | `.riv` (Rive) | Archivo único con múltiples estados |
| Imágenes portada | WebP | 360x240px, calidad 85%, < 50KB |
| Audios | MP3 | 64kbps estéreo, 22050Hz, < 500KB por lección |
| Splash screen | PNG | 1242x2688px (iOS) / 1080x2340px (Android) |

---

## 11. Modo Offline (Definido, implementación post-MVP)

- Cachear última lección vista completa (texto + audio) para reproducción offline.
- Mostrar indicador de "sin conexión" en barra superior si no hay internet.
- Los quizzes no requieren internet si la lección ya está en caché.
- El progreso se sincroniza cuando se recupera la conexión.
