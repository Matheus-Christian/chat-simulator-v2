-- ====================================================================
-- Chat Simulator Database Schema & Multi-Tenancy Configuration
-- ====================================================================

-- Habilitar pgcrypto para criptografia de senhas
CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- 1. Enums
CREATE TYPE public.user_role AS ENUM ('admin', 'colaborador');

-- 2. Perfis de Usuário (vinculados ao auth.users do Supabase)
CREATE TABLE public.profiles (
  id UUID REFERENCES auth.users(id) ON DELETE CASCADE PRIMARY KEY,
  email TEXT NOT NULL,
  role public.user_role NOT NULL DEFAULT 'colaborador',
  nome_completo TEXT,
  matricula TEXT,
  data_nascimento DATE,
  codigo_identificacao TEXT UNIQUE,
  codigo_alterado BOOLEAN NOT NULL DEFAULT false,
  criado_em TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 3. Categorias de Atendimento
CREATE TABLE public.categories (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name TEXT NOT NULL UNIQUE,
  practices TEXT[] NOT NULL DEFAULT '{}',
  steps TEXT[] NOT NULL DEFAULT '{}',
  suggestions TEXT[] NOT NULL DEFAULT '{}',
  active BOOLEAN NOT NULL DEFAULT true,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 4. Cenários
CREATE TABLE public.scenarios (
  id TEXT PRIMARY KEY, -- ex: 'iptv_facil_1', 'los_dificil_3'
  category_name TEXT NOT NULL REFERENCES public.categories(name) ON DELETE CASCADE ON UPDATE CASCADE,
  title TEXT NOT NULL,
  client_name TEXT NOT NULL,
  client_avatar TEXT,
  nivel INTEGER NOT NULL DEFAULT 1, -- 1: Fácil, 2: Médio, 3: Difícil
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 5. Passos da Árvore de Decisão
CREATE TABLE public.chat_steps (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  scenario_id TEXT NOT NULL REFERENCES public.scenarios(id) ON DELETE CASCADE,
  step_key TEXT NOT NULL, -- 'start', 'p1', 'p2_erro'
  client_message TEXT,
  is_system_action BOOLEAN NOT NULL DEFAULT false,
  system_message TEXT,
  UNIQUE(scenario_id, step_key)
);

-- 6. Opções de Resposta do Operador
CREATE TABLE public.chat_options (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  step_id UUID NOT NULL REFERENCES public.chat_steps(id) ON DELETE CASCADE,
  option_text TEXT NOT NULL,
  points INTEGER NOT NULL DEFAULT 0,
  next_step_key TEXT NOT NULL, -- aponta para step_key do próximo passo
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 7. Resultados das Simulações
CREATE TABLE public.simulation_results (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  category_name TEXT NOT NULL REFERENCES public.categories(name) ON DELETE CASCADE ON UPDATE CASCADE,
  scenario_id TEXT NOT NULL REFERENCES public.scenarios(id) ON DELETE CASCADE,
  assertividade NUMERIC(5, 2) NOT NULL, -- Ex: 80.00
  tma TEXT NOT NULL, -- Ex: '01:23'
  passed BOOLEAN NOT NULL DEFAULT false,
  correct_decisions INTEGER NOT NULL DEFAULT 0,
  total_decisions INTEGER NOT NULL DEFAULT 0,
  attempts INTEGER NOT NULL DEFAULT 1,
  last_attempt TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE(user_id, category_name, scenario_id)
);

-- ==========================================
-- ROW LEVEL SECURITY (RLS) POLICIES
-- ==========================================

ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.scenarios ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.chat_steps ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.chat_options ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.simulation_results ENABLE ROW LEVEL SECURITY;

-- Função auxiliar para checar se o usuário atual é admin
CREATE OR REPLACE FUNCTION public.is_admin()
RETURNS BOOLEAN SECURITY DEFINER AS $$
BEGIN
  RETURN EXISTS (
    SELECT 1 FROM public.profiles
    WHERE id = auth.uid() AND role = 'admin'
  );
END;
$$ LANGUAGE plpgsql;

-- Políticas para Profiles
CREATE POLICY "Colaboradores visualizam seu próprio perfil"
  ON public.profiles FOR SELECT
  USING (auth.uid() = id OR public.is_admin());

CREATE POLICY "Apenas admins alteram perfis"
  ON public.profiles FOR ALL
  USING (public.is_admin());

-- Políticas para Categories
CREATE POLICY "Qualquer usuário logado visualiza categorias"
  ON public.categories FOR SELECT
  USING (auth.uid() IS NOT NULL);

CREATE POLICY "Apenas admins gerenciam categorias"
  ON public.categories FOR ALL
  USING (public.is_admin());

-- Políticas para Scenarios
CREATE POLICY "Qualquer usuário logado visualiza cenários"
  ON public.scenarios FOR SELECT
  USING (auth.uid() IS NOT NULL);

CREATE POLICY "Apenas admins gerenciam cenários"
  ON public.scenarios FOR ALL
  USING (public.is_admin());

-- Políticas para Chat Steps
CREATE POLICY "Qualquer usuário logado visualiza passos"
  ON public.chat_steps FOR SELECT
  USING (auth.uid() IS NOT NULL);

CREATE POLICY "Apenas admins gerenciam passos"
  ON public.chat_steps FOR ALL
  USING (public.is_admin());

-- Políticas para Chat Options
CREATE POLICY "Qualquer usuário logado visualiza opções"
  ON public.chat_options FOR SELECT
  USING (auth.uid() IS NOT NULL);

CREATE POLICY "Apenas admins gerenciam opções"
  ON public.chat_options FOR ALL
  USING (public.is_admin());

-- Políticas para Simulation Results
CREATE POLICY "Colaboradores visualizam seus próprios resultados"
  ON public.simulation_results FOR SELECT
  USING (auth.uid() = user_id OR public.is_admin());

CREATE POLICY "Colaboradores gravam seus próprios resultados"
  ON public.simulation_results FOR ALL
  USING (auth.uid() = user_id OR public.is_admin());

-- ==========================================
-- DATABASE TRIGGERS
-- ==========================================

-- Trigger para sincronizar auth.users com public.profiles
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO public.profiles (
    id,
    email,
    role,
    nome_completo,
    matricula,
    data_nascimento,
    codigo_identificacao,
    codigo_alterado,
    criado_em
  )
  VALUES (
    new.id,
    new.email,
    COALESCE(
      (new.raw_user_meta_data->>'role')::public.user_role,
      CASE 
        WHEN new.email LIKE '%@chatsimulator.local' THEN 'colaborador'::public.user_role
        ELSE 'admin'::public.user_role
      END
    ),
    new.raw_user_meta_data->>'nome_completo',
    new.raw_user_meta_data->>'matricula',
    (new.raw_user_meta_data->>'data_nascimento')::date,
    new.raw_user_meta_data->>'codigo_identificacao',
    false,
    now()
  )
  ON CONFLICT (id) DO UPDATE SET
    nome_completo = EXCLUDED.nome_completo,
    matricula = EXCLUDED.matricula,
    data_nascimento = EXCLUDED.data_nascimento,
    codigo_identificacao = EXCLUDED.codigo_identificacao;
  
  RETURN new;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE OR REPLACE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- ==========================================
-- RPC HELPER FUNCTIONS FOR COLLABORATORS
-- ==========================================

-- 1. Criar Colaborador (insere em auth.users, disparando a trigger para profiles)
CREATE OR REPLACE FUNCTION public.create_collaborator(
  p_nome TEXT,
  p_email TEXT,
  p_senha TEXT,
  p_matricula TEXT,
  p_nascimento TEXT
) RETURNS JSONB SECURITY DEFINER AS $$
DECLARE
  v_user_id UUID;
  v_email TEXT;
BEGIN
  -- Restringir apenas para administradores
  IF NOT public.is_admin() THEN
    RAISE EXCEPTION 'Acesso negado. Apenas administradores podem cadastrar colaboradores.';
  END IF;

  v_email := LOWER(p_email);

  -- Verificar duplicidade de matrícula
  IF EXISTS (SELECT 1 FROM public.profiles WHERE matricula = p_matricula) THEN
    RETURN jsonb_build_object('ok', false, 'error', 'Matrícula já cadastrada.');
  END IF;

  -- Verificar duplicidade de e-mail
  IF EXISTS (SELECT 1 FROM auth.users WHERE email = v_email) THEN
    RETURN jsonb_build_object('ok', false, 'error', 'E-mail já cadastrado.');
  END IF;

  v_user_id := gen_random_uuid();

  -- Criar na tabela de autenticação
  -- Usamos dynamic SQL para contornar se confirmed_at é gerada automaticamente pelo Supabase
  IF EXISTS (
    SELECT 1 FROM information_schema.columns 
    WHERE table_schema = 'auth' AND table_name = 'users' AND column_name = 'confirmed_at' AND is_generated = 'ALWAYS'
  ) THEN
    EXECUTE '
      INSERT INTO auth.users (
        instance_id, id, aud, role, email, encrypted_password, email_confirmed_at,
        raw_app_meta_data, raw_user_meta_data, created_at, updated_at
      )
      VALUES (
        ''00000000-0000-0000-0000-000000000000'', $1, ''authenticated'', ''authenticated'', $2, $3, now(),
        ''{"provider": "email", "providers": ["email"]}''::jsonb, $4, now(), now()
      )'
      USING v_user_id, v_email, crypt(p_senha, gen_salt('bf')), 
            jsonb_build_object(
              'role', 'colaborador',
              'nome_completo', p_nome,
              'matricula', p_matricula,
              'data_nascimento', p_nascimento
            );
  ELSE
    INSERT INTO auth.users (
      instance_id,
      id,
      aud,
      role,
      email,
      encrypted_password,
      email_confirmed_at,
      confirmed_at,
      raw_app_meta_data,
      raw_user_meta_data,
      created_at,
      updated_at
    )
    VALUES (
      '00000000-0000-0000-0000-000000000000',
      v_user_id,
      'authenticated',
      'authenticated',
      v_email,
      crypt(p_senha, gen_salt('bf')),
      now(),
      now(),
      '{"provider": "email", "providers": ["email"]}'::jsonb,
      jsonb_build_object(
        'role', 'colaborador',
        'nome_completo', p_nome,
        'matricula', p_matricula,
        'data_nascimento', p_nascimento
      ),
      now(),
      now()
    );
  END IF;

  -- Forçar campos de token vazios para evitar erro scan no GoTrue (500 Database error querying schema)
  -- Executamos dinamicamente para cada coluna para evitar erros caso alguma coluna não exista
  IF EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema = 'auth' AND table_name = 'users' AND column_name = 'confirmation_token') THEN
    UPDATE auth.users SET confirmation_token = '' WHERE id = v_user_id;
  END IF;
  IF EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema = 'auth' AND table_name = 'users' AND column_name = 'email_change') THEN
    UPDATE auth.users SET email_change = '' WHERE id = v_user_id;
  END IF;
  IF EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema = 'auth' AND table_name = 'users' AND column_name = 'email_change_token_new') THEN
    UPDATE auth.users SET email_change_token_new = '' WHERE id = v_user_id;
  END IF;
  IF EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema = 'auth' AND table_name = 'users' AND column_name = 'recovery_token') THEN
    UPDATE auth.users SET recovery_token = '' WHERE id = v_user_id;
  END IF;
  IF EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema = 'auth' AND table_name = 'users' AND column_name = 'email_change_token_current') THEN
    UPDATE auth.users SET email_change_token_current = '' WHERE id = v_user_id;
  END IF;
  IF EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema = 'auth' AND table_name = 'users' AND column_name = 'phone_change_token') THEN
    UPDATE auth.users SET phone_change_token = '' WHERE id = v_user_id;
  END IF;
  IF EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema = 'auth' AND table_name = 'users' AND column_name = 'reauthentication_token') THEN
    UPDATE auth.users SET reauthentication_token = '' WHERE id = v_user_id;
  END IF;

  -- Criar na tabela de identidades (necessário para o Supabase Auth validar o login)
  -- Usamos dynamic SQL para lidar com a coluna 'email' caso ela seja física ou gerada
  IF EXISTS (
    SELECT 1 FROM information_schema.columns 
    WHERE table_schema = 'auth' AND table_name = 'identities' AND column_name = 'email' AND is_generated = 'NEVER'
  ) THEN
    EXECUTE '
      INSERT INTO auth.identities (id, user_id, provider, provider_id, identity_data, email, last_sign_in_at, created_at, updated_at)
      VALUES ($1, $2, ''email'', $3, $4, $5, now(), now(), now())'
      USING v_user_id, v_user_id, v_user_id::text, jsonb_build_object('sub', v_user_id::text, 'email', v_email, 'email_verified', true, 'phone_verified', false), v_email;
  ELSE
    INSERT INTO auth.identities (id, user_id, provider, provider_id, identity_data, last_sign_in_at, created_at, updated_at)
    VALUES (v_user_id, v_user_id, 'email', v_user_id::text, jsonb_build_object('sub', v_user_id::text, 'email', v_email, 'email_verified', true, 'phone_verified', false), now(), now(), now());
  END IF;

  RETURN jsonb_build_object('ok', true, 'id', v_user_id);
