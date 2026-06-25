-- ====================================================================
-- SEED SCRIPT: SEBRATEL CAMERAS REMODELED SCENARIOS
-- ====================================================================

-- 1. Limpar cenários anteriores de Câmeras para evitar duplicações/órfãos
DELETE FROM public.scenarios WHERE category_name = 'Câmeras' OR id IN ('sebratel_cameras_facil', 'sebratel_cameras_medio', 'sebratel_cameras_dificil');

-- 2. Garantir que a categoria Câmeras existe no contexto Sebratel
INSERT INTO public.categories (name, practices, steps, suggestions)
VALUES (
  'Câmeras',
  ARRAY[
    'Acolher o cliente cordialmente e isolar a conexão da Sebratel',
    'Conduzir reinicialização elétrica da câmera e do roteador',
    'Sugerir ajuste de resolução do streaming (HD para SD)',
    'Indicar triagem física de sinal do Wi-Fi no local da câmera',
    'Configurar canais de rede Wi-Fi e monitoramento de upload de dados',
    'Agendar visita técnica explicando taxa de visita improdutiva caso a rede esteja normal'
  ],
  ARRAY[
    'Saudação compreensiva e teste de navegação geral',
    'Reboot elétrico do roteador e do dispositivo de câmera',
    'Ajuste da qualidade do stream de vídeo na aplicação',
    'Análise da fiação/sinal do Wi-Fi na câmera',
    'Oferecimento de visita técnica com aviso de taxa'
  ],
  ARRAY[
    'Mudar resolução do streaming da câmera para SD',
    'Reiniciar roteador Sebratel da tomada',
    'Verificar largura de banda de upload consumida pelas câmeras',
    'Agendar visita com aviso de cobrança de taxa'
  ]
) ON CONFLICT (name) DO UPDATE SET 
  practices = EXCLUDED.practices,
  steps = EXCLUDED.steps,
  suggestions = EXCLUDED.suggestions;

