-- ============================================================
-- Kerdos - Migración 00002: Cambiar IDs a TEXT para legibilidad
-- ============================================================

-- Eliminar dependencias primero (orden inverso)
DROP TABLE IF EXISTS respuestas_quiz CASCADE;
DROP TABLE IF EXISTS progreso_lecciones CASCADE;
DROP TABLE IF EXISTS lecciones CASCADE;
DROP TABLE IF EXISTS modulos CASCADE;

-- Recrear módulos con TEXT ID
CREATE TABLE modulos (
  id TEXT PRIMARY KEY,
  titulo TEXT NOT NULL,
  descripcion TEXT,
  orden INT NOT NULL UNIQUE,
  icono_url TEXT,
  color_hex TEXT DEFAULT '#4CAF50',
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Recrear lecciones con TEXT ID y TEXT FK
CREATE TABLE lecciones (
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

-- Recrear progreso (user_id sigue siendo UUID de auth.users)
CREATE TABLE progreso_lecciones (
  user_id UUID NOT NULL REFERENCES perfiles(id) ON DELETE CASCADE,
  leccion_id TEXT NOT NULL REFERENCES lecciones(id) ON DELETE CASCADE,
  completada BOOLEAN DEFAULT FALSE,
  mejor_puntaje INT DEFAULT 0,
  ultimo_acceso TIMESTAMPTZ DEFAULT NOW(),
  PRIMARY KEY (user_id, leccion_id)
);

-- Recrear respuestas_quiz
CREATE TABLE respuestas_quiz (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES perfiles(id) ON DELETE CASCADE,
  leccion_id TEXT NOT NULL REFERENCES lecciones(id) ON DELETE CASCADE,
  quiz_id TEXT NOT NULL,
  correcta BOOLEAN NOT NULL,
  respondida_en TIMESTAMPTZ DEFAULT NOW()
);

-- ÍNDICES (recreados para nuevos tipos)
CREATE INDEX IF NOT EXISTS idx_lecciones_modulo_id ON lecciones(modulo_id);
CREATE INDEX IF NOT EXISTS idx_progreso_user_id ON progreso_lecciones(user_id);
CREATE INDEX IF NOT EXISTS idx_progreso_leccion_id ON progreso_lecciones(leccion_id);
CREATE INDEX IF NOT EXISTS idx_respuestas_user_id ON respuestas_quiz(user_id);
CREATE INDEX IF NOT EXISTS idx_respuestas_leccion_id ON respuestas_quiz(leccion_id);

-- RLS: habilitar nuevamente
ALTER TABLE modulos ENABLE ROW LEVEL SECURITY;
ALTER TABLE lecciones ENABLE ROW LEVEL SECURITY;
ALTER TABLE progreso_lecciones ENABLE ROW LEVEL SECURITY;
ALTER TABLE respuestas_quiz ENABLE ROW LEVEL SECURITY;

-- RLS: políticas
DROP POLICY IF EXISTS "Módulos visibles para todos" ON modulos;
CREATE POLICY "Módulos visibles para todos"
  ON modulos FOR SELECT USING (auth.role() = 'authenticated');

DROP POLICY IF EXISTS "Lecciones visibles para todos" ON lecciones;
CREATE POLICY "Lecciones visibles para todos"
  ON lecciones FOR SELECT USING (auth.role() = 'authenticated');

DROP POLICY IF EXISTS "Progreso propio" ON progreso_lecciones;
CREATE POLICY "Progreso propio"
  ON progreso_lecciones FOR ALL USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "Respuestas propias" ON respuestas_quiz;
CREATE POLICY "Respuestas propias"
  ON respuestas_quiz FOR ALL USING (auth.uid() = user_id);
