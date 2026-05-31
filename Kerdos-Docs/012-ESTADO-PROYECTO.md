# Kerdos — Estado del Proyecto (MVP)

> Documento de seguimiento — 26 de mayo de 2026
> Próxima actualización: al completar cada módulo del MVP

---

## 1. Resumen Ejecutivo

**App**: Kerdos — Educación financiera para México
**Plataforma**: Flutter 3.29.2 → Android (MVP), iOS post-MVP
**Backend**: Supabase (Auth + PostgreSQL + Storage)
**Estado general**: ⬜ 55% del MVP completado

### Lo que funciona hoy
```
Login con Google → Home con datos reales → 
Lista de lecciones → Pantalla de lección con quizzes →
Marcar como completada → Progreso actualizado
```

### Lo que falta
```
Personaje Kairo (Rive) → Audios TTS → 
Animaciones → Perfil conectado → Logros →
Modo offline → Ads → Release Play Store
```

---

## 2. Módulos del MVP — Estado Detallado

### 2.1 ⚙️ Infraestructura

| Componente | Estado | Detalle |
|------------|--------|---------|
| Proyecto Flutter | ✅ | Creado con Clean Architecture |
| GoRouter (7 rutas) | ✅ | splash, login, home, lecciones, leccion/:id, logros, perfil |
| Tema Material 3 | ✅ | Colores, tipografía (Outfit + Inter), componentes |
| Diseño System | ✅ | Documento 007-DISENO-SISTEMA.md |
| Git | ✅ | 2 commits, repo local |
| AGENTS.md | ✅ | Comandos + convenciones para AI |
| Desugaring (Android) | ✅ | Fix para flutter_local_notifications |

### 2.2 🗄️ Base de Datos (Supabase)

| Componente | Estado | Detalle |
|------------|--------|---------|
| Proyecto Supabase | ✅ | `bdistkrcwwfxcxubsyfl` |
| Migración 00001 | ✅ | Schema inicial (5 tablas) |
| Migración 00002 | ✅ | TEXT IDs para modulos/lecciones |
| Seed data | ✅ | 4 módulos, 8 lecciones, 8 quizzes |
| RLS policies | ✅ | 5 políticas activas |
| Triggers | ✅ | Auto-create perfil + auto-streak |
| Índices | ✅ | 5 índices en FK |

### 2.3 🔐 Autenticación

| Componente | Estado | Detalle |
|------------|--------|---------|
| Google Cloud Console | ✅ | Proyecto + OAuth consent + Web Client + Android Client |
| SHA-1 fingerprint | ✅ | `C5:56:1C:CA:8A:B9:70:B6:AA:59:7A:E2:8E:C8:49:6F:28:A3:A3:C1` |
| Supabase Google provider | ✅ | Activado con Web Client ID |
| AuthRemoteDataSource | ✅ | signInWithGoogle, signOut, getCurrentSession, onAuthChange |
| AuthRepository (abstract + impl) | ✅ | |
| AuthNotifier (StateNotifier) | ✅ | signInWithGoogle, signOut, _checkSession |
| SplashScreen | ✅ | Logo animado, detecta sesión activa |
| LoginScreen | ✅ | Botón "Continuar con Google" |
| **Google Sign-In funcional** | ⬜ | Pendiente probar en emulador/dispositivo real |

### 2.4 🏠 Home / Dashboard

| Componente | Estado | Detalle |
|------------|--------|---------|
| DashboardData entity | ✅ | nombre, racha, monedas, progreso, módulos, sig. lección |
| Dashboard data source | ✅ | Consulta Supabase: perfiles + modulos + lecciones + progreso |
| Providers | ✅ | `dashboardDataProvider` (FutureProvider) |
| _Header | ✅ | Saludo + racha + monedas desde datos reales |
| _ProgressCard | ✅ | Barra de progreso real |
| _NextLessonCard | ✅ | Siguiente lección desde DB, navega a `/leccion/:id` |
| _QuickStats | ✅ | Progreso, racha, lecciones, monedas reales |
| _ModuleList | ✅ | Lista de módulos con progreso real |
| _PlaceholderCharacter | ✅ | Temporal (eco icon) |

### 2.5 📚 Lecciones

| Componente | Estado | Detalle |
|------------|--------|---------|
| Modulo entity | ✅ | Con fromJson |
| Leccion entity | ✅ | contenidoJson como Map<String, dynamic>, with fromJson |
| ContentRemoteDataSource | ✅ | getModulos, getLecciones, getLeccion, getAllLecciones, getProgreso, getDashboardData, marcarCompletada |
| ContentRepository (abstract + impl) | ✅ | |
| Providers | ✅ | modulos, leccionesPorModulo, modulosConLecciones, leccion, dashboardData, progreso |
| LessonsScreen | ✅ | Lista real de módulos con lecciones, estado bloqueado/disponible/completado, navega a lección |
| LessonScreen | ✅ | **NUEVO** — Contenido + quizzes + completado |
| AchievementsScreen | ⬜ | Placeholder |

### 2.6 🎯 LessonScreen (recién creada)

| Componente | Estado | Detalle |
|------------|--------|---------|
| Parseo de contenido_json | ✅ | TextBlock + QuizBlock desde array JSON |
| Bloques de texto | ✅ | Cards con texto educativo |
| Quizzes interactivos | ✅ | 4 opciones, feedback visual (verde/rojo), explicación |
| Botón "Completar lección" | ✅ | Aparece tras responder todos los quizzes |
| Upsert en progreso_lecciones | ✅ | |
| Invalidación de providers | ✅ | Refresca dashboard + progreso al completar |
| Banner "Lección completada" | ✅ | Para lecciones ya completadas |
| Reproductor de audio | ⬜ | UI lista ("Escuchar" link), pendiente conectar just_audio |
| Navegación desde Home | ✅ | "Continuar" va a la lección real |

