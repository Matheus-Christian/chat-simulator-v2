import type { Scenario } from '../types';

export const getDifficultyText = (id: string, scenarios?: Scenario[]) => {
  if (scenarios) {
    const scen = scenarios.find(s => s.id === id);
    if (scen) {
      if (scen.nivel === 1) return 'Fácil';
      if (scen.nivel === 2) return 'Médio';
      if (scen.nivel === 3) return 'Difícil';
    }
  }
  const lower = id.toLowerCase();
  if (lower.includes('facil') || lower.includes('fácil')) return 'Fácil';
  if (lower.includes('medio') || lower.includes('médio')) return 'Médio';
  if (lower.includes('dificil') || lower.includes('difícil')) return 'Difícil';
  return id;
};
