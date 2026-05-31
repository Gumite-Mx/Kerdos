-- ============================================================
-- Kerdos - Datos Semilla (MVP)
-- ============================================================

-- ============================================================
-- MÓDULO 1: Fundamentos Financieros
-- ============================================================
INSERT INTO modulos (id, titulo, descripcion, orden, icono_url, color_hex) VALUES
  ('mod_fundamentos', 'Fundamentos Financieros', 
   'Aprende las bases del dinero: cómo administrarlo, ahorrarlo y hacerlo crecer. Ideal para empezar desde cero.',
   1, NULL, '#2E7D5B')
ON CONFLICT (id) DO NOTHING;

INSERT INTO lecciones (id, modulo_id, titulo, orden, duracion_seg, contenido_json) VALUES
('lec_fund_01', 'mod_fundamentos', '¿Por qué tu dinero no rinde?', 1, 420,
  '[
    {"texto": "¿Te ha pasado que llegas a quincena y ya no tienes dinero? A todos nos pasa. Pero no tiene por qué ser así.", "audio_timestamp_ms": 0},
    {"texto": "El problema no es cuánto ganas, sino cómo administras lo que tienes. Así es: no importa si ganas 6,000 o 60,000 pesos al mes. Si no controlas tus gastos, siempre sentirás que no te alcanza.", "audio_timestamp_ms": 5000},
    {"quiz": {
      "id": "q_fund_01_01",
      "pregunta": "Según la lección, ¿cuál es el verdadero problema financiero de la mayoría de las personas?",
      "opciones": [
        "Que ganan muy poco dinero",
        "Que no saben administrar lo que ganan",
        "Que los precios suben cada año",
        "Que no tienen un trabajo bien pagado"
      ],
      "correcta": 1,
      "explicacion": "El problema principal no es el ingreso, sino la administración. Muchas personas con altos ingresos también viven al día por falta de control financiero."
    }},
    {"texto": "La buena noticia es que las finanzas personales NO son complicadas. No necesitas ser contador ni matemático. Solo necesitas entender 3 conceptos básicos: ingresos, gastos y ahorro.", "audio_timestamp_ms": 12000},
    {"texto": "En las siguientes lecciones aprenderás exactamente cómo aplicar estos conceptos en tu vida diaria, con ejemplos reales para México. ¡Vamos allá!", "audio_timestamp_ms": 20000}
  ]')
ON CONFLICT (id) DO NOTHING;

INSERT INTO lecciones (id, modulo_id, titulo, orden, duracion_seg, contenido_json) VALUES
('lec_fund_02', 'mod_fundamentos', 'La regla 50/30/20', 2, 480,
  '[
    {"texto": "Imagina que tu dinero tiene 3 trabajos diferentes. La regla 50/30/20 te ayuda a dividir tu ingreso en 3 partes con un propósito claro.", "audio_timestamp_ms": 0},
    {"texto": "El 50% de tus ingresos debe ir a NECESIDADES: renta, comida, transporte, servicios básicos, salud. Cosas sin las que no puedes vivir.", "audio_timestamp_ms": 4000},
    {"texto": "El 30% va a DESEOS: salir a cenar, Netflix, videojuegos, ropa nueva, viajes. Cosas que disfrutas pero no necesitas para sobrevivir.", "audio_timestamp_ms": 10000},
    {"quiz": {
      "id": "q_fund_02_01",
      "pregunta": "¿Qué porcentaje de tus ingresos debería ir al ahorro según la regla 50/30/20?",
      "opciones": ["10%", "20%", "30%", "50%"],
      "correcta": 1,
      "explicacion": "El 20% va al ahorro e inversión. Esto incluye fondo de emergencia, ahorro para metas e inversión a largo plazo."
    }},
    {"texto": "El 20% restante es para AHORRO E INVERSIÓN: fondo de emergencia, metas futuras, inversiones. Esta parte es la que construye tu futuro financiero.", "audio_timestamp_ms": 16000},
    {"texto": "¿No te cuadran los números? No te preocupes. La regla no es rígida. Si tu renta es cara y necesitas 60% para necesidades, ajusta. Lo importante es tener claridad de a dónde va tu dinero.", "audio_timestamp_ms": 22000},
    {"texto": "Acción de esta semana: abre tu app de banco o saca tu libreta. Anota cuánto gastaste el mes pasado en cada categoría. Solo observa, sin juzgarte.", "audio_timestamp_ms": 30000}
  ]')
