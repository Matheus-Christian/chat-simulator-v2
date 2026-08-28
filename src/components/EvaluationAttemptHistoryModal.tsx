import React, { useEffect, useState } from 'react';
import { X, CheckCircle, XCircle } from 'lucide-react';
import { supabase } from '../lib/supabase';
import type { EvaluationAttempt } from '../types';

interface EvaluationAttemptHistoryModalProps {
  isOpen: boolean;
  onClose: () => void;
  userId: string;
  categoryName: string;
}

export const EvaluationAttemptHistoryModal: React.FC<EvaluationAttemptHistoryModalProps> = ({
  isOpen,
  onClose,
  userId,
  categoryName
}) => {
  const [attempts, setAttempts] = useState<EvaluationAttempt[]>([]);
  const [selectedAttempt, setSelectedAttempt] = useState<EvaluationAttempt | null>(null);
  const [loading, setLoading] = useState(false);

  useEffect(() => {
    const fetchAttempts = async () => {
      setLoading(true);
      try {
        const { data, error } = await supabase
          .from('evaluation_attempts')
          .select('*')
          .eq('user_id', userId)
          .eq('category_name', categoryName)
          .order('created_at', { ascending: false });

        if (error) throw error;
        setAttempts(data || []);
        if (data && data.length > 0) {
          setSelectedAttempt(data[0]);
        } else {
          setSelectedAttempt(null);
        }
      } catch (err) {
        console.error('Error fetching evaluation attempts:', err);
      } finally {
        setLoading(false);
      }
    };

    if (isOpen && userId && categoryName) {
      fetchAttempts();
    }
  }, [isOpen, userId, categoryName]);

  if (!isOpen) return null;

  return (
    <div className="admin-modal-overlay" style={{ zIndex: 1100 }}>
      <div className="admin-modal-content large" style={{ width: '90%', maxWidth: '1000px', height: '80vh', display: 'flex', flexDirection: 'column', padding: '24px' }}>
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '15px', borderBottom: '1px solid #eee', paddingBottom: '10px', flexShrink: 0 }}>
          <h2 style={{ margin: 0, fontSize: '18px', fontWeight: 700 }}>
            Tentativas de Avaliação Teórica: <span style={{ color: 'var(--brand-red)' }}>{categoryName}</span>
          </h2>
          <button className="icon-btn" onClick={onClose}>
            <X size={18} />
          </button>
        </div>

        {loading ? (
          <div style={{ display: 'flex', justifyContent: 'center', alignItems: 'center', flex: 1 }}>
            <span>Carregando histórico...</span>
          </div>
        ) : attempts.length === 0 ? (
          <div style={{ display: 'flex', justifyContent: 'center', alignItems: 'center', flex: 1, color: 'var(--text-secondary)' }}>
            Nenhuma tentativa de avaliação registrada para esta categoria.
          </div>
        ) : (
          <div style={{ display: 'flex', flex: 1, overflow: 'hidden', gap: '20px' }}>
            {/* Left Pane: Attempts List */}
            <div style={{ width: '300px', display: 'flex', flexDirection: 'column', gap: '10px', overflowY: 'auto', paddingRight: '10px', borderRight: '1px solid #e2e8f0', flexShrink: 0 }}>
              {attempts.map((att, idx) => {
                const isSelected = selectedAttempt?.id === att.id;
                const dateStr = new Date(att.created_at).toLocaleString('pt-BR');
                return (
                  <div
                    key={att.id}
                    onClick={() => setSelectedAttempt(att)}
                    style={{
                      padding: '12px',
                      borderRadius: '8px',
                      border: '1px solid',
                      borderColor: isSelected ? 'var(--brand-red)' : '#cbd5e1',
                      backgroundColor: isSelected ? '#fff5f5' : '#fff',
                      cursor: 'pointer',
                      transition: 'all 0.2s',
                      display: 'flex',
                      flexDirection: 'column',
                      gap: '6px'
                    }}
                  >
                    <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
                      <span style={{ fontSize: '11px', color: '#64748b', fontWeight: 600 }}>Tentativa #{attempts.length - idx}</span>
                      <span style={{
                        fontSize: '10px',
                        fontWeight: 700,
                        backgroundColor: att.passed ? '#d1fae5' : '#fee2e2',
                        color: att.passed ? '#065f46' : '#991b1b',
                        padding: '2px 6px',
                        borderRadius: '4px'
                      }}>
                        {att.passed ? 'Aprovado' : 'Reprovado'}
                      </span>
                    </div>
                    <div style={{ fontSize: '14px', fontWeight: 700, color: 'var(--text-primary)' }}>
                      Nota (Acertos): {att.score}%
                    </div>
                    <div style={{ fontSize: '10px', color: '#94a3b8', textAlign: 'right' }}>
                      {dateStr}
                    </div>
                  </div>
                );
              })}
            </div>

            {/* Right Pane: Questions Transcript */}
            <div style={{ flex: 1, display: 'flex', flexDirection: 'column', background: '#f8fafc', borderRadius: '8px', border: '1px solid #cbd5e1', overflow: 'hidden' }}>
              {selectedAttempt ? (
                <div style={{ display: 'flex', flexDirection: 'column', height: '100%' }}>
                  {/* Header */}
                  <div style={{ padding: '10px 15px', background: '#f0f2f5', borderBottom: '1px solid #e0e2e5', display: 'flex', justifyContent: 'space-between', fontSize: '12px', fontWeight: 600 }}>
                    <span>Questões e Respostas do Colaborador</span>
                    <span style={{ color: selectedAttempt.passed ? '#065f46' : '#991b1b' }}>
                      Nota: {selectedAttempt.score}%
                    </span>
                  </div>

                  {/* Questions Scroll Area */}
                  <div style={{ flex: 1, overflowY: 'auto', padding: '15px', display: 'flex', flexDirection: 'column', gap: '15px' }}>
                    {selectedAttempt.answers && Array.isArray(selectedAttempt.answers) && selectedAttempt.answers.map((ans: any, qIdx: number) => {
                      return (
                        <div 
                          key={qIdx} 
                          style={{ 
                            background: '#fff', 
                            borderRadius: '8px', 
                            padding: '12px 16px', 
                            boxShadow: '0 1px 3px rgba(0,0,0,0.05)', 
                            borderLeft: '4px solid',
                            borderColor: ans.is_correct ? '#2ecc71' : '#e74c3c',
                            display: 'flex',
                            flexDirection: 'column',
                            gap: '8px'
                          }}
                        >
                          <div style={{ fontWeight: 600, fontSize: '13px', display: 'flex', alignItems: 'center', gap: '8px' }}>
                            {ans.is_correct ? (
                              <CheckCircle size={15} style={{ color: '#2ecc71', flexShrink: 0 }} />
                            ) : (
                              <XCircle size={15} style={{ color: '#e74c3c', flexShrink: 0 }} />
                            )}
                            Questão {qIdx + 1}: {ans.question_text}
                          </div>
                          
                          <div style={{ fontSize: '12px', paddingLeft: '23px', display: 'flex', flexDirection: 'column', gap: '4px' }}>
                            <div style={{ 
                              color: ans.is_correct ? '#065f46' : '#991b1b',
                              backgroundColor: ans.is_correct ? '#e8fdf0' : '#fdf2f2',
                              padding: '6px 10px',
                              borderRadius: '4px',
                              border: '1px solid',
                              borderColor: ans.is_correct ? '#a7f3d0' : '#fca5a5'
                            }}>
                              <strong>Resposta Escolhida:</strong> {ans.chosen_option}
                            </div>
                            
                            {!ans.is_correct && (
                              <div style={{ 
                                color: '#1e3a8a',
                                backgroundColor: '#eff6ff',
                                padding: '6px 10px',
                                borderRadius: '4px',
                                border: '1px solid #bfdbfe',
                                marginTop: '4px'
                              }}>
                                <strong>Gabarito Correto:</strong> {ans.correct_option}
                              </div>
                            )}
                          </div>
                        </div>
                      );
                    })}
                  </div>
                </div>
              ) : (
                <div style={{ display: 'flex', justifyContent: 'center', alignItems: 'center', flex: 1, color: '#64748b', fontSize: '14px' }}>
                  Selecione uma tentativa à esquerda para ver o gabarito detalhado.
                </div>
              )}
            </div>
          </div>
        )}
      </div>
    </div>
  );
};