END;
$$ LANGUAGE plpgsql;

-- 2. Atualizar Colaborador
CREATE OR REPLACE FUNCTION public.update_collaborator(
  p_id UUID,
  p_nome TEXT,
  p_matricula TEXT,
  p_nascimento TEXT,
  p_email TEXT,
  p_senha TEXT
) RETURNS JSONB SECURITY DEFINER AS $$
DECLARE
  v_email TEXT;
BEGIN
  -- Restringir apenas para administradores
  IF NOT public.is_admin() THEN
    RAISE EXCEPTION 'Acesso negado.';
  END IF;

  v_email := LOWER(p_email);

  -- Verificar duplicidade de matrícula para outros usuários
  IF EXISTS (SELECT 1 FROM public.profiles WHERE matricula = p_matricula AND id <> p_id) THEN
    RETURN jsonb_build_object('ok', false, 'error', 'Matrícula já cadastrada por outro colaborador.');
  END IF;

  -- Verificar duplicidade de e-mail para outros usuários
  IF EXISTS (SELECT 1 FROM auth.users WHERE email = v_email AND id <> p_id) THEN
    RETURN jsonb_build_object('ok', false, 'error', 'E-mail já cadastrado por outro colaborador.');
  END IF;

  -- Atualizar auth.users (isso disparará o update via trigger/profiles)
  IF p_senha <> '' THEN
    UPDATE auth.users
    SET 
      email = v_email,
      encrypted_password = crypt(p_senha, gen_salt('bf')),
      raw_user_meta_data = jsonb_build_object(
        'role', 'colaborador',
        'nome_completo', p_nome,
        'matricula', p_matricula,
        'data_nascimento', p_nascimento
      ),
      updated_at = now()
    WHERE id = p_id;
  ELSE
    UPDATE auth.users
    SET 
      email = v_email,
      raw_user_meta_data = jsonb_build_object(
        'role', 'colaborador',
        'nome_completo', p_nome,
        'matricula', p_matricula,
        'data_nascimento', p_nascimento
      ),
      updated_at = now()
    WHERE id = p_id;
  END IF;

  -- Sincronizar o e-mail na tabela de identidades
  UPDATE auth.identities
  SET 
    identity_data = jsonb_build_object('sub', p_id::text, 'email', v_email, 'email_verified', true, 'phone_verified', false),
    updated_at = now()
  WHERE user_id = p_id AND provider = 'email';

  RETURN jsonb_build_object('ok', true);
