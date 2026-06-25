import React from 'react';
import { Volume2, VolumeX, Trash2, Search, LogOut, Shield } from 'lucide-react';
import type { Profile } from '../types';
import logoImg from '../assets/logo.png';

interface SidebarProps {
  user: Profile;
  searchQuery: string;
  setSearchQuery: (q: string) => void;
  soundEnabled: boolean;
  setSearchEnabled?: any; // compat placeholder if needed
  setSoundEnabled: (s: boolean) => void;
  lastAccuracy: number;
  bestAccuracy: number;
  onClearHistory: () => void;
  onLogout: () => void;
  children: React.ReactNode;
  className?: string;
}

export const Sidebar: React.FC<SidebarProps> = ({
  user,
  searchQuery,
  setSearchQuery,
  soundEnabled,
  setSoundEnabled,
  lastAccuracy,
  bestAccuracy,
  onClearHistory,
  onLogout,
  children,
  className,
}) => {
  return (
    <aside className={`sidebar ${className || ''}`}>
      {/* Sidebar Header */}
      <header className="sidebar-header">
        <div className="user-profile">
          <img src={logoImg} alt="Sebratel" style={{ height: '28px', width: 'auto', objectFit: 'contain' }} />
        </div>
        <div className="header-actions">
          {/* Sound toggle */}
          <button 
            className="icon-btn" 
            title="Toggle Som" 
            onClick={() => setSoundEnabled(!soundEnabled)}
          >
            {soundEnabled ? <Volume2 size={20} /> : <VolumeX size={20} />}
          </button>
          
          {/* Switch to Admin dashboard (if admin) or standard Logout */}
          {user.role === 'admin' ? (
            <button 
              className="icon-btn" 
              title="Voltar ao Painel" 
              onClick={() => window.location.hash = '#/admin'}
            >
              <Shield size={20} style={{ color: 'var(--brand-red)' }} />
            </button>
          ) : (
            <button 
              className="icon-btn" 
              title="Sair" 
              onClick={onLogout}
            >
              <LogOut size={20} />
            </button>
          )}
        </div>
      </header>

      {/* Stats Panel */}
      <div className="ranking-panel">
        <div className="ranking-item">
          <span className="ranking-label">Última:</span>
          <span className="ranking-value">{lastAccuracy}%</span>
        </div>
        <div className="ranking-item">
          <span className="ranking-label">Melhor:</span>
          <span className="ranking-value" style={{ color: '#25D366' }}>{bestAccuracy}%</span>
        </div>
        <button 
          className="icon-btn small-btn" 
          title="Limpar Histórico Local" 
          onClick={onClearHistory}
        >
          <Trash2 size={14} />
        </button>
      </div>

      {/* Search Bar */}
      <div className="search-bar">
        <div className="search-input-wrapper">
          <Search size={16} style={{ color: 'var(--text-secondary)' }} />
          <input 
            type="text" 
            placeholder="Pesquisar atendimento..." 
            value={searchQuery}
            onChange={(e) => setSearchQuery(e.target.value)}
          />
        </div>
      </div>

      {/* Chat List Container */}
      <div className="chat-list">
        {children}
      </div>
    </aside>
  );
};
