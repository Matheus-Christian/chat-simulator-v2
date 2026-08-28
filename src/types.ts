export interface Profile {
  id: string;
  email: string;
  role: 'admin' | 'colaborador';
  nome_completo: string | null;
  matricula: string | null;
  data_nascimento: string | null; // format YYYY-MM-DD
  codigo_identificacao: string | null;
  codigo_alterado: boolean;
  blocked?: boolean;
  recovery_attempts?: number;
  supervisor_id?: string | null;
  criado_em: string;
}

export interface Category {
  id: string;
  name: string;
  practices: string[];
  steps: string[];
  suggestions: string[];
  active: boolean;
  created_at: string;
}

export interface Scenario {
  id: string;
  category_name: string;
  title: string;
  client_name: string;
  client_avatar: string | null;
  nivel: 1 | 2 | 3; // 1: Fácil, 2: Médio, 3: Difícil
  created_at: string;
}

export interface ChatStep {
  id: string;
  scenario_id: string;
  step_key: string;
  client_message: string | null;
  is_system_action: boolean;
  system_message: string | null;
}

export interface ChatOption {
  id: string;
  step_id: string;
  option_text: string;
  points: number;
  next_step_key: string;
}

export interface SimulationResult {
  id: string;
  user_id: string;
  category_name: string;
  scenario_id: string;
  assertividade: number;
  tma: string;
  passed: boolean;
  correct_decisions: number;
  total_decisions: number;
  attempts: number;
  last_attempt: string;
}

// Frontend tree interfaces
export interface ChatStepWithOptions extends ChatStep {
  options: ChatOption[];
}

export interface ScenarioWithSteps extends Scenario {
  steps: Record<string, ChatStepWithOptions>;
  // Runtime generated properties
  avatar?: string;
  clientName?: string;
  uniqueId?: string;
}

export interface EvaluationQuestion {
  id: string;
  category_name: string;
  question_text: string;
  options: string[];
  correct_option_idx: number;
  created_at: string;
}

export interface EvaluationResult {
  id: string;
  user_id: string;
  category_name: string;
  score: number;
  passed: boolean;
  attempts: number;
  last_attempt: string;
}

export interface SimulationAttempt {
  id: string;
  user_id: string;
  scenario_id: string;
  accuracy: number;
  tma: string;
  passed: boolean;
  score: number;
  created_at: string;
  chat_log: Array<{
    text: string;
    type: 'in' | 'out';
    time: string;
    stepKey?: string;
    optionId?: string;
  }>;
}

export interface EvaluationAttempt {
  id: string;
  user_id: string;
  category_name: string;
  score: number;
  passed: boolean;
  created_at: string;
  answers: Array<{
    question_text: string;
    chosen_option: string;
    correct_option: string;
    is_correct: boolean;
  }>;
}