END;
$$ LANGUAGE plpgsql;

-- 3. Deletar Colaborador
CREATE OR REPLACE FUNCTION public.delete_collaborator(p_id UUID)
RETURNS JSONB SECURITY DEFINER AS $$
BEGIN
  -- Restringir apenas para administradores
  IF NOT public.is_admin() THEN
    RAISE EXCEPTION 'Acesso negado.';
  END IF;

  DELETE FROM auth.users WHERE id = p_id;
  RETURN jsonb_build_object('ok', true);
END;
$$ LANGUAGE plpgsql;

-- 4. Recuperar E-mail do Colaborador (Validação de data de nascimento e matrícula)
CREATE OR REPLACE FUNCTION public.recover_collaborator_code(
  p_nascimento DATE,
  p_matricula TEXT
) RETURNS JSONB SECURITY DEFINER AS $$
DECLARE
  v_rec RECORD;
BEGIN
  SELECT email, id
  INTO v_rec
  FROM public.profiles
  WHERE data_nascimento = p_nascimento AND matricula = p_matricula AND role = 'colaborador';

  IF NOT FOUND THEN
    RETURN jsonb_build_object('ok', false);
  END IF;

  RETURN jsonb_build_object(
    'ok', true,
    'email', v_rec.email,
    'id', v_rec.id
  );
