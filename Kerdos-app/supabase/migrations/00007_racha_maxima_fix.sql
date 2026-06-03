-- ============================================================
-- Kerdos - Migración 00007: Fix racha_maxima en actualizar_racha
-- ============================================================
-- Contexto: La función actualizar_racha() no actualizaba
-- racha_maxima en el branch ELSE (primera lección o reinicio).
-- Esto causaba que racha_maxima se quedara en 0 aunque el
-- usuario completara lecciones por primera vez.

CREATE OR REPLACE FUNCTION public.actualizar_racha()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER SET search_path = ''
AS $$
DECLARE
  dias_diff INT;
BEGIN
  SELECT (CURRENT_DATE - p.ultima_fecha_actividad) INTO dias_diff
  FROM public.perfiles p
  WHERE p.id = NEW.user_id;

  IF dias_diff = 0 THEN
    RETURN NEW;
  ELSIF dias_diff = 1 THEN
    UPDATE public.perfiles
    SET racha_actual = racha_actual + 1,
        racha_maxima = GREATEST(racha_actual + 1, racha_maxima),
        ultima_fecha_actividad = CURRENT_DATE
    WHERE id = NEW.user_id;
  ELSE
    UPDATE public.perfiles
    SET racha_actual = 1,
        racha_maxima = GREATEST(1, racha_maxima),
        ultima_fecha_actividad = CURRENT_DATE
    WHERE id = NEW.user_id;
  END IF;

  RETURN NEW;
END;
$$;
