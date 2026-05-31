# 005 — Plan de QA (Estrategia de Pruebas)

---

## 1. Enfoque General

Dado que eres un solo developer, la estrategia QA debe ser **pragmática y automatizada donde sea posible**, priorizando:

1. **Pruebas unitarias** en la capa de lógica de negocio (más rápidas, menos frágiles).
2. **Pruebas de widgets** para componentes críticos (reproductor de audio, quiz, personaje animado).
3. **Pruebas de integración** para flujos completos (login → lección → quiz).
4. **Pruebas manuales** en dispositivo físico (iPhone 12) y emulador Android.

**Ratio objetivo:** 70% unitarias, 20% widgets, 10% integración.

---

## 2. Matriz de Dispositivos para Pruebas (MVP)

| Dispositivo | SO | ¿Físico o Emulador? | Prioridad |
|-------------|----|---------------------|-----------|
| iPhone 12 | iOS 17+ | **Físico** (tuyo) | Alta (pruebas manuales de UI) |
| Pixel 6 / Samsung A52 | Android 13+ | Emulador en PC | Alta |
| Galaxy A10 / Moto G | Android 10-12 | Emulador (gama baja) | Media |
| Tablet 10" (Android) | Android 12+ | Emulador | Baja (post-MVP) |

**Nota:** Como el MVP solo sale en Android, necesitarás el emulador Android. Recomiendo **Android Studio Emulator** con imagen de Pixel 6 (API 33+) y un perfil de gama baja (API 28+, 2GB RAM) para probar rendimiento de animaciones.

---

## 3. Pirámide de Pruebas

```
        ╱╲
       ╱  ╲
      ╱ E2E╲  ← Pruebas manuales + integration driver (pocas)
     ╱──────╲
    ╱ Widget  ╲  ← Pruebas de componentes (20%)
   ╱──────────╲
  ╱   Unitarias  ╲  ← Tests de providers/repos/modelos (70%)
 ╱────────────────╲
╱                  ╲
─────────────────────
```

---

## 4. Plan de Pruebas por Feature

### 4.1 Autenticación (KRDN-01 a KRDN-03)

| Tipo | Qué probar | Herramienta | ¿Automatizable? |
|------|-----------|-------------|:---:|
| Unitaria | AuthProvider: estados (loading, authenticated, unauthenticated, error) | `flutter_test` | ✅ |
| Unitaria | Token refresh logic | `flutter_test` + mock | ✅ |
| Widget | Botón Google Sign-In: render, tap, loading state | `flutter_test` | ✅ |
| Integración | Flujo completo: login → redirección a Dashboard | `integration_test` | ✅ |
| Manual | Login con cuenta Google real, cancelación, error de red | Dispositivo físico | ❌ |
| Manual | Persistencia de sesión: cerrar app → abrir → sigue logueado | Dispositivo físico | ❌ |

### 4.2 Lecciones y Audio (KRDN-05 a KRDN-09)

| Tipo | Qué probar | Herramienta | ¿Autom.? |
|------|-----------|-------------|:---:|
| Unitaria | Modelo Lección: parseo de JSON, validación de campos | `flutter_test` | ✅ |
| Unitaria | LeccionProvider: carga de lecciones, estados (loading, success, error) | `flutter_test` + mock | ✅ |
| Unitaria | Lógica de desbloqueo secuencial de lecciones | `flutter_test` | ✅ |
| Widget | Lista de módulos expandible/contraíble | `flutter_test` | ✅ |
| Widget | Reproductor de audio: controles play/pause/skip, barra de progreso | `flutter_test` | ✅ |
| Widget | Resaltado de texto sincronizado con timestamp | `flutter_test` | ✅ |
| Integración | Cargar lección → reproducir audio → pausar → cambiar de pantalla | `integration_test` | ✅ |
| Manual | Audio en background (bloquear pantalla, cambiar de app) | Dispositivo físico | ❌ |
| Manual | Audio con audífonos bluetooth (controles, cortar llamada) | Dispositivo físico | ❌ |
| Rendimiento | Consumo de batería con reproducción prolongada (30 min) | DevTools / perfilado | ❌ |

### 4.3 Quizzes Dinámicos (KRDN-10 a KRDN-12)

| Tipo | Qué probar | Herramienta | ¿Autom.? |
|------|-----------|-------------|:---:|
| Unitaria | Modelo Quiz: parseo, validación de respuesta correcta | `flutter_test` | ✅ |
| Unitaria | QuizProvider: cálculo de puntaje, historial de respuestas | `flutter_test` | ✅ |
| Widget | QuizCard: render de pregunta, opciones, feedback visual | `flutter_test` | ✅ |
| Widget | Animación de transición entre párrafo y quiz | `flutter_test` (tiempo de animación) | ✅ |
| Widget | Feedback: correcto (verde + personaje feliz) / incorrecto (explicación) | `flutter_test` | ✅ |
| Integración | Lección completa con 3 quizzes, respuestas correctas/incorrectas | `integration_test` | ✅ |
| Manual | Quiz sin conexión a internet (cargado offline) | Dispositivo físico | ❌ |

