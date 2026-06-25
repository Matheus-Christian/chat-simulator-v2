-- ====================================================================
-- SEED SCRIPT: SEBRATEL LOS REMODELED SCENARIOS
-- ====================================================================

-- 1. Limpar cenários anteriores de LOS para evitar duplicações/órfãos
DELETE FROM public.scenarios WHERE category_name = 'LOS (Perda de Sinal)' OR id IN ('sebratel_los_facil', 'sebratel_los_medio', 'sebratel_los_dificil');

-- 2. Garantir que a categoria LOS (Perda de Sinal) existe no contexto Sebratel
INSERT INTO public.categories (name, practices, steps, suggestions)
VALUES (
  'LOS (Perda de Sinal)',
  ARRAY[
    'Acolher o cliente cordialmente e explicar o significado físico do LED LOS vermelho',
    'Indicar triagem do cabo óptico amarelo e do conector azul',
    'Esclarecer que a fibra óptica é vidro e não pode ser dobrada ou pressionada',
    'Explicar que rompimento físico de fibra externa/interna exige visita técnica presencial',
    'Garantir gratuidade de visita técnica quando há dano real na fibra',
    'Agendar a visita técnica com protocolos de segurança e janelas de horário'
  ],
  ARRAY[
    'Saudação atenciosa e explicação do LED de perda de sinal',
    'Inspeção visual do cabo óptico amarelo interno',
    'Orientação de reconexão do conector PON azul',
    'Diagnóstico de quebra física de fibra óptica e necessidade de fusão',
    'Agendamento de visita técnica presencial'
  ],
  ARRAY[
    'Verificar se o cabo amarelo de fibra está dobrado ou quebrado',
    'Desconectar e reconectar o conector azul PON no modem Sebratel',
    'Agendar visita técnica gratuita por perda de sinal físico',
    'Fornecer o protocolo da visita técnica agendada'
  ]
) ON CONFLICT (name) DO UPDATE SET 
  practices = EXCLUDED.practices,
  steps = EXCLUDED.steps,
  suggestions = EXCLUDED.suggestions;

-- 3. Inserir os 3 novos cenários (1 para cada nível)
INSERT INTO public.scenarios (id, category_name, title, client_name, client_avatar, nivel)
VALUES
  ('sebratel_los_facil', 'LOS (Perda de Sinal)', 'Rompimento de Fibra - Luz Vermelha LOS', 'Carlos Farias', NULL, 1),
  ('sebratel_los_medio', 'LOS (Perda de Sinal)', 'Conector Desencaixado - Limpeza e Ajuste da Porta PON', 'Sandra Regina', NULL, 2),
  ('sebratel_los_dificil', 'LOS (Perda de Sinal)', 'Rompimento Externo e Demanda de Solução Remota', 'Jorge Assis', NULL, 3)
ON CONFLICT (id) DO UPDATE SET
  category_name = EXCLUDED.category_name,
  title = EXCLUDED.title,
  client_name = EXCLUDED.client_name,
  client_avatar = EXCLUDED.client_avatar,
  nivel = EXCLUDED.nivel;

-- 4. Inserir chat_steps e chat_options via Bloco Pl/pgSQL
DO $$
DECLARE
  v_step_id UUID;
