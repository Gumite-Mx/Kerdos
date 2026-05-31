-- ============================================================
-- Kerdos - Esquema de Base de Datos (PostgreSQL)
-- Versión: 1.0.0 (MVP)
-- Ejecutar en: Supabase Dashboard → SQL Editor
-- ============================================================

-- 1. TABLA: perfiles
-- Se crea automáticamente un perfil cuando un usuario se registra
CREATE TABLE IF NOT EXISTS perfiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  nombre TEXT NOT NULL,
  email TEXT NOT NULL UNIQUE,
  avatar_url TEXT,
  monedas INT DEFAULT 0,
  racha_actual INT DEFAULT 0,
  racha_maxima INT DEFAULT 0,
  ultima_fecha_actividad DATE,
  fecha_registro TIMESTAMPTZ DEFAULT NOW()
);

-- Trigger para crear perfil automáticamente al registrarse
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER SET search_path = ''
AS $$
BEGIN
  INSERT INTO public.perfiles (id, nombre, email, avatar_url)
  VALUES (
    NEW.id,
    COALESCE(NEW.raw_user_meta_data ->> 'full_name', NEW.raw_user_meta_data ->> 'name', 'Usuario'),
    COALESCE(NEW.email, ''),
    NEW.raw_user_meta_data ->> 'avatar_url'
  )
  ON CONFLICT (id) DO NOTHING;
  RETURN NEW;
END;
$$;

-- Vincular el trigger al evento de registro de Supabase Auth
DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW
  EXECUTE FUNCTION public.handle_new_user();

-- 2. TABLA: modulos (TEXT ID para legibilidad en debugging)
CREATE TABLE IF NOT EXISTS modulos (
  id TEXT PRIMARY KEY,
  titulo TEXT NOT NULL,
  descripcion TEXT,
  orden INT NOT NULL UNIQUE,
  icono_url TEXT,
  color_hex TEXT DEFAULT '#4CAF50',
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 3. TABLA: lecciones (TEXT FK para consistencia con modulos)
CREATE TABLE IF NOT EXISTS lecciones (
  id TEXT PRIMARY KEY,
  modulo_id TEXT NOT NULL REFERENCES modulos(id) ON DELETE CASCADE,
  titulo TEXT NOT NULL,
  orden INT NOT NULL,
  duracion_seg INT DEFAULT 0,
  contenido_json JSONB NOT NULL DEFAULT '[]'::jsonb,
  audio_url TEXT,
  imagen_portada_url TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(modulo_id, orden)
);

-- 4. TABLA: progreso_lecciones (user_id UUID, leccion_id TEXT)
CREATE TABLE IF NOT EXISTS progreso_lecciones (
  user_id UUID NOT NULL REFERENCES perfiles(id) ON DELETE CASCADE,
  leccion_id TEXT NOT NULL REFERENCES lecciones(id) ON DELETE CASCADE,
  completada BOOLEAN DEFAULT FALSE,
  mejor_puntaje INT DEFAULT 0,
  ultimo_acceso TIMESTAMPTZ DEFAULT NOW(),
  PRIMARY KEY (user_id, leccion_id)
);

-- 5. TABLA: respuestas_quiz (user_id UUID, leccion_id TEXT)
CREATE TABLE IF NOT EXISTS respuestas_quiz (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES perfiles(id) ON DELETE CASCADE,
  leccion_id TEXT NOT NULL REFERENCES lecciones(id) ON DELETE CASCADE,
  quiz_id TEXT NOT NULL,
  correcta BOOLEAN NOT NULL,
  respondida_en TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================
-- ÍNDICES
-- ============================================================
CREATE INDEX IF NOT EXISTS idx_lecciones_modulo_id ON lecciones(modulo_id);
CREATE INDEX IF NOT EXISTS idx_progreso_user_id ON progreso_lecciones(user_id);
CREATE INDEX IF NOT EXISTS idx_progreso_leccion_id ON progreso_lecciones(leccion_id);
CREATE INDEX IF NOT EXISTS idx_respuestas_user_id ON respuestas_quiz(user_id);
CREATE INDEX IF NOT EXISTS idx_respuestas_leccion_id ON respuestas_quiz(leccion_id);

-- ============================================================
-- ROW LEVEL SECURITY (RLS)
-- ============================================================

-- Perfiles: cada usuario solo ve/edita su propio perfil
ALTER TABLE perfiles ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "Usuarios ven su propio perfil" ON perfiles;
CREATE POLICY "Usuarios ven su propio perfil"
  ON perfiles FOR ALL
  USING (auth.uid() = id);

-- Módulos: son públicos (solo lectura) para usuarios autenticados
ALTER TABLE modulos ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "Módulos visibles para todos" ON modulos;
CREATE POLICY "Módulos visibles para todos"
  ON modulos FOR SELECT
  USING (auth.role() = 'authenticated');

-- Lecciones: son públicas (solo lectura) para usuarios autenticados
ALTER TABLE lecciones ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "Lecciones visibles para todos" ON lecciones;
CREATE POLICY "Lecciones visibles para todos"
  ON lecciones FOR SELECT
  USING (auth.role() = 'authenticated');

-- Progreso: cada usuario solo ve/edita su propio progreso
ALTER TABLE progreso_lecciones ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "Progreso propio" ON progreso_lecciones;
CREATE POLICY "Progreso propio"
  ON progreso_lecciones FOR ALL
  USING (auth.uid() = user_id);

-- Respuestas: cada usuario solo ve/inserta sus propias respuestas
ALTER TABLE respuestas_quiz ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "Respuestas propias" ON respuestas_quiz;
CREATE POLICY "Respuestas propias"
  ON respuestas_quiz FOR ALL
  USING (auth.uid() = user_id);

-- ============================================================
-- FUNCIONES ÚTILES
-- ============================================================

-- Función: actualizar racha del usuario
CREATE OR REPLACE FUNCTION actualizar_racha()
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
        ultima_fecha_actividad = CURRENT_DATE
    WHERE id = NEW.user_id;
  END IF;

  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS on_progreso_actualizado ON progreso_lecciones;
CREATE TRIGGER on_progreso_actualizado
  AFTER INSERT OR UPDATE OF completada ON progreso_lecciones
  FOR EACH ROW
  WHEN (NEW.completada = TRUE)
  EXECUTE FUNCTION actualizar_racha();
