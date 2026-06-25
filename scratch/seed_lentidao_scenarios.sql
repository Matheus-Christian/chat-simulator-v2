-- ====================================================================
-- SEED SCRIPT: SEBRATEL LENTIDÃO REMODELED SCENARIOS
-- ====================================================================

-- 1. Limpar cenários anteriores de Lentidão para evitar duplicações/órfãos
DELETE FROM public.scenarios WHERE category_name = 'Lentidão' OR id IN ('sebratel_lentidao_facil', 'sebratel_lentidao_medio', 'sebratel_lentidao_dificil');

-- 2. Garantir que a categoria Lentidão existe no contexto Sebratel
INSERT INTO public.categories (name, practices, steps, suggestions)
VALUES (
  'Lentidão',
  ARRAY[
    'Acolher o cliente cordialmente e investigar a abrangência da lentidão',
    'Explicar a diferença de estabilidade entre cabo de rede (RJ45) e Wi-Fi',
    'Explicar o impacto físico de barreiras (paredes de banheiro, espelhos) no sinal Wi-Fi',
    'Orientar o reinício elétrico do roteador Sebratel para limpeza de canais e cache local',
    'Diagnosticar consumo em segundo plano (Steam, Torrents, Backups automáticos de nuvem)',
    'Esclarecer sobre a taxa de Visita Técnica Improdutiva quando o sinal da operadora está perfeito',
    'Agendar a visita técnica com protocolo estruturado e janelas de horário'
  ],
  ARRAY[
    'Saudação atenciosa e triagem da lentidão em múltiplos dispositivos',
    'Explicação sobre propagação de ondas de Wi-Fi e atenuação física',
    'Orientação para teste de ping contínuo (ping -t) no computador',
    'Isolamento de tráfego interno (downloads/uploads em segundo plano)',
    'Explicação didática sobre bufferbloat na rede residencial',
    'Finalização com agendamento técnico e explicação de taxas'
  ],
  ARRAY[
    'Verificar se a lentidão ocorre no cabo ou apenas no Wi-Fi',
    'Executar teste de ping para 8.8.8.8 no CMD',
    'Pausar downloads e backups em segundo plano durante a triagem',
    'Agendar visita técnica explicando a taxa de improdutividade'
  ]
) ON CONFLICT (name) DO UPDATE SET 
  practices = EXCLUDED.practices,
  steps = EXCLUDED.steps,
  suggestions = EXCLUDED.suggestions;