BEGIN

  -- ====================================================================
  -- SCENARIO 1: sebratel_los_facil (Fácil: 6 decisões)
  -- ====================================================================
  
  -- F1.1 Node: start
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_los_facil', 'start', 'Olá, minha internet caiu faz uma hora. Fui olhar o roteador Sebratel e tem uma luz vermelha escrita LOS piscando sem parar. O que eu faço?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_facil' AND step_key = 'start');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_facil' AND step_key = 'start'), 'Olá, Carlos! Sou o suporte técnico da Sebratel e vou te ajudar. A luz LOS piscando em vermelho indica que o roteador perdeu a comunicação física com a nossa central (falta de sinal óptico). Você realizou alguma limpeza ou movimentou o roteador recentemente?', 1, 'p1'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_facil' AND step_key = 'start'), 'Olá. Luz vermelha piscando significa que seu aparelho queimou. Vou mandar trocar.', 0, 'p1_erro');

  -- F1.1.E Node: p1_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_los_facil', 'p1_erro', 'Queimou? Mas as outras luzes estão acesas normais! Como diz isso sem nem testar?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_facil' AND step_key = 'p1_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_facil' AND step_key = 'p1_erro'), 'Peço desculpas pela resposta incorreta, Carlos. A luz LOS indica perda de sinal de fibra. Movimentaram o modem recentemente?', 1, 'p1'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_facil' AND step_key = 'p1_erro'), 'O equipamento é nosso, sabemos quando queima. Tchau.', 0, 'END');

  -- F1.2 Node: p1
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_los_facil', 'p1', 'Ninguém limpou nem mexeu em nada. A internet estava ótima e de repente caiu e apareceu a luz vermelha. O que pode ser?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_facil' AND step_key = 'p1');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_facil' AND step_key = 'p1'), 'Certo, Carlos. Isso indica que a conexão física foi interrompida. Vamos verificar o cabo de fibra. É um cabo amarelo fino conectado na parte inferior/atrás do roteador. Você consegue verificar se ele está bem plugado ou se está muito dobrado?', 1, 'p2'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_facil' AND step_key = 'p1'), 'Deve ser problema geral no bairro. Fique esperando voltar.', 0, 'p2_erro');

  -- F1.2.E Node: p2_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_los_facil', 'p2_erro', 'Eu perguntei pro meu vizinho e a internet Sebratel dele está funcionando perfeitamente! O problema é só na minha casa!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_facil' AND step_key = 'p2_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_facil' AND step_key = 'p2_erro'), 'Entendo. Isso confirma que é isolado. Pode verificar se o cabo amarelo fino de fibra atrás do roteador está bem inserido ou dobrado?', 1, 'p2'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_facil' AND step_key = 'p2_erro'), 'Então não sei. Se vira. Tchau.', 0, 'END');

  -- F1.3 Node: p2
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_los_facil', 'p2', 'Fui olhar aqui. O cabo amarelo está plugado sim, mas notei que a estante foi empurrada contra a parede e o cabo está muito esmagado e dobrado bem na quina.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_facil' AND step_key = 'p2');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_facil' AND step_key = 'p2'), 'Entendi, Carlos! Cabos de fibra são feitos de filamentos internos de vidro muito sensíveis. Se forem dobrados ou esmagados, o feixe de luz que transmite os dados se rompe. Você consegue afastar a estante com cuidado e ver se a luz LOS vermelha apaga?', 1, 'p3'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_facil' AND step_key = 'p2'), 'Esmaçado já quebrou. Nem tente mexer. Vamos mandar técnico.', 0, 'p3_erro');

  -- F1.3.E Node: p3_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_los_facil', 'p3_erro', 'Eu afastei a estante de qualquer forma. O cabo parece que voltou a ficar reto, mas a luz continua vermelha. E agora?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_facil' AND step_key = 'p3_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_facil' AND step_key = 'p3_erro'), 'Entendido. Como o sinal não restabeleceu mesmo reto, o vidro interno do filamento deve ter quebrado. Precisamos agendar uma visita para troca física do cabo. Tudo bem?', 1, 'p4'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_facil' AND step_key = 'p3_erro'), 'Agora já era, quebrou. Vou agendar com custo. Tchau.', 0, 'END');

  -- F1.4 Node: p3
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_los_facil', 'p3', 'Afastei a estante e deixei o cabo reto. Mas a luz vermelha LOS continua piscando sem parar. Acho que quebrou mesmo por dentro, né?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_facil' AND step_key = 'p3');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_facil' AND step_key = 'p3'), 'Sim, Carlos. O vidro interno se fraturou. Nesse caso, a única solução é o nosso técnico vir até a sua residência para passar um novo cabo de fibra e refazer o conector. Como o dano é físico no cabo interno e você está sem internet, vou agendar a visita de forma prioritária e sem custos de taxa para você. Qual o melhor período para te receber amanhã: manhã ou tarde?', 1, 'p4'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_facil' AND step_key = 'p3'), 'Sim, quebrou. A culpa é sua, então a visita terá taxa. Tchau.', 0, 'p4_erro');

  -- F1.4.E Node: p4_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_los_facil', 'p4_erro', 'Taxa? Eu que empurrei a estante mas foi sem querer! Se tiver cobrança eu vou cancelar a Sebratel!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_facil' AND step_key = 'p4_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_facil' AND step_key = 'p4_erro'), 'Peço desculpas. A visita para reparo físico de rompimento de fibra interna da Sebratel é gratuita. Vamos agendar para amanhã de manhã?', 1, 'p4'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_facil' AND step_key = 'p4_erro'), 'A regra é clara, houve mau uso. Cancele então se quiser. Tchau.', 0, 'END');

  -- F1.5 Node: p4
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_los_facil', 'p4', 'Pode ser amanhã no período da manhã. Minha esposa estará em casa para receber o técnico.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_facil' AND step_key = 'p4');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_facil' AND step_key = 'p4'), 'Excelente, Carlos. Agendado para amanhã no período da manhã (8h às 12h). O número de telefone final 8821 continua correto para contato no dia?', 1, 'p5'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_facil' AND step_key = 'p4'), 'Agendado. Fique em casa esperando.', 0, 'END');

  -- F1.6 Node: p5
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_los_facil', 'p5', 'Sim, esse celular está correto. Obrigado pela agilidade e pelo agendamento gratuito!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_facil' AND step_key = 'p5');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_facil' AND step_key = 'p5'), 'Por nada, Carlos! É nossa obrigação restabelecer seu sinal de internet Sebratel de forma rápida e segura. Tenha uma excelente noite e até amanhã!', 1, 'END'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_facil' AND step_key = 'p5'), 'De nada. Tchau.', 0, 'END');


  -- ====================================================================
  -- SCENARIO 2: sebratel_los_medio (Médio: 10 decisões)
  -- ====================================================================
  
  -- M2.1 Node: start
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_los_medio', 'start', 'Bom dia. Minha internet parou de funcionar e tem uma luz vermelha escrito LOS no meu modem. Eu limpei a estante hoje de manhã e a internet caiu logo depois.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_medio' AND step_key = 'start');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_medio' AND step_key = 'start'), 'Olá, Sandra! Sou o suporte técnico da Sebratel e vou te ajudar. A luz vermelha LOS indica perda física de sinal óptico. Como você limpou a estante, o cabo óptico que conecta o sinal pode ter se desencaixado. Vamos dar uma olhada na parte traseira/inferior do modem?', 1, 'p1'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_medio' AND step_key = 'start'), 'Olá. Se limpou a estante e caiu, você quebrou o modem. Vou mandar um técnico cobrar taxa.', 0, 'p1_erro');

  -- M2.1.E Node: p1_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_los_medio', 'p1_erro', 'Eu limpei com muito cuidado! Como diz que quebrei? Que falta de respeito com o cliente!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_medio' AND step_key = 'p1_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_medio' AND step_key = 'p1_erro'), 'Peço sinceras desculpas pela colocação, Sandra. Vamos verificar a conexão do cabo óptico. Pode dar uma olhada atrás do modem?', 1, 'p1'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_medio' AND step_key = 'p1_erro'), 'Apenas disse a verdade. Chame suporte particular então. Encerrando.', 0, 'END');

  -- M2.2 Node: p1
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_los_medio', 'p1', 'Estou olhando atrás do modem. Tem um conector azul quadrado com o cabo amarelo, ele parece meio solto na entrada. O que eu faço?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_medio' AND step_key = 'p1');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_medio' AND step_key = 'p1'), 'Certo, Sandra. Esse conector azul quadrado é o plugue óptico (PON) que traz o sinal da fibra. Por favor, empurre ele com cuidado para dentro da entrada até sentir ou ouvir um pequeno "click" metálico de encaixe. Pode tentar?', 1, 'p2'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_medio' AND step_key = 'p1'), 'Desencaixe ele por completo e sopre a entrada para tirar a poeira.', 0, 'p2_erro');

  -- M2.2.E Node: p2_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_los_medio', 'p2_erro', 'Eu soprei e agora a luz vermelha continua acesa. E tem risco de queimar o olho com o laser que vocês falam?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_medio' AND step_key = 'p2_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_medio' AND step_key = 'p2_erro'), 'Sim, nunca olhe diretamente para a ponta do cabo óptico desconectado, pois há emissão de laser invisível nocivo à retina. Por favor, apenas conecte o plugue azul firmemente na entrada até dar o "click".', 1, 'p2'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_medio' AND step_key = 'p2_erro'), 'Não queima não. Só reconecte e pronto.', 0, 'END');

  -- M2.3 Node: p2
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_los_medio', 'p2', 'Empurrei o conector azul, ele fez um "click" e ficou firme agora. Mas a luz vermelha LOS continua piscando do mesmo jeito. O que mais pode ser?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_medio' AND step_key = 'p2');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_medio' AND step_key = 'p2'), 'Certo, Sandra. O conector está travado. Vamos fazer um reinício elétrico: tire a fonte de energia do modem Sebratel da tomada, espere 30 segundos e ligue novamente para forçar o modem a reestabelecer o sinal da fibra PON. Pode testar?', 1, 'p3'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_medio' AND step_key = 'p2'), 'Se clicou e não voltou, o conector estragou. Precisa de técnico pago.', 0, 'p3_erro');

  -- M2.3.E Node: p3_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_los_medio', 'p3_erro', 'Cobrar taxa? Mas foi só uma limpeza normal de rotina! Isso é um absurdo!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_medio' AND step_key = 'p3_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_medio' AND step_key = 'p3_erro'), 'Peço desculpas. Vamos tentar reiniciar o modem da tomada por 30 segundos para ver se o sinal óptico sincroniza. Pode ser?', 1, 'p3'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_medio' AND step_key = 'p3_erro'), 'Se quebrou o cabo interno terá cobrança sim. Encerrando.', 0, 'END');

  -- M2.4 Node: p3
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_los_medio', 'p3', 'Desliguei da tomada, esperei e liguei. O modem acendeu as luzes de energia e Wi-Fi, mas após alguns segundos a luz LOS voltou a piscar em vermelho novamente. Não adiantou.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_medio' AND step_key = 'p3');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_medio' AND step_key = 'p3'), 'Compreendo, Sandra. Como a luz LOS vermelha persiste mesmo com o conector azul firme e a reinicialização feita, o sinal físico está interrompido. Pode ter ocorrido uma quebra do filamento de vidro invisível dentro da parte amarela do cabo óptico durante a limpeza. Para resolvermos isso, precisaremos agendar uma visita técnica presencial para substituição e fusão do cabo. Tudo bem?', 1, 'p4'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_medio' AND step_key = 'p3'), 'Se não voltou, a fibra está quebrada na rua. Espere a equipe da rua arrumar.', 0, 'p4_erro');

  -- M2.4.E Node: p4_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_los_medio', 'p4_erro', 'Mas a equipe da rua sabe que o meu cabo quebrou específico? Eu não vou ficar sem internet!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_medio' AND step_key = 'p4_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_medio' AND step_key = 'p4_erro'), 'Peço desculpas. A interrupção é interna. Precisamos agendar uma visita técnica presencial. Deseja agendar a visita?', 1, 'p4'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_medio' AND step_key = 'p4_erro'), 'Não temos como saber sem abrir chamado. Tchau.', 0, 'END');

  -- M2.5 Node: p4
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_los_medio', 'p4', 'Quero o agendamento sim. O técnico trará um cabo novo para substituir esse da limpeza?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_medio' AND step_key = 'p4');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_medio' AND step_key = 'p4'), 'Sim, Sandra. O técnico levará uma bobina de fibra interna nova e conectores para refazer a instalação física de ponta a ponta sem problemas. Qual o melhor dia para você receber o técnico: segunda, quarta ou sexta-feira?', 1, 'p5'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_medio' AND step_key = 'p4'), 'Ele vai lá analisar e se precisar ele volta outro dia com o cabo.', 0, 'p5_erro');

  -- M2.5.E Node: p5_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_los_medio', 'p5_erro', 'Voltar outro dia? Eu preciso da internet funcionando logo, trabalho de home office!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_medio' AND step_key = 'p5_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_medio' AND step_key = 'p5_erro'), 'Desculpe-me. O técnico resolverá na mesma visita, ele possui o material no veículo. Podemos agendar para segunda, quarta ou sexta?', 1, 'p5'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_medio' AND step_key = 'p5_erro'), 'Se tem pressa, contrate outra operadora. Encerrando.', 0, 'END');

  -- M2.6 Node: p5
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_los_medio', 'p5', 'Pode agendar para a próxima quarta-feira, por favor.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_medio' AND step_key = 'p5');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_medio' AND step_key = 'p5'), 'Perfeito, quarta-feira confirmada. Você prefere o período da manhã (8h às 12h) ou da tarde (13h às 18h)?', 1, 'p6'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_medio' AND step_key = 'p5'), 'Agendado. Fique atenta.', 0, 'END');

  -- M2.7 Node: p6
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_los_medio', 'p6', 'Prefiro no período da tarde, estarei de volta às 13h30.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_medio' AND step_key = 'p6');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_medio' AND step_key = 'p6'), 'Confirmado para quarta-feira à tarde. Gostaria de lembrar que, como o dano foi acidental no cabo de fibra interna da residência durante a limpeza, a visita para troca e fusão física da fibra interna é cortesia e não gerará taxas adicionais na sua fatura. Seu telefone cadastrado com final 1123 continua ativo?', 1, 'p7'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_medio' AND step_key = 'p6'), 'Confirmado. Tchau.', 0, 'END');

  -- M2.8 Node: p7
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_los_medio', 'p7', 'Sim, esse celular está correto. O técnico entra em contato antes de vir?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_medio' AND step_key = 'p7');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_medio' AND step_key = 'p7'), 'Sim, Sandra. O técnico ligará cerca de 20 minutos antes para garantir que você esteja em casa. Deixe-me gerar o protocolo de atendimento: 98432-VT. Posso ajudar em mais alguma questão?', 1, 'p8'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_medio' AND step_key = 'p7'), 'Ele não liga não, só vai direto. Tchau.', 0, 'END');

  -- M2.9 Node: p8
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_los_medio', 'p8', 'Só isso mesmo. Anotei o protocolo. Vocês foram extremamente atenciosos com as orientações físicas.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_medio' AND step_key = 'p8');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_medio' AND step_key = 'p8'), 'Agradecemos muito pelo retorno, Sandra! É nosso compromisso garantir a qualidade física do seu sinal Sebratel. Tenha uma excelente noite e uma ótima semana!', 1, 'p9'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_medio' AND step_key = 'p8'), 'Obrigado. Tchau.', 0, 'END');

  -- M2.10 Node: p9
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_los_medio', 'p9', 'Obrigada! Vou avaliar com nota máxima. Tchau!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_medio' AND step_key = 'p9');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_medio' AND step_key = 'p9'), 'Muito obrigado! Tenha um excelente descanso. Atendimento finalizado.', 1, 'END'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_medio' AND step_key = 'p9'), 'Tchau.', 0, 'END');


  -- ====================================================================
  -- SCENARIO 3: sebratel_los_dificil (Difícil: 16 decisões)
  -- ====================================================================
  
  -- D3.1 Node: start
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_los_dificil', 'start', 'Boa noite. Estou sem internet Sebratel há duas horas. A luz vermelha LOS está piscando no roteador. Quero que vocês façam um reset lógico ou atualizem meu sinal remotamente pelo sistema agora, não posso ficar sem trabalhar.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_dificil' AND step_key = 'start');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_dificil' AND step_key = 'start'), 'Olá, Jorge! Sou do suporte avançado da Sebratel. Lamento pelo ocorrido. A luz vermelha LOS piscando indica perda física total de sinal óptico (falha no recebimento da luz da fibra). Como é um problema físico na fiação, os comandos lógicos do sistema não conseguem restaurar o sinal. Vamos verificar a integridade física interna?', 1, 'p1'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_dificil' AND step_key = 'start'), 'Olá. Vou fazer o reset lógico no sistema, aguarde 15 minutos para ver se volta.', 0, 'p1_erro');

  -- D3.1.E Node: p1_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_los_dificil', 'p1_erro', 'Eu esperei 20 minutos e a luz vermelha continua piscando! Vocês me fizeram perder tempo à toa com essa desculpa lúdica.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_dificil' AND step_key = 'p1_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_dificil' AND step_key = 'p1_erro'), 'Peço desculpas pela resposta anterior. De fato, o reset lógico não funciona na luz LOS vermelha. Vamos analisar a fiação física interna da sua fibra. Pode verificar o cabo amarelo atrás do modem?', 1, 'p1'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_dificil' AND step_key = 'p1_erro'), 'Se o reset lógico não funcionou, não há nada mais que eu possa fazer. Tchau.', 0, 'END');

  -- D3.2 Node: p1
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_los_dificil', 'p1', 'Eu já olhei o cabo amarelo atrás do modem e ele está perfeitamente reto, sem nenhuma dobra, e o plugue azul está bem firme na entrada PON. Ninguém limpou a casa hoje. Por que vocês não querem mandar um comando lógico?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_dificil' AND step_key = 'p1');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_dificil' AND step_key = 'p1'), 'Jorge, compreendo a sua pressa. Contudo, a fibra óptica transmite dados por luz de laser através de um filamento de vidro. Se a luz vermelha LOS pisca, significa que o feixe de luz não está alcançando o modem (potência em -40dBm / offline). Nenhum sinal lógico elétrico de sistema consegue restabelecer a passagem da luz se houver um rompimento na fibra. Você visualiza se a fiação externa que vem do poste da rua até a sua fachada possui algum ponto solto ou rompido?', 1, 'p2'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_dificil' AND step_key = 'p1'), 'Se recusa a entender física de rede básica. Não vou mandar comando lúdico nenhum. Se vira.', 0, 'p2_erro');

  -- D3.2.E Node: p2_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_los_dificil', 'p2_erro', 'Eu vou abrir uma reclamação na Anatel pela falta de cooperação e incompetência!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_dificil' AND step_key = 'p2_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_dificil' AND step_key = 'p2_erro'), 'Peço desculpas. Deixe-me ajudar. Vamos checar a fiação que vem da rua para ver se há algum rompimento físico na fachada. Consegue visualizar?', 1, 'p2'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_dificil' AND step_key = 'p2_erro'), 'Faça como quiser. Tchau.', 0, 'END');

  -- D3.3 Node: p2
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_los_dificil', 'p2', 'Olhei pela janela do escritório. O cabo preto que vem do poste até a fachada está caído sobre o telhado da garagem. Parece que um caminhão passou e arrancou ele ou arrebentou a alça de sustentação. E agora?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_dificil' AND step_key = 'p2');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_dificil' AND step_key = 'p2'), 'Excelente observação, Jorge! Isso isola completamente a falha: o cabo drop externo de fibra óptica foi rompido fisicamente na rua. Esse tipo de ocorrência exige uma equipe técnica presencial equipada com máquina de fusão de fibra para refazer o link externo. Como o rompimento ocorreu na rua, o suporte físico é gratuito e sem qualquer taxa. Deseja que eu agende uma visita técnica emergencial?', 1, 'p3'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_dificil' AND step_key = 'p2'), 'Se o cabo caiu, a culpa é pública. O conserto terá custo operacional de visita técnica.', 0, 'p3_erro');

  -- D3.3.E Node: p3_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_los_dificil', 'p3_erro', 'Eu pagar por causa de caminhão na rua? Isso é um absurdo! A fiação na rua é de vocês!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_dificil' AND step_key = 'p3_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_dificil' AND step_key = 'p3_erro'), 'Peço desculpas. A visita para reparo de cabos externos rompidos na via pública é sim totalmente gratuita. Vamos agendar para amanhã?', 1, 'p3'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_dificil' AND step_key = 'p3_erro'), 'Se não aceita os custos, não há suporte. Encerrando.', 0, 'END');

  -- D3.4 Node: p3
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_los_dificil', 'p3', 'Sim, quero a visita técnica emergencial. Qual o dia mais rápido que vocês conseguem enviar o técnico?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_dificil' AND step_key = 'p3');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_dificil' AND step_key = 'p3'), 'Como você trabalha de home office e é uma interrupção física total de sinal externo, consegui uma janela de prioridade máxima para amanhã de manhã. Qual o período que fica melhor para você receber nossa equipe: manhã ou tarde?', 1, 'p4'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_dificil' AND step_key = 'p3'), 'Temos apenas para o final da semana. Aguarde o prazo.', 0, 'p4_erro');

  -- D3.4.E Node: p4_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_los_dificil', 'p4_erro', 'Final de semana? Eu trabalho com internet todos os dias! Isso é prejuízo comercial direto!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_dificil' AND step_key = 'p4_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_dificil' AND step_key = 'p4_erro'), 'Peço desculpas pela demora no prazo. Consegui reagendar internamente para amanhã de manhã em caráter prioritário. Pode ser?', 1, 'p4'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_dificil' AND step_key = 'p4_erro'), 'Não temos outros prazos. Cancele se quiser. Tchau.', 0, 'END');

  -- D3.5 Node: p4
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_los_dificil', 'p4', 'Amanhã de manhã fica ótimo, estarei em casa aguardando. Qual o horário estimado?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_dificil' AND step_key = 'p4');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_dificil' AND step_key = 'p4'), 'Excelente. A janela para o período da manhã é das 8h às 12h. O número de telefone cadastrado com final 4432 continua correto para o contato do técnico no dia?', 1, 'p5'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_dificil' AND step_key = 'p4'), 'Agendado. Fique em casa esperando o dia todo.', 0, 'END');

  -- D3.6 Node: p5
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_los_dificil', 'p5', 'Sim, esse celular está correto. Ele tem WhatsApp também. O técnico costuma ligar antes de vir à residência?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_dificil' AND step_key = 'p5');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_dificil' AND step_key = 'p5'), 'Sim, Jorge. O técnico entrará em contato por ligação ou WhatsApp cerca de 20 minutos antes de chegar ao local para confirmar. Como a fiação externa é da Sebratel, essa visita é totalmente gratuita e livre de taxas adicionais de suporte. Anote o protocolo do agendamento técnico: 98442-VT. Tudo bem?', 1, 'p6'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_dificil' AND step_key = 'p5'), 'Ele não liga não, só vai direto. Tchau.', 0, 'END');

  -- D3.7 Node: p6
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_los_dificil', 'p6', 'Anotado, 98442-VT. Mas me diga, se o técnico constatar que a internet do poste até o meu modem está normal e que o problema é interno do meu computador que travou o navegador, eu serei cobrado de alguma taxa?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_dificil' AND step_key = 'p6');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_dificil' AND step_key = 'p6'), 'Excelente pergunta, Jorge. A taxa de visita improdutiva só é aplicada caso o técnico comprove que o sinal está saudável no modem Sebratel e que a lentidão ou queda é de hardware particular do cliente. Como o cabo drop externo está visivelmente arrebentado na garagem, a falha é 100% nossa e não haverá qualquer taxa de forma alguma. Pode ficar tranquilo!', 1, 'p7'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_dificil' AND step_key = 'p6'), 'Se o seu computador estiver com defeito, será cobrada taxa sim.', 0, 'p7_erro');

  -- D3.8 Node: p7
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_los_dificil', 'p7', 'Perfeito! Fico muito mais seguro sabendo disso. O suporte foi muito transparente nas explicações físicas. Há algo mais que eu precise saber?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_dificil' AND step_key = 'p7');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_dificil' AND step_key = 'p7'), 'Apenas para garantir a segurança no dia, recomendamos que um adulto responsável acima de 18 anos acompanhe o técnico no local para que ele possa entrar e testar a ONU após refazer a fiação na rua. Tudo bem?', 1, 'p8'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_dificil' AND step_key = 'p7'), 'Não há mais nada. Tchau.', 0, 'END');

  -- D3.9 Node: p8
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_los_dificil', 'p8', 'Tudo bem! Eu mesmo estarei em casa acompanhando. Muito obrigado pelo atendimento excelente e pela rapidez.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_dificil' AND step_key = 'p8');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_dificil' AND step_key = 'p8'), 'Nós que agradecemos pela colaboração técnica nos testes rápidos, Jorge! Desejamos um excelente dia e até amanhã!', 1, 'p9'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_dificil' AND step_key = 'p8'), 'Obrigado. Tchau.', 0, 'END');

  -- D3.10 Node: p9
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_los_dificil', 'p9', 'Obrigada! Vou avaliar com nota máxima. Tchau!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_dificil' AND step_key = 'p9');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_dificil' AND step_key = 'p9'), 'Muito obrigado! Tenha um excelente descanso. Atendimento finalizado.', 1, 'END'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_los_dificil' AND step_key = 'p9'), 'Tchau.', 0, 'END');

END $$;
