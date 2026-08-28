-- ====================================================================
-- MIGRATION: CATEGORY EVALUATIONS TABLES & SEED QUESTIONS
-- ====================================================================

-- 1. Criar tabela de questões da avaliação
CREATE TABLE IF NOT EXISTS public.evaluation_questions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  category_name TEXT NOT NULL REFERENCES public.categories(name) ON DELETE CASCADE ON UPDATE CASCADE,
  question_text TEXT NOT NULL,
  options TEXT[] NOT NULL,
  correct_option_idx INTEGER NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 2. Criar tabela de resultados de avaliações
CREATE TABLE IF NOT EXISTS public.evaluation_results (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  category_name TEXT NOT NULL REFERENCES public.categories(name) ON DELETE CASCADE ON UPDATE CASCADE,
  score NUMERIC(5, 2) NOT NULL, -- de 0.00 a 100.00
  passed BOOLEAN NOT NULL DEFAULT false,
  attempts INTEGER NOT NULL DEFAULT 1,
  last_attempt TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE(user_id, category_name)
);

-- 3. Habilitar RLS
ALTER TABLE public.evaluation_questions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.evaluation_results ENABLE ROW LEVEL SECURITY;

-- 4. Criar políticas se não existirem
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_policies WHERE tablename = 'evaluation_questions' AND policyname = 'Qualquer usuário logado visualiza questões'
  ) THEN
    CREATE POLICY "Qualquer usuário logado visualiza questões"
      ON public.evaluation_questions FOR SELECT
      USING (auth.uid() IS NOT NULL);
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM pg_policies WHERE tablename = 'evaluation_questions' AND policyname = 'Apenas admins gerenciam questões'
  ) THEN
    CREATE POLICY "Apenas admins gerenciam questões"
      ON public.evaluation_questions FOR ALL
      USING (public.is_admin());
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM pg_policies WHERE tablename = 'evaluation_results' AND policyname = 'Colaboradores visualizam seus próprios resultados de avaliação'
  ) THEN
    CREATE POLICY "Colaboradores visualizam seus próprios resultados de avaliação"
      ON public.evaluation_results FOR SELECT
      USING (auth.uid() = user_id OR public.is_admin());
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM pg_policies WHERE tablename = 'evaluation_results' AND policyname = 'Colaboradores gravam seus próprios resultados de avaliação'
  ) THEN
    CREATE POLICY "Colaboradores gravam seus próprios resultados de avaliação"
      ON public.evaluation_results FOR ALL
      USING (auth.uid() = user_id OR public.is_admin());
  END IF;
END
$$;

-- 4.5. Criar tabela de tentativas de avaliação
CREATE TABLE IF NOT EXISTS public.evaluation_attempts (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  category_name TEXT NOT NULL REFERENCES public.categories(name) ON DELETE CASCADE ON UPDATE CASCADE,
  score INTEGER NOT NULL,
  passed BOOLEAN NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  answers JSONB NOT NULL
);

ALTER TABLE public.evaluation_attempts ENABLE ROW LEVEL SECURITY;

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_policies WHERE tablename = 'evaluation_attempts' AND policyname = 'Colaboradores visualizam suas próprias tentativas de avaliação'
  ) THEN
    CREATE POLICY "Colaboradores visualizam suas próprias tentativas de avaliação"
      ON public.evaluation_attempts FOR SELECT
      USING (auth.uid() = user_id OR public.is_admin());
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM pg_policies WHERE tablename = 'evaluation_attempts' AND policyname = 'Colaboradores gravam suas próprias tentativas de avaliação'
  ) THEN
    CREATE POLICY "Colaboradores gravam suas próprias tentativas de avaliação"
      ON public.evaluation_attempts FOR INSERT
      WITH CHECK (auth.uid() = user_id OR public.is_admin());
  END IF;
END
$$;



-- 5. Seed default questions for each of the 6 categories (5 questions each)

-- Limpar questões existentes para evitar duplicações se rodar novamente
DELETE FROM public.evaluation_questions;

