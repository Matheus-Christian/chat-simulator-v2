import React, { useEffect, useRef, useState } from 'react';
import { Lightbulb, ArrowLeft } from 'lucide-react';
import type { Scenario, ChatOption, ChatStepWithOptions } from '../types';

const getInitials = (name: string) => {
  const cleanName = name || '?';
  const parts = cleanName.trim().split(/\s+/);
  if (parts.length === 1) return parts[0].substring(0, 2).toUpperCase();
  return (parts[0].charAt(0) + parts[parts.length - 1].charAt(0)).toUpperCase();
};

interface Message {
  text: string;
  type: 'in' | 'out';
  time: string;
  stepKey?: string;
  optionId?: string;
}

interface ChatAreaProps {
  activeScenario: Scenario | null;
  messages: Message[];
  isTyping: boolean;
  clientStatus: string;
  tmaText: string;
  protocolText: string;
  soundEnabled: boolean;
  onOpenGuidance: () => void;
  isGuidanceDisabled: boolean;
  options: ChatOption[];
  onSelectOption: (opt: ChatOption) => void;
  onBackMobile: () => void;
  editMode?: boolean;
  isAdmin?: boolean;
  onEditNode?: (nodeKey: string) => void;
  activeStepKey?: string | null;
  activeStepObject?: ChatStepWithOptions | null;
  onSaveInlineMessage?: (index: number, newText: string, stepKey?: string, optionId?: string) => Promise<void>;
  onSaveActiveNodeInline?: (stepKey: string, text: string, options: any[]) => Promise<void>;
}

// Global AudioContext cache to prevent garbage collection issues
let audioCtx: AudioContext | null = null;

const playSynthSound = (type: 'in' | 'out') => {
  try {
    const AudioContextClass = window.AudioContext || (window as any).webkitAudioContext;
    if (!AudioContextClass) return;
    
    if (!audioCtx) {
      audioCtx = new AudioContextClass();
    }
    
    if (audioCtx.state === 'suspended') {
      audioCtx.resume();
    }
    
    const oscillator = audioCtx.createOscillator();
    const gainNode = audioCtx.createGain();
    
    oscillator.connect(gainNode);
    gainNode.connect(audioCtx.destination);
    
    if (type === 'in') {
      oscillator.type = 'sine';
      oscillator.frequency.setValueAtTime(500, audioCtx.currentTime);
      oscillator.frequency.exponentialRampToValueAtTime(700, audioCtx.currentTime + 0.1);
      gainNode.gain.setValueAtTime(0.1, audioCtx.currentTime);
      gainNode.gain.exponentialRampToValueAtTime(0.01, audioCtx.currentTime + 0.1);
      oscillator.start(audioCtx.currentTime);
      oscillator.stop(audioCtx.currentTime + 0.1);
    } else {
      oscillator.type = 'sine';
      oscillator.frequency.setValueAtTime(400, audioCtx.currentTime);
      oscillator.frequency.exponentialRampToValueAtTime(300, audioCtx.currentTime + 0.1);
      gainNode.gain.setValueAtTime(0.05, audioCtx.currentTime);
      gainNode.gain.exponentialRampToValueAtTime(0.01, audioCtx.currentTime + 0.1);
      oscillator.start(audioCtx.currentTime);
      oscillator.stop(audioCtx.currentTime + 0.1);
    }
  } catch (e) {
    console.error('Audio play error:', e);
  }
};