ON CONFLICT (id) DO NOTHING;

INSERT INTO lecciones (id, modulo_id, titulo, orden, duracion_seg, contenido_json) VALUES
('lec_fund_03', 'mod_fundamentos', 'Inflación: el ladrón silencioso', 3, 360,
  '[
    {"texto": "¿Sabías que tu dinero pierde valor cada día que pasa? Así es. Ese billete de $200 que tienes guardado vale menos hoy que hace un año.", "audio_timestamp_ms": 0},
    {"texto": "Eso se llama INFLACIÓN. Es el aumento general de precios. En México, la inflación ha estado entre 4% y 8% en los últimos años.", "audio_timestamp_ms": 5000},
    {"texto": "Si guardas tu dinero debajo del colchón (o en una cuenta que no da intereses), cada año pierde poder de compra. Lo que comprabas con $1000 el año pasado, hoy cuesta $1050 o más.", "audio_timestamp_ms": 10000},
    {"quiz": {
      "id": "q_fund_03_01",
      "pregunta": "¿Cuál es la relación entre educación financiera e ingresos según lo visto en la lección?",
      "opciones": [
        "A mayor educación financiera, mayor capacidad de hacer crecer el dinero",
        "La educación financiera solo sirve para ahorrar",
        "Los ingresos altos son más importantes que la educación financiera",
        "La educación financiera es útil solo para inversionistas"
      ],
      "correcta": 0,
      "explicacion": "La educación financiera te permite no solo ganar dinero, sino hacerlo trabajar para ti. Una persona con educación financiera puede generar más ingresos con los mismos recursos."
    }},
    {"texto": "La solución no es dejar de gastar, sino hacer que tu dinero TRABAJE para ti. Incluso una cuenta de ahorro que dé el 4% anual ya ayuda a no perder tanto. En módulos avanzados veremos opciones como CETES.", "audio_timestamp_ms": 16000}
  ]')
ON CONFLICT (id) DO NOTHING;

INSERT INTO lecciones (id, modulo_id, titulo, orden, duracion_seg, contenido_json) VALUES
('lec_fund_04', 'mod_fundamentos', 'TDC: ¿amiga o enemiga?', 4, 540,
  '[
    {"texto": "Las tarjetas de crédito son como el fuego: pueden darte calor o quemarte la casa. Todo depende de cómo las uses.", "audio_timestamp_ms": 0},
    {"texto": "Primero lo básico: tu TDC tiene una fecha de corte y una fecha de pago. La fecha de corte es cuando el banco calcula cuánto gastaste. La fecha de pago es la fecha límite para pagar sin intereses.", "audio_timestamp_ms": 5000},
    {"texto": "Si pagas el TOTAL de tu deuda antes de la fecha de pago, NO pagas intereses. El banco te prestó dinero GRATIS por hasta 50 días.", "audio_timestamp_ms": 12000},
    {"quiz": {
      "id": "q_fund_04_01",
      "pregunta": "¿Qué pasa si pagas solo el pago mínimo de tu tarjeta de crédito?",
      "opciones": [
        "No pagas intereses",
        "Pagas intereses sobre el saldo restante",
        "El banco cancela tu tarjeta",
        "No afecta tu historial crediticio"
      ],
      "correcta": 1,
      "explicacion": "El pago mínimo evita que reporten tu deuda como atrasada, pero SÍ generas intereses sobre el saldo restante. Es la forma más cara de usar la TDC."
    }},
    {"texto": "El secreto: usa tu TDC como si fuera de débito. Si no tienes el dinero para pagarlo hoy, no lo compres. Así la TDC se vuelve tu mejor aliada: te da protección, meses sin intereses (ofertas reales) y construye tu historial crediticio.", "audio_timestamp_ms": 18000},
    {"texto": "Tip extra: configura el pago automático del total desde tu cuenta de débito. Así nunca olvidas pagar y evitas intereses por accidente.", "audio_timestamp_ms": 28000}
  ]')
ON CONFLICT (id) DO NOTHING;

