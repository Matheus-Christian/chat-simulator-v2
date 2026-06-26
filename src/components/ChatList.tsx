import React, { useState } from 'react';
import { Lock, ChevronDown, Check } from 'lucide-react';
import type { Category, Scenario, SimulationResult, Profile } from '../types';

const getInitials = (name: string) => {
  const cleanName = name || '?';
  const parts = cleanName.trim().split(/\s+/);
  if (parts.length === 1) return parts[0].substring(0, 2).toUpperCase();
  return (parts[0].charAt(0) + parts[parts.length - 1].charAt(0)).toUpperCase();
};

interface ChatListProps {
  categories: Category[];
  scenarios: Scenario[];
  results: SimulationResult[];
  evaluationResults: any[];
  user: Profile;
  searchQuery: string;
  activeScenarioId: string | null;
  onSelectScenario: (scen: Scenario) => void;
  scenariosUnread: Record<string, boolean>;
  onOpenEvaluation: (categoryName: string) => void;
}

export const ChatList: React.FC<ChatListProps> = ({
  categories,
  scenarios,
  results,
  evaluationResults,
  user,
  searchQuery,
  activeScenarioId,
  onSelectScenario,
  scenariosUnread,
  onOpenEvaluation,
}) => {
  // Collapsed state for each category
  const [collapsedCategories, setCollapsedCategories] = useState<Record<string, boolean>>({});

  const toggleCategory = (catName: string) => {
    setCollapsedCategories(prev => ({
      ...prev,
      [catName]: !(prev[catName] ?? true),
    }));
  };

  const getDifficultyLabel = (nivel: number) => {
    switch (nivel) {
      case 3: return { text: 'Difícil', color: '#e74c3c' };
      case 2: return { text: 'Médio', color: '#f39c12' };
      default: return { text: 'Fácil', color: '#2ecc71' };
    }
  };

  // Group scenarios by category
  const groupedScenarios: Record<string, Scenario[]> = {};
  
  // Initialize groupings
  categories.forEach(cat => {
    groupedScenarios[cat.name] = [];
  });

  // Distribute scenarios matching search query
  scenarios.forEach(scen => {
    const matchesSearch = 
      scen.title.toLowerCase().includes(searchQuery.toLowerCase()) ||
      scen.client_name.toLowerCase().includes(searchQuery.toLowerCase()) ||
      scen.category_name.toLowerCase().includes(searchQuery.toLowerCase());

    if (matchesSearch) {
      if (!groupedScenarios[scen.category_name]) {
        groupedScenarios[scen.category_name] = [];
      }
      groupedScenarios[scen.category_name].push(scen);
    }
  });

  return (
    <>
      {categories.map(cat => {
        const catScenarios = groupedScenarios[cat.name] || [];
        if (catScenarios.length === 0 && searchQuery) return null; // hide empty categories during search

        const isCollapsed = collapsedCategories[cat.name] ?? true;

        // Group scenarios in this category by level for locking logic
        const l1Scenarios = catScenarios.filter(s => s.nivel === 1);
        const l2Scenarios = catScenarios.filter(s => s.nivel === 2);

        // Check user results to see which ones are passed
        const checkPassedAllInLevel = (scens: Scenario[]) => {
          if (user.role === 'admin') return true;
          if (scens.length === 0) return true;

          return scens.every(scen => {
            const res = results.find(r => r.scenario_id === scen.id);
            return res?.passed === true;
          });
        };

        const passedAllL1 = checkPassedAllInLevel(l1Scenarios);
        const passedAllL2 = checkPassedAllInLevel(l2Scenarios);

        const canAccessL2 = user.role === 'admin' || passedAllL1;
        const canAccessL3 = user.role === 'admin' || (passedAllL1 && passedAllL2);

        // Check if user has passed all scenarios in this category
        const passedAllScenarios = catScenarios.length > 0 && catScenarios.every(scen => {
          const res = results.find(r => r.scenario_id === scen.id);
          return res?.passed === true;
        });

        // Find evaluation result for this category
        const evalRes = evaluationResults?.find(e => e.category_name === cat.name);
        const hasPassedEval = evalRes?.passed === true;
        const evalScore = evalRes ? Math.round(Number(evalRes.score)) : 0;

        return (
          <div key={cat.id}>
            {/* Category Header */}
            <div 
              className={`category-header ${isCollapsed ? 'collapsed' : ''}`}
              onClick={() => toggleCategory(cat.name)}
              style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}
            >
              <span>{cat.name} ({catScenarios.length})</span>
              
              <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }} onClick={(e) => e.stopPropagation()}>
                {user.role === 'colaborador' && (
                  <button
                    onClick={() => {
                      if (!passedAllScenarios) {
                        alert('Esta avaliação está bloqueada. Conclua com sucesso todos os cenários desta categoria (assertividade >= 80%) para liberá-la.');
                        return;
                      }
                      onOpenEvaluation(cat.name);
                    }}
                    className={`evaluation-badge-btn ${hasPassedEval ? 'completed' : passedAllScenarios ? 'unlocked' : 'locked'}`}
                    title={
                      hasPassedEval 
                        ? `Aprovado com ${evalScore}% de acerto` 
                        : passedAllScenarios 
                          ? 'Avaliação de Conteúdo liberada!' 
                          : 'Conclua todos os cenários da categoria para liberar a avaliação'
                    }
                  >
                    {hasPassedEval ? (
                      <>
                        <Check size={10} style={{ strokeWidth: 3 }} /> {evalScore}%
                      </>
                    ) : passedAllScenarios ? (
                      'Avaliar'
                    ) : (
                      <>
                        <Lock size={10} /> Avaliar
                      </>
                    )}
                  </button>
                )}
                <ChevronDown size={14} />
              </div>
            </div>


            {/* Category Group */}
            <div className={`category-group ${isCollapsed ? 'collapsed' : ''}`}>
              {catScenarios.map(scen => {
                let isLocked = false;
                if (scen.nivel === 2 && !canAccessL2) isLocked = true;
                if (scen.nivel === 3 && !canAccessL3) isLocked = true;

                const isActive = activeScenarioId === scen.id;
                const isUnread = scenariosUnread[scen.id] ?? true;
                const diff = getDifficultyLabel(scen.nivel);
                
                // Check if this scenario is completed/passed
                const scenResult = results.find(r => r.scenario_id === scen.id);
                const isPassed = scenResult?.passed === true;

                const handleItemClick = () => {
                  if (isLocked) {
                    alert('Este cenário está bloqueado. Conclua os níveis anteriores desta categoria com pelo menos 80% de assertividade.');
                    return;
                  }
                  onSelectScenario(scen);
                };

                return (
                  <div 
                    key={scen.id}
                    onClick={handleItemClick}
                    className={`chat-item ${isLocked ? 'locked' : ''} ${isActive ? 'active' : ''} ${isUnread && !isLocked ? 'unread' : ''}`}
                  >
                    <div 
                      className="avatar-initials"
                      style={isLocked ? { opacity: 0.5 } : undefined}
                    >
                      {getInitials(scen.client_name)}
                    </div>

                    <div className="chat-item-info" style={isLocked ? { opacity: 0.5 } : undefined}>
                      <div className="chat-item-top">
                        <span className="chat-item-name">
                          {isLocked && <Lock size={12} style={{ color: '#e74c3c', marginRight: '4px' }} />}
                          {scen.client_name}
                        </span>
                        <span className="chat-item-time">
                          {scenResult ? `${Math.round(Number(scenResult.assertividade))}%` : '—'}
                        </span>
                      </div>

                      <div className="chat-item-last">
                        <span>{scen.title}</span>
                        <div style={{ display: 'flex', alignItems: 'center', gap: '6px' }}>
                          {isPassed && <Check size={12} style={{ color: '#25D366' }} />}
                          <span 
                            className="badge" 
                            style={{ backgroundColor: diff.color }}
                          >
                            {diff.text}
                          </span>
                        </div>
                      </div>
                    </div>
                  </div>
                );
              })}
            </div>
          </div>
        );
      })}
    </>
  );
};
