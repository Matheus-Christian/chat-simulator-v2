-- ====================================================================
-- SEED SCRIPT: SEBRATEL IPTV REMODELED SCENARIOS
-- ====================================================================

-- 1. Limpar cenários anteriores de IPTV para evitar duplicações/órfãos
DELETE FROM public.scenarios WHERE category_name = 'IPTV' OR id IN ('sebratel_iptv_facil', 'sebratel_iptv_medio', 'sebratel_iptv_dificil');

-- 2. Garantir que a categoria IPTV existe no contexto Sebratel
INSERT INTO public.categories (name, practices, steps, suggestions)
VALUES (
  'IPTV',
  ARRAY[
    'Acolher o cliente cordialmente e validar os serviços que estão funcionando',
    'Explicar que a internet Sebratel está saudável e isolar o IPTV como serviço de terceiro',
    'Conduzir testes físicos básicos (Wi-Fi vs Cabo de rede)',
    'Orientar reboot do roteador Sebratel por 30 segundos',
    'Sugerir testes avançados de DNS (mudar para o do Google 8.8.8.8)',
    'Alertar sobre taxa de visita improdutiva caso a conexão Sebratel esteja normal'
  ],
  ARRAY[
    'Saudação compreensiva e questionamento sobre outros aparelhos',
    'Verificação de parâmetros de rede e testes de velocidade',
    'Orientação de reinicialização elétrica do roteador',
    'Configuração manual de DNS alternativo (8.8.8.8)',
    'Oferecimento de visita técnica quando o cliente insiste nos travamentos'
  ],
  ARRAY[
    'Validar se Netflix ou YouTube funcionam normais',
    'Recomendar alteração de rede Wi-Fi para cabo RJ45',
    'Configurar DNS estático 8.8.8.8 no receptor',
    'Agendar visita técnica com aviso de taxa'
  ]
) ON CONFLICT (name) DO UPDATE SET 
  practices = EXCLUDED.practices,
  steps = EXCLUDED.steps,
  suggestions = EXCLUDED.suggestions;