-- 3. Inserir os 3 novos cenários (1 para cada nível)
INSERT INTO public.scenarios (id, category_name, title, client_name, client_avatar, nivel)
VALUES
  ('sebratel_lentidao_facil', 'Lentidão', 'Lentidão Localizada - Sinal Wi-Fi com Barreiras', 'Marcos Aurélio', NULL, 1),
  ('sebratel_lentidao_medio', 'Lentidão', 'Ping Alto e Lag em Jogos Online (Bufferbloat)', 'Gerson Nogueira', NULL, 2),
  ('sebratel_lentidao_dificil', 'Lentidão', 'Lentidão Geral - Saturação por Backup em Nuvem', 'Jorge Assis', NULL, 3)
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
  -- SCENARIO 1: sebratel_lentidao_facil (Fácil: 6 decisões)
  -- ====================================================================
  
  -- F1.1 Node: start
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_lentidao_facil', 'start', 'Olá, minha internet está muito lenta no quarto, mal carrega o Instagram. Podem dar uma olhada?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_facil' AND step_key = 'start');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_facil' AND step_key = 'start'), 'Olá, Marcos! Sou o suporte técnico da Sebratel e vou te ajudar. A lentidão ocorre apenas no seu quarto ou nos outros cômodos da casa também?', 1, 'p1'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_facil' AND step_key = 'start'), 'Olá. Se está lenta, mude de plano para um mais caro que resolve.', 0, 'p1_erro');

  -- F1.1.E Node: p1_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_lentidao_facil', 'p1_erro', 'Mudar de plano? Mas eu já pago caro! Como você diz isso sem nem testar a minha linha?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_facil' AND step_key = 'p1_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_facil' AND step_key = 'p1_erro'), 'Peço desculpas pela abordagem direta, Marcos. Vamos realizar um diagnóstico. A lentidão é apenas no quarto ou em outros cômodos também?', 1, 'p1'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_facil' AND step_key = 'p1_erro'), 'Se não quer mudar de plano, não consigo te ajudar. Tenha um bom dia.', 0, 'END');

  -- F1.2 Node: p1
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_lentidao_facil', 'p1', 'Na sala, perto do roteador, funciona super bem e rápido. Só no meu quarto que fica travando e demorando para abrir.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_facil' AND step_key = 'p1');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_facil' AND step_key = 'p1'), 'Entendi, Marcos! Isso nos mostra que o sinal da Sebratel que chega na sua residência está saudável, e a dificuldade é a cobertura do Wi-Fi local. O seu quarto fica muito longe do roteador? Há muitas paredes ou barreiras no caminho?', 1, 'p2'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_facil' AND step_key = 'p1'), 'Se na sala está bom, então a internet está ótima. O problema é o seu celular que está ruim.', 0, 'p2_erro');

  -- F1.2.E Node: p2_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_lentidao_facil', 'p2_erro', 'Meu celular é novo e funciona perfeitamente em qualquer outra rede Wi-Fi, menos aqui no quarto!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_facil' AND step_key = 'p2_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_facil' AND step_key = 'p2_erro'), 'Peço desculpas pelo mal-entendido, Marcos. Vamos analisar a distância física. O roteador fica muito longe do quarto ou tem muitas paredes de obstáculo?', 1, 'p2'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_facil' AND step_key = 'p2_erro'), 'Se não aceita que o aparelho é o problema, não posso fazer nada. Tchau.', 0, 'END');

  -- F1.3 Node: p2
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_lentidao_facil', 'p2', 'Fica a uns 8 metros, e tem a parede do banheiro e a do corredor bem no meio do caminho.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_facil' AND step_key = 'p2');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_facil' AND step_key = 'p2'), 'Compreendo. Paredes (principalmente de banheiros, devido a azulejos e encanamentos com água) atenuam fortemente o sinal Wi-Fi. Consegue fazer um teste aproximando-se do roteador na sala para confirmar se a velocidade normaliza?', 1, 'p3'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_facil' AND step_key = 'p2'), 'Então quebre a parede do banheiro para o sinal passar melhor. É a única forma.', 0, 'p3_erro');

  -- F1.3.E Node: p3_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_lentidao_facil', 'p3_erro', 'Quebrar a parede? Você enlouqueceu? Que tipo de suporte técnico é esse?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_facil' AND step_key = 'p3_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_facil' AND step_key = 'p3_erro'), 'Peço mil desculpas, Marcos. Foi uma colocação inadequada. O ideal é testarmos aproximando o celular do roteador na sala para ver se a lentidão desaparece. Consegue fazer esse teste?', 1, 'p3'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_facil' AND step_key = 'p3_erro'), 'Se não tem senso de humor, encerrarei o chat. Tchau.', 0, 'END');

  -- F1.4 Node: p3
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_lentidao_facil', 'p3', 'Fui para a sala e fiz o teste do lado do roteador. Carregou tudo instantaneamente e bem rápido. Mas eu preciso que funcione no quarto também.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_facil' AND step_key = 'p3');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_facil' AND step_key = 'p3'), 'Excelente! Isso confirma que a recepção no quarto está sofrendo atenuação física. Vamos realizar um reinício elétrico no roteador da Sebratel? Tire-o da tomada por 30 segundos e ligue novamente. Isso forçará o roteador a selecionar um canal de Wi-Fi mais limpo automaticamente.', 1, 'p4'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_facil' AND step_key = 'p3'), 'Certo. Então fique na sala se quiser usar a internet, pois no quarto não vai dar.', 0, 'p4_erro');

  -- F1.4.E Node: p4_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_lentidao_facil', 'p4_erro', 'Ficar na sala? Eu preciso usar no quarto para estudar à noite no computador! Vocês têm que dar um jeito!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_facil' AND step_key = 'p4_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_facil' AND step_key = 'p4_erro'), 'Desculpe, Marcos. Vamos tentar reiniciar o roteador da tomada por 30 segundos para ver se a seleção automática de canal limpa a interferência no quarto. Pode testar?', 1, 'p4'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_facil' AND step_key = 'p4_erro'), 'Não temos como mudar as leis da física. Tchau.', 0, 'END');

  -- F1.5 Node: p4
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_lentidao_facil', 'p4', 'Desliguei da tomada, esperei 30 segundos e liguei novamente. As luzes acenderam e o Wi-Fi voltou a aparecer.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_facil' AND step_key = 'p4');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_facil' AND step_key = 'p4'), 'Ótimo, Marcos! Agora, por favor, retorne ao seu quarto e faça um novo teste de navegação no Instagram. Como ficou o carregamento?', 1, 'p5'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_facil' AND step_key = 'p4'), 'Deixe ligado e tchau. Assunto resolvido.', 0, 'p5_erro');

  -- F1.5.E Node: p5_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_lentidao_facil', 'p5_erro', 'Ei, espera! Você nem me perguntou se funcionou no quarto e já quer encerrar?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_facil' AND step_key = 'p5_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_facil' AND step_key = 'p5_erro'), 'Peço desculpas pela pressa. Por favor, vá até o quarto e verifique se a navegação melhorou após a reinicialização.', 1, 'p5'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_facil' AND step_key = 'p5_erro'), 'Se ligou já deve estar funcionando. Tchau.', 0, 'END');

  -- F1.6 Node: p5
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_lentidao_facil', 'p5', 'Voltei para o quarto. Agora o Instagram carregou na hora e os stories abriram rápido! Ficou excelente!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_facil' AND step_key = 'p5');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_facil' AND step_key = 'p5'), 'Fico muito feliz, Marcos! O reinício fez o roteador Sebratel sintonizar um canal Wi-Fi mais limpo e livre de interferências. Caso no futuro a lentidão retorne no quarto, você pode realizar esse reboot simples ou avaliar a instalação de um repetidor de sinal para cobrir as barreiras. Posso ajudar em algo mais?', 1, 'p6'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_facil' AND step_key = 'p5'), 'De nada. Tchau.', 0, 'p6_erro');

  -- F1.6.E Node: p6_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_lentidao_facil', 'p6_erro', 'Que atendimento frio. Nem se despediu direito.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_facil' AND step_key = 'p6_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_facil' AND step_key = 'p6_erro'), 'Peço desculpas, Marcos. Gostaria de saber se posso ajudar com mais alguma dúvida sobre a sua internet Sebratel?', 1, 'p6'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_facil' AND step_key = 'p6_erro'), 'Tchau.', 0, 'END');

  -- F1.7 Node: p6
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_lentidao_facil', 'p6', 'Não, era só isso mesmo. Obrigado pela explicação sobre as paredes e a dica do canal!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_facil' AND step_key = 'p6');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_facil' AND step_key = 'p6'), 'Por nada, Marcos! A Sebratel agradece a preferência. Tenha uma excelente noite e ótima navegação!', 1, 'END'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_facil' AND step_key = 'p6'), 'Até logo. Tchau.', 0, 'END');


  -- ====================================================================
  -- SCENARIO 2: sebratel_lentidao_medio (Médio: 10 decisões)
  -- ====================================================================
  
  -- M2.1 Node: start
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_lentidao_medio', 'start', 'Boa tarde. Contratei a internet Sebratel para jogar online, mas meu ping está muito alto e fica dando lag no meio das partidas de Valorant. O que está acontecendo?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_medio' AND step_key = 'start');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_medio' AND step_key = 'start'), 'Olá, Gerson! Sou o suporte técnico da Sebratel e vou te ajudar a analisar essa rota. Para começarmos, seu computador está conectado ao roteador via cabo de rede ou está usando o Wi-Fi?', 1, 'p1'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_medio' AND step_key = 'start'), 'Olá. Nós não prestamos suporte para jogos online. O problema é no servidor da Riot Games.', 0, 'p1_erro');

  -- M2.1.E Node: p1_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_lentidao_medio', 'p1_erro', 'Como assim? Meus amigos estão na mesma partida jogando com ping baixo em outras operadoras! O problema é na Sebratel sim!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_medio' AND step_key = 'p1_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_medio' AND step_key = 'p1_erro'), 'Peço desculpas. Vamos investigar a sua conexão para isolar a causa. O seu computador está conectado via cabo de rede ou no Wi-Fi?', 1, 'p1'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_medio' AND step_key = 'p1_erro'), 'Então reclame com eles. Vou encerrar o atendimento.', 0, 'END');

  -- M2.2 Node: p1
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_lentidao_medio', 'p1', 'Estou usando o Wi-Fi. O roteador fica na sala e meu quarto é do lado, o sinal do Wi-Fi está cheio no Windows.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_medio' AND step_key = 'p1');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_medio' AND step_key = 'p1'), 'Entendi. Jogos online são extremamente sensíveis a perdas de pacotes milimétricas, muito comuns no Wi-Fi devido a interferências locais. Você teria um cabo de rede (RJ45) para fazermos um teste de conexão direta e isolar o Wi-Fi?', 1, 'p2'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_medio' AND step_key = 'p1'), 'Wi-Fi não serve para jogar. Compre um cabo de rede de 20 metros e passe pelo corredor da sua casa.', 0, 'p2_erro');

  -- M2.2.E Node: p2_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_lentidao_medio', 'p2_erro', 'Passar cabo no meio do corredor? Minha mãe não deixa de jeito nenhum! Tem que funcionar bem no Wi-Fi!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_medio' AND step_key = 'p2_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_medio' AND step_key = 'p2_erro'), 'Compreendo perfeitamente, Gerson. Vamos tentar fazer um teste temporário com cabo se possível, apenas para diagnóstico, ou ajustar o Wi-Fi. Você conseguiria testar com cabo por alguns minutos?', 1, 'p2'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_medio' AND step_key = 'p2_erro'), 'Se não pode usar cabo, então vai continuar travando e não há o que fazer. Tchau.', 0, 'END');

  -- M2.3 Node: p2
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_lentidao_medio', 'p2', 'Eu tenho um cabo azul aqui sim. Conectei ele agora do computador até a porta amarela do roteador Sebratel e desliguei o Wi-Fi do PC.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_medio' AND step_key = 'p2');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_medio' AND step_key = 'p2'), 'Excelente! Conectado via cabo, vamos fazer um teste de ping prático. Você consegue abrir o Prompt de Comando (CMD) do seu computador Windows?', 1, 'p3'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_medio' AND step_key = 'p2'), 'Pronto, agora jogue aí para ver se melhorou. Tchau.', 0, 'p3_erro');

  -- M2.3.E Node: p3_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_lentidao_medio', 'p3_erro', 'Eu entrei no jogo e ainda deu umas oscilações. Vocês não têm um teste mais técnico para ver a linha?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_medio' AND step_key = 'p3_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_medio' AND step_key = 'p3_erro'), 'Peço desculpas. Vamos analisar tecnicamente rodando um teste de ping pelo CMD. Pode abrir o Prompt de Comando?', 1, 'p3'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_medio' AND step_key = 'p3_erro'), 'Se travou no cabo, o problema é do seu jogo mesmo. Tchau.', 0, 'END');

  -- M2.4 Node: p3
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_lentidao_medio', 'p3', 'Abri o CMD aqui. Apareceu aquela tela preta. O que eu digito nela?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_medio' AND step_key = 'p3');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_medio' AND step_key = 'p3'), 'Digite exatamente o comando: `ping -t 8.8.8.8` e dê Enter. Deixe rodando por 15 segundos e me informe se os valores de "tempo" estão estáveis ou se há perda de pacotes.', 1, 'p4'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_medio' AND step_key = 'p3'), 'Digite `format c:` para limpar os registros antigos de rede e aperte Enter.', 0, 'p4_erro');

  -- M2.4.E Node: p4_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_lentidao_medio', 'p4_erro', 'Apareceu um aviso dizendo que isso vai apagar os arquivos do meu disco rígido! Você está tentando formatar meu PC?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_medio' AND step_key = 'p4_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_medio' AND step_key = 'p4_erro'), 'Peço mil desculpas, Gerson! Foi um erro gravíssimo de digitação da minha parte. Por favor, desconsidere. Digite `ping -t 8.8.8.8` para medirmos a latência.', 1, 'p4'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_medio' AND step_key = 'p4_erro'), 'Se não quer formatar, não sei o que fazer. Tchau.', 0, 'END');

  -- M2.5 Node: p4
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_lentidao_medio', 'p4', 'Digitei o comando. Está aparecendo várias linhas com "tempo=12ms" e "TTL=118". Está tudo entre 10ms e 15ms estável, sem nenhuma mensagem de erro.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_medio' AND step_key = 'p4');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_medio' AND step_key = 'p4'), 'Excelente! Esse teste de ping contínuo mostra que a rota da Sebratel até o servidor DNS está perfeita (12ms) e livre de perdas de pacotes físicas. Vamos checar se há consumo interno. Tem mais aparelhos consumindo internet agora?', 1, 'p5'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_medio' AND step_key = 'p4'), 'Se deu 12ms o ping está perfeito. Seu jogo está reclamando sem motivo.', 0, 'p5_erro');

  -- M2.5.E Node: p5_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_lentidao_medio', 'p5_erro', 'O ping para o Google está baixo, mas dentro do jogo ele pula para 150ms toda hora! Tem algum problema sim!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_medio' AND step_key = 'p5_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_medio' AND step_key = 'p5_erro'), 'Peço desculpas. Vamos investigar o consumo de banda na sua casa. Outros aparelhos estão conectados fazendo downloads no momento?', 1, 'p5'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_medio' AND step_key = 'p5_erro'), 'Não temos como mexer em rotas de jogos específicos. Tchau.', 0, 'END');

  -- M2.6 Node: p5
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_lentidao_medio', 'p5', 'Minha irmã está no notebook dela e meu pai está assistindo Netflix na TV da sala.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_medio' AND step_key = 'p5');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_medio' AND step_key = 'p5'), 'Entendi. Downloads e atualizações automáticas pesadas (como torrents, ou downloads na Steam) consomem toda a capacidade de processamento de pacotes da rede local, causando picos de lag (bufferbloat). Consegue checar se há downloads ativos no seu computador ou no da sua irmã?', 1, 'p6'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_medio' AND step_key = 'p5'), 'Mande sua irmã desligar o computador dela na marra para liberar a internet.', 0, 'p6_erro');

  -- M2.6.E Node: p6_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_lentidao_medio', 'p6_erro', 'Ela está fazendo o TCC da faculdade! Não posso mandar ela desligar!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_medio' AND step_key = 'p6_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_medio' AND step_key = 'p6_erro'), 'Desculpe, não quis ser inconveniente. Vamos verificar se há algum download em segundo plano no seu próprio computador que possamos ajustar. Consegue checar se a Steam ou Epic Games está aberta?', 1, 'p6'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_medio' AND step_key = 'p6_erro'), 'Então escolha: ou ela estuda ou você joga. Tchau.', 0, 'END');

  -- M2.7 Node: p6
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_lentidao_medio', 'p6', 'Fui olhar na barra de tarefas... Ah! A Steam estava aberta baixando uma atualização de jogo em segundo plano a quase 150 Mega de velocidade!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_medio' AND step_key = 'p6');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_medio' AND step_key = 'p6'), 'Aí está o motivo do ping oscilar, Gerson! Um download consumindo banda máxima satura a fila de pacotes do roteador, atrasando o tráfego do Valorant. Pode pausar essa atualização na Steam para testarmos?', 1, 'p7'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_medio' AND step_key = 'p6'), 'O problema é da Steam. Reclame com a Valve. Tchau.', 0, 'p7_erro');

  -- M2.7.E Node: p7_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_lentidao_medio', 'p7_erro', 'Mas eu preciso atualizar o jogo também! Não tem como rodar os dois juntos?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_medio' AND step_key = 'p7_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_medio' AND step_key = 'p7_erro'), 'Sim, é possível configurar um limite de velocidade na própria Steam. Mas vamos apenas pausar agora para testarmos se o ping normaliza?', 1, 'p7'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_medio' AND step_key = 'p7_erro'), 'Não é possível. Tchau.', 0, 'END');

  -- M2.8 Node: p7
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_lentidao_medio', 'p7', 'Pausei a Steam. Voltei no Valorant e o ping caiu na hora para 15ms cravado! Parou de engasgar e de travar na hora!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_medio' AND step_key = 'p7');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_medio' AND step_key = 'p7'), 'Excelente, Gerson! Para quando precisar atualizar jogos jogando, recomendo ir em Steam > Configurações > Downloads e marcar "Limitar velocidade de download" para cerca de 50 Mbps. Isso deixará banda livre suficiente para o ping não subir.', 1, 'p8'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_medio' AND step_key = 'p7'), 'Funcionou porque o sinal é bom. Agora compre um roteador gamer de 2 mil reais se quiser jogar de verdade.', 0, 'p8_erro');

  -- M2.8.E Node: p8_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_lentidao_medio', 'p8_erro', 'Um roteador de 2 mil reais? Mas a internet da Sebratel não deveria aguentar o tráfego doméstico?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_medio' AND step_key = 'p8_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_medio' AND step_key = 'p8_erro'), 'Peço desculpas pelo exagero. O roteador padrão da Sebratel é muito robusto. Apenas limitando a velocidade de download na Steam já resolve perfeitamente sem custos. Tudo bem?', 1, 'p8'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_medio' AND step_key = 'p8_erro'), 'Se não quer comprar, continue jogando com lag. Tchau.', 0, 'END');

  -- M2.9 Node: p8
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_lentidao_medio', 'p8', 'Entendi. E se eu quiser jogar no Wi-Fi futuramente, tem alguma dica para sofrer menos lag?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_medio' AND step_key = 'p8');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_medio' AND step_key = 'p8'), 'Sim! Conecte-se sempre à rede "Sebratel 5G". A rede 5GHz tem muito menos interferência e mais velocidade que a 2.4G. Só atente que o alcance dela é menor, então o ideal é jogar perto do roteador. Ficou claro?', 1, 'p9'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_medio' AND step_key = 'p8'), 'Wi-Fi nunca presta para jogar. Fique sempre no cabo e pronto.', 0, 'p9_erro');

  -- M2.9.E Node: p9_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_lentidao_medio', 'p9_erro', 'Eu jogo no celular via Wi-Fi 5G e funciona super bem!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_medio' AND step_key = 'p9_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_medio' AND step_key = 'p9_erro'), 'Correto. A rede 5G é excelente se a distância for curta e sem barreiras. Vale a pena testar no computador também. Tudo bem?', 1, 'p9'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_medio' AND step_key = 'p9_erro'), 'Se funciona no celular, jogue por ele então. Tchau.', 0, 'END');

  -- M2.10 Node: p9
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_lentidao_medio', 'p9', 'Perfeito! Vou configurar os limites de download e usar o Wi-Fi 5G no PC. Gostei muito da explicação sobre bufferbloat e o teste de ping CMD.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_medio' AND step_key = 'p9');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_medio' AND step_key = 'p9'), 'Ficamos muito contentes em ajudar a otimizar sua conexão Sebratel para os seus jogos, Gerson! Posso te ajudar em mais alguma questão?', 1, 'p10'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_medio' AND step_key = 'p9'), 'Por nada. Tchau.', 0, 'p10_erro');

  -- M2.10.E Node: p10_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_lentidao_medio', 'p10_erro', 'Vocês não vão encerrar o chamado formalmente?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_medio' AND step_key = 'p10_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_medio' AND step_key = 'p10_erro'), 'Peço desculpas. Gostaria de saber se posso ajudar em algo mais antes de finalizarmos o atendimento?', 1, 'p10'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_medio' AND step_key = 'p10_erro'), 'Não. Tchau.', 0, 'END');

  -- M2.11 Node: p10
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_lentidao_medio', 'p10', 'Só isso mesmo! Obrigado e boa noite.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_medio' AND step_key = 'p10');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_medio' AND step_key = 'p10'), 'A Sebratel agradece seu contato, Gerson. Tenha uma excelente noite e um bom divertimento nos seus jogos!', 1, 'END'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_medio' AND step_key = 'p10'), 'Boa noite. Tchau.', 0, 'END');


  -- ====================================================================
  -- SCENARIO 3: sebratel_lentidao_dificil (Difícil: 16 decisões)
  -- ====================================================================
  
  -- D3.1 Node: start
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_lentidao_dificil', 'start', 'Boa noite. Minha internet Sebratel está uma lentidão absurda há dias. Já reiniciei o roteador e continua horrível em todos os computadores e celulares da casa. Exijo um técnico presencial ou vou cancelar e ir para o Procon.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'start');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'start'), 'Olá, Jorge! Sou da equipe de suporte avançado da Sebratel. Lamento sinceramente por toda a frustração com a velocidade. Vou realizar uma triagem detalhada para resolvermos isso. A lentidão ocorre tanto no cabo de rede quanto no Wi-Fi?', 1, 'p1'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'start'), 'Olá. Se quer ir ao Procon ou cancelar, vou te transferir direto para o setor comercial.', 0, 'p1_erro');

  -- D3.1.E Node: p1_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_lentidao_dificil', 'p1_erro', 'Que absurdo! Vocês nem tentam fazer um teste técnico e já me mandam cancelar? Quero falar com o supervisor!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p1_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p1_erro'), 'Peço sinceras desculpas. Vamos realizar a triagem agora mesmo. A lentidão está ocorrendo tanto nos aparelhos conectados via cabo de rede quanto no Wi-Fi?', 1, 'p1'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p1_erro'), 'Não temos supervisor de plantão. Vou encerrar a sessão.', 0, 'END');

  -- D3.2 Node: p1
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_lentidao_dificil', 'p1', 'Em tudo! O Wi-Fi no meu celular mal carrega as fotos do WhatsApp e o computador que está conectado por cabo na sala também demora séculos para abrir páginas simples.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p1');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p1'), 'Certo, Jorge. Obrigado pelas informações. Isso indica que a lentidão afeta toda a rede local. Vou consultar os parâmetros ópticos da sua ONU (modem Sebratel) no nosso sistema para verificarmos a integridade da fibra física. Aguarda um instante?', 1, 'p2'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p1'), 'Deve ser vírus em todos os seus computadores e celulares. Passe um antivírus.', 0, 'p2_erro');

  -- D3.2.E Node: p2_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_lentidao_dificil', 'p2_erro', 'Vírus em todos os aparelhos ao mesmo tempo? Até no iPhone da minha esposa? Pare de inventar desculpas!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p2_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p2_erro'), 'Peço desculpas, Gerson. De fato, a probabilidade é baixa. Vou puxar os parâmetros de sinal da fiação óptica do modem agora para verificarmos. Aguarde por favor.', 1, 'p2'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p2_erro'), 'Se você não quer aceitar meu diagnóstico, chame suporte particular. Tchau.', 0, 'END');

  -- D3.3 Node: p2
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_lentidao_dificil', 'p2', 'Aguardando. Mas já aviso que se me cobrarem visita por problema na rede de vocês eu não vou pagar.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p2');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p2'), 'Com certeza, Jorge. Se houver falha física externa na nossa fibra ou no modem, a visita é totalmente sem custo. Consultei o sistema: a fibra está com potência excelente de -19 dBm (sinal ótimo) e sem alarmes. Para isolar o tráfego interno, consegue fazer um teste por cabo desligando o Wi-Fi do roteador por instantes?', 1, 'p3'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p2'), 'O sinal está ótimo no sistema. O problema é na sua casa e se eu mandar técnico terá taxa.', 0, 'p3_erro');

  -- M2.3.E Node: p3_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_lentidao_dificil', 'p3_erro', 'Como assim taxa se a velocidade continua lenta? Vocês podem estar com sinal bom mas com a velocidade bloqueada no sistema!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p3_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p3_erro'), 'Peço desculpas. Para descartar qualquer bloqueio ou lentidão no link da Sebratel, vamos fazer um teste via cabo de rede no PC desativando o Wi-Fi do modem temporariamente? É possível?', 1, 'p3'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p3_erro'), 'Não fazemos bloqueio. Se não aceita as condições, finalizo aqui. Tchau.', 0, 'END');

  -- D3.4 Node: p3
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_lentidao_dificil', 'p3', 'Fui no roteador e apertei o botão Wi-Fi para desligar a luz dele. Todos os celulares desconectaram. Agora o PC está sozinho conectado no cabo.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p3');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p3'), 'Perfeito, Jorge. Agora, abra o seu navegador no computador e acesse o site oficial da Anatel: `www.brasilbandalarga.com.br` para medirmos a entrega do link. Qual velocidade de download, upload e ping aparecem?', 1, 'p4'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p3'), 'Faça o teste de velocidade no site "testedevelocidadebarato.com" cheio de links patrocinados.', 0, 'p4_erro');

  -- D3.4.E Node: p4_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_lentidao_dificil', 'p4_erro', 'Esse site que você mandou está cheio de anúncios do tipo pop-up travando meu navegador! Não consigo fazer o teste!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p4_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p4_erro'), 'Peço desculpas pelo inconveniente. Use o portal oficial e limpo da Anatel: `www.brasilbandalarga.com.br` ou o Fast.com. Consegue testar nele?', 1, 'p4'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p4_erro'), 'Se seu PC trava, ele está desatualizado. Reclame com a assistência. Tchau.', 0, 'END');

  -- D3.5 Node: p4
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_lentidao_dificil', 'p4', 'Fiz o teste no Brasil Banda Larga com o cabo conectado direto. Deu 980 Mega de download, 510 Mega de upload e 4ms de ping. A velocidade deu quase o plano contratado de 1 GB (1000 Mega).', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p4');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p4'), 'Excelente resultado, Jorge! Esse teste prova que a rede física da Sebratel está operando com integridade total, entregando 980 Mega de download na porta do roteador. Agora, vamos ligar o Wi-Fi novamente e investigar o que acontece com a rede local?', 1, 'p5'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p4'), 'Se deu 980 Mega então o problema é nos seus aparelhos mesmo. Vou finalizar.', 0, 'p5_erro');

  -- D3.5.E Node: p5_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_lentidao_dificil', 'p5_erro', 'Eu não estou inventando nada! Quando ligo o Wi-Fi volta a lentidão extrema em tudo, até no PC com cabo!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p5_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p5_erro'), 'Peço desculpas. O teste de 980 Mega mostra que o link está perfeito. Vamos ativar o Wi-Fi de volta e analisar a rede local. Pode ligar o Wi-Fi?', 1, 'p5'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p5_erro'), 'Se deu a velocidade contratada, encerro a triagem por aqui. Tchau.', 0, 'END');

  -- D3.6 Node: p5
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_lentidao_dificil', 'p5', 'Liguei o Wi-Fi de volta. Os celulares da casa conectaram. E na mesma hora a lentidão voltou no computador do cabo e no meu celular também!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p5');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p5'), 'Isso é muito interessante. Significa que, assim que os dispositivos Wi-Fi conectam, algum aparelho passa a consumir toda a capacidade de envio (upload) ou recebimento (download) da rede. Há algum celular ou computador realizando uploads automáticos de fotos/vídeos para nuvem (como iCloud ou Google Fotos) ou downloads grandes?', 1, 'p6'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p5'), 'Seus aparelhos estão estragados e consumindo tudo. A culpa é da sua residência.', 0, 'p6_erro');

  -- D3.6.E Node: p6_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_lentidao_dificil', 'p6_erro', 'Aparelhos estragados? São celulares novos topo de linha! Isso não faz sentido algum!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p6_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p6_erro'), 'Desculpe-me. O termo correto é consumo de tráfego de dados. Aparelhos novos costumam realizar sincronizações automáticas volumosas. Consegue checar se há backups ativos?', 1, 'p6'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p6_erro'), 'Se não concorda, resolva com um técnico particular. Tchau.', 0, 'END');

  -- D3.7 Node: p6
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_lentidao_dificil', 'p6', 'Minha esposa comprou um celular novo hoje e deixou ele carregando na tomada. Ela comentou que ele estava sincronizando todas as fotos e vídeos do iCloud dela. Pode ser isso?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p6');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p6'), 'Com certeza, Jorge! Backups automáticos de nuvem, especialmente de fotos e vídeos antigos em celulares novos, usam 100% da taxa de UPLOAD da rede de forma ininterrupta. Como o upload fica saturado, a rede trava para todos os outros dispositivos. Poderia pedir para ela pausar o backup do iCloud por 2 minutos para testar?', 1, 'p7'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p6'), 'A nuvem não consome upload. Deve ser outra coisa no roteador. Vou alterar o canal remoto.', 0, 'p7_erro');

  -- D3.7.E Node: p7_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_lentidao_dificil', 'p7_erro', 'Você mudou o canal aí e agora desconectou todos os meus aparelhos! Que confusão!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p7_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p7_erro'), 'Peço desculpas. Voltei a configuração. O iCloud consome sim muito upload. Por favor, peça para ela pausar o backup do iCloud temporariamente no celular. Pode fazer isso?', 1, 'p7'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p7_erro'), 'Então aguarde sincronizar o roteador. Vou encerrar.', 0, 'END');

  -- D3.8 Node: p7
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_lentidao_dificil', 'p7', 'Pedi para ela pausar o backup nas configurações do iCloud. Aguardei 30 segundos... Nossa! A internet nos celulares e no meu computador voltou a voar instantaneamente! Tudo abriu na hora!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p7');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p7'), 'Excelente diagnóstico! Identificamos o vilão da lentidão: o backup do iCloud estava consumindo todo o upload do link da casa. Mas me diga, você tem alguma dúvida de como evitar que isso ocorra novamente no uso diário?', 1, 'p8'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p7'), 'Viu só? O problema era do seu lado. Pare de culpar a Sebratel da próxima vez.', 0, 'p8_erro');

  -- D3.8.E Node: p8_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_lentidao_dificil', 'p8_erro', 'Eu não sou técnico para adivinhar isso! Um suporte de verdade deveria explicar de forma polida!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p8_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p8_erro'), 'Peço sinceras desculpas pelo tom inadequado. O importante é que identificamos a origem. Gostaria que eu te explicasse como configurar o celular para evitar isso?', 1, 'p8'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p8_erro'), 'Se achou ruim, reclame. Tchau.', 0, 'END');

  -- D3.9 Node: p8
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_lentidao_dificil', 'p8', 'Como eu posso evitar isso? Quando ela ligar o backup de novo, vai travar tudo novamente?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p8');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p8'), 'Sim, Jorge. Para evitar, recomendo configurar o backup do iCloud no celular dela para rodar apenas de madrugada (deixando o celular carregando na tomada nesse horário), ou ativar o modo "Economia de Dados" no menu do Wi-Fi do próprio aparelho, o que limita sincronizações pesadas de fundo. Tudo bem?', 1, 'p9'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p8'), 'Sim, vai travar. Deixe o celular dela desligado do Wi-Fi para sempre.', 0, 'p9_erro');

  -- D3.9.E Node: p9_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_lentidao_dificil', 'p9_erro', 'Celular desligado do Wi-Fi para sempre? Que solução mais absurda!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p9_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p9_erro'), 'Peço desculpas. A melhor alternativa é agendar o backup para a madrugada ou usar o modo Economia de Dados no Wi-Fi do celular. Deseja que eu prossiga com a triagem técnica?', 1, 'p9'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p9_erro'), 'Se achou absurdo, sinto muito. Tchau.', 0, 'END');

  -- D3.10 Node: p9
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_lentidao_dificil', 'p9', 'Perfeito, vou configurar isso de madrugada. Mas me diga, eu ainda gostaria que um técnico viesse dar uma olhada na fiação física do meu corredor. É possível agendar?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p9');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p9'), 'Sim, Jorge, podemos sim realizar o agendamento técnico. No entanto, é importante informar que, caso nosso técnico compareça e certifique que o sinal óptico e a velocidade estão normais diretamente no roteador Sebratel, haverá a cobrança de uma taxa de Visita Técnica Improdutiva de R$ 90,00 na sua fatura. Tudo bem?', 1, 'p10'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p9'), 'Não enviamos técnico para quem já está com a velocidade contratada correta. Se vire.', 0, 'p10_erro');

  -- D3.10.E Node: p10_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_lentidao_dificil', 'p10_erro', 'Como não enviam? Eu pago a internet todo mês e exijo suporte presencial para vistoriar meus cabos!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p10_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p10_erro'), 'Desculpe-me. Nós enviamos sim. Apenas informei sobre a taxa de R$ 90,00 caso a rede esteja normal. Deseja prosseguir com o agendamento?', 1, 'p10'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p10_erro'), 'Não mandamos e acabou. Tchau.', 0, 'END');

  -- D3.11 Node: p10
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_lentidao_dificil', 'p10', 'Eu entendo a questão da taxa e aceito, pois quero garantir que o cabeamento no meu forro do corredor não esteja mastigado por roedores. Qual o período disponível para a visita?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p10');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p10'), 'Perfeito. Tenho disponibilidade para amanhã no período da manhã. Qual o período que fica melhor para receber o técnico: manhã (8h às 12h) ou tarde (13h às 18h)?', 1, 'p11'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p10'), 'Temos agenda apenas para o próximo mês. Aguarde o prazo.', 0, 'p11_erro');

  -- D3.11.E Node: p11_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_lentidao_dificil', 'p11_erro', 'Próximo mês? Vou abrir uma queixa na Anatel imediatamente sobre a demora no suporte!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p11_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p11_erro'), 'Peço desculpas pelo equívoco. Verifiquei e encontrei uma vaga prioritária para amanhã. Podemos agendar?', 1, 'p11'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p11_erro'), 'Abra a queixa se quiser. Encerrando.', 0, 'END');

  -- D3.12 Node: p11
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_lentidao_dificil', 'p11', 'Quero amanhã no período da manhã, por favor. Minha esposa estará em casa para recebê-lo.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p11');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p11'), 'Confirmado, Jorge! Agendado para amanhã no período da manhã (8h às 12h). O número de telefone cadastrado com final 9912 continua ativo para contato do técnico?', 1, 'p12'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p11'), 'Agendado. Fique em casa esperando.', 0, 'p12_erro');

  -- D3.12.E Node: p12_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_lentidao_dificil', 'p12_erro', 'Mas você não confirmou o telefone nem me passou o protocolo do chamado!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p12_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p12_erro'), 'Peço desculpas. Vamos confirmar: o celular de contato final 9912 está correto?', 1, 'p12'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p12_erro'), 'Não temos protocolo. Tchau.', 0, 'END');

  -- D3.13 Node: p12
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_lentidao_dificil', 'p12', 'Sim, o final 9912 está correto e ativo. Gostaria também que gerasse o número do protocolo do agendamento.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p12');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p12'), 'Perfeito, Jorge. O protocolo gerado para a visita técnica de amanhã de manhã é o 77431-VT. Por favor, anote. Posso te ajudar em mais algum detalhe?', 1, 'p13'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p12'), 'Não geramos protocolo. Tchau.', 0, 'p13_erro');

  -- D3.13.E Node: p13_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_lentidao_dificil', 'p13_erro', 'Se não tem protocolo eu não confio no agendamento! Que absurdo de suporte!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p13_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p13_erro'), 'Peço desculpas. O protocolo foi sim gerado, é o 77431-VT. Pode anotar?', 1, 'p13'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p13_erro'), 'Cancelei a visita então. Passar bem.', 0, 'END');

  -- D3.14 Node: p13
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_lentidao_dificil', 'p13', 'Anotado, 77431-VT. O técnico liga antes de vir?', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p13');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p13'), 'Sim, o técnico entrará em contato cerca de 20 minutos antes para garantir que há alguém no local. Gostaria de tirar mais alguma dúvida?', 1, 'p14'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p13'), 'Ele não liga não. Tchau.', 0, 'p14_erro');

  -- D3.14.E Node: p14_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_lentidao_dificil', 'p14_erro', 'Se ele não ligar minha esposa pode ter saído para a padaria e perder o técnico!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p14_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p14_erro'), 'Desculpe-me, o técnico ligará sim antes para avisar da chegada. Fique tranquilo.', 1, 'p14'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p14_erro'), 'Se ela não estiver, haverá taxa de qualquer forma. Tchau.', 0, 'END');

  -- D3.15 Node: p14
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_lentidao_dificil', 'p14', 'Entendido. Agradeço imensamente pelas explicações detalhadas sobre a rede de 1 GB e a honestidade na triagem!', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p14');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p14'), 'Por nada, Jorge! É um prazer ajudar a esclarecer e garantir a qualidade da sua conexão Sebratel de 1 GB. Tenha uma excelente noite!', 1, 'p15'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p14'), 'Obrigado. Tchau.', 0, 'p15_erro');

  -- D3.15.E Node: p15_erro
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_lentidao_dificil', 'p15_erro', 'Você encerra sem nenhuma saudação formal? Que falta de polidez.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p15_erro');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p15_erro'), 'Peço desculpas, Jorge. Desejo-lhe uma ótima noite e uma excelente semana. Posso finalizar o atendimento?', 1, 'p15'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p15_erro'), 'Atendimento encerrado por falta de cooperação.', 0, 'END');

  -- D3.16 Node: p15
  v_step_id := gen_random_uuid();
  INSERT INTO public.chat_steps (id, scenario_id, step_key, client_message, is_system_action, system_message)
  VALUES (v_step_id, 'sebratel_lentidao_dificil', 'p15', 'Obrigado e boa noite! Vou te dar nota máxima no suporte.', false, NULL)
  ON CONFLICT (scenario_id, step_key) DO UPDATE SET id = EXCLUDED.id, client_message = EXCLUDED.client_message;

  DELETE FROM public.chat_options WHERE step_id = (SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p15');
  INSERT INTO public.chat_options (step_id, option_text, points, next_step_key)
  VALUES 
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p15'), 'A Sebratel agradece muito a sua avaliação e carinho. Tenha um excelente descanso!', 1, 'END'),
    ((SELECT id FROM public.chat_steps WHERE scenario_id = 'sebratel_lentidao_dificil' AND step_key = 'p15'), 'Até logo. Tchau.', 0, 'END');

END $$;
