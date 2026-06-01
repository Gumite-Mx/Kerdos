-- Storage bucket for avatars (public read)
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES (
  'avatars',
  'avatars',
  true,
  5242880,
  ARRAY['image/png', 'image/jpeg', 'image/webp']::text[]
)
ON CONFLICT (id) DO NOTHING;

-- RLS: users upload their own avatar
CREATE POLICY "Usuarios suben su propio avatar"
ON storage.objects FOR INSERT
TO authenticated
WITH CHECK (
  bucket_id = 'avatars' AND
  (storage.foldername(name))[1] = auth.uid()::text
);

-- RLS: users update their own avatar
CREATE POLICY "Usuarios actualizan su propio avatar"
ON storage.objects FOR UPDATE
TO authenticated
USING (
  bucket_id = 'avatars' AND
  (storage.foldername(name))[1] = auth.uid()::text
);

-- RLS: avatars public read
CREATE POLICY "Avatares públicos (lectura)"
ON storage.objects FOR SELECT
TO public
USING (bucket_id = 'avatars');

-- RPC to update profile fields (SECURITY DEFINER bypasses RLS)
CREATE OR REPLACE FUNCTION public.actualizar_perfil(
  p_nombre TEXT DEFAULT NULL,
  p_avatar_url TEXT DEFAULT NULL
) RETURNS void
LANGUAGE plpgsql SECURITY DEFINER
AS $$
BEGIN
  UPDATE public.perfiles
  SET
    nombre = COALESCE(p_nombre, nombre),
    avatar_url = COALESCE(p_avatar_url, avatar_url)
  WHERE id = auth.uid();
END;
$$;

-- Add deletion request timestamp column
ALTER TABLE public.perfiles
ADD COLUMN IF NOT EXISTS eliminacion_solicitada_en TIMESTAMPTZ DEFAULT NULL;

-- RPC to request account deletion
CREATE OR REPLACE FUNCTION public.solicitar_eliminacion_cuenta()
RETURNS void
LANGUAGE plpgsql SECURITY DEFINER
AS $$
BEGIN
  UPDATE public.perfiles
  SET eliminacion_solicitada_en = NOW()
  WHERE id = auth.uid();
END;
$$;

-- RPC to check deletion status
CREATE OR REPLACE FUNCTION public.eliminacion_pendiente()
RETURNS JSONB
LANGUAGE plpgsql SECURITY DEFINER
AS $$
DECLARE
  v_fecha TIMESTAMPTZ;
  v_result JSONB;
BEGIN
  SELECT eliminacion_solicitada_en INTO v_fecha
  FROM public.perfiles
  WHERE id = auth.uid();

  IF v_fecha IS NULL THEN
    v_result := jsonb_build_object('pendiente', false);
  ELSE
    v_result := jsonb_build_object(
      'pendiente', true,
      'solicitada_en', v_fecha,
      'eliminacion_en', v_fecha + INTERVAL '7 days'
    );
  END IF;

  RETURN v_result;
END;
$$;
