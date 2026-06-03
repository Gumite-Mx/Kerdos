-- ============================================================
-- Kerdos - Migración 00006: Fix trigger de racha
-- ============================================================
-- Contexto: El trigger on_progreso_actualizado no se había
-- desplegado en la base de datos remota, aunque la función
-- actualizar_racha() sí existía. Esto causaba que las rachas
-- nunca se actualizaran al completar lecciones.

-- Crear trigger faltante
DROP TRIGGER IF EXISTS on_progreso_actualizado ON progreso_lecciones;
CREATE TRIGGER on_progreso_actualizado
  AFTER INSERT OR UPDATE OF completada ON progreso_lecciones
  FOR EACH ROW
  WHEN (NEW.completada = TRUE)
  EXECUTE FUNCTION actualizar_racha();