INSERT INTO lecciones (id, modulo_id, titulo, orden, duracion_seg, contenido_json) VALUES
('lec_fund_05', 'mod_fundamentos', 'Buró de Crédito', 5, 380,
  '[
    {"texto": "El Buró de Crédito no es una lista negra. Es un historial. Como tu récord de manejo, pero financiero.", "audio_timestamp_ms": 0},
    {"texto": "Cada crédito que tienes (TDC, automotriz, hipotecario, préstamo personal) se reporta al Buró. Si pagas a tiempo, eso se refleja positivamente. Si te atrasas, también.", "audio_timestamp_ms": 5000},
    {"texto": "Tener un buen historial crediticio te permite acceder a mejores tasas, mayor crédito y aprobación más rápida. Los bancos ven que eres confiable.", "audio_timestamp_ms": 11000},
    {"quiz": {
      "id": "q_fund_05_01",
      "pregunta": "¿Cada cuándo puedes solicitar tu Reporte de Crédito Especial (RCE) gratis?",
      "opciones": ["Nunca, siempre cuesta", "1 vez al año", "Cada mes", "Cada 6 meses"],
      "correcta": 1,
      "explicacion": "Tienes derecho a 1 Reporte de Crédito Especial gratis al año por cada sociedad de información crediticia (Buró de Crédito y Círculo de Crédito)."
    }},
    {"texto": "Acción de esta semana: solicita tu Reporte de Crédito Especial gratis en burodecredito.com.mx. Así sabes exactamente cómo estás parado y puedes detectar si alguien está usando tu identidad para pedir créditos.", "audio_timestamp_ms": 18000}
  ]')
ON CONFLICT (id) DO NOTHING;

-- ============================================================
-- MÓDULO 2: Ahorro Inteligente
-- ============================================================
INSERT INTO modulos (id, titulo, descripcion, orden, icono_url, color_hex) VALUES
  ('mod_ahorro', 'Ahorro Inteligente', 
   'Descubre cómo ahorrar sin sacrificar tu calidad de vida. Métodos prácticos que realmente funcionan para mexicanos.',
   2, NULL, '#007AFF')
ON CONFLICT (id) DO NOTHING;

INSERT INTO lecciones (id, modulo_id, titulo, orden, duracion_seg, contenido_json) VALUES
('lec_ahorro_01', 'mod_ahorro', 'Fondo de emergencia', 1, 360,
  '[
    {"texto": "Antes de invertir, antes de ahorrar para un viaje, antes de todo: necesitas un FONDO DE EMERGENCIA.", "audio_timestamp_ms": 0},
    {"texto": "¿Qué es? Es una cantidad de dinero guardada exclusivamente para imprevistos: que se descompone el coche, una emergencia médica, te quedas sin trabajo.", "audio_timestamp_ms": 4000},
    {"texto": "¿Cuánto necesitas? La regla general es 3 a 6 meses de tus GASTOS MENSUALES. Si gastas $10,000 al mes, tu fondo de emergencia debe ser de $30,000 a $60,000.", "audio_timestamp_ms": 9000},
    {"quiz": {
      "id": "q_ahorro_01_01",
      "pregunta": "¿En qué tipo de cuenta deberías guardar tu fondo de emergencia?",
      "opciones": [
        "En efectivo debajo del colchón",
        "En una cuenta de ahorro que puedas retirar en cualquier momento",
        "Invertido todo en acciones de la bolsa",
        "Prestado a un familiar"
      ],
      "correcta": 1,
      "explicacion": "Tu fondo de emergencia necesita estar disponible INMEDIATAMENTE. Una cuenta de ahorro o inversión líquida (como CETES a 28 días) es ideal."
    }},
    {"texto": "¿Dónde guardarlo en México? Opciones: cuenta de ahorro tradicional (Hey Banco, Klar), CETES a 28 días (líquido y seguro), o una cuenta de gastos personales separada. Lo importante es que esté disponible RÁPIDO y separado de tu dinero de gasto diario.", "audio_timestamp_ms": 15000}
  ]')
ON CONFLICT (id) DO NOTHING;

-- ============================================================
-- MÓDULO 3: Deudas
-- ============================================================
INSERT INTO modulos (id, titulo, descripcion, orden, icono_url, color_hex) VALUES
  ('mod_deudas', 'Deudas', 
   'Estrategias comprobadas para salir de deudas y no volver a caer. De la mano con la realidad mexicana.',
   3, NULL, '#FF3B30')
ON CONFLICT (id) DO NOTHING;

