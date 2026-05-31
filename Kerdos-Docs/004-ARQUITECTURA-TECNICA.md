# 004 — Arquitectura Técnica Propuesta

---

## Decisión de Stack: Flutter + Supabase (Recomendación)

Basado en tus respuestas, esta es la recomendación razonada:

### ¿Por qué Flutter y NO React Native?

| Factor | Flutter (Recomendado) | React Native |
|--------|----------------------|--------------|
| **Animaciones 2D** | Motor Skia propio. Paquetes nativos: `rive`, `lottie`, `flare`. 60fps garantizado incluso en gama media. | Depende del puente JS-Nativo. Las animaciones complejas sufren jank en dispositivos medios. |
| **Duolingo/chess.com** | Ambas apps están hechas en Flutter. Duolingo migró de RN a Flutter por rendimiento de animaciones. | chess.com está en Flutter también. |
| **Rendimiento** | Compila a nativo (ARM). Sin bridge. | Bridge JS-Nativo agrega latencia. |
| **Audio sincronizado** | `just_audio` + `syncfusion` = control preciso de timestamp por párrafo. | `expo-av` funciona, pero la sincronización texto-audio es más artesanal. |
| **Curva de aprendizaje** | Ya tienes bases de ingeniería, Dart es intuitivo. | JavaScript/TypeScript ya lo conoces si lo has usado. |
| **iOS post-MVP** | Flutter compila a iOS sin problemas. | RN también. Empate técnico. |
| **Comunidad MX** | Comunidad creciente en LatAm. | Más grande globalmente, pero menos especializada en animación educativa. |

**Veredicto:** **Flutter** es la opción óptima para Kerdos por su capacidad nativa de animación 2D fluida y el caso de uso probado (Duolingo, chess.com).

### ¿Por qué Supabase y NO Firebase ni Backend propio?

| Factor | Supabase (Recomendado para MVP) | Firebase | Backend Propio (FastAPI/Node) |
|--------|--------------------------------|----------|------------------------------|
| **Costo MVP** | Free tier generoso (2 proyectos gratis, 500MB DB, 50k usuarios) | Free tier, pero Facturación impredecible si crece. | Tu servidor + Docker = costo fijo controlado. |
| **Migración futura** | SQL nativo (PostgreSQL). Puedes migrar a tu propio Postgres en Docker después sin cambiar queries. | NoSQL (Firestore). Migrar a SQL después es doloroso. | No hay migración, ya es tuyo. |
| **Auth** | Google OAuth incluido + Row Level Security (RLS). | Firebase Auth, vendor lock-in. | Toca implementar OAuth desde cero. |
| **Almacenamiento** | Supabase Storage para audios de lecciones. | Firebase Storage, vendor lock-in. | MinIO / S3 en tu servidor. |
| **Tiempo de desarrollo** | Días. Auth + DB + Storage + RLS en < 1 semana. | Días. Similar a Supabase. | Semanas. Auth + API + storage + deploy. |
| **RLS (Row Level Security)** | Definir políticas SQL = seguridad desde la BD. | Firestore Security Rules (diferente sintaxis). | Toca implementar en código. |
| **Self-hosted** | Supabase es open source (Apache 2.0). Puedes hostearlo en tu Docker después. | Código cerrado. Vendor lock-in total. | Ya lo tienes. |

**Estrategia híbrida recomendada:**
```
MVP → Supabase (Auth + DB + Storage)
      │
      ▼
Post-MVP → Migrar a supabase self-hosted en tu Docker
         → O mantener Supabase Cloud si el costo es menor
```

---

## Diagrama de Arquitectura (MVP)

```
┌─────────────────────────────────────────────────────────────┐
│                    Kerdos App (Flutter)                      │
│                                                             │
│  ┌──────────────────────────────────────────────────────┐   │
│  │              Capa de Presentación (UI)                │   │
│  │  - Screens (Login, Dashboard, Lección, Quiz, Perfil) │   │
│  │  - Widgets (PersonajeAnimado, BarraProgreso,         │   │
│  │             ReproductorAudio, QuizCard)              │   │
│  │  - Animaciones Rive + Lottie                         │   │
│  └──────────────────────────────────────────────────────┘   │
│                         │ Riverpod/BLoC                     │
│  ┌──────────────────────────────────────────────────────┐   │
│  │           Capa de Lógica de Negocio                   │   │
│  │  - Providers/Blocs (Auth, Lecciones, Quiz, Streak)   │   │
│  │  - Repositorios (LeccionRepo, UserRepo, QuizRepo)    │   │
│  │  - Modelos de Dominio (Leccion, Usuario, Progreso)   │   │
│  └──────────────────────────────────────────────────────┘   │
│                         │                                    │
│  ┌──────────────────────────────────────────────────────┐   │
│  │              Capa de Datos                            │   │
│  │  - SupabaseClient (DB + Auth + Storage)              │   │
│  │  - AudioPlayer (just_audio)                          │   │
│  │  - GoogleSignIn                                      │   │
│  │  - AdMob (póster-MVP)                                │   │
│  └──────────────────────────────────────────────────────┘   │
└──────────────────────┬──────────────────────────────────────┘
                       │ HTTPS (Supabase API)
                       ▼
┌─────────────────────────────────────────────────────────────┐
│                    Supabase (Cloud)                          │
│                                                             │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐      │
│  │  PostgreSQL   │  │  Auth        │  │  Storage      │      │
│  │  - usuarios   │  │  - Google    │  │  - audios/    │      │
│  │  - lecciones  │  │    OAuth     │  │  - imágenes/  │      │
│  │  - progreso   │  │  - RLS       │  │  - avatares   │      │
│  │  - quizzes    │  │  - tokens    │  │               │      │
│  └──────────────┘  └──────────────┘  └──────────────┘      │
└─────────────────────────────────────────────────────────────┘
```

