-- ====================================================================
-- SEED SCRIPT: SEBRATEL TV BOX REMODELED SCENARIOS
-- ====================================================================

-- 1. Limpar cenários anteriores de TV Box para evitar duplicações/órfãos
DELETE FROM public.scenarios WHERE category_name = 'TV Box' OR id IN ('sebratel_tvbox_facil', 'sebratel_tvbox_medio', 'sebratel_tvbox_dificil');

-- 2. Garantir que a categoria TV Box existe no contexto Sebratel
INSERT INTO public.categories (name, practices, steps, suggestions)
VALUES (
  'TV Box',
  ARRAY[
    'Acolher o cliente cordialmente e validar os serviços funcionando',
    'Explicar limitações de hardware de TV Box genéricas',
    'Sugerir conexão via cabo de rede RJ45 para maior estabilidade',
    'Orientar esquecer a rede Wi-Fi e redigitar a senha',
    'Configurar IP estático e DNS público do Google (8.8.8.8)',
    'Oferecer visita técnica explicando sobre taxa de visita improdutiva se a rede estiver normal'
  ],
  ARRAY[
    'Saudação cordial e validação do Wi-Fi em outros aparelhos',
    'Orientação para reintrodução da senha do Wi-Fi',
    'Explicação sobre limitações de Wi-Fi 2.4GHz em receptores baratos',
    'Direcionamento para cabo físico ou DNS estático',
    'Finalização com agendamento estruturado de visita'
  ],
  ARRAY[
    'Sugerir cabo de rede em vez de Wi-Fi',
    'Configurar DNS 8.8.8.8 na TV Box',
    'Confirmar funcionamento de outros apps (Netflix/YouTube)',
    'Agendar visita técnica explicando taxa'
  ]
) ON CONFLICT (name) DO UPDATE SET 
  practices = EXCLUDED.practices,
  steps = EXCLUDED.steps,
  suggestions = EXCLUDED.suggestions;

