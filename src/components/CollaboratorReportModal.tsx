import React, { useEffect, useState } from 'react';
import { X } from 'lucide-react';
import { supabase } from '../lib/supabase';
import { AttemptHistoryModal } from './AttemptHistoryModal';
import { EvaluationAttemptHistoryModal } from './EvaluationAttemptHistoryModal';
import type { SimulationResult, EvaluationResult, Scenario } from '../types';
import { getDifficultyText } from '../utils/format';

interface CollaboratorReportModalProps {
  isOpen: boolean;
  onClose: () => void;
  userId: string;
  userName: string;
}

export const CollaboratorReportModal: React.FC<CollaboratorReportModalProps> = ({
  isOpen,
  onClose,
  userId,
  userName
}) => {
  const [simulationResults, setSimulationResults] = useState<SimulationResult[]>([]);
  const [evaluationResults, setEvaluationResults] = useState<EvaluationResult[]>([]);
  const [scenarios, setScenarios] = useState<Scenario[]>([]);
  const [loading, setLoading] = useState(false);

  // Nested Attempt Modals
  const [simAttemptOpen, setSimAttemptOpen] = useState(false);
  const [simAttemptScenarioId, setSimAttemptScenarioId] = useState('');
  const [simAttemptClientName, setSimAttemptClientName] = useState('');

  const [evalAttemptOpen, setEvalAttemptOpen] = useState(false);
  const [evalAttemptCategoryName, setEvalAttemptCategoryName] = useState('');

  useEffect(() => {
    const loadReportData = async () => {
      setLoading(true);
      try {
        // Scenarios (for client name mapping)
        const { data: scens } = await supabase.from('scenarios').select('*');
        setScenarios(scens || []);

        // Simulation results
        const { data: sims, error: simsErr } = await supabase
          .from('simulation_results')
          .select('*')
          .eq('user_id', userId)
          .order('last_attempt', { ascending: false });

        if (simsErr) throw simsErr;
        setSimulationResults(sims || []);

        // Evaluation results
        const { data: evals, error: evalsErr } = await supabase
          .from('evaluation_results')
          .select('*')
          .eq('user_id', userId)
          .order('last_attempt', { ascending: false });

        if (evalsErr) throw evalsErr;
        setEvaluationResults(evals || []);
      } catch (err) {
        console.error('Error loading collaborator report data:', err);
      } finally {
        setLoading(false);
      }
    };

    if (isOpen && userId) {
      loadReportData();
    }
  }, [isOpen, userId]);

  if (!isOpen) return null;

  const handleOpenSimAttempts = (scenarioId: string) => {
    const scen = scenarios.find(s => s.id === scenarioId);
    const clientName = scen ? scen.client_name : 'Cliente';
    setSimAttemptScenarioId(scenarioId);
    setSimAttemptClientName(clientName);
    setSimAttemptOpen(true);
  };

  const handleOpenEvalAttempts = (categoryName: string) => {
    setEvalAttemptCategoryName(categoryName);
    setEvalAttemptOpen(true);
  };

  return (
    <div className="admin-modal-overlay" style={{ zIndex: 1000 }}>
      <div className="admin-modal-content large" onClick={(e) => e.stopPropagation()} style={{ maxWidth: '900px', display: 'flex', flexDirection: 'column', maxHeight: '90vh' }}>
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '15px', borderBottom: '1px solid #eee', paddingBottom: '10px', flexShrink: 0 }}>
          <h2 style={{ margin: 0, fontSize: '18px', fontWeight: 700 }}>
            Meu Histórico de Desempenho: <span style={{ color: 'var(--brand-red)' }}>{userName}</span>
          </h2>
          <button className="icon-btn" onClick={onClose}>
            <X size={18} />
          </button>
        </div>

        <div style={{ flex: 1, overflowY: 'auto', display: 'flex', flexDirection: 'column', gap: '25px', paddingRight: '5px' }}>
          {loading ? (
            <div style={{ textAlign: 'center', padding: '40px' }}>Carregando histórico...</div>
          ) : (
            <>
              {/* Simulations section */}
              <div>
                <h3 style={{ fontSize: '15px', fontWeight: '700', marginBottom: '10px', color: 'var(--admin-sidebar-bg)' }}>
                  Simulações de Cenários
                </h3>
                {simulationResults.length === 0 ? (
                  <div style={{ padding: '20px', textAlign: 'center', color: 'var(--text-secondary)', background: '#f8fafc', borderRadius: '6px' }}>
                    Você ainda não concluiu nenhuma simulação de chat.
                  </div>
                ) : (
                  <table className="colab-table" style={{ width: '100%' }}>
                    <thead>
                      <tr>
                        <th style={{ textAlign: 'left' }}>Categoria</th>
                        <th>Dificuldade</th>
                        <th>Status</th>
                        <th>Tentativas</th>
                        <th>Histórico</th>
                      </tr>
                    </thead>
                    <tbody>
                      {simulationResults.map(r => {
                        const isPassed = r.passed;
                        return (
                          <tr key={r.id}>
                            <td style={{ textAlign: 'left', fontWeight: '500' }}>{r.category_name}</td>
                            <td><span style={{ fontWeight: '500' }}>{getDifficultyText(r.scenario_id, scenarios)}</span></td>
                            <td>
                              <span 
                                className="badge" 
                                style={{ backgroundColor: isPassed ? '#2ecc71' : '#e74c3c' }}
                              >
                                {isPassed ? 'Aprovado' : 'Reprovado'}
                              </span>
                            </td>
                            <td>{r.attempts}</td>
                            <td>
                              <button
                                type="button"
                                onClick={() => handleOpenSimAttempts(r.scenario_id)}
                                className="secondary-btn small"
                                style={{ padding: '2px 8px', fontSize: '11px', height: '22px', display: 'flex', alignItems: 'center', gap: '3px', margin: 'auto' }}
                              >
                                Visualizar
                              </button>
                            </td>
                          </tr>
                        );
                      })}
                    </tbody>
                  </table>
                )}
              </div>

              {/* Evaluations Section */}
              <div>
                <h3 style={{ fontSize: '15px', fontWeight: '700', marginBottom: '10px', color: 'var(--admin-sidebar-bg)' }}>
                  Avaliações de Conteúdo (Teóricas)
                </h3>
                {evaluationResults.length === 0 ? (
                  <div style={{ padding: '20px', textAlign: 'center', color: 'var(--text-secondary)', background: '#f8fafc', borderRadius: '6px' }}>
                    Você ainda não realizou nenhuma avaliação teórica.
                  </div>
                ) : (
                  <table className="colab-table" style={{ width: '100%' }}>
                    <thead>
                      <tr>
                        <th style={{ textAlign: 'left' }}>Categoria</th>
                        <th>Status</th>
                        <th>Tentativas</th>
                        <th>Gabarito</th>
                      </tr>
                    </thead>
                    <tbody>
                      {evaluationResults.map(r => {
                        const isPassed = r.passed;
                        return (
                          <tr key={r.id}>
                            <td style={{ textAlign: 'left', fontWeight: '500' }}>{r.category_name}</td>
                            <td>
                              <span 
                                className="badge" 
                                style={{ backgroundColor: isPassed ? '#2ecc71' : '#e74c3c' }}
                              >
                                {isPassed ? 'Aprovado' : 'Reprovado'}
                              </span>
                            </td>
                            <td>{r.attempts}</td>
                            <td>
                              <button
                                type="button"
                                onClick={() => handleOpenEvalAttempts(r.category_name)}
                                className="secondary-btn small"
                                style={{ padding: '2px 8px', fontSize: '11px', height: '22px', display: 'flex', alignItems: 'center', gap: '3px', margin: 'auto' }}
                              >
                                Visualizar
                              </button>
                            </td>
                          </tr>
                        );
                      })}
                    </tbody>
                  </table>
                )}
              </div>
            </>
          )}
        </div>

        <div className="modal-buttons" style={{ borderTop: '1px solid #eee', paddingTop: '12px', marginTop: '15px', flexShrink: 0 }}>
          <button className="secondary-btn" onClick={onClose}>
            Fechar Histórico
          </button>
        </div>
      </div>

      {/* --- NESTED ATTEMPT TRANSCRIPT MODALS --- */}
      <AttemptHistoryModal
        isOpen={simAttemptOpen}
        onClose={() => setSimAttemptOpen(false)}
        userId={userId}
        scenarioId={simAttemptScenarioId}
        clientName={simAttemptClientName}
      />

      <EvaluationAttemptHistoryModal
        isOpen={evalAttemptOpen}
        onClose={() => setEvalAttemptOpen(false)}
        userId={userId}
        categoryName={evalAttemptCategoryName}
      />
    </div>
  );
};