---

## Modelo de Datos (Esquema PostgreSQL)

```sql
-- Tabla: perfiles (se crea automáticamente con el trigger de Auth)
CREATE TABLE perfiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id),
  nombre TEXT NOT NULL,
  email TEXT NOT NULL UNIQUE,
  avatar_url TEXT,
  monedas INT DEFAULT 0,
  racha_actual INT DEFAULT 0,
  racha_maxima INT DEFAULT 0,
  ultima_fecha_actividad DATE,
  fecha_registro TIMESTAMPTZ DEFAULT NOW()
);

-- Tabla: modulos
CREATE TABLE modulos (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  titulo TEXT NOT NULL,
  descripcion TEXT,
  orden INT NOT NULL,
  icono_url TEXT,
  color_hex TEXT DEFAULT '#4CAF50'
);

-- Tabla: lecciones
CREATE TABLE lecciones (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  modulo_id UUID NOT NULL REFERENCES modulos(id) ON DELETE CASCADE,
  titulo TEXT NOT NULL,
  orden INT NOT NULL,
  duracion_seg INT DEFAULT 0,
  contenido_json JSONB NOT NULL, -- párrafos + quizzes incrustados
  audio_url TEXT,              -- Supabase Storage URL
  imagen_portada_url TEXT
);

-- Tabla: progreso_lecciones
CREATE TABLE progreso_lecciones (
  user_id UUID NOT NULL REFERENCES perfiles(id) ON DELETE CASCADE,
  leccion_id UUID NOT NULL REFERENCES lecciones(id) ON DELETE CASCADE,
  completada BOOLEAN DEFAULT FALSE,
  mejor_puntaje INT DEFAULT 0,
  ultimo_acceso TIMESTAMPTZ DEFAULT NOW(),
  PRIMARY KEY (user_id, leccion_id)
);

-- Tabla: respuestas_quiz
CREATE TABLE respuestas_quiz (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES perfiles(id) ON DELETE CASCADE,
  leccion_id UUID NOT NULL REFERENCES lecciones(id) ON DELETE CASCADE,
  quiz_id TEXT NOT NULL,       -- ID interno del JSON de la lección
  correcta BOOLEAN NOT NULL,
  respondida_en TIMESTAMPTZ DEFAULT NOW()
);

-- Row Level Security (RLS): cada usuario solo ve/edita sus propios datos
ALTER TABLE perfiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE progreso_lecciones ENABLE ROW LEVEL SECURITY;
ALTER TABLE respuestas_quiz ENABLE ROW LEVEL SECURITY;

-- Política: perfil solo del usuario autenticado
CREATE POLICY "Usuarios ven su propio perfil"
  ON perfiles FOR ALL
  USING (auth.uid() = id);

-- Política: progreso solo del usuario
CREATE POLICY "Progreso propio"
  ON progreso_lecciones FOR ALL
  USING (auth.uid() = user_id);
```

---

## Dependencias Clave (Flutter)

```yaml
dependencies:
  flutter:
    sdk: flutter

  # Supabase
  supabase_flutter: ^2.x

  # Auth
  google_sign_in: ^6.x

  # Animaciones
  rive: ^0.x          # Personaje 2D animado
  lottie: ^3.x        # Animaciones complementarias (confeti, etc.)

  # Audio
  just_audio: ^0.x
  audio_service: ^0.x  # Background playback

  # Estado
  flutter_riverpod: ^2.x
  riverpod_annotation: ^2.x

  # Navegación
  go_router: ^14.x

  # Notificaciones
  firebase_messaging: ^15.x  # Notificaciones push

  # Anuncios (futuro)
  google_mobile_ads: ^5.x

  # Utilidades
  intl: ^0.x          # Fechas en español
  cached_network_image: ^3.x
  shimmer: ^3.x       # Loading skeletons
```

---

## Plan de Migración (Eventual)

```
MVP (1-3 meses)           │ Post-MVP (3-6 meses)       │ Escalamiento (6+ meses)
──────────────────────────┼───────────────────────────┼──────────────────────────
Supabase Cloud            │ Mantener Supabase         │ Migrar a Supabase
Flutter (Android)          │ + Landing Page Web       │ self-hosted en tu Docker
Google Auth               │ + iOS App Store          │ + API REST propia para
Audios pre-grabados TTS   │ + Anuncios AdMob          │   features complejos
Sin pagos                 │ + Suscripciones (In-App)  │ + CMS admin web
                          │ + Más personajes 2D      │
```

---

## Herramientas de Desarrollo

| Herramienta | Propósito |
|-------------|-----------|
| **Flutter 3.x** | Framework móvil |
| **Dart** | Lenguaje de programación |
| **VS Code** + Dart/Flutter extensions | IDE |
| **Supabase Dashboard** | Admin DB, Auth, Storage |
| **Rive Editor** | Diseño de animaciones 2D del personaje |
| **ElevenLabs API** | Generación de voz realista en español para lecciones |
| **Figma** | Diseño UI/UX (crear mockups antes de codificar) |
| **Postman** | Pruebas de API (si aplica) |
| **Git** + **GitHub** | Control de versiones |