END;
$$ LANGUAGE plpgsql;

-- 8. Histórico de Tentativas de Simulação (Para visualização do Administrador)
CREATE TABLE IF NOT EXISTS public.simulation_attempts (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  scenario_id TEXT NOT NULL REFERENCES public.scenarios(id) ON DELETE CASCADE,
  accuracy INTEGER NOT NULL,
  tma TEXT NOT NULL,
  passed BOOLEAN NOT NULL,
  score INTEGER NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  chat_log JSONB NOT NULL
);

-- Habilitar RLS
ALTER TABLE public.simulation_attempts ENABLE ROW LEVEL SECURITY;

-- Políticas de Segurança RLS
CREATE POLICY "Colaboradores visualizam suas próprias tentativas"
  ON public.simulation_attempts FOR SELECT
  USING (auth.uid() = user_id OR public.is_admin());

CREATE POLICY "Colaboradores gravam suas próprias tentativas"
  ON public.simulation_attempts FOR INSERT
  WITH CHECK (auth.uid() = user_id OR public.is_admin());

-- MIGRATION: Habilitar desativação de categorias para colaboradores
ALTER TABLE public.categories ADD COLUMN IF NOT EXISTS active BOOLEAN NOT NULL DEFAULT true;

-- MIGRATION: Habilitar bloqueio de login, tentativas de recuperação e supervisor subordinado
ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS supervisor_id UUID REFERENCES public.profiles(id) ON DELETE SET NULL;
ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS blocked BOOLEAN NOT NULL DEFAULT false;
ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS recovery_attempts INTEGER NOT NULL DEFAULT 0;

