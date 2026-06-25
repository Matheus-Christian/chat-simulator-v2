-- ====================================================================
-- SEED SCRIPT: SEBRATEL TESTE DE VELOCIDADE REMODELED SCENARIOS
-- ====================================================================

-- 1. Limpar cenários anteriores de Teste de Velocidade para evitar duplicações/órfãos
DELETE FROM public.scenarios WHERE category_name = 'Teste de Velocidade' OR id IN ('sebratel_speedtest_facil', 'sebratel_speedtest_medio', 'sebratel_speedtest_dificil');

-- 2. Garantir que a categoria Teste de Velocidade existe no contexto Sebratel
INSERT INTO public.categories (name, practices, steps, suggestions)
VALUES (
  'Teste de Velocidade',
  ARRAY[
    'Acolher o cliente cordialmente e explicar o plano padrão de 1 GB (1000 Mega)',
    'Esclarecer as diferenças físicas e limites práticos entre Wi-Fi 2.4GHz e 5GHz',
    'Enfatizar a limitação de processamento de hardware de cada dispositivo (celular/computador)',
    'Explicar os limites de placas Fast Ethernet (100 Mega) versus Gigabit Ethernet (1000 Mega)',
    'Diferenciar cabos Cat5 antigos (4 vias, max 100M) de cabos Cat5e/Cat6 (8 vias, max 1000M)',
    'Esclarecer o gargalo de CPU no navegador durante testes de 1 GB e recomendar o aplicativo nativo',
    'Explicar a taxa de Visita Técnica Improdutiva e realizar o agendamento de visita técnica com protocolo'
  ],
  ARRAY[
    'Saudação atenciosa e identificação do plano de 1 GB (1000 Mega)',
    'Explicação dos limites de frequência 2.4GHz (80-100 Mega max)',
    'Orientação sobre conexão na rede 5GHz do roteador Sebratel',
    'Diagnóstico de placa Fast Ethernet 10/100 e negociação de rede',
    'Triagem de cabos de rede de 4 vias (Cat5) vs 8 vias (Cat5e/Cat6)',
    'Explicação sobre consumo de processamento/CPU durante medições no navegador',
    'Agendamento de visita técnica com termo de taxa improdutiva'
  ],
  ARRAY[
    'Perguntar se o teste foi feito no Wi-Fi ou no cabo',
    'Indicar conexão na frequência Wi-Fi 5G para testes sem fio',
    'Instruir verificação da velocidade de link (100 Mbps vs 1.0 Gbps) no Windows',
    'Explicar que testes de 1000 Mega em navegadores antigos travam na CPU',
    'Agendar visita técnica explicando a taxa de improdutividade'
  ]
) ON CONFLICT (name) DO UPDATE SET 
  practices = EXCLUDED.practices,
  steps = EXCLUDED.steps,
  suggestions = EXCLUDED.suggestions;