-- 3. Inserir os 3 novos cenários (1 para cada nível)
INSERT INTO public.scenarios (id, category_name, title, client_name, client_avatar, nivel)
VALUES
  ('sebratel_iptv_facil', 'IPTV', 'IPTV Travando - Triagem Inicial', 'Marcos Silva', NULL, 1),
  ('sebratel_iptv_medio', 'IPTV', 'Erro de Conexão no Receptor', 'Ana Souza', NULL, 2),
  ('sebratel_iptv_dificil', 'IPTV', 'Travamento Noturno e Instabilidade', 'Roberto Mello', NULL, 3)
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
  -- SCENARIO 1: sebratel_iptv_facil (Fácil: Mínimo 5 decisões. Atual: 6 decisões)
  -- ====================================================================
  
  -- F1.1 Node: start
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_iptv_facil', 'start', 'Boa tarde, meu IPTV da Sebratel está travando muito hoje. Podem resolver?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_facil' AND step_key = 'start');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_facil' AND step_key = 'start'), 'Olá, Marcos! Sou o atendente da Sebratel. Lamento pelo ocorrido. Para começarmos, você saberia me dizer se a lentidão ocorre em outros aparelhos ou serviços, como YouTube ou Netflix?', 1, 'p1'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_facil' AND step_key = 'start'), 'Olá. A Sebratel só fornece internet, se o IPTV trava o problema é deles. Procure o suporte do IPTV.', 0, 'p1_erro');

  -- F1.1.E Node: p1_erro (Desvio de erro)
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_iptv_facil', 'p1_erro', 'Nossa, mas eu pago a internet de vocês justamente pra usar o IPTV! Que atendimento grosseiro.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_facil' AND step_key = 'p1_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_facil' AND step_key = 'p1_erro'), 'Peço desculpas pela forma como me expressei. Deixe-me ajudar a verificar sua conexão. O Wi-Fi está conectado?', 1, 'p1'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_facil' AND step_key = 'p1_erro'), 'Infelizmente é a realidade. Vou encerrar o atendimento se não houver outra dúvida.', 0, 'END');

  -- F1.2 Node: p1
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_iptv_facil', 'p1', 'Não, a Netflix na Smart TV e o YouTube no celular estão carregando normal e bem rápido. Só o aplicativo do IPTV fica rodando aquela bolinha de carregamento e travando.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_facil' AND step_key = 'p1');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_facil' AND step_key = 'p1'), 'Compreendo, Marcos. Isso indica que a sua conexão física com a Sebratel está excelente. Vamos fazer um teste de velocidade rápido no seu celular ou computador para confirmarmos os parâmetros?', 1, 'p2'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_facil' AND step_key = 'p1'), 'Certo, então o problema é 100% do seu IPTV. Entre em contato com eles porque nós não damos suporte a isso.', 0, 'p2_erro');

  -- F1.2.E Node: p2_erro (Desvio de erro)
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_iptv_facil', 'p2_erro', 'Mas eu não sei como falar com eles, comprei a lista na internet! Vocês não podem dar um reset na minha porta ou algo assim para ajudar?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_facil' AND step_key = 'p2_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_facil' AND step_key = 'p2_erro'), 'Podemos sim fazer um reset de sinal no seu roteador para atualizar a rota. Pode aguardar 2 minutos enquanto faço o procedimento?', 1, 'p3'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_facil' AND step_key = 'p2_erro'), 'Não temos acesso a servidores de terceiros. Recomendo pesquisar onde comprou. Vou encerrar.', 0, 'END');

  -- F1.3 Node: p2
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_iptv_facil', 'p2', 'Fiz o teste aqui perto do roteador e deu 450 Mega de download e 200 Mega de upload, com ping de 8ms. O que isso significa?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_facil' AND step_key = 'p2');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_facil' AND step_key = 'p2'), 'Significa que a sua internet Sebratel está funcionando em perfeita velocidade e com excelente tempo de resposta. O link de internet até a sua casa está 100% saudável. Vamos reiniciar o seu roteador da tomada por 30 segundos apenas para limpar o cache de rotas?', 1, 'p3'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_facil' AND step_key = 'p2'), 'Significa que a internet está ótima e você está gastando meu tempo à toa. O problema é seu IPTV mesmo.', 0, 'p3_erro');

  -- F1.3.E Node: p3_erro (Desvio de erro)
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_iptv_facil', 'p3_erro', 'Que absurdo! Eu sou cliente de vocês faz anos e sou tratado assim. Quero cancelar essa internet!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_facil' AND step_key = 'p3_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_facil' AND step_key = 'p3_erro'), 'Peço sinceras desculpas pelo tom. Por favor, me dê uma chance de te ajudar. Pode desligar o roteador da tomada e ligar de novo para testarmos?', 1, 'p3'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_facil' AND step_key = 'p3_erro'), 'Vou transferir para o setor de cancelamento então. Tenha um bom dia.', 0, 'END');

  -- F1.4 Node: p3
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_iptv_facil', 'p3', 'Pronto, tirei da tomada, esperei um pouco e liguei de novo. A internet já voltou nos celulares. Abri o IPTV aqui mas continuou travando a imagem após alguns segundos.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_facil' AND step_key = 'p3');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_facil' AND step_key = 'p3'), 'Certo, Marcos. Como a sua internet está normal nos demais aplicativos e o reboot não resolveu, o sinal está íntegro. Podemos agendar uma visita técnica para checar seus cabos físicos, ou você prefere verificar com o suporte do seu aplicativo de IPTV primeiro?', 1, 'p4'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_facil' AND step_key = 'p3'), 'Se continua ruim, o aparelho deve estar quebrado. Compre outro receptor.', 0, 'p4_erro');

  -- F1.4.E Node: p4_erro (Desvio de erro)
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_iptv_facil', 'p4_erro', 'O aparelho é novinho! Vocês não têm boa vontade nenhuma. Vou abrir uma reclamação na Anatel.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_facil' AND step_key = 'p4_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_facil' AND step_key = 'p4_erro'), 'Peço desculpas. Deseja que eu agende uma visita técnica para que o técnico verifique o sinal e os cabos pessoalmente?', 1, 'p4'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_facil' AND step_key = 'p4_erro'), 'Fique à vontade. Encerrando o atendimento.', 0, 'END');

  -- F1.5 Node: p4
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_iptv_facil', 'p4', 'Prefiro que venha um técnico aqui em casa dar uma olhada na fiação e ver se o sinal está chegando com força no cabo que vai para a TV.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_facil' AND step_key = 'p4');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_facil' AND step_key = 'p4'), 'Perfeito, Marcos. Vou agendar a visita técnica para você. Qual o melhor período para receber nosso técnico: manhã ou tarde?', 1, 'p5'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_facil' AND step_key = 'p4'), 'Não há necessidade de técnico se a internet está normal. Não vou agendar nada.', 0, 'END');

  -- F1.6 Node: p5
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_iptv_facil', 'p5', 'Pode ser no período da tarde, por favor.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_facil' AND step_key = 'p5');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_facil' AND step_key = 'p5'), 'Visita agendada com sucesso para amanhã à tarde! Lembre-se de que se o problema for no aplicativo do IPTV e a rede estiver normal, poderá haver taxa de visita. Posso ajudar em algo mais?', 1, 'END'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_facil' AND step_key = 'p5'), 'Agendado. Tchau.', 0, 'END');


  -- ====================================================================
  -- SCENARIO 2: sebratel_iptv_medio (Médio: Mínimo 10 decisões. Atual: 10 decisões)
  -- ====================================================================
  
  -- M2.1 Node: start
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_iptv_medio', 'start', 'Oi, a internet da Sebratel está horrível, meu aplicativo de IPTV não carrega nada e fica dando erro de conexão.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_medio' AND step_key = 'start');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_medio' AND step_key = 'start'), 'Olá, Ana! Sou o suporte da Sebratel. Lamento muito pelo inconveniente. Para iniciarmos o atendimento, você poderia me informar se esse erro de conexão ocorre apenas no IPTV ou se outros sites e aplicativos também estão sem funcionar?', 1, 'p1'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_medio' AND step_key = 'start'), 'Olá. Se está com erro de conexão, seu aparelho está sem internet. Reinicie seu roteador e tente novamente.', 0, 'p1_erro');

  -- M2.1.E Node: p1_erro (Desvio de erro)
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_iptv_medio', 'p1_erro', 'Eu já reiniciei três vezes e continua a mesma coisa! Vocês só mandam reiniciar.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_medio' AND step_key = 'p1_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_medio' AND step_key = 'p1_erro'), 'Entendo a sua frustração, Ana. Peço desculpas. Vamos verificar de forma mais detalhada. Outros aparelhos em casa acessam a internet normal?', 1, 'p1'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_medio' AND step_key = 'p1_erro'), 'Se reiniciar não resolveu, então chame um técnico particular. Vou encerrar.', 0, 'END');

  -- M2.2 Node: p1
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_iptv_medio', 'p1', 'O computador e o celular da minha filha estão funcionando perfeitamente, ela está até assistindo aula online agora. Mas a minha TV Box com IPTV diz que está sem conexão com o servidor.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_medio' AND step_key = 'p1');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_medio' AND step_key = 'p1'), 'Certo, Ana. Isso mostra que a sua internet Sebratel está ativa e distribuindo sinal normalmente. Vamos verificar se a TV Box está conectada na mesma rede Wi-Fi que os outros aparelhos?', 1, 'p2'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_medio' AND step_key = 'p1'), 'Ah, então a internet está ótima. O problema é a sua TV Box que é de qualidade ruim. Resolva com quem te vendeu.', 0, 'p2_erro');

  -- M2.2.E Node: p2_erro (Desvio de erro)
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_iptv_medio', 'p2_erro', 'Que falta de educação! Eu pago caro nessa internet para poder assistir minha TV e você me trata assim?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_medio' AND step_key = 'p2_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_medio' AND step_key = 'p2_erro'), 'Perdoe-me. Vamos verificar a conexão da TV Box. Ela está conectada no Wi-Fi ou no cabo?', 1, 'p2'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_medio' AND step_key = 'p2_erro'), 'Não sou obrigado a aguentar grosseria. Finalizando atendimento.', 0, 'END');

  -- M2.3 Node: p2
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_iptv_medio', 'p2', 'Sim, ela está conectada no Wi-Fi da sala. O sinal aparece com duas barrinhas ali na tela.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_medio' AND step_key = 'p2');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_medio' AND step_key = 'p2'), 'Entendido. Duas barrinhas de sinal podem indicar que a TV Box está recebendo um sinal fraco ou sofrendo interferência, o que afeta transmissões ao vivo. Você teria como testar conectando a TV Box via cabo de rede diretamente ao roteador, mesmo que temporariamente?', 1, 'p3'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_medio' AND step_key = 'p2'), 'Se tem sinal, deveria funcionar. Sua operadora de IPTV deve ter bloqueado seu usuário.', 0, 'p3_erro');

  -- M2.3.E Node: p3_erro (Desvio de erro)
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_iptv_medio', 'p3_erro', 'Bloqueado? Eu paguei a mensalidade ontem! Isso é desculpa de vocês para não resolver.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_medio' AND step_key = 'p3_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_medio' AND step_key = 'p3_erro'), 'Peço desculpas. Vamos fazer um teste conectando a TV Box diretamente com um cabo de rede para isolar o problema do Wi-Fi. É possível?', 1, 'p3'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_medio' AND step_key = 'p3_erro'), 'Não temos como interferir no sistema deles. Encerrando.', 0, 'END');

  -- M2.4 Node: p3
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_iptv_medio', 'p3', 'Conectei o cabo de rede RJ45 que veio com o roteador. Agora o sinal na TV Box mostra 100% conectado via cabo. Tentei abrir o aplicativo, mas o erro de conexão com o servidor do IPTV persiste.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_medio' AND step_key = 'p3');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_medio' AND step_key = 'p3'), 'Excelente teste, Ana! Agora descartamos qualquer problema de Wi-Fi. Antes de avançarmos, você consegue abrir o navegador de internet da TV Box e tentar acessar qualquer site (como o Google) para ver se ela navega normalmente?', 1, 'p3_navega'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_medio' AND step_key = 'p3'), 'Bom, se nem no cabo funciona, então a Sebratel não tem mais nada a fazer. Ligue para a operadora de IPTV.', 0, 'p4_erro');

  -- M2.4.E Node: p4_erro (Desvio de erro)
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_iptv_medio', 'p4_erro', 'Eu não sei como fazer isso! Vocês vendem a internet e eu fico sem assistir? Que péssimo serviço.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_medio' AND step_key = 'p4_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_medio' AND step_key = 'p4_erro'), 'Compreendo sua insatisfação, Ana. Posso te orientar passo a passo como mudar as configurações de DNS no seu aparelho de forma bem simples. Vamos tentar?', 1, 'p3_dns'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_medio' AND step_key = 'p4_erro'), 'O serviço contratado de internet está normal. Não fazemos suporte de aplicativos. Finalizando.', 0, 'END');

  -- M2.5 Node: p3_navega
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_iptv_medio', 'p3_navega', 'Abri o Google e pesquisei uma receita, carregou a página e as imagens na hora! Então a internet está funcionando na TV Box, só o IPTV que não conecta.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_medio' AND step_key = 'p3_navega');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_medio' AND step_key = 'p3_navega'), 'Perfeito! Isso confirma de forma absoluta que a internet da Sebratel está chegando com alta qualidade na sua TV Box. O problema está na rota entre a TV Box e o servidor do IPTV. Vamos tentar alterar o DNS do seu aparelho para o DNS público do Google (8.8.8.8)? Deseja que eu te guie?', 1, 'p3_dns'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_medio' AND step_key = 'p3_navega'), 'Se navega e o IPTV não abre, então o IPTV faliu. Procure outro aplicativo.', 0, 'p4_erro');

  -- M2.6 Node: p3_dns
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_iptv_medio', 'p3_dns', 'Quero sim, por favor me ajude a configurar esse DNS. O que devo clicar primeiro?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_medio' AND step_key = 'p3_dns');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_medio' AND step_key = 'p3_dns'), 'Com a TV Box ligada, acesse o menu de Configurações do sistema, vá em Rede (ou Ethernet), e depois clique em Configurações de IP.', 1, 'p4'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_medio' AND step_key = 'p3_dns'), 'É muito complicado de explicar por aqui. Melhor você chamar um técnico.', 0, 'p5_erro');

  -- M2.6.E Node: p5_erro (Desvio de erro)
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_iptv_medio', 'p5_erro', 'Mas eu não conheço nenhum técnico! Vocês me deixam na mão assim?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_medio' AND step_key = 'p5_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_medio' AND step_key = 'p5_erro'), 'Peço desculpas. Deixe-me guiar você. Entre no menu de configurações da TV Box e selecione a opção de Rede.', 1, 'p4'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_medio' AND step_key = 'p5_erro'), 'Infelizmente não posso fazer mais nada. Encerrando.', 0, 'END');

  -- M2.7 Node: p4
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_iptv_medio', 'p4', 'Achei as configurações de IP. Está marcado como DHCP e tem vários números cinzas embaixo. O que faço?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_medio' AND step_key = 'p4');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_medio' AND step_key = 'p4'), 'Altere de DHCP para Estático. O sistema preencherá as faixas locais. Depois desça até "DNS 1" e digite 8.8.8.8. Em seguida, salve.', 1, 'p5'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_medio' AND step_key = 'p4'), 'Apague todos os números e digite 8.8.8.8 em todos os campos.', 0, 'p5_erro');

  -- M2.8 Node: p5
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_iptv_medio', 'p5', 'Mudei para Estático, digitei 8.8.8.8 no DNS 1 e salvei. Abri o aplicativo de IPTV e... carregou! Todos os canais abriram e estão funcionando perfeitos! O que era isso?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_medio' AND step_key = 'p5');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_medio' AND step_key = 'p5'), 'Que ótima notícia, Ana! Fico muito contente! Esse erro ocorre porque o servidor DNS padrão da sua conexão local pode ter dificuldade em traduzir o endereço específico do servidor do seu IPTV. O DNS 8.8.8.8 do Google resolve essa rota de forma instantânea. Como os canais voltaram, podemos ajudar em algo mais?', 1, 'p6'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_medio' AND step_key = 'p5'), 'Era bloqueio de DNS. Pronto, funcionou, tchau.', 0, 'END');

  -- M2.9 Node: p6
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_iptv_medio', 'p6', 'Não, só isso mesmo. Mas e se voltar a falhar no futuro? Eu preciso ligar aqui de novo?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_medio' AND step_key = 'p6');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_medio' AND step_key = 'p6'), 'Se a configuração estática foi salva, ela deve permanecer ativa. Caso volte a ocorrer, o ideal é primeiro testar se outros serviços (como Netflix) funcionam. Se sim, basta revisar essa configuração de DNS ou reiniciar o roteador Sebratel por 30 segundos. Tudo bem?', 1, 'p7'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_medio' AND step_key = 'p6'), 'Se falhar chame o técnico. Tchau.', 0, 'END');

  -- M2.10 Node: p7
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_iptv_medio', 'p7', 'Tudo bem! Anotei as dicas. Vocês foram muito atenciosos. Posso avaliar o atendimento?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_medio' AND step_key = 'p7');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_medio' AND step_key = 'p7'), 'Com certeza, Ana! Sua avaliação é muito importante para nós. Vou encerrar o atendimento e enviar a pesquisa de satisfação. Desejo um ótimo divertimento com seu IPTV Sebratel!', 1, 'END'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_medio' AND step_key = 'p7'), 'Não precisa avaliar. Tchau.', 0, 'END');


  -- ====================================================================
  -- SCENARIO 3: sebratel_iptv_dificil (Difícil: Mínimo 15 decisões. Atual: 16 decisões)
  -- ====================================================================
  
  -- D3.1 Node: start
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_iptv_dificil', 'start', 'Boa noite, estou muito insatisfeito com a Sebratel. Meu IPTV vive travando à noite. Se não resolverem hoje, vou cancelar minha internet.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_dificil' AND step_key = 'start');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_dificil' AND step_key = 'start'), 'Olá, Roberto! Sou do suporte avançado da Sebratel. Lamento muito pela sua insatisfação e vou te ajudar a entender o que está ocorrendo. Para começarmos, esse travamento no IPTV ocorre em canais específicos ou em todos?', 1, 'p1'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_dificil' AND step_key = 'start'), 'Olá. A Sebratel não tem obrigação de fazer IPTV funcionar. Se quiser cancelar, te transfiro para o financeiro.', 0, 'p1_erro');

  -- D3.1.E Node: p1_erro (Desvio de erro)
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_iptv_dificil', 'p1_erro', 'Que absurdo! Pago em dia e recebo essa resposta? Quero falar com o supervisor do suporte agora!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_dificil' AND step_key = 'p1_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_dificil' AND step_key = 'p1_erro'), 'Peço sinceras desculpas pelo ocorrido, Roberto. Fui infeliz na resposta. Por favor, me dê a oportunidade de analisar sua conexão. O travamento ocorre em todos os canais?', 1, 'p1'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_dificil' AND step_key = 'p1_erro'), 'Infelizmente não há supervisores disponíveis. Encerrando.', 0, 'END');

  -- D3.2 Node: p1
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_iptv_dificil', 'p1', 'Trava em todos os canais, principalmente nos de esportes em Full HD e 4K. A imagem fica congelando a cada 10 segundos. O que vocês vão fazer?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_dificil' AND step_key = 'p1');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_dificil' AND step_key = 'p1'), 'Compreendo, Roberto. Canais em Full HD/4K exigem uma taxa de bits muito estável. Para investigarmos, o travamento ocorre também em outros aplicativos de vídeo pesados, como Netflix ou YouTube no mesmo horário?', 1, 'p2'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_dificil' AND step_key = 'p1'), 'Nossa internet é estável. O servidor do seu IPTV que deve ser pirata e não aguenta muitos usuários.', 0, 'p2_erro');

  -- D3.2.E Node: p2_erro (Desvio de erro)
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_iptv_dificil', 'p2_erro', 'Não é pirata, eu pago mensalidade! E a Netflix funciona normal. O problema só pode ser na velocidade que vocês me entregam.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_dificil' AND step_key = 'p2_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_dificil' AND step_key = 'p2_erro'), 'Entendo perfeitamente, Roberto. Para descartarmos problemas de velocidade, podemos realizar um teste oficial de banda larga agora?', 1, 'p3'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_dificil' AND step_key = 'p2_erro'), 'Se a Netflix funciona, a internet está boa. Não vou perder tempo com teste. Tchau.', 0, 'END');

  -- D3.3 Node: p2
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_iptv_dificil', 'p2', 'Não, a Netflix na TV carrega os filmes em 4K instantaneamente e o YouTube no celular roda perfeito. O problema é exclusivo no aplicativo do IPTV.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_dificil' AND step_key = 'p2');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_dificil' AND step_key = 'p2'), 'Excelente informação, Roberto. Isso comprova que a sua conexão Sebratel está recebendo e processando dados em alta definição com estabilidade. Vamos realizar um teste de velocidade (Speedtest) no celular ou computador para documentarmos a velocidade contratada?', 1, 'p3'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_dificil' AND step_key = 'p2'), 'Se a Netflix funciona e o IPTV não, a culpa é do IPTV. Fale com eles e não conosco.', 0, 'p3_erro');

  -- D3.3.E Node: p3_erro (Desvio de erro)
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_iptv_dificil', 'p3_erro', 'Mas eu pago vocês pela internet! Se a rota para o IPTV está ruim, a culpa é de vocês!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_dificil' AND step_key = 'p3_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_dificil' AND step_key = 'p3_erro'), 'Você tem razão em querer um tráfego de qualidade. Vamos fazer um teste de velocidade rápido para verificarmos os parâmetros da rota. Pode ser?', 1, 'p3'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_dificil' AND step_key = 'p3_erro'), 'Não temos controle sobre rotas externas. Encerrando.', 0, 'END');

  -- D3.4 Node: p3
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_iptv_dificil', 'p3', 'Fiz o teste aqui no computador e deu 520 Mega de download, 280 Mega de upload, com ping de 5ms e jitter de 1ms. E agora, o que dizem?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_dificil' AND step_key = 'p3');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_dificil' AND step_key = 'p3'), 'Excelente! Esses números são perfeitos e indicam que sua conexão Sebratel está impecável. Para prosseguirmos, o seu aparelho IPTV está conectado ao roteador via cabo de rede RJ45 ou pelo Wi-Fi?', 1, 'p4'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_dificil' AND step_key = 'p3'), 'Diz que a internet está perfeita e você está reclamando sem motivo. O problema é do IPTV.', 0, 'p4_erro');

  -- D3.4.E Node: p4_erro (Desvio de erro)
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_iptv_dificil', 'p4_erro', 'Como sem motivo? Eu não consigo assistir meu futebol! Que suporte horroroso.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_dificil' AND step_key = 'p4_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_dificil' AND step_key = 'p4_erro'), 'Peço desculpas. Vamos analisar a conexão física do aparelho. Ele está no Wi-Fi ou no cabo?', 1, 'p4'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_dificil' AND step_key = 'p4_erro'), 'Lamento. Finalizando.', 0, 'END');

  -- D3.5 Node: p4
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_iptv_dificil', 'p4', 'Ele está no Wi-Fi. O roteador fica no corredor, a uns 6 metros de distância do receptor na sala. O sinal aparece cheio.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_dificil' AND step_key = 'p4');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_dificil' AND step_key = 'p4'), 'Certo. Conexões Wi-Fi, mesmo com sinal cheio, podem sofrer com perda de pacotes devido a interferências locais (como paredes e outros aparelhos de 2.4GHz), o que causa congelamento em transmissões ao vivo de IPTV. Seria possível conectar o receptor via cabo de rede apenas para testar?', 1, 'p5'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_dificil' AND step_key = 'p4'), 'Wi-Fi a 6 metros é muito longe. Compre um repetidor ou mude o roteador de lugar.', 0, 'p5_erro');

  -- D3.5.E Node: p5_erro (Desvio de erro)
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_iptv_dificil', 'p5_erro', 'Eu não vou gastar dinheiro com repetidor nem mudar fiação! Vocês que se virem para resolver o sinal.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_dificil' AND step_key = 'p5_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_dificil' AND step_key = 'p5_erro'), 'Peço desculpas. Vamos tentar fazer um teste temporário usando um cabo de rede direto, se você tiver um em casa, para isolarmos a interferência.', 1, 'p5'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_dificil' AND step_key = 'p5_erro'), 'Se não quer ajudar no diagnóstico, não posso fazer nada. Tchau.', 0, 'END');

  -- D3.6 Node: p5
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_iptv_dificil', 'p5', 'Arrumei um cabo longo aqui e conectei. Agora o receptor está conectado via cabo de rede. Abri o jogo de futebol... mas ainda dá pequenas travadas de 2 segundos a cada minuto, embora tenha melhorado um pouco.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_dificil' AND step_key = 'p5');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_dificil' AND step_key = 'p5'), 'Ótimo diagnóstico! A melhora confirma que o Wi-Fi tinha interferência, mas ainda temos um gargalo. Vamos desligar o seu roteador Sebratel e o aparelho IPTV da energia por 1 minuto completo para renovar as tabelas ARP e o cache do roteador?', 1, 'p6'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_dificil' AND step_key = 'p5'), 'Se melhorou, já está bom demais. O resto é instabilidade normal do IPTV.', 0, 'p6_erro');

  -- D3.6.E Node: p6_erro (Desvio de erro)
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_iptv_dificil', 'p6_erro', 'Como bom demais? Fica travando no meio do lance! Que descaso com o cliente.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_dificil' AND step_key = 'p6_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_dificil' AND step_key = 'p6_erro'), 'Peço desculpas. Vamos reiniciar o roteador e o receptor da tomada para limpar o cache de rede. Pode fazer isso?', 1, 'p6'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_dificil' AND step_key = 'p6_erro'), 'Não temos o que fazer. Encerrando.', 0, 'END');

  -- D3.7 Node: p6
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_iptv_dificil', 'p6', 'Fiz o procedimento, aguardei e liguei tudo de volta. A internet restabeleceu. Abri o futebol de novo, mas a imagem travou novamente logo em seguida.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_dificil' AND step_key = 'p6');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_dificil' AND step_key = 'p6'), 'Entendido, Roberto. Como a internet Sebratel está estável (Netflix funcionando e velocidade normal no cabo) e o reboot não eliminou o sintoma, pode haver instabilidade nas rotas do DNS local da operadora até esse IPTV. Vamos testar alterar o DNS da TV Box para o do Google (8.8.8.8) para ver se melhora a rota?', 1, 'p7'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_dificil' AND step_key = 'p6'), 'Então a culpa é do seu IPTV pirata mesmo. Reclame com eles.', 0, 'p7_erro');

  -- D3.7.E Node: p7_erro (Desvio de erro)
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_iptv_dificil', 'p7_erro', 'Vocês sempre culpam o IPTV! E se for bloqueio da Sebratel? Eu sei que operadoras bloqueiam IPTV!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_dificil' AND step_key = 'p7_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_dificil' AND step_key = 'p7_erro'), 'A Sebratel não realiza bloqueios de tráfego. Vamos tentar alterar o DNS para 8.8.8.8 para testar se a rota de tradução melhora. Deseja tentar?', 1, 'p7'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_dificil' AND step_key = 'p7_erro'), 'Não fazemos bloqueio. Se não acredita, cancele. Finalizando.', 0, 'END');

  -- D3.8 Node: p7
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_iptv_dificil', 'p7', 'Alterei o DNS para 8.8.8.8 conforme as instruções. Salvei e reiniciei o aplicativo. O futebol rodou liso por 2 minutos, mas depois travou de novo e congelou a tela.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_dificil' AND step_key = 'p7');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_dificil' AND step_key = 'p7'), 'Compreendo, Roberto. O fato de rodar bem por 2 minutos mostra que a conexão é capaz de processar, mas sofre bloqueios de tráfego de dados por rotas saturadas (Traffic Shaping). Para investigarmos se é um bloqueio da rota externa, você teria algum serviço de VPN ativo no celular que pudéssemos compartilhar com o receptor para testar?', 1, 'p8'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_dificil' AND step_key = 'p7'), 'Se travou de novo, o DNS não adiantou. Não há mais nada que possamos fazer.', 0, 'p8_erro');

  -- D3.8.E Node: p8_erro (Desvio de erro)
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_iptv_dificil', 'p8_erro', 'Então vou cancelar agora mesmo! Vocês são incompetentes.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_dificil' AND step_key = 'p8_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_dificil' AND step_key = 'p8_erro'), 'Lamento muito. Deixe-me sugerir um teste com VPN para investigarmos se a rota está sofrendo Traffic Shaping automático. Podemos tentar?', 1, 'p8'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_dificil' AND step_key = 'p8_erro'), 'Vou transferir para o cancelamento. Tchau.', 0, 'END');

  -- D3.9 Node: p8
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_iptv_dificil', 'p8', 'Eu não uso VPN e não sei como configurar isso na TV Box. Não tem outra forma de resolver pelo lado de vocês?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_dificil' AND step_key = 'p8');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_dificil' AND step_key = 'p8'), 'Perfeitamente, Roberto. Sem problemas. Pelo nosso lado, o sinal óptico que chega ao seu modem está com potência perfeita (-19 dBm) e sem perda de pacotes na rede Sebratel. Para descartar qualquer falha física oculta nos cabos da casa ou no conector da fibra, podemos agendar uma visita do nosso técnico. O que acha?', 1, 'p9'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_dificil' AND step_key = 'p8'), 'Se o nosso sinal está perfeito, não há motivo para mandar técnico. O problema é seu IPTV e ponto.', 0, 'p9_erro');

  -- D3.9.E Node: p9_erro (Desvio de erro)
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_iptv_dificil', 'p9_erro', 'Vocês se recusam a mandar um técnico? Que suporte horrível! Vou reclamar na ouvidoria.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_dificil' AND step_key = 'p9_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_dificil' AND step_key = 'p9_erro'), 'Peço desculpas. Eu posso agendar a visita técnica sim. Deseja que eu faça o agendamento?', 1, 'p9'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_dificil' AND step_key = 'p9_erro'), 'Faça como desejar. Encerrando.', 0, 'END');

  -- D3.10 Node: p9
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_iptv_dificil', 'p9', 'Quero sim a visita técnica. Se o técnico vier aqui e o problema for físico na fiação, ele resolve na hora?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_dificil' AND step_key = 'p9');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_dificil' AND step_key = 'p9'), 'Sim, Roberto. Se for identificado qualquer problema no cabo de fibra, conectores ou no modem da Sebratel, o técnico fará a substituição imediata sem custo algum. Para agendarmos, qual o melhor dia da semana para você: segunda, quarta ou sexta-feira?', 1, 'p10'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_dificil' AND step_key = 'p9'), 'Ele só vai lá medir o sinal e dizer que está normal. Não vai resolver nada do seu IPTV.', 0, 'p10_erro');

  -- D3.10.E Node: p10_erro (Desvio de erro)
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_iptv_dificil', 'p10_erro', 'Então por que mandar o técnico se ele não vai resolver? Que palhaçada!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_dificil' AND step_key = 'p10_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_dificil' AND step_key = 'p10_erro'), 'Perdoe-me. O técnico irá sim analisar toda a rede física para garantir que não há falhas. Podemos agendar para segunda, quarta ou sexta?', 1, 'p10'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_dificil' AND step_key = 'p10_erro'), 'Infelizmente é isso. Encerrando.', 0, 'END');

  -- D3.11 Node: p10
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_iptv_dificil', 'p10', 'Pode agendar para a próxima quarta-feira. Qual o horário que ele costuma passar?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_dificil' AND step_key = 'p10');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_dificil' AND step_key = 'p10'), 'Perfeito. As visitas ocorrem em faixas de horário. Prefere que seja no período da manhã (8h às 12h) ou no período da tarde (13h às 18h)?', 1, 'p11'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_dificil' AND step_key = 'p10'), 'Ele passa a hora que puder. Fique esperando o dia todo.', 0, 'p11_erro');

  -- D3.11.E Node: p11_erro (Desvio de erro)
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_iptv_dificil', 'p11_erro', 'Como assim o dia todo? Eu trabalho! Que falta de organização.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_dificil' AND step_key = 'p11_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_dificil' AND step_key = 'p11_erro'), 'Mil desculpas. Nós temos janelas de atendimento. Prefere o período da manhã ou da tarde?', 1, 'p11'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_dificil' AND step_key = 'p11_erro'), 'É a regra. Encerrando.', 0, 'END');

  -- D3.12 Node: p11
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_iptv_dificil', 'p11', 'Prefiro no período da manhã, pois trabalho em casa nesse horário.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_dificil' AND step_key = 'p11');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_dificil' AND step_key = 'p11'), 'Excelente. Confirmado para o período da manhã na quarta-feira. Para garantir que o técnico consiga se comunicar com você no dia, seu número de contato principal continua sendo o final 4321?', 1, 'p11_fone'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_dificil' AND step_key = 'p11'), 'Agendado. Fique atento ao celular.', 0, 'END');

  -- D3.13 Node: p11_fone
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_iptv_dificil', 'p11_fone', 'Sim, esse celular está sempre comigo. Se o técnico ligar, eu atendo na hora. Há algo mais que eu precise saber?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_dificil' AND step_key = 'p11_fone');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_dificil' AND step_key = 'p11_fone'), 'Perfeito. Gostaria de lembrar também que, caso o técnico verifique toda a fiação e equipamentos Sebratel e comprove que a nossa internet está 100% saudável, e que a instabilidade é exclusiva do aplicativo do IPTV de terceiros, poderá ser cobrada uma taxa de visita improdutiva. Você está de acordo com essa condição?', 1, 'p12'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_dificil' AND step_key = 'p11_fone'), 'Não há mais nada. Tchau.', 0, 'END');

  -- D3.14 Node: p12
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_iptv_dificil', 'p12', 'Estou ciente sim. Se a internet dele der o teste correto, eu sei que a fiação está boa e procuro outra lista de IPTV. Pode confirmar.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_dificil' AND step_key = 'p12');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_dificil' AND step_key = 'p12'), 'Excelente! Sua postura e colaboração no atendimento ajudaram muito a isolar o problema. Deixe-me fornecer o protocolo da visita agendada: 20260625-VT. Deseja anotar?', 1, 'p12_proto'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_dificil' AND step_key = 'p12'), 'Confirmado. Tchau.', 0, 'END');

  -- D3.15 Node: p12_proto
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_iptv_dificil', 'p12_proto', 'Anotei aqui, 20260625-VT. Obrigado.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_dificil' AND step_key = 'p12_proto');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_dificil' AND step_key = 'p12_proto'), 'Por nada, Roberto! Posso ajudar em mais alguma questão ou dúvida relacionada ao seu link de internet Sebratel?', 1, 'p13'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_dificil' AND step_key = 'p12_proto'), 'De nada. Tchau.', 0, 'END');

  -- D3.16 Node: p13
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_iptv_dificil', 'p13', 'Só isso mesmo. Obrigado pela paciência e pelas explicações técnicas.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_dificil' AND step_key = 'p13');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_dificil' AND step_key = 'p13'), 'Foi um prazer atendê-lo e te ajudar no diagnóstico, Roberto! Tenha uma excelente noite e um bom divertimento com seus demais serviços Sebratel!', 1, 'END'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_dificil' AND step_key = 'p13'), 'De nada. Tchau.', 0, 'END');

END $$;