export const ChatArea: React.FC<ChatAreaProps> = ({
  activeScenario,
  messages,
  isTyping,
  clientStatus,
  tmaText,
  protocolText,
  soundEnabled,
  onOpenGuidance,
  isGuidanceDisabled,
  options,
  onSelectOption,
  onBackMobile,
  editMode = false,
  isAdmin = false,
  onEditNode,
  activeStepKey,
  activeStepObject,
  onSaveInlineMessage,
  onSaveActiveNodeInline,
}) => {
  const chatBoxRef = useRef<HTMLDivElement>(null);
  const prevMessagesLength = useRef(messages.length);

  // Inline editing states for historical messages
  const [editingMessageIndex, setEditingMessageIndex] = useState<number | null>(null);
  const [tempMessageText, setTempMessageText] = useState<string>('');

  // Inline editing states for the current active node (footer)
  const [isEditingActiveNode, setIsEditingActiveNode] = useState(false);
  const [activeNodeText, setActiveNodeText] = useState('');
  const [activeNodeOptions, setActiveNodeOptions] = useState<any[]>([]);

  useEffect(() => {
    setIsEditingActiveNode(false);
  }, [activeStepKey, options]);

  const handleStartEditActiveNode = () => {
    if (!activeStepObject) return;
    setIsEditingActiveNode(true);
    setActiveNodeText(activeStepObject.is_system_action ? (activeStepObject.system_message || '') : (activeStepObject.client_message || ''));
    setActiveNodeOptions(activeStepObject.options.map(o => ({
      id: o.id,
      option_text: o.option_text,
      points: o.points,
      next_step_key: o.next_step_key
    })));
  };

  // Auto-scroll to bottom
  useEffect(() => {
    if (chatBoxRef.current) {
      chatBoxRef.current.scrollTop = chatBoxRef.current.scrollHeight;
    }
  }, [messages, isTyping]);

  // Audio trigger
  useEffect(() => {
    if (messages.length > prevMessagesLength.current) {
      const lastMsg = messages[messages.length - 1];
      if (soundEnabled) {
        playSynthSound(lastMsg.type);
      }
    }
    prevMessagesLength.current = messages.length;
  }, [messages, soundEnabled]);

  if (!activeScenario) {
    return (
      <main className="chat-area">
        <div className="welcome-screen">
          <svg 
            width="80" 
            height="80" 
            viewBox="0 0 24 24" 
            fill="none" 
            stroke="currentColor" 
            strokeWidth="1.5" 
            strokeLinecap="round" 
            strokeLinejoin="round" 
            style={{ color: '#ccc' }}
          >
            <path d="M21 15a2 2 0 0 1-2 2H7l-4 4V5a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2z"></path>
          </svg>
          <h2 style={{ fontWeight: '700' }}>Simulador de Atendimento</h2>
          <p style={{ maxWidth: '400px', fontSize: '14px', lineHeight: '1.5' }}>
            Selecione um cliente na lista à esquerda para começar o treinamento de chat.
          </p>
          <p style={{ maxWidth: '400px', fontSize: '13px', color: 'var(--text-secondary)' }}>
            Dica: Durante o chat, use o ícone de lâmpada no canto superior direito para ver orientações específicas.
          </p>
        </div>
      </main>
    );
  }

  return (
    <main className="chat-area">
      {/* Chat Header */}
      <header className="chat-header">
        <div className="chat-header-info">
          <button 
            className="icon-btn mobile-back-btn" 
            onClick={onBackMobile}
          >
            <ArrowLeft size={18} />
          </button>
          
          <div className="avatar-initials">
            {getInitials(activeScenario.client_name)}
          </div>
          
          <div className="client-details">
            <span className="client-name">{activeScenario.client_name}</span>
            <span className="client-status">{clientStatus}</span>
          </div>
        </div>

        <div className="header-right" style={{ display: 'flex', alignItems: 'center', gap: '12px' }}>
          {editMode && isAdmin && (
            <button 
              className="secondary-btn small" 
              title="Editar Cenário" 
              onClick={() => onEditNode?.(activeStepKey || 'start')}
              style={{ display: 'flex', alignItems: 'center', gap: '4px', height: '36px', padding: '0 12px', borderColor: 'var(--brand-red)', color: 'var(--brand-red)', fontWeight: 600 }}
            >
              ✎ Editar Cenário
            </button>
          )}

          <div className="kpi-panel">
            <div className="kpi-item">
              <span className="kpi-label">TMA:</span>
              <span className="kpi-value">{tmaText}</span>
            </div>
            <div className="kpi-item" style={{ borderLeft: '1px solid #e0e0e0', paddingLeft: '12px' }}>
              <span className="kpi-label">Protocolo:</span>
              <span className="kpi-value" style={{ color: 'var(--text-primary)' }}>{protocolText}</span>
            </div>
          </div>
          
          <button 
            className="icon-btn" 
            title="Orientações de Suporte" 
            onClick={onOpenGuidance}
            disabled={isGuidanceDisabled}
            style={isGuidanceDisabled ? { opacity: 0.5, cursor: 'not-allowed' } : undefined}
          >
            <Lightbulb size={20} style={{ color: isGuidanceDisabled ? '#8696a0' : '#f59e0b' }} />
          </button>
        </div>
      </header>

      {/* Chat Messages Box */}
      <div className="chat-box" ref={chatBoxRef}>
        {messages.map((msg, index) => {
          const isMessageEditing = editingMessageIndex === index;
          return (
            <div key={index} className="message-row" style={{ display: 'flex', flexDirection: 'column', alignItems: msg.type === 'in' ? 'flex-start' : 'flex-end', marginBottom: '8px' }}>
              <div className={`message message-${msg.type}`} style={{ position: 'relative' }}>
                {isMessageEditing ? (
                  <div style={{ display: 'flex', flexDirection: 'column', gap: '8px', minWidth: '220px' }}>
                    <textarea
                      value={tempMessageText}
                      onChange={(e) => setTempMessageText(e.target.value)}
                      style={{ width: '100%', padding: '6px', fontSize: '13px', borderRadius: '4px', border: '1px solid #cbd5e1', resize: 'vertical' }}
                      rows={2}
                    />
                    <div style={{ display: 'flex', gap: '6px', justifyContent: 'flex-end' }}>
                      <button
                        type="button"
                        className="secondary-btn small"
                        style={{ padding: '2px 8px', fontSize: '11px', height: '22px' }}
                        onClick={() => setEditingMessageIndex(null)}
                      >
                        Cancelar
                      </button>
                      <button
                        type="button"
                        className="primary-btn small"
                        style={{ padding: '2px 8px', fontSize: '11px', height: '22px' }}
                        onClick={async () => {
                          if (onSaveInlineMessage) {
                            await onSaveInlineMessage(index, tempMessageText, msg.stepKey, msg.optionId);
                          }
                          setEditingMessageIndex(null);
                        }}
                      >
                        Salvar
                      </button>
                    </div>
                  </div>
                ) : (
                  <>
                    {msg.text}
                    <span className="message-time">{msg.time}</span>
                  </>
                )}
              </div>
              {editMode && isAdmin && msg.stepKey && !isMessageEditing && (
                <div 
                  style={{ 
                    fontSize: '11px', 
                    color: 'var(--text-secondary)', 
                    display: 'flex', 
                    alignItems: 'center', 
                    gap: '6px', 
                    marginTop: '4px', 
                    background: '#f8fafc',
                    padding: '2px 8px',
                    borderRadius: '4px',
                    border: '1px solid #e2e8f0',
                    cursor: 'pointer',
                    userSelect: 'none'
                  }}
                  onClick={() => {
                    setEditingMessageIndex(index);
                    setTempMessageText(msg.text);
                  }}
                  title="Editar este balão diretamente"
                >
                  <span style={{ fontWeight: 600 }}>Nó:</span> <code style={{ color: 'var(--brand-red)', fontFamily: 'monospace' }}>{msg.stepKey}</code>
                  <span style={{ fontSize: '10px', color: 'var(--brand-red)' }}>✎ Editar texto</span>
                </div>
              )}
            </div>
          );
        })}

        {isTyping && (
          <div className="message-row">
            <div className="typing-indicator">
              <div className="dot"></div>
              <div className="dot"></div>
              <div className="dot"></div>
            </div>
          </div>
        )}
      </div>

      {/* Operator options container */}
      <footer className="chat-footer">
        {editMode && isAdmin && activeStepKey && (
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', width: '100%', marginBottom: '10px', padding: '0 5px', borderBottom: '1px solid #eee', paddingBottom: '6px' }}>
            <span style={{ fontSize: '12px', color: 'var(--text-secondary)' }}>
              Nó atual: <code style={{ fontWeight: 'bold', color: 'var(--brand-red)', fontFamily: 'monospace' }}>{activeStepKey}</code>
            </span>
            {!isEditingActiveNode && (
              <button 
                onClick={handleStartEditActiveNode}
                className="secondary-btn small"
                style={{ padding: '4px 10px', fontSize: '11px', display: 'flex', alignItems: 'center', gap: '4px', height: '24px', borderColor: 'var(--brand-red)', color: 'var(--brand-red)' }}
              >
                ✎ Editar este nó
              </button>
            )}
          </div>
        )}
        
        {isEditingActiveNode ? (
          <div style={{ display: 'flex', flexDirection: 'column', gap: '12px', width: '100%', padding: '10px', background: '#f8fafc', borderRadius: '8px', border: '1px solid #cbd5e1' }} onClick={(e) => e.stopPropagation()}>
            <div className="form-group" style={{ margin: 0 }}>
              <label style={{ fontSize: '11px', fontWeight: 600, display: 'block', marginBottom: '4px' }}>
                {activeStepObject?.is_system_action ? 'Mensagem de Sistema (Ação)' : 'Mensagem do Cliente'}
              </label>
              <textarea
                value={activeNodeText}
                onChange={(e) => setActiveNodeText(e.target.value)}
                style={{ width: '100%', padding: '6px', fontSize: '13px', borderRadius: '4px', border: '1px solid #cbd5e1', resize: 'vertical' }}
                rows={2}
              />
            </div>

            <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(200px, 1fr))', gap: '10px' }}>
              {activeNodeOptions.map((opt, idx) => (
                <div key={idx} style={{ background: '#fff', padding: '8px', borderRadius: '6px', border: '1px solid #e2e8f0' }}>
                  <div style={{ fontSize: '10px', fontWeight: 700, color: 'var(--text-secondary)', marginBottom: '4px' }}>Opção {idx + 1}</div>
                  <textarea
                    value={opt.option_text}
                    onChange={(e) => {
                      const copy = [...activeNodeOptions];
                      copy[idx].option_text = e.target.value;
                      setActiveNodeOptions(copy);
                    }}
                    placeholder="Texto da opção..."
                    style={{ width: '100%', padding: '6px 8px', fontSize: '12px', marginBottom: '6px', borderRadius: '4px', border: '1px solid #cbd5e1', resize: 'vertical', fontFamily: 'inherit' }}
                    rows={2}
                  />
                  <div style={{ display: 'flex', gap: '6px', fontSize: '10px' }}>
                    <label style={{ flex: 1 }}>
                      Pontos:
                      <input
                        type="number"
                        min={0}
                        max={1}
                        value={opt.points}
                        onChange={(e) => {
                          const copy = [...activeNodeOptions];
                          copy[idx].points = Number(e.target.value);
                          setActiveNodeOptions(copy);
                        }}
                        style={{ width: '100%', padding: '2px', fontSize: '10px', borderRadius: '3px', border: '1px solid #cbd5e1', marginTop: '2px' }}
                      />
                    </label>
                    <label style={{ flex: 1.5 }}>
                      Próximo:
                      <input
                        type="text"
                        value={opt.next_step_key}
                        onChange={(e) => {
                          const copy = [...activeNodeOptions];
                          copy[idx].next_step_key = e.target.value;
                          setActiveNodeOptions(copy);
                        }}
                        placeholder="ID do próximo nó..."
                        style={{ width: '100%', padding: '2px', fontSize: '10px', borderRadius: '3px', border: '1px solid #cbd5e1', marginTop: '2px' }}
                      />
                    </label>
                  </div>
                </div>
              ))}
            </div>

            <div style={{ display: 'flex', gap: '8px', justifyContent: 'flex-end', marginTop: '4px' }}>
              <button
                type="button"
                className="secondary-btn small"
                onClick={() => setIsEditingActiveNode(false)}
              >
                Cancelar
              </button>
              <button
                type="button"
                className="primary-btn small"
                style={{ backgroundColor: 'var(--brand-red)' }}
                onClick={async () => {
                  if (onSaveActiveNodeInline && activeStepKey) {
                    await onSaveActiveNodeInline(activeStepKey, activeNodeText, activeNodeOptions);
                  }
                  setIsEditingActiveNode(false);
                }}
              >
                Salvar Alterações
              </button>
            </div>
          </div>
        ) : (
          <div className="options-container">
            {options.length > 0 && options.map((opt) => (
              <button 
                key={opt.id}
                onClick={() => onSelectOption(opt)}
                className="option-btn"
                style={editMode && isAdmin ? { display: 'flex', flexDirection: 'column', alignItems: 'center', gap: '2px', padding: '8px 12px' } : undefined}
              >
                <span style={{ fontWeight: 500 }}>{opt.option_text}</span>
                {editMode && isAdmin && (
                  <span style={{ fontSize: '10px', opacity: 0.8, borderTop: '1px solid rgba(0,0,0,0.1)', paddingTop: '2px', marginTop: '2px', width: '100%', display: 'block', textAlign: 'center' }}>
                    Pontos: {opt.points} pt | Próximo: ➔ {opt.next_step_key === 'END' ? 'FIM' : opt.next_step_key === 'END_VISITA' ? 'VISITA' : opt.next_step_key}
                  </span>
                )}
              </button>
            ))}
          </div>
        )}
      </footer>
    </main>
  );
};
