import React, { useEffect, useState } from 'react';
import { X } from 'lucide-react';
import { supabase } from '../lib/supabase';
import type { SimulationAttempt } from '../types';
import { getDifficultyText } from '../utils/format';

interface AttemptHistoryModalProps {
  isOpen: boolean;
  onClose: () => void;
  userId: string;
  scenarioId: string;
  clientName: string;
}

export const AttemptHistoryModal: React.FC<AttemptHistoryModalProps> = ({
  isOpen,
  onClose,
  userId,
  scenarioId,
  clientName
}) => {
  const [attempts, setAttempts] = useState<SimulationAttempt[]>([]);
  const [selectedAttempt, setSelectedAttempt] = useState<SimulationAttempt | null>(null);
  const [loading, setLoading] = useState(false);

  useEffect(() => {
    const fetchAttempts = async () => {
      setLoading(true);
      try {
        const { data, error } = await supabase
          .from('simulation_attempts')
          .select('*')
          .eq('user_id', userId)
          .eq('scenario_id', scenarioId)
          .order('created_at', { ascending: false });

        if (error) throw error;
        setAttempts(data || []);
        if (data && data.length > 0) {
          setSelectedAttempt(data[0]);
        } else {
          setSelectedAttempt(null);
        }
      } catch (err) {
        console.error('Error fetching attempts:', err);
      } finally {
        setLoading(false);
      }
    };

    if (isOpen && userId && scenarioId) {
      fetchAttempts();
    }
  }, [isOpen, userId, scenarioId]);

  if (!isOpen) return null;

  return (
    <div className="admin-modal-overlay" style={{ zIndex: 1100 }}>
      <div className="admin-modal-content large" style={{ width: '90%', maxWidth: '1000px', height: '80vh', display: 'flex', flexDirection: 'column', padding: '24px' }}>
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '15px', borderBottom: '1px solid #eee', paddingBottom: '10px', flexShrink: 0 }}>
          <h2 style={{ margin: 0, fontSize: '18px', fontWeight: 700 }}>
            Histórico de Tentativas: <span style={{ color: 'var(--brand-red)' }}>{getDifficultyText(scenarioId)}</span> ({clientName})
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
            Nenhuma tentativa registrada para este cenário.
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
                      Assertividade: {att.accuracy}%
                    </div>
                    <div style={{ display: 'flex', justifyContent: 'space-between', fontSize: '11px', color: '#64748b' }}>
                      <span>TMA: {att.tma}</span>
                      <span>Pontos: {att.score} pt</span>
                    </div>
                    <div style={{ fontSize: '10px', color: '#94a3b8', textAlign: 'right' }}>
                      {dateStr}
                    </div>
                  </div>
                );
              })}
            </div>

            {/* Right Pane: Chat Log View */}
            <div style={{ flex: 1, display: 'flex', flexDirection: 'column', background: '#efeae2', borderRadius: '8px', border: '1px solid #cbd5e1', overflow: 'hidden' }}>
              {selectedAttempt ? (
                <div style={{ display: 'flex', flexDirection: 'column', height: '100%' }}>
                  {/* Header */}
                  <div style={{ padding: '10px 15px', background: '#f0f2f5', borderBottom: '1px solid #e0e2e5', display: 'flex', justifyContent: 'space-between', fontSize: '12px', fontWeight: 600 }}>
                    <span>Transcrição da Conversa</span>
                    <span style={{ color: '#64748b' }}>TMA total: {selectedAttempt.tma}</span>
                  </div>

                  {/* Message Box */}
                  <div style={{ flex: 1, overflowY: 'auto', padding: '15px', display: 'flex', flexDirection: 'column', gap: '10px' }}>
                    {selectedAttempt.chat_log && Array.isArray(selectedAttempt.chat_log) && selectedAttempt.chat_log.map((msg: any, mIdx: number) => {
                      const isClient = msg.type === 'in';
                      return (
                        <div 
                          key={mIdx} 
                          style={{ 
                            display: 'flex', 
                            flexDirection: 'column', 
                            alignItems: isClient ? 'flex-start' : 'flex-end',
                            width: '100%'
                          }}
                        >
                          <div 
                            style={{ 
                              background: isClient ? '#fff' : '#fff8a6', 
                              color: 'var(--text-primary)', 
                              borderRadius: isClient ? '12px 12px 12px 0' : '12px 12px 0 12px', 
                              padding: '8px 12px', 
                              boxShadow: '0 1px 2px rgba(0,0,0,0.1)', 
                              maxWidth: '85%', 
                              fontSize: '13px',
                              lineHeight: '1.4'
                            }}
                          >
                            <div>{msg.text}</div>
                            <div style={{ fontSize: '9px', color: '#94a3b8', textAlign: 'right', marginTop: '4px' }}>
                              {msg.time}
                            </div>
                          </div>
                          {msg.stepKey && (
                            <span style={{ fontSize: '9px', color: '#94a3b8', margin: '2px 5px 0' }}>
                              Nó: {msg.stepKey}
                            </span>
                          )}
                        </div>
                      );
                    })}
                  </div>
                </div>
              ) : (
                <div style={{ display: 'flex', justifyContent: 'center', alignItems: 'center', flex: 1, color: '#64748b', fontSize: '14px' }}>
                  Selecione uma tentativa à esquerda para visualizar a conversa.
                </div>
              )}
            </div>
          </div>
        )}
      </div>
    </div>
  );
};
