# Kerdos — Sistema de Rachas y Logros

> Documento técnico — 2 de junio de 2026
> Estado: Implementación parcial, plan de finalización

---

## 1. Resumen

Documentación del sistema de rachas (streaks) y logros (achievements) de Kerdos. Incluye el estado actual del backend y frontend, el problema crítico encontrado, y el plan detallado para completar la funcionalidad.

---

## 2. Estado Actual (Descubrimiento)

### 2.1 Infraestructura desplegada en Supabase

| Componente | Estado | Detalle |
|------------|--------|---------|
| Proyecto Supabase | ✅ | `bdistkrcwwfxcxubsyfl` |
| Migraciones 00001–00005 | ✅ | Aplicadas en DB remota |
| Tabla `perfiles` | ✅ | Columnas: `racha_actual`, `racha_maxima`, `ultima_fecha_actividad` |
| Tabla `logros` | ✅ | 13 logros con condiciones (`streak`, `lessons_completed`, `coins`, `module_completed`, `all_modules`, `all_lessons`) |
| Tabla `logros_usuario` | ✅ | Por usuario: `user_id`, `logro_id`, `desbloqueado_en` |
| RPC `actualizar_racha()` | ✅ | Función PL/pgSQL para rachas |
| RPC `award_coins()` | ✅ | Otorga monedas + auditoría |
| RPC `get_modulo_progreso()` | ✅ | Progreso por módulo |
| Edge `validate-quiz` v2 | ✅ | Valida quizzes |
| Edge `complete-lesson` v2 | ✅ | Marca completada + monedas + llama a `check-achievements` |
| Edge `check-achievements` v1 | ✅ | Evalúa condiciones e inserta logros nuevos |

### 2.2 ❌ Problema Crítico Encontrado

**El trigger `on_progreso_actualizado` NO existía en la base de datos remota.**

```
RPC actualizar_racha()  →  ✅ EXISTE en DB
Trigger on_progreso_actualizado  →  ❌ NO EXISTÍA en DB (creado ahora)
```

**Consecuencia**: Cada vez que `complete-lesson` hacía upsert en `progreso_lecciones`, la función `actualizar_racha()` NUNCA se ejecutaba. Las rachas permanecían en 0 aunque el usuario completara lecciones.

**Fix aplicado** (2 de junio 2026):
```sql
CREATE TRIGGER on_progreso_actualizado
  AFTER INSERT OR UPDATE OF completada ON progreso_lecciones
  FOR EACH ROW
  WHEN (NEW.completada = TRUE)
  EXECUTE FUNCTION actualizar_racha();
```

**Archivo de migración**: `Kerdos-app/supabase/migrations/00006_streak_trigger_fix.sql`

### 2.3 Rachas — Lógica actual (después del fix)

La función `actualizar_racha()` en PostgreSQL:

```
Al completar una lección (INSERT o UPDATE de completada = TRUE):

  dias_diff = CURRENT_DATE - perfiles.ultima_fecha_actividad

  ┌────────────┬──────────────────────────────────────────────┐
  │ dias_diff  │ Acción                                       │
  ├────────────┼──────────────────────────────────────────────┤
  │ 0          │ Sin cambios (ya completó hoy)                │
  │ 1          │ racha_actual += 1, racha_maxima = max        │
  │ > 1        │ racha_actual = 1 (reinicio)                  │
  │ NULL       │ racha_actual = 1 (primera vez)               │
  └────────────┴──────────────────────────────────────────────┘

  Siempre: ultima_fecha_actividad = CURRENT_DATE
```

**Regla**: Ciclo de 24 horas basado en día calendario (madrugada → noche). Si el usuario completa una lección cada día calendario, la racha se incrementa. Si omite un día, la racha se reinicia a 1.

### 2.4 Logros — Lógica actual

La edge function `check-achievements` evalúa 6 tipos de condición:

| Tipo | Condición | Ejemplos |
|------|-----------|----------|
| `lessons_completed` | `total_completadas >= N` | Primer paso (1), Estudiante (5), Dedicado (10) |
| `all_lessons` | `total_completadas >= total_en_db` | Maestro |
| `streak` | `racha_maxima >= N` | Consistente (3), Comprometido (7), Imparable (30) |
| `coins` | `monedas >= N` | Ahorrador (100), Inversionista (500), Magnate (1000) |
| `module_completed` | `completadas_modulo >= total_modulo` | Ahorro, Inversión |
| `all_modules` | `todos los módulos completados` | Experto |

Se llama **fire-and-forget** desde `complete-lesson` al finalizar.

---

## 3. Plan de Implementación

### Fase 1 — Backend ✅ (Completado)

| # | Tarea | Estado |
|---|-------|--------|
| 1.1 | Verificar edge functions desplegadas | ✅ |
| 1.2 | Verificar migraciones aplicadas | ✅ |
| 1.3 | Crear trigger `on_progreso_actualizado` faltante | ✅ |
| 1.4 | Crear migración `00006_streak_trigger_fix.sql` | ✅ |
| 1.5 | Verificar que RPC `award_coins` existe | ✅ |

### Fase 2 — Frontend: Feedback de logros nuevos