-- 3. Inserir os 3 novos cenários (1 para cada nível)
INSERT INTO public.scenarios (id, category_name, title, client_name, client_avatar, nivel)
VALUES
  ('sebratel_tvbox_facil', 'TV Box', 'TV Box - Dificuldade de Conexão Wi-Fi', 'Claudio Pontes', NULL, 1),
  ('sebratel_tvbox_medio', 'TV Box', 'TV Box - Conectado sem Internet', 'Juliana Lima', NULL, 2),
  ('sebratel_tvbox_dificil', 'TV Box', 'TV Box - Travamento Geral de Aplicativos', 'Gerson Nogueira', NULL, 3)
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
  -- SCENARIO 1: sebratel_tvbox_facil (Fácil: 6 decisões)
  -- ====================================================================
  
  -- F1.1 Node: start
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_tvbox_facil', 'start', 'Olá, comprei uma TV Box nova mas não estou conseguindo conectar no Wi-Fi da Sebratel.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_facil' AND step_key = 'start');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_facil' AND step_key = 'start'), 'Olá, Claudio! Sou o suporte da Sebratel. Lamento que esteja com dificuldades. Para começarmos, você saberia me dizer se outros aparelhos (como celulares ou notebooks) conectam normalmente no seu Wi-Fi?', 1, 'p1'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_facil' AND step_key = 'start'), 'Olá. Se a TV Box é nova o problema deve ser nela. Procure o suporte do aparelho.', 0, 'p1_erro');

  -- F1.1.E Node: p1_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_tvbox_facil', 'p1_erro', 'Nossa, que grosseria! A internet é de vocês e o aparelho só não conecta nela.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_facil' AND step_key = 'p1_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_facil' AND step_key = 'p1_erro'), 'Peço desculpas pela resposta. Deixe-me ajudar a verificar sua conexão. Outros aparelhos em casa conectam normalmente na rede?', 1, 'p1'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_facil' AND step_key = 'p1_erro'), 'Infelizmente não prestamos suporte para TV Box. Vou encerrar.', 0, 'END');

  -- F1.2 Node: p1
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_tvbox_facil', 'p1', 'Sim, no meu celular e no computador da minha esposa a internet está funcionando normalmente. Só a TV Box diz "Erro de autenticação" ao tentar conectar.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_facil' AND step_key = 'p1');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_facil' AND step_key = 'p1'), 'Certo, Claudio. Isso mostra que a internet Sebratel está saudável. Esse erro normalmente indica senha incorreta ou caractere incorreto. Vamos esquecer a rede Wi-Fi na TV Box e digitar a senha novamente com bastante atenção?', 1, 'p2'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_facil' AND step_key = 'p1'), 'Então sua TV Box está quebrada. Troque na loja.', 0, 'p2_erro');

  -- F1.2.E Node: p2_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_tvbox_facil', 'p2_erro', 'Mas ela é nova, tirei da caixa hoje! Não pode ser defeito, deve ser bloqueio de vocês.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_facil' AND step_key = 'p2_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_facil' AND step_key = 'p2_erro'), 'Não fazemos qualquer bloqueio de aparelhos. Vamos tentar esquecer a rede Wi-Fi na TV Box e reinserir a senha para garantir?', 1, 'p2'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_facil' AND step_key = 'p2_erro'), 'Se não quiser tentar, chame um técnico particular. Encerrando.', 0, 'END');

  -- F1.3 Node: p2
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_tvbox_facil', 'p2', 'Esqueci a rede e digitei de novo bem devagar... e conectou! Porém, agora quando coloco um vídeo no YouTube, fica carregando e travando um pouco.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_facil' AND step_key = 'p2');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_facil' AND step_key = 'p2'), 'Excelente, Claudio! Metade do problema foi resolvido. Sobre o YouTube travar, a TV Box está conectada na rede Wi-Fi de 2.4GHz ou de 5GHz? Você visualiza as duas opções?', 1, 'p3'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_facil' AND step_key = 'p2'), 'Se conectou mas trava, sua internet deve estar lenta hoje. Reinicie seu modem da Sebratel.', 0, 'p3_erro');

  -- F1.3.E Node: p3_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_tvbox_facil', 'p3_erro', 'Eu já desliguei o roteador e liguei de novo antes de falar com você, continua travando.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_facil' AND step_key = 'p3_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_facil' AND step_key = 'p3_erro'), 'Compreendo. Vamos verificar a rede conectada. A TV Box está conectada no Wi-Fi de 5GHz ou 2.4GHz?', 1, 'p3'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_facil' AND step_key = 'p3_erro'), 'Se não resolveu, chame a assistência do aparelho. Tchau.', 0, 'END');

  -- F1.4 Node: p3
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_tvbox_facil', 'p3', 'Só aparece a rede "Sebratel 2.4G". Ela está do lado do roteador mas não encontra a rede 5G de jeito nenhum.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_facil' AND step_key = 'p3');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_facil' AND step_key = 'p3'), 'Claudio, isso ocorre porque algumas TV Box importadas ou de baixo custo possuem placas de Wi-Fi antigas que só suportam redes 2.4GHz (que tem menor velocidade e sofrem mais interferências). Você teria um cabo de rede (RJ45) para conectar ela diretamente ao roteador?', 1, 'p4'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_facil' AND step_key = 'p3'), 'Se não tem 5G nela, compre outra TV Box que preste. Essa aí não vai funcionar bem.', 0, 'p4_erro');

  -- F1.4.E Node: p4_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_tvbox_facil', 'p4_erro', 'Que absurdo, comprei essa semana! Não vou jogar fora. Vocês têm que dar um jeito na rede 2.4G!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_facil' AND step_key = 'p4_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_facil' AND step_key = 'p4_erro'), 'Entendo, Claudio. Desculpe-me. Para melhorarmos o desempenho na rede 2.4G, recomendo conectarmos um cabo de rede nela para testar a velocidade máxima do sinal físico. Tem algum disponível?', 1, 'p4'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_facil' AND step_key = 'p4_erro'), 'Não há o que fazer na rede 2.4G saturada. Reclame na Anatel se quiser. Encerrando.', 0, 'END');

  -- F1.5 Node: p4
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_tvbox_facil', 'p4', 'Tenho um cabo azul aqui sim. Conectei na TV Box e na porta amarela do roteador Sebratel. Abri o YouTube em 4K e rodou liso instantaneamente! O problema era o Wi-Fi dela mesmo. Posso cancelar o agendamento de visita técnica que o outro atendente abriu?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_facil' AND step_key = 'p4');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_facil' AND step_key = 'p4'), 'Que excelente notícia, Claudio! O cabo de rede fornece estabilidade absoluta. Vou cancelar a visita técnica sim, evitando que você tenha qualquer cobrança de taxa de visita improdutiva. Posso te ajudar em algo mais?', 1, 'p5'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_facil' AND step_key = 'p4'), 'Se já resolveu, cancela aí. Tchau.', 0, 'END');

  -- F1.6 Node: p5
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_tvbox_facil', 'p5', 'Só isso mesmo! Salvou meu dia. Muito obrigado pelo atendimento excelente!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_facil' AND step_key = 'p5');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_facil' AND step_key = 'p5'), 'Por nada, Claudio! Foi um prazer te ajudar a resolver. Tenha um excelente divertimento com sua TV Box e uma ótima semana!', 1, 'END'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_facil' AND step_key = 'p5'), 'De nada. Tchau.', 0, 'END');


  -- ====================================================================
  -- SCENARIO 2: sebratel_tvbox_medio (Médio: 10 decisões)
  -- ====================================================================
  
  -- M2.1 Node: start
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_tvbox_medio', 'start', 'Boa tarde. Minha TV Box da Sebratel parou de funcionar do nada. Aparece uma mensagem escrito "Conectado sem internet" nas configurações.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_medio' AND step_key = 'start');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_medio' AND step_key = 'start'), 'Olá, Juliana! Sou o suporte técnico da Sebratel. Lamento muito pelo inconveniente. Para começarmos a analisar, outros aparelhos na sua casa (como celulares) estão acessando a internet normalmente?', 1, 'p1'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_medio' AND step_key = 'start'), 'Olá. Se diz conectado sem internet, reinicie seu roteador e espere 10 minutos.', 0, 'p1_erro');

  -- M2.1.E Node: p1_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_tvbox_medio', 'p1_erro', 'Eu já desliguei o roteador da tomada e liguei de novo, mas continua dizendo a mesma coisa na TV Box.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_medio' AND step_key = 'p1_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_medio' AND step_key = 'p1_erro'), 'Entendi, Juliana. Me diga: os seus outros aparelhos como celulares e computadores navegam normalmente?', 1, 'p1'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_medio' AND step_key = 'p1_erro'), 'Se reiniciar não adiantou, o problema é físico. Vou mandar um técnico cobrar taxa.', 0, 'END');

  -- M2.2 Node: p1
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_tvbox_medio', 'p1', 'Sim, nos celulares e no tablet da minha filha a internet está ótima e bem rápida. Só a TV Box do quarto que diz conectado sem internet.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_medio' AND step_key = 'p1');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_medio' AND step_key = 'p1'), 'Certo. Como a internet da Sebratel está saudável, o problema é uma falha de comunicação lógica (DHCP/IP) entre a TV Box e o roteador. Vamos tentar desligar a TV Box da tomada e religá-la após 20 segundos para forçar uma nova solicitação de IP?', 1, 'p2'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_medio' AND step_key = 'p1'), 'Ah, então a internet está funcionando. Chame quem te vendeu a TV Box para arrumar.', 0, 'p2_erro');

  -- M2.2.E Node: p2_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_tvbox_medio', 'p2_erro', 'Como assim? Vocês que fornecem o sinal de internet para o aparelho, têm que resolver!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_medio' AND step_key = 'p2_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_medio' AND step_key = 'p2_erro'), 'Peço desculpas. Vamos tentar reiniciar a TV Box da energia elétrica por 20 segundos para ver se ela restabelece o IP. Pode testar?', 1, 'p2'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_medio' AND step_key = 'p2_erro'), 'O sinal está normal nos outros aparelhos. Finalizando o suporte.', 0, 'END');

  -- M2.3 Node: p2
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_tvbox_medio', 'p2', 'Tirei da tomada, esperei e liguei de novo. Ela iniciou, mas continua mostrando o mesmo aviso de "Conectado sem internet" no Wi-Fi do quarto.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_medio' AND step_key = 'p2');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_medio' AND step_key = 'p2'), 'Certo. Como a reinicialização simples não forçou o DHCP, vamos verificar os parâmetros de IP. Você consegue acessar o menu de Configurações de Rede da TV Box e clicar em "Detalhes" ou "Avançado" da sua rede?', 1, 'p3'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_medio' AND step_key = 'p2'), 'Se não funcionou, então a placa de rede da sua TV Box queimou. Precisa comprar outra.', 0, 'p3_erro');

  -- M2.3.E Node: p3_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_tvbox_medio', 'p3_erro', 'Queimou do nada? Ela funcionava ontem! Deve ter alguma configuração errada.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_medio' AND step_key = 'p3_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_medio' AND step_key = 'p3_erro'), 'Você tem razão. Vamos tentar ajustar a configuração de IP. Acesse o menu de Rede da TV Box e clique nas configurações avançadas.', 1, 'p3'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_medio' AND step_key = 'p3_erro'), 'Não prestamos suporte de configuração de rede. Vou encerrar.', 0, 'END');

  -- M2.4 Node: p3
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_tvbox_medio', 'p3', 'Achei as configurações avançadas. Aparece "Configurações de IP: DHCP". O que devo mudar?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_medio' AND step_key = 'p3');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_medio' AND step_key = 'p3'), 'Vamos alterar de "DHCP" para "Estático" (ou Static). Isso nos permitirá definir um endereço de IP fixo e os servidores DNS manualmente. Posso te passar os números para digitar?', 1, 'p4'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_medio' AND step_key = 'p3'), 'Mantenha em DHCP, e apenas apague os dados que estão aí.', 0, 'p4_erro');

  -- M2.4.E Node: p4_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_tvbox_medio', 'p4_erro', 'Eu tentei apagar, mas não deixa editar enquanto estiver em DHCP.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_medio' AND step_key = 'p4_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_medio' AND step_key = 'p4_erro'), 'Desculpe-me. Mude a opção de "DHCP" para "Estático". Assim os campos ficarão abertos para edição.', 1, 'p4'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_medio' AND step_key = 'p4_erro'), 'Então o aparelho travou. Tchau.', 0, 'END');

  -- M2.5 Node: p4
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_tvbox_medio', 'p4', 'Mudei para Estático. O primeiro campo que pede é o "Endereço IP". Qual número coloco?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_medio' AND step_key = 'p4');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_medio' AND step_key = 'p4'), 'Digite o IP: 192.168.1.185. Isso evitará conflito com outros aparelhos. O próximo campo é o "Gateway", coloque 192.168.1.1. Tudo bem?', 1, 'p5'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_iptv_medio' AND step_key = 'p4'), 'Digite 8.8.8.8 no IP.', 0, 'p5_erro');

  -- M2.5.E Node: p5_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_tvbox_medio', 'p5_erro', 'Coloquei 8.8.8.8 e diz que o endereço de IP é inválido para a sub-rede.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_medio' AND step_key = 'p5_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_medio' AND step_key = 'p5_erro'), 'Correto, desculpe. O IP correto é 192.168.1.185, e o Gateway é 192.168.1.1. Pode digitar esses números?', 1, 'p5'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_medio' AND step_key = 'p5_erro'), 'Se não aceita, ligue para o fabricante da box.', 0, 'END');

  -- M2.6 Node: p5
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_tvbox_medio', 'p5', 'Coloquei o IP 192.168.1.185 e o Gateway 192.168.1.1. Agora pede "Comprimento do Prefixo da Rede" (ou Máscara de rede) e os campos DNS 1 e DNS 2. O que digito?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_medio' AND step_key = 'p5');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_medio' AND step_key = 'p5'), 'No comprimento do prefixo digite 24. No campo "DNS 1" digite 8.8.8.8 (DNS do Google) e no "DNS 2" digite 8.8.4.4. Em seguida, salve a configuração.', 1, 'p6'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_medio' AND step_key = 'p5'), 'Digite qualquer número no prefixo e deixe o DNS em branco.', 0, 'p6_erro');

  -- M2.6.E Node: p6_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_tvbox_medio', 'p6_erro', 'Eu salvei sem DNS e agora sumiu até a mensagem de conectado. Não funciona mais nada.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_medio' AND step_key = 'p6_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_medio' AND step_key = 'p6_erro'), 'Peço desculpas. Vamos ajustar: coloque o Prefixo como 24, e o DNS 1 como 8.8.8.8. Salve em seguida.', 1, 'p6'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_medio' AND step_key = 'p6_erro'), 'Vou mandar um técnico porque você desconfigurou tudo.', 0, 'END');

  -- M2.7 Node: p6
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_tvbox_medio', 'p6', 'Pronto, salvei com prefixo 24 e DNS 8.8.8.8. O status mudou na hora para "Conectado" e sumiu o aviso de sem internet! Deixe-me abrir o YouTube... Carregou! E a Netflix também está funcionando perfeita! O que causou isso?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_medio' AND step_key = 'p6');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_medio' AND step_key = 'p6'), 'Que bom, Juliana! Isso ocorre porque em redes Wi-Fi residenciais, com muitos celulares conectando ao mesmo tempo, a TV Box pode sofrer conflito de endereço de IP ou perder a resolução de nomes (DNS) no roteador. Definindo as configurações de IP como estáticas, garantimos que ela tenha uma rota exclusiva e direta para navegar. Posso te ajudar em algo mais?', 1, 'p7'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_medio' AND step_key = 'p6'), 'Deu sorte que funcionou. Mais alguma coisa?', 0, 'END');

  -- M2.8 Node: p7
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_tvbox_medio', 'p7', 'Não, só isso mesmo. Mas essa configuração que fizemos é definitiva ou vai sumir se eu desligar a TV Box?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_medio' AND step_key = 'p7');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_medio' AND step_key = 'p7'), 'Ela é definitiva, Juliana. Como salvamos a configuração como estática diretamente no sistema da sua TV Box, o endereço IP e o DNS permanecerão gravados mesmo se você tirar o aparelho da tomada. Fique tranquila!', 1, 'p8'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_medio' AND step_key = 'p7'), 'Se desligar vai sumir e você terá que fazer tudo de novo. Tchau.', 0, 'END');

  -- M2.9 Node: p8
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_tvbox_medio', 'p8', 'Ah, maravilhoso! Que alívio saber disso. Fiquei muito feliz com o atendimento, foi bem detalhado e explicativo.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_medio' AND step_key = 'p8');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_medio' AND step_key = 'p8'), 'Agradeço imensamente pelo feedback, Juliana! Nosso compromisso na Sebratel é garantir a melhor experiência na sua conexão. Desejo um ótimo divertimento e uma excelente noite!', 1, 'p9'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_medio' AND step_key = 'p8'), 'Obrigado. Tchau.', 0, 'END');

  -- M2.10 Node: p9
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_tvbox_medio', 'p9', 'Obrigada! Vou avaliar com nota máxima. Tchau!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_medio' AND step_key = 'p9');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_medio' AND step_key = 'p9'), 'Muito obrigado! Tenha um ótimo descanso. Atendimento finalizado.', 1, 'END'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_medio' AND step_key = 'p9'), 'Tchau.', 0, 'END');


  -- ====================================================================
  -- SCENARIO 3: sebratel_tvbox_dificil (Difícil: 16 decisões)
  -- ====================================================================
  
  -- D3.1 Node: start
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_tvbox_dificil', 'start', 'Boa noite. Estou com muita lentidão no meu aparelho de TV Box. Não consigo assistir absolutamente nada. Quero uma solução ou vou cancelar a internet Sebratel.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_dificil' AND step_key = 'start');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_dificil' AND step_key = 'start'), 'Olá, Gerson! Sou da equipe de suporte avançado da Sebratel. Lamento pela insatisfação e vou te auxiliar com esse diagnóstico. Para darmos início, essa lentidão ocorre apenas na TV Box ou em outros aparelhos também?', 1, 'p1'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_dificil' AND step_key = 'start'), 'Olá. Se está lento, cancele se quiser. Mas antes desligue o modem da tomada.', 0, 'p1_erro');

  -- D3.1.E Node: p1_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_tvbox_dificil', 'p1_erro', 'Que postura arrogante! Quero falar com a ouvidoria agora mesmo! Vocês são péssimos.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_dificil' AND step_key = 'p1_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_dificil' AND step_key = 'p1_erro'), 'Peço sinceras desculpas pelo tom. Por favor, permita-me investigar sua fiação e sinal. O problema de lentidão ocorre também em celulares?', 1, 'p1'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_dificil' AND step_key = 'p1_erro'), 'Não temos ouvidoria no chat. Cancelando atendimento.', 0, 'END');

  -- D3.2 Node: p1
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_tvbox_dificil', 'p1', 'No celular e no notebook a internet está normal, fiz até teste e deu 600 Mega de velocidade. Mas na TV Box fica carregando e dá erro de conexão toda hora!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_dificil' AND step_key = 'p1');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_dificil' AND step_key = 'p1'), 'Excelente, Gerson. Esse teste comprova que a sua fibra Sebratel está 100% íntegra e entregando a banda contratada. Vamos focar na conexão do aparelho. A sua TV Box está conectada pelo Wi-Fi ou cabo de rede?', 1, 'p2'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_dificil' AND step_key = 'p1'), 'Se a velocidade deu 600 Mega no PC, o problema é 100% do seu aparelho pirata. Procure quem te vendeu.', 0, 'p2_erro');

  -- D3.2.E Node: p2_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_tvbox_dificil', 'p2_erro', 'Eu paguei caro por esse aparelho e ele funciona em outros lugares! Vocês que estão limitando o tráfego dele.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_dificil' AND step_key = 'p2_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_dificil' AND step_key = 'p2_erro'), 'A Sebratel respeita a neutralidade da rede e não realiza limitação de tráfego. Vamos analisar se a TV Box está no Wi-Fi ou no cabo para melhorar a conexão?', 1, 'p2'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_dificil' AND step_key = 'p2_erro'), 'Não limitamos nada. Resolva sozinho se preferir. Encerrando.', 0, 'END');

  -- D3.3 Node: p2
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_tvbox_dificil', 'p2', 'Ela está conectada no Wi-Fi. O modem fica no corredor e a TV Box na sala, a uns 5 metros de distância.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_dificil' AND step_key = 'p2');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_dificil' AND step_key = 'p2'), 'Certo. Obstáculos físicos como paredes reduzem a potência do Wi-Fi, o que gera perda de pacotes e travamentos em transmissões ao vivo. Você possui um cabo de rede de rede (RJ45) para conectarmos diretamente e isolar a interferência do Wi-Fi?', 1, 'p3'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_dificil' AND step_key = 'p2'), 'Wi-Fi a 5 metros com parede não funciona. Mude o roteador de lugar.', 0, 'p3_erro');

  -- D3.3.E Node: p3_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_tvbox_dificil', 'p3_erro', 'Eu não vou quebrar parede nem mudar cabos de fibra de lugar! Vocês que têm que dar um jeito.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_dificil' AND step_key = 'p3_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_dificil' AND step_key = 'p3_erro'), 'Desculpe, Gerson. Fui impreciso. Podemos testar ligando um cabo de rede temporário na TV Box para verificarmos se a estabilidade melhora? É possível?', 1, 'p3'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_dificil' AND step_key = 'p3_erro'), 'Se não quer colaborar com a triagem, não consigo ajudar. Tchau.', 0, 'END');

  -- D3.4 Node: p3
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_tvbox_dificil', 'p3', 'Liguei o cabo aqui. Agora mostra que está conectado via cabo de rede local. Abri o aplicativo de canais, mas continua travando muito e dando buffering.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_dificil' AND step_key = 'p3');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_dificil' AND step_key = 'p3'), 'Excelente teste. Isso descarta qualquer problema de interferência de sinal do Wi-Fi. Agora, vamos tentar realizar uma reinicialização física na própria TV Box e no roteador Sebratel simultaneamente por 1 minuto para atualizar a rota local?', 1, 'p4'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_dificil' AND step_key = 'p3'), 'Se no cabo também trava, então sua internet está com defeito geral mesmo.', 0, 'p4_erro');

  -- D3.4.E Node: p4_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_tvbox_dificil', 'p4_erro', 'Eu sabia! Quero o desconto na minha fatura pelo período lento!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_dificil' AND step_key = 'p4_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_dificil' AND step_key = 'p4_erro'), 'Peço desculpas. Vamos tentar reiniciar o roteador e a TV Box por 1 minuto para limparmos as conexões do sistema antes de pedir desconto. Pode ser?', 1, 'p4'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_dificil' AND step_key = 'p4_erro'), 'Não damos desconto sem análise técnica. Vou encerrar.', 0, 'END');

  -- D3.5 Node: p4
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_tvbox_dificil', 'p4', 'Desliguei ambos da tomada por um minuto inteiro e liguei. A rede voltou. Tentei rodar o aplicativo de canais, mas continua engasgando e dando travamentos frequentes.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_dificil' AND step_key = 'p4');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_dificil' AND step_key = 'p4'), 'Compreendo, Gerson. Como os celulares continuam normais no cabo e no Wi-Fi, o sinal que chega até a residência está perfeito. Vamos tentar alterar o DNS nas configurações de rede da TV Box para o do Google (8.8.8.8), pois as rotas de IPTV costumam responder melhor a ele. Vamos tentar?', 1, 'p5'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_dificil' AND step_key = 'p4'), 'Bom, então chame o técnico particular porque o link está normal. Passar bem.', 0, 'p5_erro');

  -- D3.5.E Node: p5_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_tvbox_dificil', 'p5_erro', 'Eu não vou chamar técnico nenhum! Se vocês não resolverem o travamento, eu vou cancelar hoje!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_dificil' AND step_key = 'p5_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_dificil' AND step_key = 'p5_erro'), 'Peço desculpas pela resposta anterior. Vamos tentar um ajuste de configuração de DNS no aparelho que costuma resolver essas rotas de streaming de forma simples. Pode ser?', 1, 'p5'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_dificil' AND step_key = 'p5_erro'), 'Vou transferir para o setor de cancelamento então. Tenha um bom dia.', 0, 'END');

  -- D3.6 Node: p5
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_tvbox_dificil', 'p5', 'Achei o menu e mudei as configurações de IP de DHCP para Estático. Digitei o DNS 1 como 8.8.8.8 e o DNS 2 como 8.8.4.4. Salvei. Mas o aplicativo de canais continua travando.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_dificil' AND step_key = 'p5');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_dificil' AND step_key = 'p5'), 'Entendido. Já que a conexão física está estável e o DNS foi alterado, o travamento pode ser causado por saturação ou limitação de memória RAM no próprio processador da sua TV Box. Você saberia me dizer se outros aplicativos nela, como Netflix ou YouTube, também travam?', 1, 'p6'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_dificil' AND step_key = 'p5'), 'Se mudou o DNS e continua ruim, o aplicativo de canais que você usa deve ser pirata e de má qualidade.', 0, 'p6_erro');

  -- D3.6.E Node: p6_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_tvbox_dificil', 'p6_erro', 'Eu pago a mensalidade desse aplicativo de canais, não é de graça! Vocês só sabem colocar a culpa nos outros!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_dificil' AND step_key = 'p6_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_dificil' AND step_key = 'p6_erro'), 'Peço desculpas pela colocação, Gerson. O objetivo é testar se o problema é geral no processamento do aparelho. Outros aplicativos nele funcionam normalmente?', 1, 'p6'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_dificil' AND step_key = 'p6_erro'), 'Se não aceita a realidade, não posso te ajudar. Encerrando.', 0, 'END');

  -- D3.7 Node: p6
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_tvbox_dificil', 'p6', 'Testei aqui. A Netflix e o YouTube na TV Box abrem, mas os vídeos demoram para começar e depois de 1 minuto rodando a imagem congela ou fecha o aplicativo sozinho!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_dificil' AND step_key = 'p6');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_dificil' AND step_key = 'p6'), 'Excelente observação, Gerson! Esse comportamento (aplicativo fechar sozinho ou congelar vídeo após alguns segundos em múltiplos apps) indica saturação de memória interna do aparelho ou falha no sistema operacional da TV Box. Você já tentou limpar o cache ou fazer uma restauração de fábrica no aparelho?', 1, 'p7'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_dificil' AND step_key = 'p6'), 'Se até a Netflix fecha sozinha, sua TV Box está quebrada mesmo. Compre outra.', 0, 'p7_erro');

  -- D3.7.E Node: p7_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_tvbox_dificil', 'p7_erro', 'Que facilidade para mandar comprar outro! Vocês não querem trabalhar e mandar um técnico para ver a fiação!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_dificil' AND step_key = 'p7_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_dificil' AND step_key = 'p7_erro'), 'Peço desculpas. Vamos tentar fazer uma limpeza de cache nos aplicativos da TV Box para vermos se libera espaço de processamento local. Pode fazer isso?', 1, 'p7'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_dificil' AND step_key = 'p7_erro'), 'Se recusa a aceitar o defeito do aparelho. Encerrando atendimento.', 0, 'END');

  -- D3.8 Node: p7
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_tvbox_dificil', 'p7', 'Fiz a limpeza de cache dos aplicativos no menu de configurações e desinstalei dois apps que não usava. Reiniciei o aparelho de canais e agora ele rodou por 5 minutos sem travar nenhuma vez! Melhorou bastante, mas o sinal de rede da Sebratel não tem risco de estar oscilando no cabo?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_dificil' AND step_key = 'p7');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_dificil' AND step_key = 'p7'), 'Fico feliz que a limpeza tenha surtido efeito, Gerson! Pelo nosso lado do suporte, a potência do sinal de fibra que chega ao seu modem está perfeita (-20 dBm) e com estabilidade constante. Para eliminarmos qualquer dúvida física de oscilação nos cabos ou conectores internos, você prefere agendar uma visita do nosso técnico ou continuar acompanhando o desempenho?', 1, 'p8'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_dificil' AND step_key = 'p7'), 'Não tem risco de oscilação. Nosso sinal é perfeito. Se continua travando é o aparelho ruim de novo.', 0, 'p8_erro');

  -- D3.8.E Node: p8_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_tvbox_dificil', 'p8_erro', 'Eu quero que venha um técnico aqui em casa sim! Não vou ficar na dúvida. Se tiver oscilação física eu quero resolvido!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_dificil' AND step_key = 'p8_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_dificil' AND step_key = 'p8_erro'), 'Com certeza, Gerson. Podemos agendar uma visita sim para certificar a qualidade física. Qual o melhor dia da semana?', 1, 'p9'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_dificil' AND step_key = 'p8_erro'), 'Não enviaremos técnico para medir sinal que já está normal no sistema. Tenha um bom dia.', 0, 'END');

  -- D3.9 Node: p8
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_tvbox_dificil', 'p8', 'Prefiro que venha um técnico dar uma olhada. Vai que o conector da fibra está com sujeira ou o cabo de rede está ruim.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_dificil' AND step_key = 'p8');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_dificil' AND step_key = 'p8'), 'Perfeito, Gerson. Vamos agendar a visita para garantir que sua infraestrutura física esteja impecável. Qual o melhor dia da semana para você receber nossa equipe: segunda, quarta ou sexta-feira?', 1, 'p9'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_dificil' AND step_key = 'p8'), 'Não vejo necessidade de técnico. Apenas continue usando o cabo.', 0, 'p9_erro');

  -- D3.9.E Node: p9_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_tvbox_dificil', 'p9_erro', 'Eu estou exigindo a visita! Se vocês se negam a mandar suporte físico, vou cancelar a assinatura agora.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_dificil' AND step_key = 'p9_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_dificil' AND step_key = 'p9_erro'), 'Peço desculpas pelo mal-entendido. Podemos agendar sim. Prefere segunda, quarta ou sexta-feira?', 1, 'p9'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_dificil' AND step_key = 'p9_erro'), 'Vou transferir para o cancelamento imediato então. Tenha um bom dia.', 0, 'END');

  -- D3.10 Node: p9
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_tvbox_dificil', 'p9', 'Pode ser na próxima sexta-feira. Em qual período o técnico costuma passar?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_dificil' AND step_key = 'p9');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_dificil' AND step_key = 'p9'), 'Temos duas faixas de horário para sexta-feira. Você prefere no período da manhã (8h às 12h) ou no período da tarde (13h às 18h)?', 1, 'p10'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_dificil' AND step_key = 'p9'), 'Ele passa o dia todo, não temos hora marcada. Fique em casa esperando.', 0, 'p10_erro');

  -- D3.10.E Node: p10_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_tvbox_dificil', 'p10_erro', 'Eu não posso ficar o dia todo esperando técnico, eu trabalho! Que desorganização!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_dificil' AND step_key = 'p10_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_dificil' AND step_key = 'p10_erro'), 'Mil desculpas. Conseguimos selecionar períodos específicos. Prefere manhã ou tarde?', 1, 'p10'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_dificil' AND step_key = 'p10_erro'), 'Se não pode esperar, então não tem visita. Encerrando.', 0, 'END');

  -- D3.11 Node: p10
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_tvbox_dificil', 'p10', 'Prefiro no período da tarde, estarei em casa a partir das 14h.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_dificil' AND step_key = 'p10');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_dificil' AND step_key = 'p10'), 'Confirmado para sexta-feira à tarde. Para que nossa equipe consiga contatar você no dia, seu telefone cadastrado com final 9876 continua ativo?', 1, 'p11'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_dificil' AND step_key = 'p10'), 'Agendado. Fique com o celular ligado.', 0, 'END');

  -- D3.12 Node: p11
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_tvbox_dificil', 'p11', 'Sim, esse celular está ativo e tem WhatsApp também. O técnico costuma ligar antes de vir?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_dificil' AND step_key = 'p11');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_dificil' AND step_key = 'p11'), 'Sim, Gerson. O técnico ligará cerca de 20 a 30 minutos antes para confirmar que você está no local. Gostaria também de informar que caso a rede física da Sebratel esteja 100% saudável e o problema seja comprovadamente de hardware do seu aparelho, poderá ser cobrada uma taxa de visita improdutiva na sua próxima fatura. Tudo bem?', 1, 'p12'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_dificil' AND step_key = 'p11'), 'Ele não liga não, ele só bate na porta. Tchau.', 0, 'END');

  -- D3.13 Node: p12
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_tvbox_dificil', 'p12', 'Tudo bem, concordo. Se o teste do técnico der a velocidade contratada no modem dele, eu sei que a fiação está boa e levo minha TV Box para uma assistência técnica autorizada. Pode confirmar o agendamento.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_dificil' AND step_key = 'p12');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_dificil' AND step_key = 'p12'), 'Excelente! Sua colaboração e compreensão ajudaram muito na condução dos testes rápidos. Anote o protocolo da visita agendada: 98723-VT. Há algo mais que eu possa te ajudar por aqui?', 1, 'p13'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_dificil' AND step_key = 'p12'), 'Confirmado. Tchau.', 0, 'END');

  -- D3.14 Node: p13
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_tvbox_dificil', 'p13', 'Não, só isso mesmo. Muito obrigado pela atenção e pelo suporte didático.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_dificil' AND step_key = 'p13');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_dificil' AND step_key = 'p13'), 'Por nada, Gerson! É nossa satisfação prestar o melhor suporte. Tenha uma excelente noite e um ótimo divertimento!', 1, 'p14'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_dificil' AND step_key = 'p13'), 'De nada. Tchau.', 0, 'END');

  -- D3.15 Node: p14
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_tvbox_dificil', 'p14', 'Obrigado. Tchau!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_dificil' AND step_key = 'p14');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_dificil' AND step_key = 'p14'), 'Obrigado você! Encerrando atendimento com sucesso.', 1, 'END'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_tvbox_dificil' AND step_key = 'p14'), 'Tchau.', 0, 'END');

END $$;
