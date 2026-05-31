# 009 — Personaje 2D y Sistema de Animaciones

> **Propósito:** Definir el diseño conceptual del personaje mascota de Kerdos, sus animaciones, el sistema de transiciones y todas las microinteracciones del MVP. Inspirado en Duolingo (Duo) y chess.com (pitipuntos).

---

## 1. Concepto del Personaje

### 1.1 Ficha Técnica

| Atributo | Especificación |
|----------|----------------|
| **Nombre** | *Por definir* (sugerencia: **"Kairo"** — del griego καιρός: "momento oportuno") |
| **Especie** | Zorro (astuto, inteligente, confiable — atributos financieros) |
| **Edad aparente** | Joven adulto (cercano a estudiantes + jóvenes profesionistas) |
| **Estilo visual** | Flat 2D con sombras suaves, colores sólidos, líneas limpias |
| **Paleta** | Naranja (#F5A623) como color principal, blanco crema para vientre/cara, puntas de orejas y patas en Primary (#2E7D5B) |
| **Expresiones base** | Feliz, concentrado, sorprendido, motivador, orgulloso |
| **Tamaño en pantalla** | 120-160dp altura (ocupa ~25% de la pantalla) |

### 1.2 Personalidad (Brand Voice del Personaje)

```
- Motivador pero no intenso (no "¡ERES EL MEJOR!" sino "Vas muy bien, sigue así")
- Cercano pero no informal (usa "tú", no "wey" ni "bro")
- Experto pero humilde ("Déjame explicarte esto de forma sencilla...")
- Apoyador en errores ("Casi lo tienes, esta es la clave...")
```

**Frases del personaje (banco inicial):**

| Contexto | Frase |
|----------|-------|
| Bienvenida diaria | "¡Qué bueno verte de nuevo! Hoy vamos a aprender algo nuevo." |
| Quiz correcto | "¡Excelente! Eso demuestra que vas entendiendo." |
| Quiz incorrecto | "Casi. Fíjate en esto: [explicación breve]. Inténtalo de nuevo." |
| Racha de 3 días | "3 días seguidos. ¡Ya es un hábito!" |
| Racha de 7 días | "¡Una semana completa! Esto es disciplina financiera." |
| Lección completada | "Lección dominada. Cada día sabes un poco más." |
| Inactividad (>24h) | "Te he extrañado. ¿Listo para continuar tu viaje financiero?" |

---

## 2. Sistema de Animaciones (Rive)

### 2.1 Arquitectura del archivo `.riv`

La herramienta es **Rive Editor** (rive.app). Se crea UN solo archivo `.riv` que contiene:

```
Kairo_Character.riv
├── Artboard: "Kairo_Idle"
│   ├── Animation: "idle" (loop) — respiración suave, parpadeo ocasional
│   └── Animation: "idle_blink" (trigger) — parpadeo rápido
│
├── Artboard: "Kairo_Happy"
│   └── Animation: "happy" (one-shot) — salto + sonrisa + brazos arriba
│
├── Artboard: "Kairo_Encourage"
│   └── Animation: "encourage" (one-shot) — asentimiento + sonrisa suave + pulgar arriba
│
├── Artboard: "Kairo_Sad"
│   └── Animation: "sad" (one-shot) — orejas caídas, mirada abajo (uso limitado)
│
├── Artboard: "Kairo_Streak"
│   └── Animation: "streak" (loop) — baile rítmico con llamas alrededor
│
├── Artboard: "Kairo_Thinking"
│   └── Animation: "thinking" (loop) — mira arriba, toca barbilla
│
└── Artboard: "Kairo_Entrance"
    └── Animation: "entrance" (one-shot) — salta desde abajo + aterriza
```

### 2.2 Control desde Flutter

Cada `StateMachine` en Rive expone **inputs** que Flutter controla:

```dart
// Ejemplo conceptual de control
class KairoCharacterController {
  void triggerHappy() {
    riveController.fireInput('trigger_happy');
  }

  void triggerEncourage() {
    riveController.fireInput('trigger_encourage');
  }

  void setMood(Mood mood) {
    riveController.setBoolInput('is_streak', mood == Mood.streak);
  }
}
```

### 2.3 Mapa de Estados y Transiciones

```
                  ┌──────────┐
     entrada ──► │  idle    │ ◄── loop por defecto
                  └────┬─────┘
                       │
          ┌────────────┼────────────┐
          ▼            ▼            ▼
     ┌────────┐  ┌──────────┐  ┌────────┐
     │ happy  │  │ encourage│  │ thinking│
     │(acierto)│  │ (error)  │  │ (quiz)  │
     └───┬────┘  └────┬─────┘  └───┬────┘
          │            │            │
          └────────────┼────────────┘
                       ▼
                  ┌──────────┐
                  │  idle    │  ← siempre regresa a idle
                  └──────────┘

     Evento especial:
     ┌────────┐
     │ streak │  ← loop mientras dure la celebración de racha
     └────────┘
```

**Reglas de transición:**
1. Toda animación one-shot transiciona automáticamente a `idle` al terminar.
2. `streak` solo se activa desde Home (no dentro de lecciones).
3. El personaje no debe interrumpir la experiencia educativa: no hay animaciones durante la narración de audio, solo en pausas naturales (entre párrafos, feedback de quiz).
4. `sad` se usa solo en caso extremo (ej. perder una racha de 7+ días). No abusar.

---

## 3. Microinteracciones (No-Personaje)

### 3.1 Transiciones de Pantalla

| Elemento | Animación |
|----------|-----------|
| Cards de lección al aparecer | Stagger fade-in + slide up (50ms delay entre cada card, desde abajo) |
| Bottom Nav cambio de tab | Icono escala 1.0→1.2→1.0 + tinta de color |
| Barra de progreso | Animate de 0% al valor real (duración: 800ms, curva easeOutCubic) |
| Modal de lección completada | Scale 0.8→1.0 con spring físico + backdrop fade |
| Monedas ganadas | Contador animado de 0→valor (duración: 1.5s por cada 100 monedas) |

### 3.2 Loaders y Skeleton States

```
Card Skeleton (mientras carga):
  ┌────────────────────────┐
  │  ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓    │  ← shimmer animation
  │  ▓▓▓▓▓▓▓▓              │  (gradiente gris que se mueve
  │  ▓▓▓▓▓▓▓▓▓▓▓▓▓▓       │    de izquierda a derecha)
  └────────────────────────┘

Quiz Loading:
  No aplica (los quizzes viajan con la lección, no hay carga adicional)
```

### 3.3 Feedback Táctil (Haptics)

| Acción | Haptic |
|--------|--------|
| Botón presionado | Light impact |
| Quiz respuesta correcta | Medium impact + success sound |
| Quiz respuesta incorrecta | Notification error |
| Lección completada | Heavy impact + celebración |
| Cambio de tab | Selection feedback |

**Implementación:** Usar `HapticFeedback` de Flutter (`flutter/services.dart`).

---

## 4. Sonidos y Efectos de Audio (No-Voz)

### 4.1 Banco de Sonidos

| ID | Sonido | Duración | Contexto |
|----|--------|----------|----------|
| `sfx_tap` | Click suave | 100ms | Botones genéricos |
| `sfx_correct` | Campanita ascendente | 600ms | Quiz correcto |
| `sfx_incorrect` | Zumbido corto suave | 400ms | Quiz incorrecto |
| `sfx_coin` | Moneda cayendo | 300ms | Ganar monedas |
| `sfx_streak` | Fuego + campana | 800ms | Logro de racha |
| `sfx_complete` | Fanfarria corta | 1500ms | Lección completada |
| `sfx_page` | Página pasando | 200ms | Cambio de párrafo en lección |
| `bgm_home` | Música ambiente suave | loop | En Home Dashboard (opcional) |

### 4.2 Política de Audio

| Regla | Detalle |
|-------|---------|
| Los sonidos SFX no se reproducen si el audio de la lección está activo | Prioridad: voz lección > SFX > BGM |
| El usuario puede silenciar SFX desde perfil (toggle) | Post-MVP |
| Sin música BGM en el MVP (reduce tamaño de app y complejidad) | Opcional post-MVP |

---

## 5. Restricciones de Rendimiento

| Aspecto | Límite |
|---------|--------|
| Personaje en pantalla simultáneo | 1 (no múltiples personajes) |
| Archivo Rive tamaño máximo | < 500KB (optimizar vectores) |
| Animaciones simultáneas máximas | 3 (personaje + 1 microinteracción + 1 transición) |
| FPS objetivo | 60fps estables en gama media (Snapdragon 600 series) |
| Modo rendimiento reducido | Si el dispositivo tiene < 3GB RAM: reducir animaciones a idle + transiciones básicas |

**Detección de dispositivo de gama baja:**
```dart
// Evaluar al inicio y almacenar en provider
bool isLowEndDevice() {
  final totalMemory = PlatformInfo.totalMemory; // ~3GB en gama baja
  return totalMemory < 3 * 1024 * 1024 * 1024;
}
```

---

## 6. Assets y Entregables para el Diseñador

| Asset | Formato | Especificación | ¿Crítico para MVP? |
|-------|---------|----------------|:---:|
| Personaje Kairo (idle) | `.riv` | 1 artboard con animación idle loop | ✅ |
| Personaje Kairo (happy) | `.riv` | Animación one-shot de celebración | ✅ |
| Personaje Kairo (encourage) | `.riv` | Animación one-shot de ánimo | ✅ |
| Personaje Kairo (streak) | `.riv` | Animación loop de baile con llamas | Post-MVP |
| Partículas de monedas | `.riv` o Lottie | Efecto de monedas al ganar | Post-MVP |
| Iconos de interfaz | `.svg` | 24x24px, stroke 2px | ✅ |
| Ilustración Login | `.svg` | Flat illustration, temática financiera | ✅ |
| Imágenes portada lección | WebP | 360x240px | Post-MVP |
| Logo Kerdos | `.svg` + `.png` | Con y sin texto, variante icono | ✅ |
