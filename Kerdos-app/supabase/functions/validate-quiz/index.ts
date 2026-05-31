import { serve } from 'https://deno.land/std@0.177.0/http/server.ts';
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2.49.1';
import { corsHeaders, handleCors } from '../_shared/cors.ts';

const FALLBACK_CORRECTAS: Record<string, number> = {
  'q_fund_01_01': 1,
  'q_fund_02_01': 1,
  'q_fund_03_01': 0,
  'q_fund_04_01': 1,
  'q_fund_05_01': 1,
  'q_ahorro_01_01': 1,
  'q_deudas_01_01': 1,
  'q_inv_01_01': 1,
};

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

    const { quizId, leccionId, answerIndex } = await req.json();
    if (!quizId || !leccionId || answerIndex === undefined) {
      return new Response(JSON.stringify({ error: 'Faltan campos: quizId, leccionId, answerIndex' }), {
        status: 400,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    // Try quiz_correctas first, then fallback map, then contenido_json
    let correctaIndex: number | null = null;

    const { data: quiz } = await supabase
      .from('quiz_correctas')
      .select('correcta')
      .eq('quiz_id', quizId)
      .maybeSingle();

    if (quiz?.correcta !== undefined) {
      correctaIndex = quiz.correcta;
    } else if (FALLBACK_CORRECTAS[quizId] !== undefined) {
      correctaIndex = FALLBACK_CORRECTAS[quizId];
    } else {
      const { data: leccion } = await supabase
        .from('lecciones')
        .select('contenido_json')
        .eq('id', leccionId)
        .single();

      if (leccion?.contenido_json) {
        const raw = leccion.contenido_json;
        const bloques: any[] = Array.isArray(raw) ? raw : (raw.contenido_json ?? []);
        for (const bloque of bloques) {
          if (bloque.quiz?.id === quizId && bloque.quiz.correcta !== undefined) {
            correctaIndex = bloque.quiz.correcta;
            break;
          }
        }
      }
    }

    if (correctaIndex === null) {
      return new Response(JSON.stringify({ error: 'Quiz no encontrado' }), {
        status: 404,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    const esCorrecta = answerIndex === correctaIndex;

    const { error: insertError } = await supabase.from('respuestas_quiz').insert({
      user_id: user.id,
      leccion_id: leccionId,
      quiz_id: quizId,
      correcta: esCorrecta,
    });

    if (insertError) {
      console.error('Error guardando respuesta:', insertError);
    }

    return new Response(JSON.stringify({ correcta: esCorrecta }), {
      status: 200,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  } catch (err) {
    console.error('Error en validate-quiz:', err);
    return new Response(JSON.stringify({ error: 'Error interno' }), {
      status: 500,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  }
});
