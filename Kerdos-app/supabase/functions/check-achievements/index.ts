import { serve } from 'https://deno.land/std@0.177.0/http/server.ts';
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2.49.1';
import { corsHeaders, handleCors } from '../_shared/cors.ts';

interface ModuloProgreso {
  id: string;
  total: number;
  completadas: number;
}

serve(async (req) => {
  const corsResponse = handleCors(req);
  if (corsResponse) return corsResponse;

  try {
    const authHeader = req.headers.get('Authorization');
    if (!authHeader) {
      return new Response(JSON.stringify({ error: 'No autorizado' }), {
        status: 401,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    const supabase = createClient(
      Deno.env.get('SUPABASE_URL')!,
      Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!,
      { global: { headers: { Authorization: authHeader } } },
    );

    const { data: { user }, error: userError } = await supabase.auth.getUser();
    if (userError || !user) {
      return new Response(JSON.stringify({ error: 'Token inválido' }), {
        status: 401,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    // 1. Catálogo de logros
    const { data: logros, error: logrosError } = await supabase
      .from('logros')
      .select('id, condicion_tipo, condicion_valor')
      .order('orden');

    if (logrosError || !logros) {
      return new Response(JSON.stringify({ error: 'Error cargando logros' }), {
        status: 500,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    // 2. Stats del usuario
    const { data: perfil } = await supabase
      .from('perfiles')
      .select('monedas, racha_maxima')
      .eq('id', user.id)
      .single();

    const monedas = perfil?.monedas ?? 0;
    const rachaMaxima = perfil?.racha_maxima ?? 0;

    // 3. Lecciones completadas
    const { count: leccionesCompletadas } = await supabase
      .from('progreso_lecciones')
      .select('*', { count: 'exact', head: true })
      .eq('user_id', user.id)
      .eq('completada', true);

    const totalCompletadas = leccionesCompletadas ?? 0;

    // 4. Total de lecciones
    const { count: totalLecciones } = await supabase
      .from('lecciones')
      .select('*', { count: 'exact', head: true });

    // 5. Progreso por módulo
    const { data: modulosProgreso } = await supabase
      .rpc('get_modulo_progreso', { p_user_id: user.id });

    const progresoModulos = (modulosProgreso ?? []) as ModuloProgreso[];

    // 6. Logros ya desbloqueados (para detectar solo los nuevos)
    const { data: yaDesbloqueados } = await supabase
      .from('logros_usuario')
      .select('logro_id')
      .eq('user_id', user.id);

    const yaDesbloqueadosSet = new Set(yaDesbloqueados?.map((r) => r.logro_id) ?? []);

    // 7. Evaluar logros y detectar nuevos
    const nuevos: string[] = [];

    for (const logro of logros) {
      let unlocked = false;

      switch (logro.condicion_tipo) {
        case 'lessons_completed':
          unlocked = totalCompletadas >= parseInt(logro.condicion_valor ?? '0');
          break;

        case 'all_lessons':
          unlocked = totalCompletadas >= (totalLecciones ?? 0) && (totalLecciones ?? 0) > 0;
          break;

        case 'streak':
          unlocked = rachaMaxima >= parseInt(logro.condicion_valor ?? '0');
          break;

        case 'coins':
          unlocked = monedas >= parseInt(logro.condicion_valor ?? '0');
          break;

        case 'module_completed': {
          const prog = progresoModulos.find((m) => m.id === logro.condicion_valor);
          unlocked = (prog?.total ?? 0) > 0 && (prog?.completadas ?? 0) >= (prog?.total ?? 0);
          break;
        }

        case 'all_modules':
          unlocked = progresoModulos.length > 0 &&
            progresoModulos.every((m) => m.total > 0 && m.completadas >= m.total);
          break;
      }

      if (unlocked && !yaDesbloqueadosSet.has(logro.id)) {
        const { error: insertError } = await supabase
          .from('logros_usuario')
          .insert({
            user_id: user.id,
            logro_id: logro.id,
            desbloqueado_en: new Date().toISOString(),
          });

        if (!insertError) {
          nuevos.push(logro.id);
        }
      }
    }

    return new Response(JSON.stringify({ nuevos }), {
      status: 200,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  } catch (err) {
    console.error('Error en check-achievements:', err);
    return new Response(JSON.stringify({ error: 'Error interno' }), {
      status: 500,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  }
});