INSERT INTO lecciones (id, modulo_id, titulo, orden, duracion_seg, contenido_json) VALUES
('lec_deudas_01', 'mod_deudas', 'Bola de nieve vs avalancha', 1, 420,
  '[
    {"texto": "Tienes varias deudas y no sabes por cuál empezar. Dos métodos comprobados te sacarán del hoyo: bola de nieve y avalancha.", "audio_timestamp_ms": 0},
    {"texto": "BOLA DE NIEVE: ordena tus deudas de la más pequeña a la más grande (sin importar la tasa). Paga el mínimo de todas y destina todo el dinero extra a la más pequeña. Cuando la termines, pasa a la siguiente.", "audio_timestamp_ms": 5000},
    {"texto": "AVALANCHA: ordena tus deudas de la tasa de interés más alta a la más baja. Paga el mínimo de todas y el dinero extra a la deuda con mayor interés. Es matemáticamente más eficiente.", "audio_timestamp_ms": 13000},
    {"quiz": {
      "id": "q_deudas_01_01",
      "pregunta": "¿Cuál de estos métodos es psicológicamente más motivador para la mayoría de las personas?",
      "opciones": [
        "Avalancha (primero la tasa más alta)",
        "Bola de nieve (primero la deuda más pequeña)",
        "Ambos son igual de motivadores",
        "Ninguno, mejor pagar todas a la vez"
      ],
      "correcta": 1,
      "explicacion": "La bola de nieve da victorias rápidas al pagar deudas pequeñas primero, lo que genera impulso psicológico y motivación para seguir."
    }},
    {"texto": "¿Cuál elegir? Si eres una persona disciplinada y analítica: AVALANCHA (ahorras más en intereses). Si necesitas motivación constante: BOLA DE NIEVE (victorias rápidas). Ambos funcionan. Elige el que puedas mantener.", "audio_timestamp_ms": 20000}
  ]')
ON CONFLICT (id) DO NOTHING;

-- ============================================================
-- MÓDULO 4: Inversión para Principiantes
-- ============================================================
INSERT INTO modulos (id, titulo, descripcion, orden, icono_url, color_hex) VALUES
  ('mod_inversion', 'Inversión para Principiantes', 
   'El mundo de las inversiones explicado desde cero. CETES, interés compuesto y cómo hacer que tu dinero trabaje para ti.',
   4, NULL, '#F5A623')
ON CONFLICT (id) DO NOTHING;

INSERT INTO lecciones (id, modulo_id, titulo, orden, duracion_seg, contenido_json) VALUES
('lec_inv_01', 'mod_inversion', 'CETES Directo: la puerta de entrada', 1, 390,
  '[
    {"texto": "CETES es la inversión más segura de México. ¿Por qué? Porque está respaldada por el Gobierno Federal. Básicamente, le prestas dinero al gobierno y él te paga intereses.", "audio_timestamp_ms": 0},
    {"texto": "Puedes empezar con $100 pesos. Así de fácil. Descarga la app CETES Directo, regístrate con tu CURP y cuenta CLABE, y ya puedes comprar CETES a 28, 91, 182 o 364 días.", "audio_timestamp_ms": 6000},
    {"texto": "El rendimiento actual de CETES (2025-2026) ronda el 9-10% anual. Eso es mucho más que cualquier cuenta de ahorro tradicional. Y es seguridad prácticamente absoluta.", "audio_timestamp_ms": 13000},
    {"quiz": {
      "id": "q_inv_01_01",
      "pregunta": "¿Por qué CETES se considera la inversión más segura en México?",
      "opciones": [
        "Porque la paga un banco privado",
        "Porque está respaldada por el Gobierno Federal",
        "Porque siempre da el 20% de rendimiento",
        "Porque no cobra impuestos"
      ],
      "correcta": 1,
      "explicacion": "CETES es un instrumento de deuda emitido por el Gobierno Federal. El riesgo de que el gobierno no pague es extremadamente bajo (riesgo soberano)."
    }},
    {"texto": "Tip pro: empieza con CETES a 28 días. Así tu dinero no queda atado por mucho tiempo y puedes ir probando. Cuando te sientas cómodo, diversifica a plazos más largos que dan un poco más de rendimiento.", "audio_timestamp_ms": 19000}
  ]')
ON CONFLICT (id) DO NOTHING;

-- ============================================================
-- Respuestas correctas de quizzes (tabla oculta, sin RLS público)
-- ============================================================
INSERT INTO quiz_correctas (quiz_id, correcta) VALUES
  ('q_fund_01_01', 1),
  ('q_fund_02_01', 1),
  ('q_fund_03_01', 0),
  ('q_fund_04_01', 1),
  ('q_fund_05_01', 1),
  ('q_ahorro_01_01', 1),
  ('q_deudas_01_01', 1),
  ('q_inv_01_01', 1)
ON CONFLICT (quiz_id) DO NOTHING;