### 2.7 👤 Perfil

| Componente | Estado | Detalle |
|------------|--------|---------|
| ProfileScreen | ✅ | UI completa con avatar, stats, logout |
| **Datos reales** | ⬜ | Usa hardcoded `'8/20'`, `'45 min'` — pendiente conectar a DB |
| Editar perfil | ⬜ | No está en MVP |

### 2.8 🏆 Logros

| Componente | Estado | Detalle |
|------------|--------|---------|
| AchievementsScreen | ⬜ | Placeholder vacío |

### 2.9 🎨 Personaje / Animaciones

| Componente | Estado | Detalle |
|------------|--------|---------|
| Documento de diseño | ✅ | 009-ANIMACIONES-PERSONAJE.md |
| Personaje Kairo (Rive) | ⬜ | Pendiente diseñar .riv file |
| Animaciones de UI | ⬜ | Pendiente (FlutterAnimate, Lottie) |

### 2.10 🔊 Audio / Voz

| Componente | Estado | Detalle |
|------------|--------|---------|
| Documento de contenido | ✅ | 010-CONTENIDO-VOZ.md |
| ElevenLabs TTS config | ⬜ | Pendiente generar audios |
| Subir audios a Supabase Storage | ⬜ | |
| Conectar just_audio en lección | ⬜ | UI preparada, falta pipeline |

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
| 1 | Probar Google Sign-In en emulador | — | 30 min |
| 2 | Diseñar personaje Kairo en Rive (idle + happy + talking) | — | 1-2 días |
| 3 | Generar audios ElevenLabs para 8 lecciones | — | 2-3 horas |
| 4 | Subir audios a Supabase Storage bucket `audios_lecciones` | (3) | 30 min |
| 5 | Conectar just_audio en LessonScreen | (4) | 2 horas |
| 6 | Conectar ProfileScreen a datos reales de `perfiles` | — | 1 hora |
| 7 | Crear Asset directories + migrar Google Fonts a assets | — | 30 min |

### 🟧 Prioridad Media (Completar MVP)

| # | Tarea | Depende de | Esfuerzo |
|---|-------|-----------|----------|
| 8 | AchievementsScreen con datos de `respuestas_quiz` | — | 2 horas |
| 9 | Animaciones de transición entre pantallas (FlutterAnimate) | — | 1-2 horas |
| 10 | Micro-interacciones en quizzes (shimmer, confetti al acertar) | — | 1 hora |
| 11 | Feedback háptico en respuestas correctas/incorrectas | — | 30 min |
| 12 | SplashScreen animada con logo Kerdos + Kairo | (2) | 1 hora |
| 13 | Notificaciones locales (recordatorio de estudio diario) | — | 2 horas |

### 🟨 Prioridad Baja (Post-MVP / Release)

| # | Tarea | Depende de | Esfuerzo |
|---|-------|-----------|----------|
| 14 | Modo offline con caché local (Hive o SQLite) | — | 3-4 días |
| 15 | Detector de conectividad + banner "sin internet" | — | 1 hora |
| 16 | Integrar AdMob en HomeScreen y entre lecciones | — | 2 días |
| 17 | Generar keystore de release + SHA-1 de release | — | 30 min |
| 18 | Agregar Android Client ID de release en Google Cloud | (17) | 10 min |
| 19 | Build APK de release firmado | (17) | 15 min |
| 20 | Listados en Google Play Console + pruebas beta | (19) | 1 semana |
| 21 | Modo oscuro | — | 2 horas |

---

## 5. Arquitectura Actual

```
┌────────────────────────────────────────────────────┐
│                   PRESENTATION                      │
│  Screens (ConsumerWidget) ← Providers (Riverpod)   │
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
                       │ HTTP
              ┌────────▼────────┐
              │    Supabase     │
              │  (Auth + PG +   │
              │   Storage)      │
              └─────────────────┘
```

### Features implementadas vs planeadas

```
Feature          DataLayer   Providers   Screens
──────────────────────────────────────────────────
Auth             ✅           ✅          ✅
Home             ✅           ✅          ✅
Lessons          ✅           ✅          ✅
Lesson Player    ✅ (DS+Repo) ✅          ✅ (nuevo)
Profile          ⬜           ⬜          ⬜ (solo UI)
Achievements     ⬜           ⬜          ⬜ (placeholder)
```

---

## 6. Datos Clave

### Supabase
- **URL**: `https://bdistkrcwwfxcxubsyfl.supabase.co`
- **DB**: `postgresql://postgres:{password}@db.bdistkrcwwfxcxubsyfl.supabase.co:5432/postgres`
- **Project ref**: `bdistkrcwwfxcxubsyfl`
- **Tablas**: `perfiles`, `modulos`, `lecciones`, `progreso_lecciones`, `respuestas_quiz`
- **Seed**: 4 módulos, 8 lecciones, 8 quizzes

### Google Cloud
- **Proyecto**: Kerdos
- **Android package**: `com.kerdos.kerdos`
- **Debug SHA-1**: `C5:56:1C:CA:8A:B9:70:B6:AA:59:7A:E2:8E:C8:49:6F:28:A3:A3:C1`
- **Redirect URI**: `https://bdistkrcwwfxcxubsyfl.supabase.co/auth/v1/callback`

### Flutter
- **SDK**: `^3.7.2`
- **Análisis**: `flutter analyze` — 0 issues
- **Build debug**: `flutter build apk --debug` — exitoso
- **Archivos en lib/**: 40 archivos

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