### 4.4 Gamificación y Personaje (KRDN-13 a KRDN-15)

| Tipo | Qué probar | Herramienta | ¿Autom.? |
|------|-----------|-------------|:---:|
| Unitaria | Cálculo de racha (streak): lógica de fechas consecutivas | `flutter_test` | ✅ |
| Unitaria | Sistema de monedas: ganar/gastar, persistencia | `flutter_test` | ✅ |
| Widget | PersonajeAnimado: render de cada estado (idle, happy, encourage, streak) | `flutter_test` | ✅ |
| Widget | Transición entre estados del personaje | `flutter_test` (Goldens) | ✅ |
| Manual | Animaciones del personaje en gama baja (¿lag? ¿60fps?) | Emulador gama baja | ❌ |
| Manual | Experiencia: ¿la animación motiva o distrae? | Tú mismo como usuario | ❌ |

### 4.5 Notificaciones Push (KRDN-16, KRDN-17)

| Tipo | Qué probar | Herramienta | ¿Autom.? |
|------|-----------|-------------|:---:|
| Unitaria | Lógica de programación de notificaciones diarias | `flutter_test` | ✅ |
| Unitaria | Condición: no notificar si ya abrió la app hoy | `flutter_test` | ✅ |
| Manual | Recepción de notificación push real (FCM) | Dispositivo físico | ❌ |
| Manual | Tap en notificación → abre la app en pantalla correcta | Dispositivo físico | ❌ |

---

## 5. Criterios de Aceptación Transversales (Definition of Done)

Para que una historia se considere "Done", debe cumplir:

| # | Criterio | ¿Cómo se verifica? |
|---|----------|-------------------|
| 1 | El código compila sin errores | `flutter analyze` — 0 warnings, 0 errors |
| 2 | Pasa todas las pruebas unitarias del feature | `flutter test` — 100% verdes |
| 3 | Pasa pruebas de widget del feature | `flutter test` |
| 4 | No rompe pruebas existentes de otros features | `flutter test` — regresión cero |
| 5 | La UI se ve correcta en emulador Android (Pixel 6, API 33) | Revisión manual |
| 6 | No hay regresiones visuales obvias | Comparación visual con mockups de Figma |
| 7 | El feature funciona offline (si aplica) o al menos no crashea | Prueba manual con modo avión |

---

## 6. Estrategia de Pruebas Manuales (Checklist Diario/Semanal)

| Frecuencia | Checklist |
|------------|-----------|
| **Diario** (tu uso personal) | Abrir app → completar 1 lección → responder quiz → verificar que el progreso se guarde |
| **Semanal** | Login/Logout, streak de 3 días, notificaciones push, audio en background |
| **Por release** | Probar en emulador de gama baja, verificar consumo de batería, revisar Google Play Console (Pre-launch report) |

---

## 7. Herramientas de QA

| Herramienta | Propósito |
|-------------|-----------|
| `flutter_test` | Pruebas unitarias y de widgets |
| `integration_test` (Flutter) | Pruebas de integración E2E |
| **Android Studio Emulator** | Emulación de dispositivos Android |
| **Firebase Test Lab** (futuro) | Pruebas en dispositivos reales en la nube (útil para release) |
| **DevTools** (Flutter) | Perfilado de rendimiento (animaciones, memoria, batería) |
| **Dart Code Metrics** | Análisis estático de calidad de código |
| **Google Play Console** | Pre-launch report (pruebas automáticas en 30+ dispositivos) |

---

## 8. Plan de Pruebas para Release del MVP

```
FASE 1 ── Semana 1-2: Pruebas unitarias + widgets
  - Escribir tests para Auth, Lecciones, Quiz, Streak
  - Cobertura objetivo: >70% en capa de lógica

FASE 2 ── Semana 3: Pruebas de integración
  - Flujo crítico: Login → Dashboard → Lección → Quiz → Resultado
  - Flujo: Streak de 2 días → notificación → abrir app

FASE 3 ── Semana 4: Pruebas manuales + rendimiento
  - Prueba en emulador gama baja (animaciones)
  - Prueba sin internet (modo avión)
  - Prueba de batería (30 min de lecciones con audio)

FASE 4 ── Pre-release
  - Subir a Google Play Console (Internal Testing)
  - Correr Pre-launch report (Google)
  - Correr `flutter analyze` + `dart code metrics`
  - Correr `flutter test --coverage` (mínimo 70%)
```
