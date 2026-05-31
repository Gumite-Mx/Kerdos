-- ============================================================
-- Kerdos - Migración 00003: Seguridad en quizzes y monedas
-- ============================================================

-- 1. Tabla oculta de respuestas correctas (sin acceso público)
CREATE TABLE IF NOT EXISTS quiz_correctas (
  quiz_id TEXT PRIMARY KEY,
  correcta INT NOT NULL
);
ALTER TABLE quiz_correctas ENABLE ROW LEVEL SECURITY;
-- Sin políticas = solo acceso via service_role (Edge Functions)

-- 2. Tabla de auditoría de monedas
CREATE TABLE IF NOT EXISTS transacciones_monedas (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES perfiles(id) ON DELETE CASCADE,
  cantidad INT NOT NULL,
  tipo TEXT NOT NULL CHECK (tipo IN ('earn', 'spend')),
  concepto TEXT NOT NULL,
  referencia_id TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);
ALTER TABLE transacciones_monedas ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Usuarios ven sus transacciones"
  ON transacciones_monedas FOR SELECT
  USING (auth.uid() = user_id);

-- 3. Endurecer RLS de perfiles
DROP POLICY IF EXISTS "Usuarios ven su propio perfil" ON perfiles;
CREATE POLICY "Usuarios leen su perfil"
  ON perfiles FOR SELECT
  USING (auth.uid() = id);

-- 4. Migrar respuestas_correctas existentes desde contenido_json
-- Esto se ejecuta después de que el seed actualice quiz_correctas
-- (los datos se poblan en seed.sql)

-- 5. Función RPC: award_coins (uso exclusivo via Edge Functions)
CREATE OR REPLACE FUNCTION public.award_coins(
  p_user_id UUID,
  p_cantidad INT,
  p_concepto TEXT,
  p_referencia_id TEXT DEFAULT NULL
)
RETURNS INT
LANGUAGE plpgsql
SECURITY DEFINER SET search_path = ''
AS $$
DECLARE
  v_nuevo_saldo INT;
BEGIN
  -- Actualizar saldo
  UPDATE public.perfiles
  SET monedas = monedas + p_cantidad
  WHERE id = p_user_id
  RETURNING monedas INTO v_nuevo_saldo;

  -- Registrar auditoría
  INSERT INTO public.transacciones_monedas (user_id, cantidad, tipo, concepto, referencia_id)
  VALUES (p_user_id, p_cantidad, 'earn', p_concepto, p_referencia_id);

  RETURN v_nuevo_saldo;
END;
$$;

-- 6. Índices
CREATE INDEX IF NOT EXISTS idx_transacciones_user_id ON transacciones_monedas(user_id);
CREATE INDEX IF NOT EXISTS idx_transacciones_concepto ON transacciones_monedas(concepto);
