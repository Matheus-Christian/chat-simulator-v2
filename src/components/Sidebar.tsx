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
  editMode?: boolean;
  setEditMode?: (e: boolean) => void;
  onNewCategory?: () => void;
  onNewScenario?: () => void;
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
  editMode = false,
  setEditMode,
  onNewCategory,
  onNewScenario,
}) => {
  return (
    <aside className={`sidebar ${className || ''}`}>
      {/* Sidebar Header */}
      <header className="sidebar-header">
        <div className="user-profile">
          <img src={logoImg} alt="Sebratel" style={{ height: '28px', width: 'auto', objectFit: 'contain' }} />
        </div>
        <div className="header-actions" style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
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
            <>
              {/* Toggle Edit Mode */}
              <button 
                className="icon-btn" 
                title={editMode ? "Desativar Modo Edição" : "Ativar Modo Edição"} 
                onClick={() => setEditMode?.(!editMode)}
                style={editMode ? { color: 'var(--brand-red)', backgroundColor: 'rgba(209, 11, 23, 0.15)' } : undefined}
              >
                <span style={{ fontSize: '16px', fontWeight: 'bold' }}>✎</span>
              </button>
              
              <button 
                className="icon-btn" 
                title="Voltar ao Painel" 
                onClick={() => window.location.hash = '#/admin'}
              >
                <Shield size={20} style={{ color: 'var(--brand-red)' }} />
              </button>
            </>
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

      {/* Edit Mode Category & Scenario Controls */}
      {editMode && user.role === 'admin' && (
        <div style={{ display: 'flex', gap: '8px', padding: '10px 16px', background: '#f8fafc', borderBottom: '1px solid var(--border-color)', flexShrink: 0 }}>
          <button 
            type="button"
            onClick={onNewCategory} 
            className="primary-btn small" 
            style={{ flex: 1, padding: '6px 8px', fontSize: '11px', display: 'flex', alignItems: 'center', justifyContent: 'center', gap: '4px', height: '30px' }}
          >
            + Nova Categoria
          </button>
          <button 
            type="button"
            onClick={onNewScenario} 
            className="primary-btn small" 
            style={{ flex: 1, padding: '6px 8px', fontSize: '11px', display: 'flex', alignItems: 'center', justifyContent: 'center', gap: '4px', backgroundColor: 'var(--admin-sidebar-bg)', height: '30px' }}
          >
            + Novo Cenário
          </button>
        </div>
      )}

      {/* Chat List Container */}
      <div className="chat-list" style={{ flex: 1, overflowY: 'auto' }}>
        {children}
      </div>
    </aside>
  );
};
