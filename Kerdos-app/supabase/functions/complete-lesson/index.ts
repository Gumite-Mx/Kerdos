import { serve } from 'https://deno.land/std@0.177.0/http/server.ts';
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2.49.1';
import { corsHeaders, handleCors } from '../_shared/cors.ts';

const COINS_POR_LECCION = 10;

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

    const { leccionId } = await req.json();
    if (!leccionId) {
      return new Response(JSON.stringify({ error: 'Falta campo: leccionId' }), {
        status: 400,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    // 1. Obtener la lección con su contenido
    const { data: leccion, error: leccionError } = await supabase
      .from('lecciones')
      .select('id, modulo_id, contenido_json')
      .eq('id', leccionId)
      .single();

    if (leccionError || !leccion) {
      return new Response(JSON.stringify({ error: 'Lección no encontrada' }), {
        status: 404,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    // 2. Extraer todos los quiz IDs del contenido JSONB
    const quizIds: string[] = [];
    const raw = leccion.contenido_json;
    const bloques: any[] = Array.isArray(raw) ? raw : (raw['contenido_json'] ?? []);

    for (const bloque of bloques) {
      if (bloque.quiz?.id) {
        quizIds.push(bloque.quiz.id);
      }
    }

    // 3. Si hay quizzes, verificar que todos estén respondidos correctamente
    if (quizIds.length > 0) {
      const { data: respuestas, error: respError } = await supabase
        .from('respuestas_quiz')
        .select('quiz_id, correcta')
        .eq('user_id', user.id)
        .eq('leccion_id', leccionId)
        .in('quiz_id', quizIds);

      if (respError) {
        return new Response(JSON.stringify({ error: 'Error verificando respuestas' }), {
          status: 500,
          headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        });
      }

      const respondidas = new Set(respuestas?.map((r) => r.quiz_id) ?? []);
      const correctas = new Set(
        respuestas?.filter((r) => r.correcta).map((r) => r.quiz_id) ?? [],
      );

      const sinResponder = quizIds.filter((id) => !respondidas.has(id));
      const incorrectas = quizIds.filter((id) => respondidas.has(id) && !correctas.has(id));

      if (sinResponder.length > 0 || incorrectas.length > 0) {
        return new Response(JSON.stringify({
          error: 'Responde correctamente todas las preguntas antes de completar',
          sinResponder,
          incorrectas,
        }), {
          status: 400,
          headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        });
      }
    }

    // 4. Marcar lección completada en progreso
    const { error: progError } = await supabase.from('progreso_lecciones').upsert({
      user_id: user.id,
      leccion_id: leccionId,
      completada: true,
      ultimo_acceso: new Date().toISOString(),
    }, {
      onConflict: 'user_id, leccion_id',
    });

    if (progError) {
      return new Response(JSON.stringify({ error: 'Error guardando progreso' }), {
        status: 500,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    // 5. Award coins (atómico: actualizar saldo + auditoría)
    const { error: coinError } = await supabase.rpc('award_coins', {
      p_user_id: user.id,
      p_cantidad: COINS_POR_LECCION,
      p_concepto: 'lesson_completed',
      p_referencia_id: leccionId,
    });

    if (coinError) {
      console.error('Error award coins:', coinError);
    }

    // 6. Evaluar logros y capturar nuevos desbloqueos
    let nuevosLogros: string[] = [];
    try {
      const supabaseUrl = Deno.env.get('SUPABASE_URL')!;
      const achRes = await fetch(`${supabaseUrl}/functions/v1/check-achievements`, {
        method: 'POST',
        headers: {
          Authorization: authHeader,
          'Content-Type': 'application/json',
        },
      });
      const achData = await achRes.json();
      if (Array.isArray(achData?.nuevos)) {
        nuevosLogros = achData.nuevos;
      }
    } catch (_) {
      // Silencioso: no bloquear la lección por un error de logros
    }

    return new Response(JSON.stringify({
      success: true,
      coins: COINS_POR_LECCION,
      nuevosLogros,
    }), {
      status: 200,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  } catch (err) {
    console.error('Error en complete-lesson:', err);
    return new Response(JSON.stringify({ error: 'Error interno' }), {
      status: 500,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  }
});
