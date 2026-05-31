import { serve } from 'https://deno.land/std@0.177.0/http/server.ts';
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2.49.1';
import { corsHeaders, handleCors } from '../_shared/cors.ts';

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

    const { data: quiz, error: quizError } = await supabase
      .from('quiz_correctas')
      .select('correcta')
      .eq('quiz_id', quizId)
      .single();

    if (quizError || !quiz) {
      return new Response(JSON.stringify({ error: 'Quiz no encontrado' }), {
        status: 404,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    const esCorrecta = answerIndex === quiz.correcta;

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
