import React, { useEffect, useRef } from 'react';
import { Lightbulb, ArrowLeft } from 'lucide-react';
import type { Scenario, ChatOption } from '../types';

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
}) => {
  const chatBoxRef = useRef<HTMLDivElement>(null);
  const prevMessagesLength = useRef(messages.length);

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

        <div className="header-right">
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
        {messages.map((msg, index) => (
          <div key={index} className="message-row">
            <div className={`message message-${msg.type}`}>
              {msg.text}
              <span className="message-time">{msg.time}</span>
            </div>
          </div>
        ))}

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
        <div className="options-container">
          {options.length > 0 && options.map((opt) => (
            <button 
              key={opt.id}
              onClick={() => onSelectOption(opt)}
              className="option-btn"
            >
              {opt.option_text}
            </button>
          ))}
        </div>
      </footer>
    </main>
  );
};
