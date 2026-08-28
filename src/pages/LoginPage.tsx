import React, { useState } from 'react';
import { useAuth } from '../context/AuthContext';
import { supabase } from '../lib/supabase';
import { User, Calendar, HelpCircle, CheckCircle, AlertTriangle, Key, ArrowRight, Shield } from 'lucide-react';
import logoImg from '../assets/logo.png';

export const LoginPage: React.FC = () => {
  const { loginColaborador, loginAdmin } = useAuth();
  
  // Login states
  const [isAdminMode, setIsAdminMode] = useState(false);
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [errorMsg, setErrorMsg] = useState('');
  const [isLoggingIn, setIsLoggingIn] = useState(false);
  
  // Prerequisites (Collaborator)
  const [isAware, setIsAware] = useState(false);

  // Recovery modal states
  const [isRecoveryOpen, setIsRecoveryOpen] = useState(false);
  const [recBirthdate, setRecBirthdate] = useState('');
  const [recEmail, setRecEmail] = useState('');
  const [recNewPassword, setRecNewPassword] = useState('');
  const [recConfirmNewPassword, setRecConfirmNewPassword] = useState('');
  const [recError, setRecError] = useState('');
  const [recSuccess, setRecSuccess] = useState<boolean>(false);
  const [isRecovering, setIsRecovering] = useState(false);

  const handleLoginSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setErrorMsg('');
    setIsLoggingIn(true);

    if (isAdminMode) {
      const res = await loginAdmin(email, password);
      if (!res.ok) {
        setErrorMsg(res.error || 'Erro ao fazer login administrativo.');
        setIsLoggingIn(false);
      }
      // Redirect handled by router
    } else {
      if (!isAware) {
        setErrorMsg('Você precisa marcar que está ciente dos requisitos.');
        setIsLoggingIn(false);
        return;
      }
      const res = await loginColaborador(email, password);
      if (!res.ok) {
        setErrorMsg(res.error || 'Erro ao fazer login.');
        setIsLoggingIn(false);
      }
    }
  };

  const handleRecoverySubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setRecError('');
    setRecSuccess(false);

    if (!recEmail.trim() || !recBirthdate || !recNewPassword || !recConfirmNewPassword) {
      setRecError('Preencha todos os campos.');
      return;
    }

    if (recNewPassword.length < 6) {
      setRecError('A nova senha deve ter no mínimo 6 caracteres.');
      return;
    }

    if (recNewPassword !== recConfirmNewPassword) {
      setRecError('As senhas não coincidem.');
      return;
    }

    setIsRecovering(true);

    try {
      const { data, error } = await supabase.rpc('verify_and_reset_password', {
        p_email: recEmail.trim(),
        p_nascimento: recBirthdate,
        p_new_password: recNewPassword
      });

      if (error) throw error;

      if (!data || !data.ok) {
        setRecError(data.error || 'Dados incorretos.');
      } else {
        setRecSuccess(true);
      }
    } catch (err: any) {
      console.error(err);
      setRecError(err.message || 'Erro ao conectar. Tente novamente.');
    } finally {
      setIsRecovering(false);
    }
  };

  const closeRecoveryModal = () => {
    setIsRecoveryOpen(false);
    setRecBirthdate('');
    setRecEmail('');
    setRecNewPassword('');
    setRecConfirmNewPassword('');
    setRecError('');
    setRecSuccess(false);
  };

  return (
    <div className="login-page-container">
      {/* Navbar */}
      <nav className="main-nav">
        <div className="nav-container">
          <div className="nav-logo">
            <img src={logoImg} alt="Sebratel" style={{ height: '36px', width: 'auto', objectFit: 'contain' }} />
          </div>
          <ul className="nav-links">
            <li>
              <button 
                onClick={() => {
                  setIsAdminMode(!isAdminMode);
                  setErrorMsg('');
                  setEmail('');
                  setPassword('');
                }}
                className="nav-link"
                style={{ border: 'none', background: 'none' }}
              >
                {isAdminMode ? <User size={16} /> : <Shield size={16} />}
                <span>{isAdminMode ? 'Área de Treinamento' : 'Acesso Supervisor'}</span>
              </button>
            </li>
          </ul>
        </div>
      </nav>

      {/* Main Form Box */}
      <div className="intro-screen">
        <div className="intro-content">
          <h1 className="intro-title">
            {isAdminMode ? 'Painel Administrativo' : 'Simulador de Atendimento'}
          </h1>
          <p className="intro-subtitle">
            {isAdminMode 
              ? 'Área restrita para supervisores e gestores' 
              : 'Treinamento prático de atendimento ao cliente via chat'}
          </p>

          <form onSubmit={handleLoginSubmit} style={{ maxWidth: '440px', margin: '0 auto', textAlign: 'left' }}>
            {!isAdminMode ? (
              <>
                {/* Prerequisites (Collaborator) */}
                <div className="prerequisites-section">
                  <h3 className="prereq-title">Termo de Ciência</h3>
                  <ul className="prereq-list">
                    <li>
                      <div className="prereq-icon"><CheckCircle size={20} /></div>
                      <span>Compreendo que esta é uma simulação para fins pedagógicos.</span>
                    </li>
                  </ul>
                  
                  <div className="prereq-checkbox-group" style={{ marginTop: '15px' }}>
                    <input 
                      type="checkbox" 
                      id="chk-ciente"
                      checked={isAware}
                      onChange={(e) => setIsAware(e.target.checked)}
                    />
                    <label htmlFor="chk-ciente">Estou ciente e concordo com os termos.</label>
                  </div>
                </div>

                {/* E-mail & Password inputs */}
                <div className="id-code-section" style={{ display: 'flex', flexDirection: 'column', gap: '15px' }}>
                  <div>
                    <label className="id-code-label" style={{ marginBottom: '8px' }}>
                      <User size={16} /> E-mail de Treinamento
                    </label>
                    <div className="id-code-input-wrapper">
                      <input 
                        type="email" 
                        placeholder="Ex: colaborador@provedor.local"
                        value={email}
                        onChange={(e) => {
                          setEmail(e.target.value);
                          setErrorMsg('');
                        }}
                        className={`id-code-input ${errorMsg ? 'input-error' : ''}`}
                      />
                      <User className="id-code-icon" size={18} />
                    </div>
                  </div>

                  <div>
                    <label className="id-code-label" style={{ marginBottom: '8px' }}>
                      <Key size={16} /> Senha
                    </label>
                    <div className="id-code-input-wrapper">
                      <input 
                        type="password" 
                        placeholder="Digite sua senha..."
                        value={password}
                        onChange={(e) => {
                          setPassword(e.target.value);
                          setErrorMsg('');
                        }}
                        className={`id-code-input ${errorMsg ? 'input-error' : ''}`}
                      />
                      <Key className="id-code-icon" size={18} />
                    </div>
                  </div>
                  
                  {errorMsg && <span className="id-code-error-msg" style={{ margin: '0' }}>{errorMsg}</span>}
                  
                  <div style={{ marginTop: '5px', display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
                    <button 
                      type="button"
                      onClick={() => setIsRecoveryOpen(true)}
                      style={{ background: 'none', border: 'none', color: 'var(--text-secondary)', cursor: 'pointer', fontSize: '12px', fontWeight: '500', textDecoration: 'underline' }}
                    >
                      Esqueci minha senha (Recuperar Senha)
                    </button>
                  </div>
                </div>

                <button 
                  type="submit" 
                  className="intro-btn" 
                  style={{ width: '100%', display: 'flex', alignItems: 'center', justifyContent: 'center', gap: '8px' }}
                  disabled={isLoggingIn || !isAware || !email.trim() || !password}
                >
                  {isLoggingIn ? 'Verificando...' : 'Iniciar Treinamento'} <ArrowRight size={18} />
                </button>
              </>
            ) : (
              // Admin login form
              <div style={{ background: '#f8f9fa', border: '1px solid #e8eaed', padding: '24px', borderRadius: '10px', marginBottom: '24px' }}>
                <div className="form-group" style={{ marginBottom: '15px' }}>
                  <label htmlFor="admin-email" style={{ fontWeight: '600', fontSize: '13px', display: 'flex', alignItems: 'center', gap: '6px' }}>
                    <User size={15} style={{ color: 'var(--brand-red)' }} /> E-mail do Administrador
                  </label>
                  <input 
                    type="email" 
                    id="admin-email"
                    placeholder="Ex: supervisor@provedor.local"
                    value={email}
                    onChange={(e) => { setEmail(e.target.value); setErrorMsg(''); }}
                    style={{ width: '100%', padding: '10px 14px', borderRadius: '8px', border: '1.5px solid #dde1e7', outline: 'none' }}
                  />
                </div>

                <div className="form-group" style={{ marginBottom: '10px' }}>
                  <label htmlFor="admin-password" style={{ fontWeight: '600', fontSize: '13px', display: 'flex', alignItems: 'center', gap: '6px' }}>
                    <Key size={15} style={{ color: 'var(--brand-red)' }} /> Senha
                  </label>
                  <input 
                    type="password" 
                    id="admin-password"
                    placeholder="••••••••"
                    value={password}
                    onChange={(e) => { setPassword(e.target.value); setErrorMsg(''); }}
                    style={{ width: '100%', padding: '10px 14px', borderRadius: '8px', border: '1.5px solid #dde1e7', outline: 'none' }}
                  />
                </div>

                {errorMsg && <span className="id-code-error-msg" style={{ marginBottom: '15px', display: 'block' }}>{errorMsg}</span>}

                <button 
                  type="submit" 
                  className="intro-btn" 
                  style={{ width: '100%', marginTop: '10px', display: 'flex', alignItems: 'center', justifyContent: 'center', gap: '8px' }}
                  disabled={isLoggingIn || !email.trim() || !password}
                >
                  {isLoggingIn ? 'Autenticando...' : 'Acessar Painel'} <Shield size={18} />
                </button>
              </div>
            )}
          </form>
        </div>
      </div>

      {/* Footer */}
      <footer className="main-footer">
        <div className="footer-container">
          <div className="footer-logo-wrap">
            <span style={{ fontSize: '14px', fontWeight: '700', color: 'var(--text-secondary)' }}>SEBRATEL</span>
          </div>
          <div className="footer-divider"></div>
          <div className="footer-info">
            <span className="footer-copy">© 2026 Sebratel. Todos os direitos reservados.</span>
            <span className="footer-warning">
              <AlertTriangle size={12} style={{ color: 'var(--brand-red)' }} /> Uso interno. Todas as simulações e dados são registrados.
            </span>
          </div>
        </div>
      </footer>

      {/* Collaborator Recovery Modal */}
      {isRecoveryOpen && (
        <div className="auth-modal-overlay" onClick={closeRecoveryModal}>
          <div className="auth-modal" onClick={(e) => e.stopPropagation()}>
            <div className="auth-modal-header">
              <button className="auth-modal-close" onClick={closeRecoveryModal}>×</button>
              <div className="auth-modal-icon">
                <HelpCircle size={28} />
              </div>
              <h2>Recuperar Senha</h2>
              <p>Preencha os dados e informe uma nova senha</p>
            </div>
            
            <div className="auth-modal-body">
              {!recSuccess ? (
                // Form to look up user and change password
                <form onSubmit={handleRecoverySubmit} style={{ display: 'flex', flexDirection: 'column', gap: '14px' }}>
                  <div className="auth-form-group">
                    <label htmlFor="rec-email">
                      <User size={15} /> E-mail de Treinamento
                    </label>
                    <input 
                      type="email" 
                      id="rec-email"
                      placeholder="Ex: colaborador@provedor.local"
                      value={recEmail}
                      onChange={(e) => setRecEmail(e.target.value)}
                      style={{ padding: '10px 14px', border: '1.5px solid #dde1e7', borderRadius: '8px', outline: 'none' }}
                      required
                    />
                  </div>

                  <div className="auth-form-group">
                    <label htmlFor="rec-nasc">
                      <Calendar size={15} /> Data de Nascimento
                    </label>
                    <input 
                      type="date" 
                      id="rec-nasc"
                      value={recBirthdate}
                      onChange={(e) => setRecBirthdate(e.target.value)}
                      style={{ padding: '10px 14px', border: '1.5px solid #dde1e7', borderRadius: '8px', outline: 'none' }}
                      required
                    />
                  </div>

                  <div className="auth-form-group">
                    <label htmlFor="rec-senha">
                      <Key size={15} /> Nova Senha (mín. 6 chars)
                    </label>
                    <input 
                      type="password" 
                      id="rec-senha"
                      placeholder="Digite a nova senha..."
                      value={recNewPassword}
                      onChange={(e) => setRecNewPassword(e.target.value)}
                      style={{ padding: '10px 14px', border: '1.5px solid #dde1e7', borderRadius: '8px', outline: 'none' }}
                      required
                    />
                  </div>

                  <div className="auth-form-group">
                    <label htmlFor="rec-conf-senha">
                      <Key size={15} /> Confirmar Nova Senha
                    </label>
                    <input 
                      type="password" 
                      id="rec-conf-senha"
                      placeholder="Confirme a nova senha..."
                      value={recConfirmNewPassword}
                      onChange={(e) => setRecConfirmNewPassword(e.target.value)}
                      style={{ padding: '10px 14px', border: '1.5px solid #dde1e7', borderRadius: '8px', outline: 'none' }}
                      required
                    />
                  </div>

                  {recError && (
                    <span 
                      className="id-code-error-msg" 
                      style={{ 
                        margin: '0', 
                        padding: '10px', 
                        borderRadius: '6px', 
                        background: '#fee2e2', 
                        color: '#991b1b', 
                        border: '1px solid #fca5a5',
                        fontSize: '12px',
                        lineHeight: '1.4'
                      }}
                    >
                      {recError}
                    </span>
                  )}

                  <button 
                    type="submit" 
                    className="btn-primary" 
                    style={{ marginTop: '10px' }}
                    disabled={isRecovering}
                  >
                    {isRecovering ? 'Processando...' : 'Recuperar Senha'}
                  </button>
                </form>
              ) : (
                // Display success
                <div style={{ textAlign: 'center', display: 'flex', flexDirection: 'column', gap: '15px' }}>
                  <div className="result-highlight" style={{ fontSize: '15px', color: '#1b5e20', background: '#e8f5e9', padding: '15px', borderRadius: '8px', display: 'flex', flexDirection: 'column', gap: '5px' }}>
                    <span style={{ fontWeight: 'bold', fontSize: '16px' }}>Sucesso!</span>
                    <span>Sua senha foi redefinida com sucesso.</span>
                  </div>

                  <div style={{ fontSize: '13px', color: 'var(--text-secondary)', padding: '10px', background: '#f8fafc', borderRadius: '6px', border: '1px solid var(--border-color)', textAlign: 'left', lineHeight: '1.4' }}>
                    Você já pode utilizar seu e-mail de treinamento e a nova senha para iniciar o simulador.
                  </div>

                  <button 
                    onClick={closeRecoveryModal}
                    className="secondary-btn" 
                    style={{ width: '100%', marginTop: '10px' }}
                  >
                    Fechar e Voltar
                  </button>
                </div>
              )}
            </div>
          </div>
        </div>
      )}
    </div>
  );
};