-- Câmeras Questions
INSERT INTO public.evaluation_questions (category_name, question_text, options, correct_option_idx) VALUES
('Câmeras', 
 'Qual é o primeiro passo recomendado ao iniciar o suporte para uma câmera offline?', 
 ARRAY['Agendar visita técnica imediatamente', 'Acolher o cliente e orientar a reinicialização elétrica da câmera e do roteador', 'Solicitar a compra de uma câmera nova', 'Mudar o plano de internet do cliente'], 
 1),
('Câmeras', 
 'Quando a transmissão da câmera está travando ou lenta, qual sugestão pode melhorar a estabilidade?', 
 ARRAY['Aumentar a resolução da câmera para 4K', 'Desligar o Wi-Fi e usar apenas dados móveis no celular', 'Sugerir a redução da resolução do streaming de HD para SD', 'Reiniciar o computador do cliente'], 
 2),
('Câmeras', 
 'Se a câmera está distante do roteador e o sinal oscila, qual a melhor orientação?', 
 ARRAY['Deixar como está, pois o Wi-Fi se adapta sozinho', 'Aproximar a câmera do roteador ou melhorar o posicionamento do sinal Wi-Fi', 'Cancelar o contrato de suporte', 'Trocar todos os cabos de energia da casa'], 
 1),
('Câmeras', 
 'O que deve ser explicado ao cliente sobre a taxa de Visita Técnica Improdutiva?', 
 ARRAY['A visita é sempre cobrada, mesmo que o problema seja da operadora', 'Que a visita é gratuita mesmo que o problema seja no equipamento particular do cliente', 'Que poderá ser cobrada taxa se o técnico constatar que a internet da operadora está normal e o problema é na câmera do cliente', 'Que a operadora não faz visitas para câmeras'], 
 2),
('Câmeras', 
 'Ao realizar a triagem, por que isolamos a conexão da operadora?', 
 ARRAY['Para garantir que o sinal de internet está chegando normalmente até o roteador', 'Para desligar o sinal do cliente por segurança', 'Para forçar o cliente a comprar outro roteador', 'Para economizar banda de rede'], 
 0);

-- IPTV Questions
INSERT INTO public.evaluation_questions (category_name, question_text, options, correct_option_idx) VALUES
('IPTV', 
 'Qual a primeira ação ao atender um cliente com problemas no serviço de IPTV?', 
 ARRAY['Dizer que a culpa é do aplicativo de IPTV e desligar', 'Acolher o cliente e validar quais outros serviços de internet estão funcionando', 'Mudar a senha do Wi-Fi do cliente', 'Reconfigurar o roteador do zero'], 
 1),
('IPTV', 
 'Como o operador deve posicionar a operadora em relação a travamentos em aplicativos de IPTV de terceiros?', 
 ARRAY['Dizer que a operadora garante o funcionamento de qualquer IPTV pirata', 'Explicar que a internet da operadora está normal e isolar o IPTV como um serviço de terceiros', 'Desligar o sinal de internet para testar', 'Recomendar que o cliente use outra operadora'], 
 1),
('IPTV', 
 'Qual teste físico básico é recomendado para diagnosticar travamentos no IPTV?', 
 ARRAY['Trocar de televisão', 'Testar a conexão via cabo de rede em vez do Wi-Fi', 'Mudar a tomada elétrica do roteador', 'Desconectar todos os celulares da casa permanentemente'], 
 1),
('IPTV', 
 'Qual alteração de DNS costuma ser sugerida para melhorar a comunicação com servidores de streaming de IPTV?', 
 ARRAY['Remover o DNS e deixar em branco', 'Configurar um DNS público estável, como o do Google (8.8.8.8)', 'Utilizar um IP inválido', 'Desativar o protocolo IPv4'], 
 1),
('IPTV', 
 'Em qual situação o agendamento de visita técnica para problema de IPTV pode gerar cobrança de taxa?', 
 ARRAY['Se for constatado que a conexão de internet da operadora está funcionando perfeitamente', 'Sempre que o técnico for até a casa do cliente', 'Apenas se o cliente não estiver em casa', 'Nunca é cobrada taxa sob nenhuma circunstância'], 
 0);