-- Função de recuperação e redefinição de senha com limite de 3 tentativas
CREATE OR REPLACE FUNCTION public.verify_and_reset_password(
  p_email TEXT,
  p_nascimento TEXT,
  p_new_password TEXT
) RETURNS JSONB SECURITY DEFINER AS $$
DECLARE
  v_rec RECORD;
BEGIN
  -- Verificar se já está bloqueado
  SELECT id, blocked, recovery_attempts INTO v_rec
  FROM public.profiles
  WHERE email = p_email AND role = 'colaborador';

  IF NOT FOUND THEN
    RETURN jsonb_build_object('ok', false, 'error', 'Dados incorretos.');
  END IF;

  IF v_rec.blocked THEN
    RETURN jsonb_build_object('ok', false, 'blocked', true, 'error', 'Acesso bloqueado por excesso de tentativas. Entre em contato com seu supervisor para liberar seu acesso.');
  END IF;

  -- Validar data de nascimento (conversão segura de TEXT para DATE)
  IF EXISTS (
    SELECT 1 FROM public.profiles 
    WHERE email = p_email AND data_nascimento = p_nascimento::date AND role = 'colaborador'
  ) THEN
    -- Redefinir senha no auth.users
    UPDATE auth.users
    SET encrypted_password = crypt(p_new_password, gen_salt('bf'))
    WHERE id = v_rec.id;

    -- Resetar contadores de tentativa
    UPDATE public.profiles
    SET recovery_attempts = 0, blocked = false
    WHERE id = v_rec.id;

    RETURN jsonb_build_object('ok', true);
  ELSE
    -- Incrementar tentativas
    UPDATE public.profiles
    SET recovery_attempts = recovery_attempts + 1
    WHERE id = v_rec.id;

    -- Bloquear se atingir 3 tentativas
    IF v_rec.recovery_attempts + 1 >= 3 THEN
      UPDATE public.profiles
      SET blocked = true
      WHERE id = v_rec.id;
      RETURN jsonb_build_object('ok', false, 'blocked', true, 'error', 'Acesso bloqueado por excesso de tentativas. Entre em contato com seu supervisor para liberar seu acesso.');
    END IF;

    RETURN jsonb_build_object('ok', false, 'error', 'Dados incorretos. Restam ' || (3 - (v_rec.recovery_attempts + 1)) || ' tentativas.');
  END IF;
END;
$$ LANGUAGE plpgsql;