-- 3. Inserir os 3 novos cenários (1 para cada nível)
INSERT INTO public.scenarios (id, category_name, title, client_name, client_avatar, nivel)
VALUES
  ('sebratel_speedtest_facil', 'Teste de Velocidade', 'Teste no Wi-Fi - Limitações de Frequência 2.4G', 'Marcos Aurélio', NULL, 1),
  ('sebratel_speedtest_medio', 'Teste de Velocidade', 'Teste no Cabo Limitado a 100 Mega (Fast Ethernet)', 'Sandra Regina', NULL, 2),
  ('sebratel_speedtest_dificil', 'Teste de Velocidade', 'Acusação de Fracionamento e Gargalo de Processamento', 'Carlos Farias', NULL, 3)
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
  -- SCENARIO 1: sebratel_speedtest_facil (Fácil: 6 decisões)
  -- ====================================================================
  
  -- F1.1 Node: start
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_speedtest_facil', 'start', 'Olá, contratei o plano da Sebratel de 1 GB (1000 Mega), mas faço o teste de velocidade no meu celular e só dá 80 Mega de download! Vocês estão me entregando menos da metade do contratado!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_facil' AND step_key = 'start');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_facil' AND step_key = 'start'), 'Olá, Marcos! Sou o suporte técnico da Sebratel e vou te ajudar a entender essa medição. O seu teste no celular foi realizado conectado ao Wi-Fi ou no cabo de rede?', 1, 'p1'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_facil' AND step_key = 'start'), 'Olá. No Wi-Fi a velocidade nunca é garantida. Se quer 1000 Mega use apenas cabo.', 0, 'p1_erro');

  -- F1.1.E Node: p1_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_speedtest_facil', 'p1_erro', 'Nunca é garantida? Mas eu paguei caro por 1000 Mega! Não posso usar cabo no celular! Que desculpa é essa?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_facil' AND step_key = 'p1_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_facil' AND step_key = 'p1_erro'), 'Peço desculpas pela resposta anterior, Marcos. De fato, queremos que você aproveite ao máximo sua rede de 1 GB. Vamos investigar as configurações do seu Wi-Fi. O celular está conectado na rede de 2.4GHz ou 5GHz?', 1, 'p1'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_facil' AND step_key = 'p1_erro'), 'Se não quer aceitar o cabo, não posso te ajudar. Tchau.', 0, 'END');

  -- F1.2 Node: p1
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_speedtest_facil', 'p1', 'No Wi-Fi, claro! Estou do lado do roteador da Sebratel aqui na sala de estar.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_facil' AND step_key = 'p1');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_facil' AND step_key = 'p1'), 'Certo. O roteador da Sebratel possui duas frequências de Wi-Fi: a 2.4GHz e a 5GHz. Obter cerca de 80 Mega de velocidade é o limite físico da rede de 2.4GHz devido a interferências locais. Você visualiza a rede com final "5G" na lista de Wi-Fi do seu celular?', 1, 'p2'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_facil' AND step_key = 'p1'), 'Deve ser problema do servidor de teste. Tente medir de madrugada.', 0, 'p2_erro');

  -- F1.2.E Node: p2_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_speedtest_facil', 'p2_erro', 'Eu já medi de madrugada e deu exatamente a mesma coisa, 80 Mega! A Sebratel está limitando a minha linha!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_facil' AND step_key = 'p2_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_facil' AND step_key = 'p2_erro'), 'Peço desculpas, não limitamos a velocidade. O resultado de 80 Mega indica limite físico da rede 2.4GHz. Você visualiza a rede com final "5G" nas configurações de Wi-Fi do seu celular?', 1, 'p2'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_facil' AND step_key = 'p2_erro'), 'Se acha que limitamos, cancele o contrato. Tchau.', 0, 'END');

  -- F1.3 Node: p2
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_speedtest_facil', 'p2', 'Sim, aparece a rede "Sebratel 5G". Mas me disseram que a 5G tem o alcance menor, por isso eu sempre conecto na normal.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_facil' AND step_key = 'p2');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_facil' AND step_key = 'p2'), 'Correto, Marcos! A rede 5G tem menor alcance, mas oferece velocidades altíssimas de até 600-800 Mega. Já a rede 2.4G alcança mais longe, mas é limitada a cerca de 80-100 Mega devido ao processamento dos pacotes nessa frequência. Por favor, conecte-se na rede "Sebratel 5G" e vamos testar novamente?', 1, 'p3'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_facil' AND step_key = 'p2'), 'Se você prefere alcance, então se contente com 80 Mega e não reclame.', 0, 'p3_erro');

  -- F1.3.E Node: p3_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_speedtest_facil', 'p3_erro', 'Eu quero a velocidade de 1000 Mega que eu contratei! Não vou me contentar com 80 Mega!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_facil' AND step_key = 'p3_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_facil' AND step_key = 'p3_erro'), 'Peço desculpas. Vamos tentar obter o máximo de velocidade possível. Por favor, conecte na rede Wi-Fi "Sebratel 5G" para testarmos. Tudo bem?', 1, 'p3'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_facil' AND step_key = 'p3_erro'), 'Então reclame com a Anatel. Encerrando.', 0, 'END');

  -- F1.4 Node: p3
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_speedtest_facil', 'p3', 'Mudei para a rede "Sebratel 5G" aqui no meu celular. Refiz o teste de velocidade no site... Deu 450 Mega de download! Melhorou muito, mas ainda não é os 1000 Mega que eu contratei!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_facil' AND step_key = 'p3');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_facil' AND step_key = 'p3'), 'Ótimo resultado! Chegamos a 450 Mega no Wi-Fi. Gostaria de explicar que smartphones possuem limitações de processamento de hardware que impedem que o processador do celular decodifique mais do que 400-500 Mega de tráfego de dados por segundo via ondas sem fio. A velocidade de 1000 Mega (1 GB) é garantida na fiação física direto no roteador. Ficou clara essa diferença de processamento?', 1, 'p4'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_facil' AND step_key = 'p3'), 'Se deu 450 Mega no celular já está ótimo. Aparelho nenhum de Wi-Fi passa disso.', 0, 'p4_erro');

  -- F1.4.E Node: p4_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_speedtest_facil', 'p4_erro', 'Claro que passa! Meu vizinho disse que no Wi-Fi dele dá 900 Mega no iPhone 15 Pro Max dele!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_facil' AND step_key = 'p4_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_facil' AND step_key = 'p4_erro'), 'Correto, Marcos. Aparelhos mais novos com Wi-Fi 6 ou superior e processadores avançados conseguem processar mais dados. Em modelos intermediários, a placa de Wi-Fi e o processamento limitam a cerca de 450 Mega. A velocidade de 1 GB da Sebratel está chegando perfeita no roteador. Entende?', 1, 'p4'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_facil' AND step_key = 'p4_erro'), 'O iPhone dele custa 10 mil reais, compre um igual ou não reclame. Tchau.', 0, 'END');

  -- F1.5 Node: p4
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_speedtest_facil', 'p4', 'Ah, entendi! O processador do meu celular intermediário de fato é mais simples e não consegue aguentar o processamento de 1 GB de dados voando pelo ar. E para eu receber os 1000 Mega completos no meu computador, eu preciso de cabo?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_facil' AND step_key = 'p4');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_facil' AND step_key = 'p4'), 'Isso mesmo, Marcos! Para obter os 1000 Mega contratados da Sebratel no computador, você deve conectá-lo via cabo de rede RJ45 (Cat5e ou Cat6) na porta de rede Gigabit Ethernet (10/100/1000 Mbps) do PC. Isso elimina a perda e o gargalo de processamento do Wi-Fi. Posso ajudar em algo mais?', 1, 'p5'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_facil' AND step_key = 'p4'), 'Sim, precisa de cabo. Tchau.', 0, 'p5_erro');

  -- F1.5.E Node: p5_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_speedtest_facil', 'p5_erro', 'Ué, mas qual tipo de cabo? Tem diferença de cabo também?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_facil' AND step_key = 'p5_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_facil' AND step_key = 'p5_erro'), 'Sim, Marcos. O cabo deve ser de categoria Cat5e ou Cat6 com 8 vias. Cabos antigos de 4 vias limitam a velocidade a 100 Mega. Tudo bem?', 1, 'p5'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_facil' AND step_key = 'p5_erro'), 'Qualquer cabo serve. Tchau.', 0, 'END');

  -- F1.6 Node: p5
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_speedtest_facil', 'p5', 'Ficou super claro! Eu tenho um cabo Cat6 aqui que veio com o computador. Vou usar ele no meu PC para aproveitar os 1000 Mega. Muito obrigado pela explicação didática e pela paciência!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_facil' AND step_key = 'p5');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_facil' AND step_key = 'p5'), 'Por nada, Marcos! Ficamos felizes em esclarecer os limites do Wi-Fi e ajudar você a desfrutar da velocidade máxima da sua Sebratel de 1 GB. Tenha uma excelente noite e ótima navegação!', 1, 'END'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_facil' AND step_key = 'p5'), 'Tchau.', 0, 'END');


  -- ====================================================================
  -- SCENARIO 2: sebratel_speedtest_medio (Médio: 10 decisões)
  -- ====================================================================
  
  -- M2.1 Node: start
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_speedtest_medio', 'start', 'Bom dia. Contratei o plano de internet de 1 GB (1000 Mega) da Sebratel, mas fazendo o teste de velocidade no cabo de rede no meu computador, ele fica travado em exatamente 95 a 100 Mega! Não passa disso de jeito nenhum!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_medio' AND step_key = 'start');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_medio' AND step_key = 'start'), 'Olá, Sandra! Sou o suporte técnico da Sebratel e vou te auxiliar com esse diagnóstico. Quando o teste fica travado em exatamente 100 Mega via cabo, indica uma limitação física de placa de rede ou cabo de rede Fast Ethernet (10/100 Mbps). Vamos checar as especificações do seu cabo?', 1, 'p1'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_medio' AND step_key = 'start'), 'Olá. Se dá 100 Mega, o seu contrato deve ter sido ativado errado. Vou abrir chamado de correção comercial.', 0, 'p1_erro');

  -- M2.1.E Node: p1_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_speedtest_medio', 'p1_erro', 'Comercial errado? Mas na minha fatura que recebi hoje está cobrando o plano de 1 GB de forma correta! Vocês estão me cobrando 1 GB e entregando 100 Mega!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_medio' AND step_key = 'p1_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_medio' AND step_key = 'p1_erro'), 'Peço desculpas pela confusão. O contrato está ativo em 1 GB. A trava em 100 Mega indica limitação física da placa de rede ou fiação do computador. Vamos verificar o cabo de rede utilizado?', 1, 'p1'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_medio' AND step_key = 'p1_erro'), 'Se está cobrando 1 GB, aguarde a correção comercial em 5 dias úteis. Tchau.', 0, 'END');

  -- M2.2 Node: p1
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_speedtest_medio', 'p1', 'Verificar o cabo? É um cabo cinza de rede normal que eu já usava na minha operadora antiga e dava os mesmos 100 Mega. Ele está conectado na porta LAN do roteador Sebratel.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_medio' AND step_key = 'p1');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_medio' AND step_key = 'p1'), 'Certo, Sandra. Para trafegarmos acima de 100 Mega e atingirmos a velocidade de 1000 Mega (1 GB) Sebratel, o cabo de rede precisa obrigatoriamente ter 8 vias (fios coloridos) internas, sendo de categoria Cat5e ou Cat6. Você consegue olhar a ponta transparente do conector do cabo e contar se há 4 ou 8 vias metálicas coloridas?', 1, 'p2'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_medio' AND step_key = 'p1'), 'Se usava na outra operadora, o cabo está ótimo. O problema deve ser no roteador Sebratel.', 0, 'p2_erro');

  -- M2.2.E Node: p2_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_speedtest_medio', 'p2_erro', 'Eu sabia! Esse roteador de vocês é fraco. Quero que mandem trocar o equipamento por um melhor!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_medio' AND step_key = 'p2_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_medio' AND step_key = 'p2_erro'), 'Peço desculpas. O roteador Sebratel possui portas Gigabit Ethernet de 1000 Mbps. Mas se o cabo de rede for antigo, a porta negociará apenas a 100 Mbps. Pode verificar se o cabo possui 4 ou 8 vias coloridas no conector?', 1, 'p2'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_medio' AND step_key = 'p2_erro'), 'Se não confia no roteador, compre um por conta. Encerrando.', 0, 'END');

  -- M2.3 Node: p2
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_speedtest_medio', 'p2', 'Fui olhar a pontinha transparente contra a luz... Tem apenas 4 fios coloridos lá dentro! Verde, verde claro, laranja e laranja claro. Faltam fios ali?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_medio' AND step_key = 'p2');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_medio' AND step_key = 'p2'), 'Sim, Sandra! Cabos com apenas 4 fios (vias) são cabos de padrão Fast Ethernet (Cat5 antigo). Eles são limitados a negociar fisicamente a velocidade máxima de 100 Mega. Para trafegarmos os 1000 Mega da Sebratel, precisamos de um cabo com 8 fios (8 vias) coloridos. Você tem outro cabo de rede guardado em casa?', 1, 'p3'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_medio' AND step_key = 'p2'), 'Sim, faltam fios. A culpa é do seu cabo barato. Compre outro na loja.', 0, 'p3_erro');

  -- M2.3.E Node: p3_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_speedtest_medio', 'p3_erro', 'Eu não sabia disso! A Sebratel deveria ter fornecido o cabo adequado na instalação!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_medio' AND step_key = 'p3_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_medio' AND step_key = 'p3_erro'), 'Peço desculpas. De fato, o técnico deixa um cabo homologado na instalação. Você possui o cabo amarelo ou azul que veio na caixa do roteador da Sebratel?', 1, 'p3'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_medio' AND step_key = 'p3_erro'), 'Não fornecemos cabo para computadores particulares dos clientes. Tchau.', 0, 'END');

  -- M2.4 Node: p3
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_speedtest_medio', 'p3', 'Achei um cabo amarelo que veio na caixinha do roteador da Sebratel. Fui ver o conector e ele tem sim 8 vias coloridas lá dentro! Está escrito Cat5e nele. Posso conectar esse?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_medio' AND step_key = 'p3');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_medio' AND step_key = 'p3'), 'Sim, Sandra! Cabos Cat5e com 8 vias suportam tráfego de até 1000 Mega (Gigabit). Por favor, substitua o cabo antigo por esse amarelo e conecte-o no computador. Vamos ver se a conexão altera o status?', 1, 'p4'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_medio' AND step_key = 'p3'), 'Conecte aí e teste a velocidade no mesmo site. Tchau.', 0, 'p4_erro');

  -- M2.4.E Node: p4_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_speedtest_medio', 'p4_erro', 'Eu conectei o cabo amarelo, mas a internet no computador parou de funcionar completamente! Não abre nenhuma página!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_medio' AND step_key = 'p4_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_medio' AND step_key = 'p4_erro'), 'Peço desculpas. Desconecte e conecte novamente o cabo amarelo garantindo que ele faça o "click" de encaixe perfeito nas duas pontas. Pode verificar?', 1, 'p4'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_medio' AND step_key = 'p4_erro'), 'Se não funciona, o cabo novo veio com defeito de fábrica. Compre outro. Tchau.', 0, 'END');

  -- M2.5 Node: p4
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_speedtest_medio', 'p4', 'Substituí o cabo pelo amarelo e encaixei bem. A internet voltou instantaneamente no computador. Porém, refiz o teste de velocidade e continua dando exatamente 100 Mega! Não subiu!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_medio' AND step_key = 'p4');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_medio' AND step_key = 'p4'), 'Compreendo, Sandra. Como o cabo de 8 vias já está conectado, precisamos verificar as especificações da placa de rede do seu computador. Ela pode estar configurada/limitada a 100 Mbps nas opções do Windows. Vamos abrir o status da placa de rede?', 1, 'p5'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_medio' AND step_key = 'p4'), 'Se o cabo é de 8 vias e não passou de 100 Mega, seu computador é velho e não presta para 1000 Mega.', 0, 'p5_erro');

  -- M2.5.E Node: p5_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_speedtest_medio', 'p5_erro', 'Meu computador não é velho! Comprei faz um ano para trabalhar de home office! Exijo que mandem o suporte técnico para arrumar!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_medio' AND step_key = 'p5_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_medio' AND step_key = 'p5_erro'), 'Peço desculpas pela colocação inadequada. Sendo um computador recente, a placa de rede de fato suporta 1000 Mega. Vamos abrir as conexões de rede do Windows para ver a velocidade de link negociada?', 1, 'p5'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_medio' AND step_key = 'p5_erro'), 'Se acha que o técnico vai resolver computador particular, agendo cobrando R$ 90,00. Deseja?', 0, 'END');

  -- M2.6 Node: p5
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_speedtest_medio', 'p5', 'Sim, uso o Windows 11. Como eu faço para ver essa velocidade da placa de rede?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_medio' AND step_key = 'p5');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_medio' AND step_key = 'p5'), 'Aperte a tecla Windows + R, digite `ncpa.cpl` e aperte Enter. Isso abrirá a tela de Conexões de Rede. Em seguida, dê dois cliques na conexão chamada "Ethernet" e me informe qual o valor do campo "Velocidade" (ou Link Speed).', 1, 'p6'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_medio' AND step_key = 'p5'), 'Clique com o botão direito no ícone da internet, vá em Propriedades e procure a velocidade de link.', 0, 'p6_erro');

  -- M2.6.E Node: p6_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_speedtest_medio', 'p6_erro', 'Cliquei com o botão direito mas não aparece essa opção de Propriedades de rede aqui no Windows 11. Onde fica?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_medio' AND step_key = 'p6_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_medio' AND step_key = 'p6_erro'), 'Desculpe-me. Pressione a tecla Windows + R, digite `ncpa.cpl` e dê Enter. Dê duplo clique no ícone "Ethernet". Qual velocidade aparece descrita lá?', 1, 'p6'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_medio' AND step_key = 'p6_erro'), 'Se não encontrou, então não consigo ajudar remotamente. Tchau.', 0, 'END');

  -- M2.7 Node: p6
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_speedtest_medio', 'p6', 'Abri o painel. No status da conexão Ethernet está escrito: "Velocidade: 100,0 Mbps". O que significa?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_medio' AND step_key = 'p6');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_medio' AND step_key = 'p6'), 'Isso confirma que o Windows negociou a conexão física com o roteador a apenas 100 Mbps. Vamos forçar a negociação a 1.0 Gbps (1000 Mbps): na mesma tela, clique em "Propriedades" > "Configurar" > vá na aba "Avançado", selecione a opção "Velocidade e Duplex" (Speed & Duplex) e mude o valor de "Negociação Automática" para "1.0 Gbps Full Duplex". Salve em seguida.', 1, 'p7'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_medio' AND step_key = 'p6'), 'Significa que sua velocidade está travada de propósito no Windows. Não há conserto lógico.', 0, 'p7_erro');

  -- M2.7.E Node: p7_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_speedtest_medio', 'p7_erro', 'Como não há conserto? Minha placa de rede é Gigabit! Tem que ter alguma opção de forçar no sistema!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_medio' AND step_key = 'p7_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_medio' AND step_key = 'p7_erro'), 'Peço desculpas. Sim, vamos forçar: clique em Propriedades > Configurar > Avançado > Velocidade e Duplex e mude para "1.0 Gbps Full Duplex" e salve. Consegue fazer?', 1, 'p7'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_medio' AND step_key = 'p7_erro'), 'Se acha que há conserto, procure na internet. Tchau.', 0, 'END');

  -- M2.8 Node: p7
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_speedtest_medio', 'p7', 'Cliquei nas propriedades avançadas, achei "Velocidade e Duplex" mas a maior velocidade disponível na lista é "100 Mbps Full Duplex". Não aparece a opção de "1.0 Gbps" para selecionar. O que está acontecendo?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_medio' AND step_key = 'p7');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_medio' AND step_key = 'p7'), 'Sandra, se não aparece a opção de 1.0 Gbps (1000 Mbps) na lista, significa que a placa física de rede integrada do seu computador é de padrão antigo Fast Ethernet (limitada a 100 Mega de fábrica). Computadores mais econômicos ou notebooks sem porta de rede integrada usando adaptadores USB-Ethernet simples costumam ter essa limitação de hardware. A velocidade de 1 GB está chegando perfeita no roteador Sebratel, mas a placa do computador gargala no limite dela. Ficou claro?', 1, 'p8'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_medio' AND step_key = 'p7'), 'Ah, se não tem Gigabit na lista, jogue seu PC no lixo e compre outro.', 0, 'p8_erro');

  -- M2.8.E Node: p8_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_speedtest_medio', 'p8_erro', 'Que falta de respeito profissional! Meu computador é ótimo!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_medio' AND step_key = 'p8_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_medio' AND step_key = 'p8_erro'), 'Peço desculpas pela grosseria. O computador de fato pode ser rápido, mas a entrada de rede dele possui limite físico de 100 Mbps de fábrica. Ficou clara a explicação?', 1, 'p8'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_medio' AND step_key = 'p8_erro'), 'Apenas disse a realidade de hardware. Tchau.', 0, 'END');

  -- M2.9 Node: p8
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_speedtest_medio', 'p8', 'Entendi. O meu notebook é daqueles bem fininhos e estou usando um adaptador USB na entrada dele para ligar o cabo. O adaptador deve ser limitado a 100 Mega mesmo. Há alguma forma de contornar isso?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_medio' AND step_key = 'p8');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_medio' AND step_key = 'p8'), 'Sim! Você pode adquirir um adaptador USB 3.0 para RJ45 que seja padrão "Gigabit Ethernet 10/100/1000 Mbps". Eles custam pouco no mercado e permitem que notebooks ultrafinos trafeguem acima de 100 Mega usando o cabo amarelo de 8 vias da Sebratel. Além disso, se o seu notebook tiver Wi-Fi 5G, você obterá mais velocidade usando a rede Wi-Fi de 5GHz sem adaptadores. Tudo bem?', 1, 'p9'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_medio' AND step_key = 'p8'), 'Não há como contornar. Fique nos 100 Mega e pare de reclamar.', 0, 'p9_erro');

  -- M2.9.E Node: p9_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_speedtest_medio', 'p9_erro', 'Eu quero usar a velocidade de 1000 Mega que estou pagando no meu computador de trabalho!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_medio' AND step_key = 'p9_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_medio' AND step_key = 'p9_erro'), 'Peço desculpas. A melhor solução é comprar um adaptador Gigabit USB 3.0 para RJ45 ou testar no Wi-Fi 5G se seu notebook for compatível. Ficou claro?', 1, 'p9'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_medio' AND step_key = 'p9_erro'), 'Se não aceita comprar o adaptador correto, reclame na Anatel. Tchau.', 0, 'END');

  -- M2.10 Node: p9
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_speedtest_medio', 'p9', 'Conectei meu notebook no Wi-Fi "Sebratel 5G" e desliguei o adaptador. Fiz o teste e deu 450 Mega! Maravilhoso! Já é muito melhor que 100 Mega. Vou comprar o adaptador Gigabit USB 3.0 para chegar nos 1000 Mega no cabo.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_medio' AND step_key = 'p9');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_medio' AND step_key = 'p9'), 'Excelente escolha, Sandra! O Wi-Fi 5G deu um salto enorme e o adaptador resolverá de vez o limite do cabo. Ficamos muito satisfeitos em isolar e resolver essa medição. Posso ajudar com mais alguma questão técnica?', 1, 'p10'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_medio' AND step_key = 'p9'), 'De nada. Tchau.', 0, 'p10_erro');

  -- M2.10.E Node: p10_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_speedtest_medio', 'p10_erro', 'Vocês não finalizam o chamado oficialmente com protocolo?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_medio' AND step_key = 'p10_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_medio' AND step_key = 'p10_erro'), 'Peço desculpas. Gostaria de saber se posso ajudar em algo mais antes de gerar o protocolo final de encerramento?', 1, 'p10'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_medio' AND step_key = 'p10_erro'), 'Não geramos protocolo. Tchau.', 0, 'END');

  -- M2.11 Node: p10
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_speedtest_medio', 'p10', 'Só isso mesmo! Obrigada pelo atendimento super completo, aprendi muito sobre cabo de 4 vias!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_medio' AND step_key = 'p10');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_medio' AND step_key = 'p10'), 'É um prazer esclarecer, Sandra! A Sebratel agradece seu contato e confiança. Tenha um excelente dia de trabalho e ótima navegação!', 1, 'END'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_medio' AND step_key = 'p10'), 'Tchau.', 0, 'END');


  -- ====================================================================
  -- SCENARIO 3: sebratel_speedtest_dificil (Difícil: 16 decisões)
  -- ====================================================================
  
  -- D3.1 Node: start
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_speedtest_dificil', 'start', 'Boa noite. Estou tendo problemas sérios com a Sebratel. Contratei o plano de 1 GB (1000 Mega), mas faço o teste de velocidade no meu computador e só bate 350 a 400 Mega. Vocês estão praticando fracionamento de link! Quero a visita de um técnico e desconto na fatura agora!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'start');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'start'), 'Olá, Carlos! Sou da equipe de suporte avançado da Sebratel. Compreendo sua preocupação com a entrega de banda e lamento pela frustração. A Sebratel não realiza qualquer limite ou fracionamento de tráfego. Para darmos início à triagem, o teste foi realizado no cabo de rede ou via Wi-Fi?', 1, 'p1'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'start'), 'Olá. Se bate 400 Mega está ótimo para qualquer residência. Não fazemos desconto.', 0, 'p1_erro');

  -- D3.1.E Node: p1_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_speedtest_dificil', 'p1_erro', 'Ótimo para quem? Eu contratei e pago por 1000 Mega, não por 400! Isso é propaganda enganosa e vou abrir chamado no Procon!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p1_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p1_erro'), 'Peço sinceras desculpas pela resposta anterior, Carlos. Queremos sim garantir a entrega de 1 GB. Vamos realizar a triagem. O computador do teste está conectado via cabo de rede Cat5e/Cat6 direto no roteador?', 1, 'p1'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p1_erro'), 'Se quer abrir Procon, encerro o chat por aqui. Tchau.', 0, 'END');

  -- D3.2 Node: p1
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_speedtest_dificil', 'p1', 'Fiz o teste no meu notebook Gamer conectado por cabo de rede Cat6 com 8 vias direto no roteador da Sebratel. A placa é Gigabit 1000 Mbps e o link negociou a 1.0 Gbps certinho no Windows.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p1');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p1'), 'Excelente! Fiação Cat6 8 vias e placa de rede Gigabit negociando a 1.0 Gbps no Windows descartam qualquer limitação física simples. Durante a execução do teste de velocidade de 1 GB no navegador (Google Chrome/Edge), você notou se o consumo de Processamento (CPU) do seu computador chegou a 100% no Gerenciador de Tarefas?', 1, 'p2'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p1'), 'Se o link deu 1.0 Gbps e bate 400 Mega, o servidor de testes da Anatel está congestionado. Não é culpa nossa.', 0, 'p2_erro');

  -- D3.2.E Node: p2_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_speedtest_dificil', 'p2_erro', 'Eu já mudei de servidor no site do Speedtest várias vezes e todos travam perto de 400 Mega! Pare de colocar a culpa nos outros!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p2_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p2_erro'), 'Peço desculpas. Vamos analisar o processador. Em conexões de 1000 Mega, o teste via navegador consome muita CPU. Consegue verificar o uso de CPU durante a medição?', 1, 'p2'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p2_erro'), 'Se deu igual em todos os servidores, então sua fiação interna deve estar quebrada. Tchau.', 0, 'END');

  -- D3.3 Node: p2
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_speedtest_dificil', 'p2', 'Uso de CPU? Fui medir de novo com a aba de desempenho do Gerenciador de Tarefas aberta... E vi que assim que clico em "Iniciar" no teste, a CPU bate 100% de uso na mesma hora no navegador! Por que isso acontece?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p2');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p2'), 'Excelente observação, Carlos! Isso isola completamente a falha: trata-se de um gargalo de processamento local do navegador. Em conexões de altíssima velocidade (1 GB / 1000 Mega), o navegador precisa descriptografar e gerenciar milhões de pacotes por segundo via JavaScript em tempo real. Se a CPU do notebook atingir 100%, o processamento do navegador limita a velocidade de download de forma lógica na medição. Para obtermos o valor real da rede sem o gargalo do navegador, você poderia testar pelo aplicativo nativo do Speedtest para Windows ou macOS?', 1, 'p3'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p2'), 'Isso significa que seu processador Gamer é fraco. Compre um computador melhor.', 0, 'p3_erro');

  -- D3.3.E Node: p3_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_speedtest_dificil', 'p3_erro', 'Processador fraco? É um Intel Core i7 recente! Vocês estão inventando desculpas técnicas para não me entregar a velocidade contratada!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p3_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p3_erro'), 'Peço desculpas. O Core i7 é sim excelente, contudo os navegadores possuem limites de execução de threads JavaScript que causam gargalos. Para provarmos o sinal físico livre desse gargalo, recomenda-se usar o aplicativo nativo da Speedtest Desktop. Consegue instalar para testarmos?', 1, 'p3'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p3_erro'), 'Se não acredita nas limitações do navegador, encerro aqui. Tchau.', 0, 'END');

  -- D3.4 Node: p3
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_speedtest_dificil', 'p3', 'Instalei o aplicativo oficial Speedtest pela Windows Store como você sugeriu. Executei a medição por ele... Deu 970 Mega de download e 500 Mega de upload! E a CPU ficou estável em apenas 20% no gerenciador! A internet de 1 GB realmente está batendo!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p3');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p3'), 'Que resultado fantástico, Carlos! O aplicativo oficial roda diretamente em linguagem de máquina nativa, evitando o gargalo do navegador e comprovando que a fibra da Sebratel está entregando 970 Mega (próximo ao limite máximo teórico Gigabit de 1000 Mega devido ao cabeçalho TCP/IP). Ficou claro como o processamento do aparelho afeta o teste?', 1, 'p4'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p3'), 'Viu? Falei que a internet estava normal e você me acusou de fracionamento à toa.', 0, 'p4_erro');

  -- D3.4.E Node: p4_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_speedtest_dificil', 'p4_erro', 'Eu acusei porque no navegador continuava dando 400 Mega e nenhum suporte anterior me explicou sobre essa limitação de CPU!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p4_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p4_erro'), 'Peço desculpas pela falta de informação anterior, Carlos. O importante é que desmistificamos e provamos a qualidade da sua rede de 1 GB. Ficou alguma dúvida sobre o processamento das placas?', 1, 'p4'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p4_erro'), 'Se já resolveu, vou fechar o chamado. Tchau.', 0, 'END');

  -- D3.5 Node: p4
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_speedtest_dificil', 'p4', 'Ficou bem esclarecido sim. Mas me diga, no Wi-Fi da minha casa, o meu smartphone topo de linha dá apenas 400 a 450 Mega. Eu gostaria de agendar uma visita para o técnico verificar a fiação física externa e a posição do roteador para ver se tem como bater 1 GB no Wi-Fi.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p4');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p4'), 'Compreendo, Carlos. Podemos agendar sim a visita técnica. No entanto, é importante informar que, caso nosso técnico certifique que a velocidade de 1000 Mega está chegando perfeitamente no roteador Sebratel e que o Wi-Fi está operando nas frequências normais, haverá a cobrança de uma taxa de Visita Técnica Improdutiva de R$ 90,00 na fatura. Queremos evitar essa taxa desnecessária para você. Gostaria de agendar mesmo assim?', 1, 'p5'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p4'), 'Não mandamos técnico para analisar sinal Wi-Fi. Compre um roteador de Wi-Fi 6 por conta.', 0, 'p5_erro');

  -- D3.5.E Node: p5_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_speedtest_dificil', 'p5_erro', 'Como não mandam? Eu pago o plano mais caro de 1 GB e exijo suporte presencial para vistoriar a fiação!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p5_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p5_erro'), 'Peço desculpas. Nós enviamos sim. Apenas alertei sobre a taxa improdutiva se o roteador estiver normal. Deseja realizar o agendamento técnico?', 1, 'p5'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p5_erro'), 'Não enviamos e pronto. Encerrando o chat.', 0, 'END');

  -- D3.6 Node: p5
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_speedtest_dificil', 'p5', 'Eu entendo a questão da taxa. Quero agendar sim, pois mudei o roteador de tomada recentemente e a fibra externa que vem do poste parece meio esticada na entrada da casa. Gostaria de garantir que a fiação física está segura. Tem vaga para amanhã?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p5');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p5'), 'Compreendi, Carlos. A fibra esticada na entrada da residência é de fato um motivo válido e seguro para vistoria técnica física preventiva e gratuita. Consegui uma vaga para amanhã no período da manhã. Fica bom para você receber o técnico?', 1, 'p6'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p5'), 'Temos vaga apenas para daqui a 15 dias. Aguarde.', 0, 'p6_erro');

  -- D3.6.E Node: p6_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_speedtest_dificil', 'p6_erro', 'Daqui a 15 dias? Se a fibra arrebentar com o vento eu vou ficar sem trabalhar! Isso é falta de urgência!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p6_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p6_erro'), 'Peço desculpas. Remanejei nossa agenda interna e consegui encaixar a visita para amanhã de manhã. Fica melhor para você?', 1, 'p6'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p6_erro'), 'Não há outras vagas. Tchau.', 0, 'END');

  -- D3.7 Node: p6
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_speedtest_dificil', 'p6', 'Sim, amanhã de manhã fica ótimo. Vou pedir para minha esposa acompanhar o técnico.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p6');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p6'), 'Excelente. A janela de atendimento para amanhã de manhã é das 8h às 12h. O número de telefone cadastrado com final 8821 continua correto para contato da equipe técnica?', 1, 'p7'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p6'), 'Agendado. Fique em casa esperando o dia todo.', 0, 'p7_erro');

  -- D3.7.E Node: p7_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_speedtest_dificil', 'p7_erro', 'Eu preciso saber o período e o protocolo! Não vou ficar o dia todo plantado esperando sem confirmação!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p7_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p7_erro'), 'Peço desculpas. A visita está agendada especificamente para o período da manhã (8h às 12h) e confirmaremos o telefone de contato final 8821. Tudo bem?', 1, 'p7'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p7_erro'), 'Não temos protocolo nem horário definido. Tchau.', 0, 'END');

  -- D3.8 Node: p7
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_speedtest_dificil', 'p7', 'Sim, o celular com final 8821 continua correto. Qual o protocolo deste agendamento técnico?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p7');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p7'), 'O protocolo do seu chamado técnico é 98451-VT. Por favor, anote. Gostaria de lembrar que, como a equipe técnica irá vistoriar a integridade física da fibra esticada na entrada da residência, esse reparo é gratuito e sem qualquer taxa adicional de visita técnica improdutiva. Tudo bem?', 1, 'p8'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p7'), 'Não temos protocolo para chamados internos. Tchau.', 0, 'p8_erro');

  -- D3.8.E Node: p8_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_speedtest_dificil', 'p8_erro', 'Sem protocolo? E se o técnico não vier como vou reclamar com a gerência?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p8_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p8_erro'), 'Peço desculpas. O protocolo foi sim gerado e é o 98451-VT. Por favor, anote. Tudo certo?', 1, 'p8'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p8_erro'), 'Não temos gerência. Cancelando o chamado.', 0, 'END');

  -- D3.9 Node: p8
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_speedtest_dificil', 'p8', 'Anotado, 98451-VT. E o técnico costuma ligar antes de vir à residência para confirmar que está a caminho?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p8');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p8'), 'Sim, Carlos. O técnico ligará ou enviará mensagem via WhatsApp cerca de 20 minutos antes de chegar ao local para avisar. Posso te ajudar em mais algum ponto do suporte?', 1, 'p9'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p8'), 'Ele não entra em contato não. Só vai e se não tiver ninguém ele vai embora. Tchau.', 0, 'p9_erro');

  -- D3.9.E Node: p9_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_speedtest_dificil', 'p9_erro', 'Se ele for embora sem ligar eu vou ficar sem internet! Exijo que ele ligue antes!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p9_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p9_erro'), 'Desculpe-me. Sim, é padrão de nossa equipe técnica ligar cerca de 20 minutos antes de se deslocar para garantir que há alguém no local. Fique tranquilo.', 1, 'p9'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p9_erro'), 'Não temos como garantir. Tchau.', 0, 'END');

  -- D3.10 Node: p9
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_speedtest_dificil', 'p9', 'Perfeito. E se futuramente eu notar que o sinal do Wi-Fi está oscilando, além do gargalo de processamento do computador, o processamento do próprio roteador Sebratel pode sofrer gargalos se eu tiver muitos aparelhos conectados?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p9');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p9'), 'Sim, Carlos, pode ocorrer! O roteador Sebratel possui um processador Dual-Core excelente para uso residencial, mas se houver 30 a 40 dispositivos conectados simultaneamente realizando tráfego pesado (como downloads, streaming em 4K e backups de fotos), o processador do roteador pode sofrer sobrecarga de filas de conexões. Nesses casos, reiniciá-lo uma vez por semana limpa a tabela de conexões e resolve o gargalo. Ficou claro?', 1, 'p10'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p9'), 'Não, o roteador da operadora nunca sofre gargalos. Seus aparelhos que são ruins.', 0, 'p10_erro');

  -- D3.10.E Node: p10_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_speedtest_dificil', 'p10_erro', 'Meus aparelhos são ótimos! Você é muito ignorante em relação a hardware de consumidor!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p10_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p10_erro'), 'Peço desculpas. De fato, com muitos dispositivos ativos, qualquer roteador residencial pode sobrecarregar suas tabelas NAT temporariamente. O ideal é reiniciá-lo periodicamente. Ficou claro?', 1, 'p10'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p10_erro'), 'Se não gosta das minhas respostas, vou encerrar o chat agora. Tchau.', 0, 'END');

  -- D3.11 Node: p10
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_speedtest_dificil', 'p10', 'Sim, ficou muito claro! Vou programar um reinício semanal no roteador para garantir a melhor performance. Deixe-me perguntar: a velocidade de upload contratada no meu plano de 1 GB é quanto?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p10');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p10'), 'No seu plano de 1 GB da Sebratel, a velocidade de upload é de 500 Mega (50% de taxa de simetria), o que é ideal para backup em nuvem rápidos e videochamadas em alta definição. O seu teste no aplicativo registrou 500 Mega exatos, o que confirma a entrega total. Tudo bem?', 1, 'p11'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p10'), 'O upload é de 10 Mega apenas. Ninguém usa upload mesmo.', 0, 'p11_erro');

  -- D3.11.E Node: p11_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_speedtest_dificil', 'p11_erro', 'Apenas 10 Mega? Eu faço backups diários de vídeos pesados de 50 GB! Se fosse só 10 Mega seria inviável!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p11_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p11_erro'), 'Peço desculpas pelo equívoco. O plano correto de 1 GB entrega 500 Mega de upload para garantir a rapidez de seus backups. Seu teste de 500 Mega está correto. Tudo bem?', 1, 'p11'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p11_erro'), 'Se acha ruim 10 Mega, cancele a internet. Tchau.', 0, 'END');

  -- D3.12 Node: p11
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_speedtest_dificil', 'p11', 'Entendido! 500 Mega de upload é excelente mesmo. E sobre a velocidade no Wi-Fi do meu notebook de 400 Mega, ela pode subir se eu mudar a placa do meu note para Wi-Fi 6?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p11');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p11'), 'Sim, Carlos! Se o seu notebook for compatível e você atualizar a placa dele para Wi-Fi 6 (802.11ax), ele conseguirá se comunicar com taxas de transmissão de ar muito mais eficientes, conseguindo bater 700 a 800 Mega de velocidade de download sem fio se estiver próximo ao roteador. Vale super a pena a atualização de hardware. Ficou clara a dica?', 1, 'p12'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p11'), 'Não muda nada. Wi-Fi 6 é apenas golpe comercial.', 0, 'p12_erro');

  -- D3.12.E Node: p12_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_speedtest_dificil', 'p12_erro', 'Golpe comercial? Mas todos os portais de tecnologia dizem que o Wi-Fi 6 dobra as velocidades de ar!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p12_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p12_erro'), 'Peço desculpas. De fato, o Wi-Fi 6 é sim muito mais eficiente e dobra as taxas de modulação. A atualização trará benefícios reais. Posso te ajudar em mais algo?', 1, 'p12'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p12_erro'), 'Se quer gastar dinheiro com isso, gaste. Encerrando o chat.', 0, 'END');

  -- D3.13 Node: p12
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_speedtest_dificil', 'p12', 'Ficou bem esclarecido! Muito obrigado pelas dicas técnicas incríveis! Gostaria também de saber se meu plano de 1 GB tem alguma franquia de dados mensal que bloqueia a velocidade após consumir muito?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p12');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p12'), 'De forma alguma, Carlos! Os planos de banda larga de fibra óptica da Sebratel são totalmente ilimitados, sem qualquer franquia de consumo de dados ou limite de tráfego (traffic shaping). Você pode baixar quantos arquivos quiser na velocidade de 1000 Mega o mês inteiro. Tudo bem?', 1, 'p13'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p12'), 'Sim, se consumir mais de 100 GB no mês sua velocidade cai para 10 Mega.', 0, 'p13_erro');

  -- D3.13.E Node: p13_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_speedtest_dificil', 'p13_erro', 'Reduzir para 10 Mega? Isso é contra as regras da Anatel para banda larga fixa! Eu vou cancelar e denunciar!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p13_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p13_erro'), 'Peço desculpas pelo erro de informação. Nossos planos são sim 100% ilimitados e sem qualquer tipo de franquia ou redução. Tudo bem?', 1, 'p13'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p13_erro'), 'Denuncie se quiser, a regra é nossa. Tchau.', 0, 'END');

  -- D3.14 Node: p13
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_speedtest_dificil', 'p13', 'Excelente, que alívio saber disso! Fiquei super tranquilo agora. O suporte de vocês foi extremamente detalhista nas explicações físicas de rede.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p13');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p13'), 'Agradecemos imensamente o feedback, Carlos! Nosso objetivo na Sebratel é prestar o suporte mais transparente e completo. Deseja realizar mais alguma pergunta ou posso finalizar com o protocolo?', 1, 'p14'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p13'), 'De nada. Tchau.', 0, 'p14_erro');

  -- D3.14.E Node: p14_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_speedtest_dificil', 'p14_erro', 'Você vai encerrar sem nem me dar tchau oficialmente?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p14_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p14_erro'), 'Peço desculpas. Tenha uma excelente noite e uma ótima semana, Carlos. Posso ajudar em mais algum detalhe?', 1, 'p14'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p14_erro'), 'Tchau.', 0, 'END');

  -- D3.15 Node: p14
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_speedtest_dificil', 'p14', 'Não, só isso mesmo. Pode finalizar. Tenha uma boa noite!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p14');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p14'), 'Muito obrigado, Carlos! Tenha uma excelente noite, bom descanso e aproveite sua internet Sebratel de 1 GB! Atendimento finalizado.', 1, 'p15'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p14'), 'Boa noite. Tchau.', 0, 'p15_erro');

  -- D3.16 Node: p15
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_speedtest_dificil', 'p15', 'Tchau!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p15');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p15'), 'Atendimento encerrado com sucesso. Obrigado!', 1, 'END'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_speedtest_dificil' AND step_key = 'p15'), 'Tchau.', 0, 'END');

END $$;