-- 3. Inserir os 3 novos cenários (1 para cada nível)
INSERT INTO public.scenarios (id, category_name, title, client_name, client_avatar, nivel)
VALUES
  ('sebratel_cameras_facil', 'Câmeras', 'Câmera Offline - Triagem Elétrica e Rede', 'Roberto Sales', NULL, 1),
  ('sebratel_cameras_medio', 'Câmeras', 'Câmera Travando - Triagem de Sinal e Ajuste de Streaming', 'Mariana Santos', NULL, 2),
  ('sebratel_cameras_dificil', 'Câmeras', 'Instabilidade e Desconexões Noturnas de Múltiplas Câmeras', 'Haroldo Diniz', NULL, 3)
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
  -- SCENARIO 1: sebratel_cameras_facil (Fácil: 6 decisões)
  -- ====================================================================
  
  -- F1.1 Node: start
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_cameras_facil', 'start', 'Olá, tenho uma câmera de segurança Wi-Fi na garagem e hoje ela simplesmente apareceu offline no aplicativo. Podem ver se a internet caiu?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_facil' AND step_key = 'start');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_facil' AND step_key = 'start'), 'Olá, Roberto! Sou o suporte técnico da Sebratel. Lamento que esteja com problemas na sua câmera. Para iniciarmos a triagem, outros dispositivos em casa (como celulares ou TVs) estão acessando a internet normalmente?', 1, 'p1'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_facil' AND step_key = 'start'), 'Olá. A Sebratel só vende internet. Se a câmera está offline o problema é da câmera. Chame um técnico de segurança.', 0, 'p1_erro');

  -- F1.1.E Node: p1_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_cameras_facil', 'p1_erro', 'Mas a câmera usa a internet de vocês! Podiam ter mais boa vontade de verificar se o sinal está normal.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_facil' AND step_key = 'p1_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_facil' AND step_key = 'p1_erro'), 'Peço desculpas pelo ocorrido, Roberto. Deixe-me analisar sua conexão física. Seus celulares estão navegando normalmente na internet?', 1, 'p1'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_facil' AND step_key = 'p1_erro'), 'Não temos como mexer em aparelhos de segurança de terceiros. Encerrando atendimento.', 0, 'END');

  -- F1.2 Node: p1
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_cameras_facil', 'p1', 'Sim, no celular a internet está excelente, estou inclusive falando com você por ela. O sinal do Wi-Fi na casa está ótimo. Só a câmera que não conecta.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_facil' AND step_key = 'p1');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_facil' AND step_key = 'p1'), 'Perfeito, Roberto. Isso nos mostra que a internet Sebratel está saudável. Para ajudarmos na câmera, você saberia me dizer se ela já foi reiniciada da tomada física hoje?', 1, 'p2'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_facil' AND step_key = 'p1'), 'Se a internet está normal, então o problema é da câmera que estragou. Procure a loja.', 0, 'p2_erro');

  -- F1.2.E Node: p2_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_cameras_facil', 'p2_erro', 'Ela não está estragada, comprei faz apenas duas semanas! Deve ser algum bloqueio que vocês fizeram.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_facil' AND step_key = 'p2_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_facil' AND step_key = 'p2_erro'), 'A Sebratel não realiza qualquer bloqueio de dispositivos locais. Por favor, me dê uma chance de te ajudar a triar. Podemos reiniciar a câmera da energia por 15 segundos?', 1, 'p2'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_facil' AND step_key = 'p2_erro'), 'Não temos bloqueios. Finalizando suporte.', 0, 'END');

  -- F1.3 Node: p2
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_cameras_facil', 'p2', 'Fui até a garagem, tirei o plugue da tomada, esperei 15 segundos e recoloquei. A câmera acendeu uma luz vermelha, depois piscou verde, mas no app do celular continua constando como offline.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_facil' AND step_key = 'p2');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_facil' AND step_key = 'p2'), 'Excelente teste. Algumas marcas de câmeras IoT podem prender as conexões em caches de rede. Vamos reiniciar o roteador da Sebratel da tomada por 30 segundos para limpar a tabela ARP e forçar o re-pareamento da câmera?', 1, 'p3'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_facil' AND step_key = 'p2'), 'Se a reinicialização da câmera não resolveu, a fiação dela está quebrada. Chame um eletricista.', 0, 'p3_erro');

  -- F1.3.E Node: p3_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_cameras_facil', 'p3_erro', 'Eu já chamei o eletricista e ele disse que a fiação de tomada está 100% perfeita. O problema é de comunicação!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_facil' AND step_key = 'p3_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_facil' AND step_key = 'p3_erro'), 'Entendo. Por favor, me dê a oportunidade de prosseguir com a triagem de rede. Podemos desligar o roteador Sebratel da energia elétrica por 30 segundos?', 1, 'p3'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_facil' AND step_key = 'p3_erro'), 'Sem testes no roteador não consigo prosseguir. Tchau.', 0, 'END');

  -- F1.4 Node: p3
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_cameras_facil', 'p3', 'Pronto, desliguei o roteador da Sebratel, esperei e liguei. A internet dos celulares já voltou. E a câmera... acabei de olhar e ela apareceu online e já estou vendo a imagem da garagem! Resolveu! Mas por que isso acontece?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_facil' AND step_key = 'p3');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_facil' AND step_key = 'p3'), 'Fico extremamente contente, Roberto! Isso ocorre porque roteadores residenciais gerenciam dezenas de conexões locais simultaneamente, e às vezes o cache de tabela IP do roteador precisa ser esvaziado para renovar o sinal do Wi-Fi com aparelhos inteligentes. Como o sinal voltou normal, podemos ajudar em algo mais?', 1, 'p4'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_facil' AND step_key = 'p3'), 'Acontece porque roteadores travam. Pronto, tchau.', 0, 'END');

  -- F1.5 Node: p4
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_cameras_facil', 'p4', 'Não, só isso mesmo. Fiquei muito satisfeito com as explicações técnicas e a presteza.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_facil' AND step_key = 'p4');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_facil' AND step_key = 'p4'), 'Nós que agradecemos pela colaboração nos testes, Roberto! Desejo um excelente monitoramento das suas câmeras e uma ótima noite com a internet Sebratel!', 1, 'p5'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_facil' AND step_key = 'p4'), 'De nada. Tchau.', 0, 'END');

  -- F1.6 Node: p5
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_cameras_facil', 'p5', 'Igualmente! Vou avaliar com nota máxima. Até mais.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_facil' AND step_key = 'p5');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_facil' AND step_key = 'p5'), 'Muito obrigado! Atendimento finalizado com sucesso.', 1, 'END'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_facil' AND step_key = 'p5'), 'Tchau.', 0, 'END');


  -- ====================================================================
  -- SCENARIO 2: sebratel_cameras_medio (Médio: 10 decisões)
  -- ====================================================================
  
  -- M2.1 Node: start
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_cameras_medio', 'start', 'Olá, minha câmera de segurança instalada no corredor vive travando a imagem e fica dando congelamentos constantes no app do celular. A internet Sebratel de vocês está muito lenta.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_medio' AND step_key = 'start');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_medio' AND step_key = 'start'), 'Olá, Mariana! Sou o suporte técnico da Sebratel. Lamento pelo inconveniente com o travamento das imagens. Para começarmos, outros aparelhos na sua casa (como YouTube no celular ou Netflix na TV) funcionam normalmente sem travar?', 1, 'p1'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_medio' AND step_key = 'start'), 'Olá. Se a câmera trava a imagem, o Wi-Fi está ruim. Compre um repetidor.', 0, 'p1_erro');

  -- M2.1.E Node: p1_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_cameras_medio', 'p1_erro', 'Eu não vou comprar repetidor sem antes vocês testarem meu sinal! Vocês querem que o cliente gaste à toa.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_medio' AND step_key = 'p1_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_medio' AND step_key = 'p1_erro'), 'Peço desculpas pelo mal-entendido, Mariana. Vamos analisar. Outros aparelhos em casa navegam sem travamento na internet?', 1, 'p1'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_medio' AND step_key = 'p1_erro'), 'O sinal de Wi-Fi é de responsabilidade do cliente. Tchau.', 0, 'END');

  -- M2.2 Node: p1
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_cameras_medio', 'p1', 'Sim, o YouTube no celular roda liso e as séries na Netflix em HD funcionam perfeitamente sem travar nada. Só o monitoramento da câmera que fica engasgando.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_medio' AND step_key = 'p1');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_medio' AND step_key = 'p1'), 'Entendido, Mariana. Como a Netflix e o YouTube funcionam perfeitamente, a sua conexão Sebratel está recebendo e processando dados em alta definição de forma estável. Você sabe me dizer em qual resolução a imagem da câmera está configurada no app: HD (alta definição) ou SD (definição padrão)?', 1, 'p2'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_medio' AND step_key = 'p1'), 'Ah, então a internet está ótima e você está reclamando sem motivo. Procure a marca da câmera.', 0, 'p2_erro');

  -- M2.2.E Node: p2_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_cameras_medio', 'p2_erro', 'Eu quero assistir em boa qualidade! O suporte técnico da Sebratel devia ter interesse em resolver meu tráfego.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_medio' AND step_key = 'p2_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_medio' AND step_key = 'p2_erro'), 'Desculpe-me, Mariana. Vamos analisar a qualidade de fluxo da câmera. Ela está transmitindo em HD ou SD no aplicativo?', 1, 'p2'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_medio' AND step_key = 'p2_erro'), 'Se recusa a responder à triagem basica. Tchau.', 0, 'END');

  -- M2.3 Node: p2
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_cameras_medio', 'p2', 'Ela está configurada como "HD" no aplicativo. Eu mudei para "SD", o travamento diminuiu bastante, mas ainda dá pequenas engasgadas a cada 30 segundos. Eu queria em HD porque a imagem fica mais nítida.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_medio' AND step_key = 'p2');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_medio' AND step_key = 'p2'), 'Compreendo, Mariana. O fluxo HD de câmeras exige uma taxa de upload de dados muito estável, e oscilações no Wi-Fi local afetam diretamente isso. Você sabe me dizer quantas barrinhas de sinal de Wi-Fi a câmera indica nas configurações do app dela?', 1, 'p3'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_medio' AND step_key = 'p2'), 'Se em SD funciona e HD trava, seu plano de internet Sebratel é muito baixo. Mude de plano.', 0, 'p3_erro');

  -- M2.3.E Node: p3_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_cameras_medio', 'p3_erro', 'Eu já tenho o plano de 500 Mega! Não pode ser plano baixo para uma câmera de segurança simples.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_medio' AND step_key = 'p3_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_medio' AND step_key = 'p3_erro'), 'Você está certa, Mariana. 500 Mega é mais que suficiente. Vamos verificar a intensidade do sinal Wi-Fi que a câmera está recebendo. O aplicativo indica quantas barras de sinal?', 1, 'p3'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_medio' AND step_key = 'p3_erro'), 'Sem upgrade de plano não há o que fazer. Encerrando.', 0, 'END');

  -- M2.4 Node: p3
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_cameras_medio', 'p3', 'Aparece apenas uma barrinha de sinal Wi-Fi no aplicativo da câmera. Ela fica presa na parede no final do corredor, e o roteador fica na sala.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_medio' AND step_key = 'p3');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_medio' AND step_key = 'p3'), 'Excelente! Uma barrinha indica sinal fraco, o que explica os travamentos em HD, pois os pacotes de dados de upload sofrem perdas constantes na distância. Para testarmos a estabilidade física do sinal, você teria como aproximar a câmera temporariamente do roteador Sebratel e testar se ela roda liso em HD?', 1, 'p4'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_medio' AND step_key = 'p3'), 'Se só tem uma barrinha, compre um cabo de fibra óptica particular e passe pelo teto.', 0, 'p4_erro');

  -- M2.4.E Node: p4_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_cameras_medio', 'p4_erro', 'Eu não vou furar teto! Não tem como testar de forma mais fácil antes de mexer na instalação?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_medio' AND step_key = 'p4_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_medio' AND step_key = 'p4_erro'), 'Peço desculpas. Sim, podemos fazer um teste aproximando a câmera temporariamente do roteador, ligando em uma tomada próxima na sala. Pode fazer esse teste?', 1, 'p4'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_medio' AND step_key = 'p4_erro'), 'Se não quer cabear, não há o que fazer. Tchau.', 0, 'END');

  -- M2.5 Node: p4
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_cameras_medio', 'p4', 'Retirei ela do suporte e liguei na tomada da sala do lado do roteador. O sinal subiu para 3 barrinhas (cheio). Abri o aplicativo em HD e a imagem carregou instantaneamente, liso e sem travar nada! Mas eu preciso que ela funcione no corredor, como resolvo?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_medio' AND step_key = 'p4');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_medio' AND step_key = 'p4'), 'Excelente, Mariana! O teste isolou o problema: a conexão Sebratel está impecável, mas o Wi-Fi perde força devido à distância e paredes até o corredor. Para resolver no corredor, a melhor solução é a instalação de um repetidor de sinal Wi-Fi no meio do caminho ou passar um cabo de rede até ela. Deseja agendar uma visita do nosso técnico para que ele analise e ofereça a melhor solução física?', 1, 'p5'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_medio' AND step_key = 'p4'), 'Se funciona na sala, então deixe a câmera instalada na sala de vez.', 0, 'p5_erro');

  -- M2.5.E Node: p5_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_cameras_medio', 'p5_erro', 'Eu preciso monitorar o corredor de entrada, não a sala! Que suporte sem lógica.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_medio' AND step_key = 'p5_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_medio' AND step_key = 'p5_erro'), 'Peço desculpas. Deseja que eu agende uma visita técnica para que nosso técnico faça a análise física e te indique a instalação de um repetidor ou cabeamento no corredor?', 1, 'p5'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_medio' AND step_key = 'p5_erro'), 'Infelizmente é isso. Encerrando o chat.', 0, 'END');

  -- M2.6 Node: p5
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_cameras_medio', 'p5', 'Quero sim a visita técnica. Mas me diga, se o técnico vier aqui e ver que a fiação e o roteador de vocês estão normais, eu terei algum custo?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_medio' AND step_key = 'p5');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_medio' AND step_key = 'p5'), 'Sim, Mariana. Se a nossa rede física e roteador estiverem operando com 100% de performance, e a instabilidade for de sinal fraco devido à distância local da sua câmera de segurança de terceiros, poderá ser cobrada uma taxa de visita improdutiva. Você concorda com essa condição para o agendamento?', 1, 'p6'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_medio' AND step_key = 'p5'), 'Não há custo nenhum. Nosso técnico resolve tudo de graça.', 0, 'p6_erro');

  -- M2.6.E Node: p6_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_cameras_medio', 'p6_erro', 'O técnico veio aqui e cobrou taxa na fatura depois! Eu não sabia de nada disso e não aceito!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_medio' AND step_key = 'p6_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_medio' AND step_key = 'p6_erro'), 'Peço desculpas. Eu informo agora: caso a rede esteja normal, poderá ser cobrada uma taxa de visita improdutiva. Deseja manter o agendamento ciente disso?', 1, 'p6'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_medio' AND step_key = 'p6_erro'), 'Não posso fazer nada sobre a taxa. Tchau.', 0, 'END');

  -- M2.7 Node: p6
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_cameras_medio', 'p6', 'Concordo sim. Se ele puder certificar que a rede física de vocês está 100%, eu mesma compro um repetidor no mercado e coloco no corredor. Qual o dia disponível?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_medio' AND step_key = 'p6');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_medio' AND step_key = 'p6'), 'Excelente atitude, Mariana! Temos horários disponíveis para amanhã. Prefere o período da manhã (8h às 12h) ou da tarde (13h às 18h)?', 1, 'p7'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_medio' AND step_key = 'p6'), 'Temos qualquer horário. Fique em casa esperando.', 0, 'p7_erro');

  -- M2.8 Node: p7
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_cameras_medio', 'p7', 'Pode agendar para o período da manhã, por favor.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_medio' AND step_key = 'p7');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_medio' AND step_key = 'p7'), 'Agendamento confirmado para amanhã no período da manhã! O número de telefone cadastrado com final 5543 continua ativo para contato?', 1, 'p8'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_medio' AND step_key = 'p7'), 'Agendado. Tchau.', 0, 'END');

  -- M2.9 Node: p8
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_cameras_medio', 'p8', 'Sim, esse celular está ativo sim. O técnico liga antes de passar?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_medio' AND step_key = 'p8');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_medio' AND step_key = 'p8'), 'Sim, Mariana. Nosso técnico ligará cerca de 20 minutos antes de chegar na residência para garantir que você esteja no local. Anote o protocolo da visita agendada: 43292-VT. Posso ajudar em mais alguma questão?', 1, 'p9'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_medio' AND step_key = 'p8'), 'Ele não liga não, só vai direto. Tchau.', 0, 'END');

  -- M2.10 Node: p9
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_cameras_medio', 'p9', 'Não, só isso. Muito obrigado pela paciência e pelo excelente atendimento técnico.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_medio' AND step_key = 'p9');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_medio' AND step_key = 'p9'), 'Por nada, Mariana! É nossa satisfação poder te auxiliar nos diagnósticos de conectividade. Desejo um ótimo monitoramento das câmeras e uma excelente semana!', 1, 'END'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_medio' AND step_key = 'p9'), 'Tchau.', 0, 'END');


  -- ====================================================================
  -- SCENARIO 3: sebratel_cameras_dificil (Difícil: 16 decisões)
  -- ====================================================================
  
  -- D3.1 Node: start
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_cameras_dificil', 'start', 'Boa noite. Estou com problemas graves de conexão na Sebratel. Minhas 4 câmeras de segurança instaladas no quintal caem todas as noites exatamente a partir das 19h. Durante o dia elas funcionam perfeitamente. Se vocês não resolverem isso hoje, vou cancelar minha internet!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_dificil' AND step_key = 'start');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_dificil' AND step_key = 'start'), 'Olá, Haroldo! Sou do suporte avançado da Sebratel. Lamento muito pelo inconveniente do desligamento noturno. Para começarmos a analisar, outros aparelhos na sua casa (como celulares ou computadores) também perdem internet ou ficam lentos a partir das 19h?', 1, 'p1'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_dificil' AND step_key = 'start'), 'Olá. Se caem só à noite, seu Wi-Fi está sobrecarregado. Desligue seus celulares para liberar a rede.', 0, 'p1_erro');

  -- D3.1.E Node: p1_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_cameras_dificil', 'p1_erro', 'Como vou desligar meus celulares? Eu pago 1 GB de velocidade justamente para usar tudo ao mesmo tempo! Suporte inútil.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_dificil' AND step_key = 'p1_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_dificil' AND step_key = 'p1_erro'), 'Peço desculpas pela forma de me expressar. Fui infeliz. Vamos investigar: outros aparelhos também perdem sinal ou ficam lentos após as 19h?', 1, 'p1'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_dificil' AND step_key = 'p1_erro'), 'Infelizmente é isso. Encerrando suporte.', 0, 'END');

  -- D3.2 Node: p1
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_cameras_dificil', 'p1', 'Não, os celulares, computadores e a Smart TV da sala navegam normalmente e sem nenhuma lentidão à noite. Apenas as 4 câmeras de segurança ficam offline ou travando no aplicativo.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_dificil' AND step_key = 'p1');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_dificil' AND step_key = 'p1'), 'Certo, Haroldo. Isso nos dá uma grande pista técnica: o link físico de fibra da Sebratel está 100% saudável e operando perfeitamente. Vamos investigar o tráfego de upload. Você sabe me dizer se as câmeras transmitem o sinal em HD (alta definição) ou SD (definição padrão)?', 1, 'p2'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_dificil' AND step_key = 'p1'), 'Ah, então a internet está ótima. O problema é dos servidores das suas câmeras que devem estar lentos à noite.', 0, 'p2_erro');

  -- D3.2.E Node: p2_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_cameras_dificil', 'p2_erro', 'O servidor da câmera é da Intelbras, eles garantiram que está normal. O problema de rota é na rede de vocês!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_dificil' AND step_key = 'p2_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_dificil' AND step_key = 'p2_erro'), 'Entendido. Vamos verificar as resoluções de transmissão das câmeras. Elas estão configuradas em HD ou SD no aplicativo?', 1, 'p2'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_dificil' AND step_key = 'p2_erro'), 'A Intelbras que resolva então. Finalizando atendimento.', 0, 'END');

  -- D3.3 Node: p2
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_cameras_dificil', 'p2', 'Todas as 4 câmeras estão configuradas em HD. Elas são novas e gravam em alta definição 1080p.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_dificil' AND step_key = 'p2');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_dificil' AND step_key = 'p2'), 'Certo, Haroldo. 4 câmeras transmitindo simultaneamente em HD 1080p exigem cerca de 16 a 20 Mbps constantes apenas de taxa de **upload** da sua internet. Além disso, à noite as câmeras acendem os LEDs infravermelhos para a visão noturna, o que aumenta consideravelmente o consumo de energia da câmera e pode reduzir a sensibilidade do receptor Wi-Fi delas. Para testarmos, seria possível temporariamente alterar a resolução de 2 câmeras para SD à noite para ver se a instabilidade reduz?', 1, 'p3'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_dificil' AND step_key = 'p2'), '4 câmeras HD é muita coisa. Seu Wi-Fi residencial não aguenta. Desligue 3 delas e deixe só uma.', 0, 'p3_erro');

  -- D3.3.E Node: p3_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_cameras_dificil', 'p3_erro', 'Eu preciso das 4 câmeras filmando o quintal por segurança! Não vou desligar nenhuma. Vocês têm que dar estabilidade!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_dificil' AND step_key = 'p3_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_dificil' AND step_key = 'p3_erro'), 'Peço desculpas. Vamos tentar fazer um teste rápido alterando temporariamente a resolução de transmissão de 2 câmeras para SD à noite para fins de diagnóstico. Pode ser?', 1, 'p3'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_dificil' AND step_key = 'p3_erro'), 'Se não quer testar, então as câmeras continuarão caindo. Tchau.', 0, 'END');

  -- D3.4 Node: p3
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_cameras_dificil', 'p3', 'Mudei duas delas para SD aqui no app da Intelbras... as outras duas que ficaram em HD continuam caindo do mesmo jeito, e as de SD também começaram a travar agora pouco. Não adiantou muito.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_dificil' AND step_key = 'p3');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_dificil' AND step_key = 'p3'), 'Excelente teste, Haroldo. Isso nos mostra que não é saturação pura de tráfego de dados (upload). Pode haver uma interferência grave no canal do Wi-Fi local à noite, quando as redes dos vizinhos estão mais ativas. Você tem como verificar se as câmeras estão conectadas na rede de 2.4GHz ou 5GHz do roteador?', 1, 'p4'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_dificil' AND step_key = 'p3'), 'Bom, então se tudo trava o seu roteador deve estar estragado. Compre outro.', 0, 'p4_erro');

  -- D3.4.E Node: p4_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_cameras_dificil', 'p4_erro', 'O roteador é novo de vocês, da Sebratel! Como diz que está quebrado? Quero um técnico aqui para trocar agora!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_dificil' AND step_key = 'p4_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_dificil' AND step_key = 'p4_erro'), 'Peço desculpas. O roteador está saudável nos testes de sistema. Vamos verificar a rede de conexão das câmeras. Elas conectam na rede 2.4G ou 5G?', 1, 'p4'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_dificil' AND step_key = 'p4_erro'), 'Não faremos troca de equipamento sem necessidade comprovada. Encerrando.', 0, 'END');

  -- D3.5 Node: p4
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_cameras_dificil', 'p4', 'Elas só suportam a rede de 2.4G. Nas configurações da câmera mostra que elas não encontram a rede de 5G de vocês de jeito nenhum.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_dificil' AND step_key = 'p4');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_dificil' AND step_key = 'p4'), 'Compreendo perfeitamente, Haroldo. Dispositivos inteligentes (IoT) quase sempre operam na frequência de 2.4GHz, que tem maior alcance mas sofre com interferência de vizinhos (especialmente à noite, quando o uso aumenta na região). Eu posso fazer uma alteração manual do canal do Wi-Fi 2.4GHz no seu roteador Sebratel aqui pelo sistema para testarmos um canal mais limpo. Pode aguardar 1 minuto enquanto faço o procedimento?', 1, 'p5'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_dificil' AND step_key = 'p4'), 'Se só tem 2.4G, a interferência é inevitável à noite. A Sebratel não se responsabiliza pelo sinal do ar.', 0, 'p5_erro');

  -- D3.5.E Node: p5_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_cameras_dificil', 'p5_erro', 'Como não se responsabiliza? Vocês que configuraram a rede! Quero cancelar essa internet!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_dificil' AND step_key = 'p5_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_dificil' AND step_key = 'p5_erro'), 'Peço desculpas. Deixe-me tentar otimizar a sua rede 2.4G mudando o canal Wi-Fi remotamente pelo sistema para uma frequência livre. Pode aguardar um minuto enquanto realizo?', 1, 'p5'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_dificil' AND step_key = 'p5_erro'), 'Encaminhando para o setor de cancelamento então. Tenha um bom dia.', 0, 'END');

  -- D3.6 Node: p5
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_cameras_dificil', 'p5', 'Aguardei aqui. O roteador reiniciou e o sinal já voltou no meu celular. Abri o aplicativo das câmeras, mas duas delas continuam caindo e mostrando offline nas imagens à noite.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_dificil' AND step_key = 'p5');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_dificil' AND step_key = 'p5'), 'Entendido. Já que a alteração de canais não resolveu a queda de todas, o problema pode estar no consumo elétrico das câmeras ou na atenuação física do Wi-Fi devido às paredes externas do quintal. As duas câmeras que caem ficam mais distantes do roteador do que as outras duas que permaneceram online?', 1, 'p6'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_dificil' AND step_key = 'p5'), 'Se mudou o canal e continua caindo, a fiação delas na rua deve estar com curto elétrico. Chame um eletricista.', 0, 'p6_erro');

  -- D3.6.E Node: p6_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_cameras_dificil', 'p6_erro', 'Não tem curto elétrico nenhum, elas funcionam o dia todo! Vocês inventam desculpas para não mandar o técnico.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_dificil' AND step_key = 'p6_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_dificil' AND step_key = 'p6_erro'), 'Peço desculpas. Vamos analisar a posição física das duas que caem. Elas ficam mais distantes do roteador?', 1, 'p6'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_dificil' AND step_key = 'p6_erro'), 'Se não concorda, encerro por aqui. Tenha uma boa noite.', 0, 'END');

  -- D3.7 Node: p6
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_cameras_dificil', 'p6', 'Sim, as duas que ficam offline são as da piscina e do portão dos fundos. As duas da frente continuam online. O sinal delas fica oscilando entre uma e duas barrinhas no app. Tem como mandar um técnico resolver isso na fiação ou no roteador?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_dificil' AND step_key = 'p6');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_dificil' AND step_key = 'p6'), 'Compreendo, Haroldo. Câmeras no quintal sofrem com barreiras severas (como paredes de tijolo e concreto úmido). À noite, com o acendimento do infravermelho de visão noturna, elas consomem mais energia e a placa Wi-Fi perde potência de recepção, causando quedas constantes. Para certificar que o roteador Sebratel e fiação da fibra estão com performance 100%, posso agendar uma visita técnica. Tudo bem?', 1, 'p7'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_dificil' AND step_key = 'p6'), 'Não enviamos técnico se as da frente funcionam. A internet está normal, compre repetidores.', 0, 'p7_erro');

  -- D3.7.E Node: p7_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_cameras_dificil', 'p7_erro', 'Eu exijo o suporte técnico da Sebratel na minha casa! Se vocês se negam a mandar suporte físico, vou cancelar tudo!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_dificil' AND step_key = 'p7_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_dificil' AND step_key = 'p7_erro'), 'Peço desculpas. Eu posso agendar a visita do técnico sim. Deseja realizar o agendamento técnico?', 1, 'p7'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_dificil' AND step_key = 'p7_erro'), 'Vou transferir para o setor de cancelamento então. Passar bem.', 0, 'END');

  -- D3.8 Node: p7
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_cameras_dificil', 'p7', 'Quero sim o técnico aqui. Se ele vier e identificar que a internet de vocês está 100%, o que acontece com a visita?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_dificil' AND step_key = 'p7');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_dificil' AND step_key = 'p7'), 'Caso o técnico faça os testes de potência e velocidade no modem Sebratel e comprove que o link está perfeito, e que a queda é causada por perda de sinal natural do Wi-Fi devido às barreiras físicas da sua residência até as câmeras externas de segurança, poderá haver cobrança de taxa de visita improdutiva na próxima fatura. Você concorda com essa condição?', 1, 'p8'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_dificil' AND step_key = 'p7'), 'Se estiver tudo normal a visita é de graça. Pode agendar.', 0, 'p8_erro');

  -- D3.8.E Node: p8_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_cameras_dificil', 'p8_erro', 'Eu não aceito taxa de visita de jeito nenhum! A internet tem que cobrir a casa toda!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_dificil' AND step_key = 'p8_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_dificil' AND step_key = 'p8_erro'), 'Entendo perfeitamente. A taxa de visita improdutiva só é cobrada caso o sinal contratado esteja impecável no modem principal da Sebratel. Deseja manter o agendamento sob esta regra?', 1, 'p8'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_dificil' AND step_key = 'p8_erro'), 'Se não concorda com os termos, não agendo. Vou encerrar.', 0, 'END');

  -- D3.9 Node: p8
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_cameras_dificil', 'p8', 'Estou de acordo sim. Se o teste dele no modem der 100% eu mesmo compro um repetidor externo para o quintal. Qual o dia disponível para a visita?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_dificil' AND step_key = 'p8');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_dificil' AND step_key = 'p8'), 'Excelente atitude e raciocínio técnico, Haroldo! Temos visitas para amanhã. Qual o melhor dia da semana para você receber o técnico: segunda, quarta ou sexta-feira?', 1, 'p9'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_dificil' AND step_key = 'p8'), 'Qualquer dia. Tchau.', 0, 'END');

  -- D3.10 Node: p9
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_cameras_dificil', 'p9', 'Pode ser na próxima segunda-feira. Qual o período em que ele passa?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_dificil' AND step_key = 'p9');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_dificil' AND step_key = 'p9'), 'Para segunda-feira, temos janelas de atendimento. Você prefere no período da manhã (8h às 12h) ou no período da tarde (13h às 18h)?', 1, 'p10'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_dificil' AND step_key = 'p9'), 'Ele passa o dia todo, não temos hora marcada. Fique esperando.', 0, 'p10_erro');

  -- D3.10.E Node: p10_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_cameras_dificil', 'p10_erro', 'Eu trabalho fora de casa na segunda, só posso receber em horários definidos!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_dificil' AND step_key = 'p10_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_dificil' AND step_key = 'p10_erro'), 'Entendo perfeitamente, Haroldo. Desculpe. Temos a janela do período da manhã ou da tarde. Qual fica mais viável?', 1, 'p10'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_dificil' AND step_key = 'p10_erro'), 'Se não tem tempo de esperar, não enviamos. Tchau.', 0, 'END');

  -- D3.11 Node: p10
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_cameras_dificil', 'p10', 'Prefiro no período da manhã, pois meu cunhado estará em casa nesse horário.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_dificil' AND step_key = 'p10');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_dificil' AND step_key = 'p10'), 'Confirmado para segunda-feira à tarde. Para que nossa equipe consiga contatar você no dia, seu telefone cadastrado com final 3211 continua ativo?', 1, 'p11'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_dificil' AND step_key = 'p10'), 'Agendado. Fique com o celular ligado.', 0, 'END');

  -- D3.12 Node: p11
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_cameras_dificil', 'p11', 'Sim, esse celular está ativo sim. O técnico liga antes de passar?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_dificil' AND step_key = 'p11');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_dificil' AND step_key = 'p11'), 'Sim, Haroldo. Nosso técnico ligará cerca de 20 minutos antes de chegar na residência para garantir que você esteja no local. Anote o protocolo da visita agendada: 98112-VT. Posso ajudar em mais alguma questão?', 1, 'p12'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_dificil' AND step_key = 'p11'), 'Ele não liga não, só vai direto. Tchau.', 0, 'END');

  -- D3.13 Node: p12
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_cameras_dificil', 'p12', 'O protocolo está anotado sim. Se eu quiser alterar a data da visita depois, eu posso falar com você de novo?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_dificil' AND step_key = 'p12');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_dificil' AND step_key = 'p12'), 'Sim, Haroldo. Caso precise reagendar, basta entrar em contato com nossa central ou pelo chat Sebratel informando esse mesmo protocolo que acabei de passar para realizarmos a alteração sem custos adicionais. Tudo bem?', 1, 'p13'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_dificil' AND step_key = 'p12'), 'Pode sim. Tchau.', 0, 'END');

  -- D3.14 Node: p13
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_cameras_dificil', 'p13', 'Tudo bem! Anotado. Vocês foram muito atenciosos com esse diagnóstico complexo de Wi-Fi e upload.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_dificil' AND step_key = 'p13');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_dificil' AND step_key = 'p13'), 'Agradeço muito pelo feedback, Haroldo! Nosso compromisso na Sebratel é garantir a melhor experiência na sua conexão. Desejo um excelente monitoramento e uma ótima noite!', 1, 'p14'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_dificil' AND step_key = 'p13'), 'Obrigado. Tchau.', 0, 'END');

  -- D3.15 Node: p14
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_cameras_dificil', 'p14', 'Obrigada! Vou avaliar com nota máxima. Tchau!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_dificil' AND step_key = 'p14');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_dificil' AND step_key = 'p14'), 'Muito obrigado! Tenha um ótimo descanso. Atendimento finalizado.', 1, 'END'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_cameras_dificil' AND step_key = 'p14'), 'Tchau.', 0, 'END');

END $$;
