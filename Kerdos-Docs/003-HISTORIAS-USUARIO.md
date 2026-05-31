# 003 — Historias de Usuario Detalladas (MVP)

---

## KRDN-01: Inicio de sesión con Google

**Historia:** Como usuario nuevo, quiero iniciar sesión con Google para acceder a la app sin crear otra cuenta.

**Criterios de Aceptación:**
- [CA01] La pantalla de bienvenida muestra un botón "Continuar con Google" como única opción de login.
- [CA02] Al tocar el botón, se abre el flujo nativo de Google Sign-In.
- [CA03] Si el usuario cancela el flujo, regresa a la pantalla de bienvenida sin errores.
- [CA04] Si es la primera vez del usuario, se crea automáticamente su perfil en la BD con nombre, email, avatar de Google.
- [CA05] Tras autenticarse exitosamente, el usuario es redirigido al Home / Dashboard.
- [CA06] El token de sesión se refresca automáticamente (sin necesidad de relogueo por 30 días).

**Notas Técnicas:**
- Usar `google_sign_in` (Flutter) o `@react-native-google-signin` si se elige RN.
- Vincular a Supabase Auth (provider Google).

---

## KRDN-02: Sesión persistente

**Historia:** Como usuario, quiero que la app recuerde mi sesión para no tener que loguearme cada vez que abra la app.

**Criterios de Aceptación:**
- [CA01] Al abrir la app con sesión activa, se muestra una splash screen y se redirige automáticamente al Dashboard.
- [CA02] Si el token expiró (>30 días), se muestra pantalla de login con mensaje "Tu sesión expiró, inicia sesión nuevamente".

---

## KRDN-05: Lista de lecciones por módulos

**Historia:** Como usuario, quiero ver una lista de lecciones organizadas por módulos/temario para elegir qué aprender.

**Criterios de Aceptación:**
- [CA01] El Dashboard/Directorio muestra módulos (e.g., "Fundamentos", "Ahorro", "Deudas", "Inversión").
- [CA02] Cada módulo se expande para mostrar las lecciones que contiene.
- [CA03] Cada lección muestra: título, duración estimada (min), estado (bloqueado/disponible/completado), icono.
- [CA04] Las lecciones se desbloquean secuencialmente (completar la anterior para desbloquear la siguiente).
- [CA05] El módulo muestra su progreso (e.g., "3/5 lecciones completadas").
- [CA06] Transiciones animadas al expandir/contraer módulos.

---

## KRDN-07: Narración con voz realista

**Historia:** Como usuario, quiero escuchar la narración en voz realista de la lección mientras leo o en segundo plano.

**Criterios de Aceptación:**
- [CA01] Cada lección tiene un archivo de audio asociado (generado por TTS, ej. ElevenLabs o Google Cloud TTS).
- [CA02] Al abrir una lección, el audio comienza a reproducirse automáticamente (configurable).
- [CA03] El audio se sincroniza visualmente: la frase actual se resalta en el texto mientras se narra.
- [CA04] El audio continúa reproduciéndose si el usuario bloquea el teléfono o cambia de app (background playback).
- [CA05] Controles visibles: Play/Pause, Skip Back 15s, Skip Forward 15s, barra de progreso del audio.
- [CA06] Si el usuario interactúa con un quiz incrustado, el audio se pausa automáticamente y se reanuda al terminar.

**Consideraciones Técnicas:**
- Pre-generar los audios en backend/Supabase Storage (no TTS en tiempo real en cliente para evitar latencia).
- Usar `just_audio` (Flutter) o `expo-av` (RN) para reproducción.
- Formato: MP3/Opus, ~64kbps para equilibrio calidad/descarga.

---

## KRDN-10: Quizzes incrustados en la narrativa

**Historia:** Como usuario, quiero que durante la lección aparezcan preguntas incrustadas en la narrativa para comprobar que estoy entendiendo.

**Criterios de Aceptación:**
- [CA01] Durante la lectura/reproducción de la lección, en puntos estratégicos aparece una pregunta sin interrumpir el flujo (transición suave).
- [CA02] Tipos de pregunta soportados: opción múltiple (2-4 opciones), verdadero/falso.
- [CA03] La pregunta se muestra con un diseño tipo "burbuja de pensamiento" del personaje animado.
- [CA04] Usar notación JSON: la lección contiene marcadores con `{quiz_id, pregunta, opciones, correcta, explicacion, timestamp_ms}`.
- [CA05] El usuario debe responder para continuar la lección (no puede saltarse la pregunta).
- [CA06] Si responde correctamente: animación positiva del personaje + sonido de acierto + +10 monedas.
- [CA07] Si responde incorrectamente: el personaje muestra expresión de ánimo + muestra la explicación educativa (no solo "incorrecto").

**Formato de datos del quiz incrustado (lección en JSON):**
```json
{
  "leccion_id": "mod01_lec03",
  "parrafos": [
    {"texto": "...", "audio_timestamp_ms": 0},
    {"texto": "...", "audio_timestamp_ms": 4500},
    {"quiz": {
        "id": "q_03_01",
        "pregunta": "¿Cuál es la regla 50/30/20?",
        "opciones": [
          "50% necesidades, 30% deseos, 20% ahorro",
          "50% ahorro, 30% necesidades, 20% deseos",
          "50% deseos, 30% ahorro, 20% necesidades"
        ],
        "correcta": 0,
        "explicacion": "La regla 50/30/20 destina el 50% a necesidades básicas..."
    }},
    {"texto": "...", "audio_timestamp_ms": 12000}
  ]
}
```

---

## KRDN-13: Personaje 2D animado

**Historia:** Como usuario, quiero ver un personaje 2D animado que reaccione a mis aciertos/errores para hacer el aprendizaje más ameno.

**Criterios de Aceptación:**
- [CA01] El personaje principal aparece en la pantalla de inicio, en las lecciones y en los quizzes.
- [CA02] El personaje tiene al menos 4 animaciones:
  - `idle` (esperando): respiración suave, parpadeo.
  - `happy` (acierto): salto, celebración, confeti visual.
  - `encourage` (error): gesto de ánimo, "casi lo logras".
  - `streak` (racha): baila/festeja al mantener racha de días.
- [CA03] Las animaciones son suaves (60fps) y no afectan el rendimiento en dispositivos de gama media.
- [CA04] El personaje se puede personalizar en el futuro (diferentes avatares).

**Recomendación Técnica:**
- Usar **Rive** (rive.app) para animaciones 2D interactivas con estados. Es el estándar para apps tipo Duolingo.
- Rive permite exportar animaciones con triggers (eventos) que se controlan desde código Flutter.
- Flutter tiene paquete oficial `rive` con excelente rendimiento (Skia Canvas, 60fps).

---

## KRDN-18: Anuncios en versión gratuita

**Historia:** Como usuario gratuito, quiero ver anuncios entre lecciones para que la app sea sostenible sin pagar.

**Criterios de Aceptación:**
- [CA01] Los anuncios solo se muestran entre lecciones completadas, NUNCA durante una lección o quiz.
- [CA02] Soporte para anuncios tipo banner (parte inferior) e interstitial (pantalla completa entre lecciones).
- [CA03] Si el usuario es premium (post-MVP), los anuncios desaparecen por completo.
- [CA04] Los anuncios no deben interferir con la experiencia de audio en segundo plano.
- [CA05] Implementar con Google AdMob.

**Nota:** Diferir implementación de anuncios a una iteración posterior del MVP si el tiempo es ajustado. Priorizar la experiencia educativa.
