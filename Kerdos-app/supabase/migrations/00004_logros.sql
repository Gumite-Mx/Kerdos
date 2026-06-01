-- ============================================================
-- Kerdos - Migración 00004: Sistema de logros
-- ============================================================

-- 1. Catálogo de logros
CREATE TABLE IF NOT EXISTS logros (
  id TEXT PRIMARY KEY,
  categoria TEXT NOT NULL,
  titulo TEXT NOT NULL,
  descripcion TEXT NOT NULL,
  icono TEXT NOT NULL,
  condicion_tipo TEXT NOT NULL,
  condicion_valor TEXT,
  orden INT NOT NULL
);

ALTER TABLE logros ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Todos los usuarios ven logros"
  ON logros FOR SELECT
  USING (auth.role() = 'authenticated');

-- 2. Logros desbloqueados por usuario
CREATE TABLE IF NOT EXISTS logros_usuario (
  user_id UUID NOT NULL REFERENCES perfiles(id) ON DELETE CASCADE,
  logro_id TEXT NOT NULL REFERENCES logros(id) ON DELETE CASCADE,
  desbloqueado_en TIMESTAMPTZ DEFAULT NOW(),
  PRIMARY KEY (user_id, logro_id)
);

ALTER TABLE logros_usuario ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Usuario lee sus logros"
  ON logros_usuario FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Edge Function inserta logros"
  ON logros_usuario FOR INSERT
  WITH CHECK (auth.uid() = user_id);

-- 3. Seed: 13 logros del MVP
INSERT INTO logros (id, categoria, titulo, descripcion, icono, condicion_tipo, condicion_valor, orden) VALUES
  ('logro_primer_paso',   'Progreso', 'Primer paso',   'Completa tu primera lección',   'directions_walk_rounded',       'lessons_completed', '1',    1),
  ('logro_estudiante',    'Progreso', 'Estudiante',    'Completa 5 lecciones',          'school_rounded',                'lessons_completed', '5',    2),
  ('logro_dedicado',      'Progreso', 'Dedicado',      'Completa 10 lecciones',         'auto_stories_rounded',          'lessons_completed', '10',   3),
  ('logro_maestro',       'Progreso', 'Maestro',       'Completa todas las lecciones',  'military_tech_rounded',         'all_lessons',        NULL,   4),
  ('logro_consistente',   'Rachas',   'Consistente',   'Racha de 3 días',              'local_fire_department_rounded', 'streak',             '3',    5),
  ('logro_comprometido',  'Rachas',   'Comprometido',  'Racha de 7 días',              'local_fire_department_rounded', 'streak',             '7',    6),
  ('logro_imparable',     'Rachas',   'Imparable',     'Racha de 30 días',             'local_fire_department_rounded', 'streak',             '30',   7),
  ('logro_ahorrador',     'Monedas',  'Ahorrador',     'Acumula 100 monedas',          'monetization_on_rounded',       'coins',              '100',  8),
  ('logro_inversionista', 'Monedas',  'Inversionista', 'Acumula 500 monedas',          'account_balance_wallet_rounded','coins',              '500',  9),
  ('logro_magnate',       'Monedas',  'Magnate',       'Acumula 1000 monedas',         'diamond_rounded',               'coins',              '1000', 10),
  ('logro_ahorro',        'Temas',    'Ahorro',       'Completa módulo de ahorro',     'savings_rounded',              'module_completed',   'mod_ahorro',     11),
  ('logro_inversion',     'Temas',    'Inversión',    'Completa módulo de inversión',  'trending_up_rounded',           'module_completed',   'mod_inversion',  12),
  ('logro_experto',       'Temas',    'Experto',      'Completa todos los módulos',    'workspace_premium_rounded',     'all_modules',        NULL,             13)
ON CONFLICT (id) DO NOTHING;

-- 4. Función RPC: progreso por módulo para un usuario
CREATE OR REPLACE FUNCTION public.get_modulo_progreso(p_user_id UUID)
RETURNS TABLE(id TEXT, total BIGINT, completadas BIGINT)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = ''
AS $$
BEGIN
  RETURN QUERY
  SELECT
    m.id,
    COUNT(l.id)::BIGINT AS total,
    COUNT(pl.leccion_id) FILTER (WHERE pl.completada)::BIGINT AS completadas
  FROM public.modulos m
  JOIN public.lecciones l ON l.modulo_id = m.id
  LEFT JOIN public.progreso_lecciones pl
    ON pl.leccion_id = l.id AND pl.user_id = p_user_id
  GROUP BY m.id
  ORDER BY m.orden;
END;
$$;

-- 5. Índices
CREATE INDEX IF NOT EXISTS idx_logros_usuario_user_id ON logros_usuario(user_id);
CREATE INDEX IF NOT EXISTS idx_logros_usuario_logro_id ON logros_usuario(logro_id);