-- Lentidão Questions
INSERT INTO public.evaluation_questions (category_name, question_text, options, correct_option_idx) VALUES
('Lentidão', 
 'Qual a primeira atitude no atendimento de lentidão?', 
 ARRAY['Trocar o roteador do cliente imediatamente', 'Acolher o cliente e investigar a abrangência da lentidão (se afeta um ou todos os dispositivos)', 'Agendar visita técnica sem fazer perguntas', 'Reduzir a velocidade do plano do cliente'], 
 1),
('Lentidão', 
 'Qual a principal diferença física que o operador deve explicar entre cabo de rede e Wi-Fi?', 
 ARRAY['O Wi-Fi é sempre mais rápido que o cabo', 'O cabo de rede oferece uma conexão mais estável e livre de interferências externas do que o Wi-Fi', 'O cabo de rede não funciona para planos acima de 100 Mega', 'O Wi-Fi não sofre nenhuma perda com barreiras físicas'], 
 1),
('Lentidão', 
 'Que tipo de obstáculo físico prejudica significativamente o sinal do Wi-Fi?', 
 ARRAY['Paredes de concreto, espelhos e banheiros', 'Portas de vidro transparente apenas', 'A quantidade de tomadas na sala', 'A cor das paredes'], 
 0),
('Lentidão', 
 'Por que orientamos o cliente a reiniciar eletricamente o roteador?', 
 ARRAY['Para apagar as configurações de rede', 'Para limpar o cache do roteador e selecionar canais de Wi-Fi menos congestionados', 'Para aumentar a velocidade contratada', 'Para testar se o roteador queima'], 
 1),
('Lentidão', 
 'O que pode causar lentidão na internet mesmo quando o sinal da operadora está normal?', 
 ARRAY['Downloads ou atualizações em segundo plano (Steam, Torrents, Backups de nuvem)', 'O cliente usar o cabo de rede em vez do Wi-Fi', 'O cliente ter um plano de 1 GB', 'O roteador estar ligado na tomada correta'], 
 0);

-- LOS Questions
INSERT INTO public.evaluation_questions (category_name, question_text, options, correct_option_idx) VALUES
('LOS (Perda de Sinal)', 
 'O que significa quando o LED "LOS" do modem/ONU está piscando em vermelho?', 
 ARRAY['Que o sinal de Wi-Fi está muito forte', 'Que há uma perda física de sinal óptico (sem conexão com a central)', 'Que o modem está atualizando o sistema', 'Que o limite de dados mensais foi atingido'], 
 1),
('LOS (Perda de Sinal)', 
 'Qual triagem física básica o cliente deve fazer no modem ao sinalizar LOS vermelho?', 
 ARRAY['Desconectar todas as antenas do aparelho', 'Verificar a conexão do cabo óptico amarelo e se o conector azul está bem encaixado', 'Limpar o modem com água e sabão', 'Trocar o cabo de rede que vai para o computador'], 
 1),
('LOS (Perda de Sinal)', 
 'Por que a fibra óptica requer cuidados especiais de manuseio e curvatura?', 
 ARRAY['Porque ela é feita de metal flexível', 'Porque é feita de vidro ultra fino e pode quebrar internamente se for dobrada ou prensada', 'Porque ela esquenta muito fácil', 'Porque ela atrai raios se estiver exposta'], 
 1),
('LOS (Perda de Sinal)', 
 'Quando é constatado que a fibra externa foi rompida (ex: por um caminhão), qual a ação correta?', 
 ARRAY['Pedir para o cliente emendar a fibra sozinho', 'Agendar uma visita técnica presencial para reparo da fibra externa', 'Dizer que não há o que fazer', 'Recomendar que o cliente compre outro modem'], 
 1),
('LOS (Perda de Sinal)', 
 'A visita técnica para reparar uma fibra óptica rompida externamente (na rua) é cobrada do cliente?', 
 ARRAY['Sim, pois o rompimento ocorreu na rua', 'Não, a manutenção da rede externa da operadora é de responsabilidade da própria empresa e sem custo para o cliente', 'Sim, todas as visitas têm taxa obrigatória', 'Sim, mas com desconto de 50%'], 
 1);