| # | Tarea | Estado | Depende de |
|---|-------|--------|------------|
| 2.1 | Modificar `complete-lesson` para devolver `nuevosLogros` en la respuesta | ⬜ | — |
| 2.2 | Modificar `_completarLeccion()` para mostrar celebración de logros nuevos | ⬜ | 2.1 |
| 2.3 | Invalidar `logrosProvider` al completar lección | ⬜ | — |
| 2.4 | Mostrar contador/badge de "logros nuevos" en tab de logros | ⬜ | 2.1 |

**Detalle 2.1** — Modificar `complete-lesson/index.ts`:

```typescript
// Cambiar de fire-and-forget a secuencial
const achievementsResponse = await fetch(`${supabaseUrl}/functions/v1/check-achievements`, {
  method: 'POST',
  headers: { Authorization: authHeader, 'Content-Type': 'application/json' },
});
const achievementsData = await achievementsResponse.json();
const nuevosLogros = achievementsData?.nuevos ?? [];

return new Response(JSON.stringify({
  success: true,
  coins: COINS_POR_LECCION,
  nuevosLogros,  // ← array de IDs de logros recién desbloqueados
}), { status: 200, ... });
```

**Detalle 2.2** — Modificar `lesson_screen.dart` `_completarLeccion()`:

```dart
// Parsear nuevosLogros de la respuesta
final data = result.data as Map<String, dynamic>;
final nuevosLogros = (data['nuevosLogros'] as List?)?.cast<String>() ?? [];

ref.invalidate(progresoProvider);
ref.invalidate(dashboardDataProvider);
ref.invalidate(logrosProvider);  // ← nuevo

if (nuevosLogros.isNotEmpty && mounted) {
  // Mostrar modal de celebración con los nombres de logros
  _mostrarCelebracionLogros(nuevosLogros);
}
```

### Fase 3 — Frontend: Mejoras en visualización de racha

| # | Tarea | Estado |
|---|-------|--------|
| 3.1 | Agregar `ultimaFechaActividad` al `DashboardData` entity | ⬜ |
| 3.2 | Actualizar `getDashboardData()` en datasource para incluirlo | ⬜ |
| 3.3 | Mostrar texto descriptivo de racha en HomeScreen | ⬜ |

### Fase 4 — Pruebas y validación

| # | Tarea | Estado |
|---|-------|--------|
| 4.1 | `flutter analyze` — sin issues | ⬜ |
| 4.2 | `flutter test` — tests existentes + nuevos | ⬜ |
| 4.3 | Probar: completar lección → streak = 1 | ⬜ |
| 4.4 | Probar: completar 2 lecciones en mismo día → streak = 1 (sin cambio) | ⬜ |
| 4.5 | Probar: completar en día consecutivo → streak = 2 | ⬜ |
| 4.6 | Probar: saltar un día → streak = 1 (reinicio) | ⬜ |
| 4.7 | Probar: desbloquear logro → ver celebración | ⬜ |

---

## 4. Diagrama de Flujo (Objetivo)

```
[LessonScreen] → supabase.functions.invoke('complete-lesson')
    │
    ▼
complete-lesson edge function:
  ┌─ 1. Verificar quizzes respondidos correctamente
  ├─ 2. UPSERT progreso_lecciones ──→ DB TRIGGER → actualizar_racha()
  ├─ 3. RPC award_coins()
  ├─ 4. LLAMAR check-achievements (secuencial) ──→ { nuevos: [...] }
  └─ 5. RESPONDER { success, coins, nuevosLogros }
    │
    ▼
[LessonScreen]:
  ┌─ Invalida progresoProvider, dashboardDataProvider, logrosProvider
  ├─ Muestra confetti
  └─ Si nuevosLogros.length > 0 → Modal de celebración
      ↓
[AchievementsScreen]: (al abrirse) Datos actualizados por logrosProvider
```

---

## 5. Archivos Modificados / Creados

### Creados
- `Kerdos-app/supabase/migrations/00006_streak_trigger_fix.sql`
- `Kerdos-Docs/013-RACHAS-LOGROS.md` (este documento)

### Por modificar (Fase 2-3)
- `Kerdos-app/supabase/functions/complete-lesson/index.ts` — respuesta con `nuevosLogros`
- `Kerdos-app/lib/features/lessons/presentation/screens/lesson_screen.dart` — celebración + invalidar logrosProvider
- `Kerdos-app/lib/features/home/domain/entities/dashboard_data.dart` — agregar `ultimaFechaActividad`
- `Kerdos-app/lib/features/lessons/data/datasources/content_remote_datasource.dart` — incluir campo
- `Kerdos-app/lib/features/home/presentation/screens/home_screen.dart` — texto de racha

---

## 6. Comandos Útiles

```bash
# Desplegar edge function actualizada
supabase functions deploy complete-lesson

# Aplicar migración faltante
supabase db push --db-url "postgresql://postgres:{password}@db.bdistkrcwwfxcxubsyfl.supabase.co:5432/postgres"

# Verificar trigger
supabase db query "SELECT tgname FROM pg_trigger WHERE tgname = 'on_progreso_actualizado';" --db-url "..."

# Verificar racha de un usuario
supabase db query "SELECT nombre, racha_actual, racha_maxima, ultima_fecha_actividad FROM perfiles;" --db-url "..."

# Verificar logros desbloqueados
supabase db query "SELECT * FROM logros_usuario;" --db-url "..."

# Verificar edge functions desplegadas
supabase functions list

# Verificar estado del código
flutter analyze
flutter test
```