-- Teste de Velocidade Questions
INSERT INTO public.evaluation_questions (category_name, question_text, options, correct_option_idx) VALUES
('Teste de Velocidade', 
 'Qual a diferença prática entre as frequências Wi-Fi de 2.4GHz e 5GHz?', 
 ARRAY['A de 2.4GHz tem mais velocidade, mas menos alcance', 'A de 5GHz suporta velocidades muito maiores, mas tem menor alcance e poder de penetração em barreiras', 'A de 2.4GHz não funciona em celulares', 'A de 5GHz serve apenas para computadores de mesa'], 
 1),
('Teste de Velocidade', 
 'Para atingir e testar velocidades próximas de 1 GB (1000 Mega), o que é necessário no dispositivo do cliente?', 
 ARRAY['Placa de rede Gigabit Ethernet (10/100/1000) e cabo de rede adequado (Cat5e ou Cat6)', 'Apenas conectar no Wi-Fi de 2.4GHz', 'Qualquer celular antigo ou computador atinge essa velocidade no Wi-Fi', 'Uma placa de rede Fast Ethernet (10/100)'], 
 0),
('Teste de Velocidade', 
 'Qual a limitação de velocidade de uma placa de rede do tipo Fast Ethernet?', 
 ARRAY['Suporta até 1000 Mega (1 GB)', 'Está limitada a no máximo 100 Mega de velocidade', 'Não funciona com fibra óptica', 'Está limitada a 10 Mega'], 
 1),
('Teste de Velocidade', 
 'Por que realizar testes de alta velocidade (como 1 GB) em navegadores web pode dar um resultado abaixo do contratado?', 
 ARRAY['Porque o navegador consome muita memória RAM e processador, gargalando o teste. O recomendado é usar o app oficial do Speedtest', 'Porque o navegador limita a internet a 50 Mega por segurança', 'Porque os navegadores não aceitam fibra óptica', 'Porque o teste em navegador só funciona à noite'], 
 0),
('Teste de Velocidade', 
 'Se um teste de velocidade via cabo adequado e placa Gigabit der abaixo de 80% do contratado, qual o procedimento?', 
 ARRAY['Dizer ao cliente que é normal e encerrar o contato', 'Investigar interferências de hardware e, se persistir, agendar visita técnica investigativa', 'Cancelar o plano do cliente na hora', 'Mudar o DNS do roteador para resolver na hora'], 
 1);

-- TV Box Questions
INSERT INTO public.evaluation_questions (category_name, question_text, options, correct_option_idx) VALUES
('TV Box', 
 'Ao atender um suporte de TV Box travando, qual a primeira ação?', 
 ARRAY['Cancelar o plano do cliente', 'Acolher o cliente cordialmente e validar se os outros serviços de internet estão funcionando normalmente', 'Dizer que a TV Box está queimada', 'Agendar visita técnica imediata'], 
 1),
('TV Box', 
 'O que o operador deve pontuar sobre aparelhos de TV Box genéricos?', 
 ARRAY['Que eles têm a mesma capacidade de processamento que um computador potente', 'Que possuem limitações de hardware (processador e memória fracos) que podem causar travamentos independentes da internet', 'Que eles aumentam a velocidade da internet contratada', 'Que eles não precisam de internet para funcionar'], 
 1),
('TV Box', 
 'Qual a melhor forma de conexão física recomendada para uma TV Box funcionar com maior estabilidade?', 
 ARRAY['Conexão via cabo de rede RJ45 conectado diretamente ao roteador', 'Deixar no Wi-Fi 2.4GHz a 15 metros de distância do roteador', 'Usar dados móveis roteados do celular', 'Utilizar um extensor de tomada elétrico'], 
 0),
('TV Box', 
 'Qual passo de configuração de rede na própria TV Box pode resolver problemas de conexão local com o roteador?', 
 ARRAY['Esquecer a rede Wi-Fi e reinserir a senha para restabelecer a conexão limpa', 'Mudar a linguagem do aparelho para inglês', 'Desligar o roteador por 24 horas', 'Formatar a TV Box de fábrica de hora em hora'], 
 0),
('TV Box', 
 'Que configuração de IP e DNS avançada pode ser feita na TV Box para otimizar o streaming de vídeo?', 
 ARRAY['Configurar IP estático (fixo) e DNS público estável como o do Google (8.8.8.8)', 'Desativar o DNS do aparelho', 'Mudar o IP para um endereço de outro país', 'Usar IP dinâmico sem gateway'], 
 0);
