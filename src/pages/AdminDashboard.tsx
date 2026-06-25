import React, { useState, useEffect } from 'react';
import { useAuth } from '../context/AuthContext';
import { supabase } from '../lib/supabase';
import { ScenarioEditorModal } from '../components/ScenarioEditorModal';
import { 
  BarChart2, Folder, List, Users, ShieldAlert, Database, 
  Plus, Trash2, Edit, Search, FileText, Upload, Download, 
  LogOut, RefreshCw, Key, Shield, Calendar, Hash, X, User,
  Menu
} from 'lucide-react';
import type { Category, Scenario, Profile, SimulationResult } from '../types';

export const AdminDashboard: React.FC = () => {
  const { user, logout } = useAuth();
  
  // Tabs
  const [activeTab, setActiveTab] = useState<'dashboard' | 'categories' | 'scenarios' | 'colaboradores' | 'admins' | 'backup'>('dashboard');
  const [isSidebarOpen, setIsSidebarOpen] = useState(false);

  // Lists state
  const [categories, setCategories] = useState<Category[]>([]);
  const [scenarios, setScenarios] = useState<Scenario[]>([]);
  const [collaborators, setCollaborators] = useState<Profile[]>([]);
  const [adminsList, setAdminsList] = useState<Profile[]>([]);
  const [loading, setLoading] = useState(true);

  // Filter & Search
  const [filterCategory, setFilterCategory] = useState('');
  const [searchColab, setSearchColab] = useState('');

  // Modals Open
  const [isScenarioModalOpen, setIsScenarioModalOpen] = useState(false);
  const [selectedScenario, setSelectedScenario] = useState<Scenario | null>(null);

  // Category Modal Form
  const [isCatModalOpen, setIsCatModalOpen] = useState(false);
  const [selectedCategory, setSelectedCategory] = useState<Category | null>(null);
  const [catName, setCatName] = useState('');
  const [catPractices, setCatPractices] = useState<string[]>(['']);
  const [catSteps, setCatSteps] = useState<string[]>(['']);
  const [catSuggestions, setCatSuggestions] = useState<string[]>(['']);

  // Collaborator Modal Form
  const [isColabModalOpen, setIsColabModalOpen] = useState(false);
  const [selectedColab, setSelectedColab] = useState<Profile | null>(null);
  const [colabNome, setColabNome] = useState('');
  const [colabNasc, setColabNasc] = useState('');
  const [colabMatricula, setColabMatricula] = useState('');
  const [colabEmail, setColabEmail] = useState('');
  const [colabSenha, setColabSenha] = useState('');
  const [colabError, setColabError] = useState('');
  const [colabSaving, setColabSaving] = useState(false);

  // Individual Report Modal Form
  const [isReportModalOpen, setIsReportModalOpen] = useState(false);
  const [reportColab, setReportColab] = useState<Profile | null>(null);
  const [reportResults, setReportResults] = useState<SimulationResult[]>([]);
  const [loadingReport, setLoadingReport] = useState(false);

  // Admin Modal Form
  const [isAdminModalOpen, setIsAdminModalOpen] = useState(false);
  const [newAdminEmail, setNewAdminEmail] = useState('');
  const [newAdminPass, setNewAdminPass] = useState('');
  const [adminError, setAdminError] = useState('');
  const [adminSaving, setAdminSaving] = useState(false);

  // Load all lists
  const loadData = async () => {
    try {
      setLoading(true);
      
      // Categories
      const { data: cats } = await supabase.from('categories').select('*').order('name');
      setCategories(cats || []);

      // Scenarios
      const { data: scens } = await supabase.from('scenarios').select('*').order('title');
      setScenarios(scens || []);

      // Profiles (Colaboradores & Admins)
      const { data: profiles } = await supabase.from('profiles').select('*').order('criado_em', { ascending: false });
      if (profiles) {
        setCollaborators(profiles.filter(p => p.role === 'colaborador'));
        setAdminsList(profiles.filter(p => p.role === 'admin'));
      }
    } catch (e) {
      console.error(e);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    loadData();
  }, []);



  // --- CATEGORIES CRUD ---
  const openCategoryModal = (cat: Category | null = null) => {
    setSelectedCategory(cat);
    if (cat) {
      setCatName(cat.name);
      setCatPractices(cat.practices.length > 0 ? cat.practices : ['']);
      setCatSteps(cat.steps.length > 0 ? cat.steps : ['']);
      setCatSuggestions(cat.suggestions.length > 0 ? cat.suggestions : ['']);
    } else {
      setCatName('');
      setCatPractices(['']);
      setCatSteps(['']);
      setCatSuggestions(['']);
    }
    setIsCatModalOpen(true);
  };

  const handleSaveCategory = async (e: React.FormEvent) => {
    e.preventDefault();
    const name = catName.trim();
    if (!name) return alert('Nome da categoria é obrigatório.');

    const practices = catPractices.map(v => v.trim()).filter(Boolean);
    const steps = catSteps.map(v => v.trim()).filter(Boolean);
    const suggestions = catSuggestions.map(v => v.trim()).filter(Boolean);

    try {
      const payload = {
        name,
        practices,
        steps,
        suggestions
      };

      if (selectedCategory) {
        // Edit Category
        const { error } = await supabase
          .from('categories')
          .update(payload)
          .eq('id', selectedCategory.id);
        if (error) throw error;
      } else {
        // Create Category
        const { error } = await supabase
          .from('categories')
          .insert(payload);
        if (error) throw error;
      }

      setIsCatModalOpen(false);
      loadData();
    } catch (err: any) {
      console.error(err);
      alert('Erro ao salvar categoria: ' + err.message);
    }
  };

  const handleDeleteCategory = async (name: string) => {
    if (window.confirm(`Excluir categoria "${name}" apagará todos os seus cenários associados. Continuar?`)) {
      try {
        const { error } = await supabase
          .from('categories')
          .delete()
          .eq('name', name);
        if (error) throw error;
        loadData();
      } catch (err: any) {
        console.error(err);
        alert(err.message);
      }
    }
  };

  // --- SCENARIOS CRUD ---
  const openScenarioModal = (scen: Scenario | null = null) => {
    if (categories.length === 0) {
      alert('Você precisa cadastrar pelo menos uma categoria primeiro.');
      return;
    }
    setSelectedScenario(scen);
    setIsScenarioModalOpen(true);
  };

  const handleDeleteScenario = async (id: string) => {
    if (window.confirm(`Deseja realmente excluir o cenário "${id}"?`)) {
      try {
        const { error } = await supabase
          .from('scenarios')
          .delete()
          .eq('id', id);
        if (error) throw error;
        loadData();
      } catch (err: any) {
        console.error(err);
        alert(err.message);
      }
    }
  };

  // --- COLLABORATORS CRUD ---
  const openColabModal = (colab: Profile | null = null) => {
    setSelectedColab(colab);
    setColabError('');
    if (colab) {
      setColabNome(colab.nome_completo || '');
      setColabNasc(colab.data_nascimento || '');
      setColabMatricula(colab.matricula || '');
      setColabEmail(colab.email || '');
      setColabSenha('');
    } else {
      setColabNome('');
      setColabNasc('');
      setColabMatricula('');
      setColabEmail('');
      setColabSenha('');
    }
    setIsColabModalOpen(true);
  };

  const handleSaveColab = async (e: React.FormEvent) => {
    e.preventDefault();
    setColabError('');

    const emailTrim = colabEmail.trim();
    const senhaTrim = colabSenha.trim();

    if (!colabNome.trim() || !colabNasc || !colabMatricula.trim() || !emailTrim) {
      setColabError('Preencha todos os campos obrigatórios.');
      return;
    }

    if (!selectedColab && !senhaTrim) {
      setColabError('A senha é obrigatória para novos colaboradores.');
      return;
    }

    if (senhaTrim && senhaTrim.length < 6) {
      setColabError('A senha deve conter no mínimo 6 caracteres.');
      return;
    }

    setColabSaving(true);

    try {
      if (selectedColab) {
        // Edit Collaborator
        const { data, error } = await supabase.rpc('update_collaborator', {
          p_id: selectedColab.id,
          p_nome: colabNome.trim(),
          p_matricula: colabMatricula.trim(),
          p_nascimento: colabNasc,
          p_email: emailTrim,
          p_senha: senhaTrim
        });

        if (error) throw error;
        if (!data.ok) {
          setColabError(data.error || 'Erro ao editar colaborador.');
          setColabSaving(false);
          return;
        }
      } else {
        // Create Collaborator
        const { data, error } = await supabase.rpc('create_collaborator', {
          p_nome: colabNome.trim(),
          p_matricula: colabMatricula.trim(),
          p_nascimento: colabNasc,
          p_email: emailTrim,
          p_senha: senhaTrim
        });

        if (error) throw error;
        if (!data.ok) {
          setColabError(data.error || 'Erro ao cadastrar colaborador.');
          setColabSaving(false);
          return;
        }
      }

      setIsColabModalOpen(false);
      loadData();
    } catch (err: any) {
      console.error(err);
      setColabError(err.message || 'Erro inesperado.');
    } finally {
      setColabSaving(false);
    }
  };

  const handleDeleteColab = async (id: string, name: string) => {
    if (window.confirm(`Excluir o colaborador "${name}"? Esta ação removerá seus acessos e histórico permanentemente.`)) {
      try {
        const { data, error } = await supabase.rpc('delete_collaborator', { p_id: id });
        if (error) throw error;
        if (!data.ok) throw new Error(data.error);

        loadData();
      } catch (err: any) {
        console.error(err);
        alert('Erro ao excluir colaborador: ' + err.message);
      }
    }
  };

  // --- REPORT DIALOG ---
  const handleOpenReport = async (colab: Profile) => {
    setReportColab(colab);
    setIsReportModalOpen(true);
    setLoadingReport(true);
    setReportResults([]);

    try {
      const { data, error } = await supabase
        .from('simulation_results')
        .select('*')
        .eq('user_id', colab.id);

      if (error) throw error;
      setReportResults(data || []);
    } catch (err: any) {
      console.error(err);
    } finally {
      setLoadingReport(false);
    }
  };

  // --- ADMIN CREATION ---
  const handleCreateAdmin = async (e: React.FormEvent) => {
    e.preventDefault();
    setAdminError('');

    if (!newAdminEmail.trim() || !newAdminPass) {
      setAdminError('Preencha e-mail e senha.');
      return;
    }
    if (newAdminPass.length < 6) {
      setAdminError('A senha deve conter no mínimo 6 caracteres.');
      return;
    }

    setAdminSaving(true);

    try {
      // Create user in Supabase Auth natively
      const { error } = await supabase.auth.signUp({
        email: newAdminEmail.trim(),
        password: newAdminPass,
        options: {
          data: {
            role: 'admin',
            nome_completo: 'Administrador'
          }
        }
      });

      if (error) throw error;

      alert(`Administrador criado! Um e-mail de confirmação foi enviado para ${newAdminEmail.trim()}.`);
      setIsAdminModalOpen(false);
      setNewAdminEmail('');
      setNewAdminPass('');
      loadData();
    } catch (err: any) {
      console.error(err);
      setAdminError(err.message || 'Erro ao criar administrador.');
    } finally {
      setAdminSaving(false);
    }
  };

  const handleDeleteAdmin = async (id: string, email: string) => {
    if (user?.id === id) {
      alert('Você não pode remover a si mesmo!');
      return;
    }
    if (adminsList.length <= 1) {
      alert('Não é possível remover o último administrador.');
      return;
    }

    if (window.confirm(`Remover o administrador "${email}"? Ele perderá acesso ao painel imediatamente.`)) {
      try {
        const { error } = await supabase.rpc('delete_collaborator', { p_id: id }); // also handles admins
        if (error) throw error;
        loadData();
      } catch (err: any) {
        console.error(err);
        alert(err.message);
      }
    }
  };

  // --- BACKUP & RESTORE ---
  const handleExportBackup = async () => {
    try {
      const { data: cats } = await supabase.from('categories').select('*');
      const { data: scens } = await supabase.from('scenarios').select('*');
      const { data: steps } = await supabase.from('chat_steps').select('*');
      const { data: opts } = await supabase.from('chat_options').select('*');

      const payload = {
        categories: cats || [],
        scenarios: scens || [],
        chat_steps: steps || [],
        chat_options: opts || []
      };

      const jsonStr = JSON.stringify(payload, null, 2);
      const blob = new Blob([jsonStr], { type: 'application/json' });
      const url = URL.createObjectURL(blob);
      const a = document.createElement('a');
      a.href = url;
      a.download = `chatsimulator_backup_${new Date().toISOString().split('T')[0]}.json`;
      a.click();
      URL.revokeObjectURL(url);
    } catch (err: any) {
      console.error(err);
      alert('Erro ao exportar banco.');
    }
  };

  const handleImportBackup = (e: React.ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0];
    if (!file) return;

    if (!window.confirm('Atenção: A restauração apagará todas as categorias, cenários, passos e opções atuais para injetar os do backup. Resultados de colaboradores não serão excluídos, mas podem ficar orfanados. Continuar?')) {
      e.target.value = '';
      return;
    }

    const reader = new FileReader();
    reader.onload = async (event) => {
      try {
        const target = event.target as FileReader;
        if (!target?.result) throw new Error('Falha ao ler arquivo de backup.');
        const backup = JSON.parse(target.result as string);
        if (!backup.categories || !backup.scenarios || !backup.chat_steps) {
          throw new Error('Arquivo de backup inválido.');
        }

        // Delete all categories (this cascades to scenarios, steps, options)
        const { error: delErr } = await supabase
          .from('categories')
          .delete()
          .neq('id', '00000000-0000-0000-0000-000000000000'); // delete all
        if (delErr) throw delErr;

        // Restore Categories
        if (backup.categories.length > 0) {
          const { error } = await supabase.from('categories').insert(backup.categories);
          if (error) throw error;
        }

        // Restore Scenarios
        if (backup.scenarios.length > 0) {
          const { error } = await supabase.from('scenarios').insert(backup.scenarios);
          if (error) throw error;
        }

        // Restore Steps
        if (backup.chat_steps.length > 0) {
          const { error } = await supabase.from('chat_steps').insert(backup.chat_steps.map((s: any) => ({
            id: s.id,
            scenario_id: s.scenario_id,
            step_key: s.step_key,
            client_message: s.client_message,
            is_system_action: s.is_system_action,
            system_message: s.system_message
          })));
          if (error) throw error;
        }

        // Restore Options
        if (backup.chat_options && backup.chat_options.length > 0) {
          const { error } = await supabase.from('chat_options').insert(backup.chat_options.map((o: any) => ({
            id: o.id,
            step_id: o.step_id,
            option_text: o.option_text,
            points: o.points,
            next_step_key: o.next_step_key
          })));
          if (error) throw error;
        }

        alert('Banco de dados restaurado com sucesso!');
        loadData();
      } catch (err: any) {
        console.error(err);
        alert('Erro ao importar backup: ' + err.message);
      }
    };
    reader.readAsText(file);
  };

  // Filter Scenarios
  const filteredScenarios = filterCategory 
    ? scenarios.filter(s => s.category_name === filterCategory)
    : scenarios;

  // Filter Collaborators
  const filteredCollaborators = searchColab
    ? collaborators.filter(c => 
        (c.nome_completo || '').toLowerCase().includes(searchColab.toLowerCase()) || 
        (c.matricula || '').toLowerCase().includes(searchColab.toLowerCase())
      )
    : collaborators;

  return (
    <div className="admin-screen">
      {/* Sidebar */}
      <aside className={`admin-sidebar ${isSidebarOpen ? 'open' : ''}`}>
        <div className="brand" style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', width: '100%' }}>
          <div style={{ display: 'flex', alignItems: 'center', gap: '0.5rem' }}>
            <Shield size={22} style={{ color: 'var(--brand-red)' }} />
            <span>SUPERVISÃO</span>
          </div>
          <button 
            className="icon-btn close-sidebar-btn" 
            onClick={() => setIsSidebarOpen(false)}
            style={{ color: 'white', display: 'none', padding: '4px' }}
            title="Fechar Menu"
          >
            <X size={18} />
          </button>
        </div>
        
        <nav>
          <a onClick={() => { setActiveTab('dashboard'); setIsSidebarOpen(false); }} className={activeTab === 'dashboard' ? 'active' : ''}>
            <BarChart2 size={18} /> Dashboard
          </a>
          <a onClick={() => { setActiveTab('categories'); setIsSidebarOpen(false); }} className={activeTab === 'categories' ? 'active' : ''}>
            <Folder size={18} /> Categorias
          </a>
          <a onClick={() => { setActiveTab('scenarios'); setIsSidebarOpen(false); }} className={activeTab === 'scenarios' ? 'active' : ''}>
            <List size={18} /> Cenários
          </a>
          <a onClick={() => { setActiveTab('colaboradores'); setIsSidebarOpen(false); }} className={activeTab === 'colaboradores' ? 'active' : ''}>
            <Users size={18} /> Colaboradores
          </a>
          <a onClick={() => { setActiveTab('admins'); setIsSidebarOpen(false); }} className={activeTab === 'admins' ? 'active' : ''}>
            <ShieldAlert size={18} /> Administradores
          </a>
          <a onClick={() => { setActiveTab('backup'); setIsSidebarOpen(false); }} className={activeTab === 'backup' ? 'active' : ''}>
            <Database size={18} /> Backup & Restauração
          </a>
        </nav>

        <button onClick={logout} className="logout-btn">
          <LogOut size={18} /> Sair do Painel
        </button>
      </aside>

      {/* Main Content Area */}
      <main className="admin-content">
        <header className="topbar">
          <div style={{ display: 'flex', alignItems: 'center', gap: '12px' }}>
            <button 
              className="icon-btn menu-toggle-btn" 
              onClick={() => setIsSidebarOpen(true)}
              style={{ display: 'none' }}
              title="Abrir Menu"
            >
              <Menu size={20} />
            </button>
            <h2 style={{ fontSize: '18px', fontWeight: '700' }}>
              Olá, {user?.nome_completo || 'Supervisor'}
            </h2>
          </div>
          <button 
            className="secondary-btn small" 
            onClick={() => window.location.hash = '#/simulator'}
          >
            Acessar Simulador <ArrowRight size={14} />
          </button>
        </header>

        <div className="content-wrapper">
          {loading ? (
            <div style={{ display: 'flex', gap: '10px', alignItems: 'center', justifyContent: 'center', height: '50vh', color: 'var(--text-secondary)' }}>
              <RefreshCw className="animate-spin" size={20} /> Carregando informações...
            </div>
          ) : (
            <>
              {/* --- DASHBOARD TAB --- */}
              {activeTab === 'dashboard' && (
                <div>
                  <div className="section-header">
                    <h1 style={{ fontSize: '22px', fontWeight: '800' }}>Visão Geral</h1>
                  </div>

                  <div className="stats-grid">
                    <div className="stat-card">
                      <Folder />
                      <div className="stat-info">
                        <h3>Categorias</h3>
                        <p>{categories.length}</p>
                      </div>
                    </div>
                    <div className="stat-card">
                      <List />
                      <div className="stat-info">
                        <h3>Cenários</h3>
                        <p>{scenarios.length}</p>
                      </div>
                    </div>
                    <div className="stat-card">
                      <Users />
                      <div className="stat-info">
                        <h3>Colaboradores</h3>
                        <p>{collaborators.length}</p>
                      </div>
                    </div>
                  </div>

                  <div className="info-alert" style={{ marginTop: '20px' }}>
                    <Shield size={20} />
                    <p>
                      <strong>Configuração de Segurança RLS Ativa:</strong> As políticas de Row Level Security garantem que colaboradores apenas consultem cenários e enviem seus próprios resultados. Edição e consultas cruzadas de performance são restritas a contas administrativas.
                    </p>
                  </div>
                </div>
              )}

              {/* --- CATEGORIES TAB --- */}
              {activeTab === 'categories' && (
                <div>
                  <div className="section-header">
                    <h1 style={{ fontSize: '22px', fontWeight: '800' }}>Categorias de Suporte</h1>
                    <button onClick={() => openCategoryModal()} className="primary-btn">
                      <Plus size={16} /> Nova Categoria
                    </button>
                  </div>

                  <div className="card-list">
                    {categories.length === 0 ? (
                      <div className="empty-state">
                        <Folder size={40} />
                        Nenhuma categoria cadastrada ainda.
                      </div>
                    ) : (
                      categories.map(cat => (
                        <div key={cat.id} className="list-card">
                          <span style={{ fontSize: '15px', fontWeight: '600' }}>{cat.name}</span>
                          <div style={{ display: 'flex', gap: '8px' }}>
                            <button onClick={() => openCategoryModal(cat)} className="secondary-btn small">
                              <Edit size={12} /> Editar
                            </button>
                            <button onClick={() => handleDeleteCategory(cat.name)} className="danger-btn small">
                              <Trash2 size={12} /> Excluir
                            </button>
                          </div>
                        </div>
                      ))
                    )}
                  </div>
                </div>
              )}

              {/* --- SCENARIOS TAB --- */}
              {activeTab === 'scenarios' && (
                <div>
                  <div className="section-header">
                    <h1 style={{ fontSize: '22px', fontWeight: '800' }}>Cenários Mapeados</h1>
                    <div style={{ display: 'flex', gap: '10px' }}>
                      <select 
                        value={filterCategory} 
                        onChange={(e) => setFilterCategory(e.target.value)}
                        style={{ padding: '8px 12px', border: '1px solid var(--border-color)', borderRadius: '8px' }}
                      >
                        <option value="">Todas as Categorias</option>
                        {categories.map((c, i) => (
                          <option key={i} value={c.name}>{c.name}</option>
                        ))}
                      </select>
                      
                      <button onClick={() => openScenarioModal()} className="primary-btn">
                        <Plus size={16} /> Novo Cenário
                      </button>
                    </div>
                  </div>

                  <div className="scenarios-grid">
                    {filteredScenarios.length === 0 ? (
                      <div className="empty-state" style={{ gridColumn: '1 / -1' }}>
                        <List size={40} />
                        Nenhum cenário encontrado.
                      </div>
                    ) : (
                      filteredScenarios.map(scen => {
                        const isDificil = scen.nivel === 3;
                        const isMedio = scen.nivel === 2;
                        const diffText = isDificil ? 'Difícil' : isMedio ? 'Médio' : 'Fácil';
                        const diffColor = isDificil ? '#e74c3c' : isMedio ? '#f39c12' : '#2ecc71';

                        return (
                          <div key={scen.id} className="scenario-card">
                            <div className="badge-group">
                              <span className="badge" style={{ backgroundColor: 'var(--admin-sidebar-bg)', color: '#fff' }}>{scen.category_name}</span>
                              <span className="badge" style={{ backgroundColor: diffColor }}>Nível {diffText}</span>
                            </div>
                            <h3>{scen.title}</h3>
                            <p style={{ fontSize: '11px', color: 'var(--text-secondary)', marginBottom: '15px' }}>ID: <code>{scen.id}</code></p>
                            
                            <div style={{ display: 'flex', gap: '8px', marginTop: 'auto' }}>
                              <button onClick={() => openScenarioModal(scen)} className="secondary-btn" style={{ flex: 1 }}>
                                <Edit size={14} /> Editar
                              </button>
                              <button onClick={() => handleDeleteScenario(scen.id)} className="danger-btn" style={{ padding: '8px 12px' }}>
                                <Trash2 size={14} />
                              </button>
                            </div>
                          </div>
                        );
                      })
                    )}
                  </div>
                </div>
              )}

              {/* --- COLLABORATORS TAB --- */}
              {activeTab === 'colaboradores' && (
                <div>
                  <div className="section-header">
                    <h1 style={{ fontSize: '22px', fontWeight: '800' }}>Equipe de Colaboradores</h1>
                    <div style={{ display: 'flex', gap: '10px' }}>
                      <div className="search-input-wrapper" style={{ background: '#fff', border: '1.5px solid var(--border-color)', height: '40px', width: '220px' }}>
                        <Search size={16} style={{ color: 'var(--text-secondary)' }} />
                        <input 
                          type="text" 
                          placeholder="Nome ou matrícula..." 
                          value={searchColab}
                          onChange={(e) => setSearchColab(e.target.value)}
                        />
                      </div>
                      <button onClick={() => openColabModal()} className="primary-btn">
                        <Plus size={16} /> Novo Colaborador
                      </button>
                    </div>
                  </div>

                  <div className="colab-table-wrap">
                    {filteredCollaborators.length === 0 ? (
                      <div className="empty-state">
                        <Users size={40} />
                        Nenhum colaborador encontrado.
                      </div>
                    ) : (
                      <table className="colab-table">
                        <thead>
                          <tr>
                            <th>Nome</th>
                            <th>Matrícula</th>
                            <th>E-mail</th>
                            <th>Nascimento</th>
                            <th>Criado Em</th>
                            <th>Ações</th>
                          </tr>
                        </thead>
                        <tbody>
                          {filteredCollaborators.map(c => {
                            const dateNasc = c.data_nascimento 
                              ? c.data_nascimento.split('-').reverse().join('/') 
                              : '-';
                            const dateCreated = c.criado_em 
                              ? new Date(c.criado_em).toLocaleDateString('pt-BR') 
                              : '-';

                            return (
                              <tr key={c.id}>
                                <td style={{ textAlign: 'left', fontWeight: '500' }}>{c.nome_completo}</td>
                                <td>{c.matricula}</td>
                                <td><code>{c.email}</code></td>
                                <td>{dateNasc}</td>
                                <td>{dateCreated}</td>
                                <td>
                                  <div style={{ display: 'inline-flex', gap: '5px' }}>
                                    <button onClick={() => openColabModal(c)} className="secondary-btn small" title="Editar">
                                      <Edit size={12} />
                                    </button>
                                    <button onClick={() => handleOpenReport(c)} className="primary-btn small" style={{ backgroundColor: 'var(--admin-sidebar-bg)' }} title="Relatório de Assertividade">
                                      <FileText size={12} />
                                    </button>
                                    <button onClick={() => handleDeleteColab(c.id, c.nome_completo || '')} className="danger-btn small" title="Deletar">
                                      <Trash2 size={12} />
                                    </button>
                                  </div>
                                </td>
                              </tr>
                            );
                          })}
                        </tbody>
                      </table>
                    )}
                  </div>
                </div>
              )}

              {/* --- ADMINS TAB --- */}
              {activeTab === 'admins' && (
                <div>
                  <div className="section-header">
                    <h1 style={{ fontSize: '22px', fontWeight: '800' }}>Administradores / Supervisores</h1>
                    <button onClick={() => setIsAdminModalOpen(true)} className="primary-btn">
                      <Plus size={16} /> Novo Administrador
                    </button>
                  </div>

                  <div className="colab-table-wrap" style={{ maxWidth: '600px' }}>
                    <table className="colab-table">
                      <thead>
                        <tr>
                          <th style={{ textAlign: 'left' }}>E-mail</th>
                          <th>Data Cadastro</th>
                          <th>Ações</th>
                        </tr>
                      </thead>
                      <tbody>
                        {adminsList.map(adm => {
                          const dateCreated = adm.criado_em 
                            ? new Date(adm.criado_em).toLocaleDateString('pt-BR') 
                            : '-';

                          return (
                            <tr key={adm.id}>
                              <td style={{ textAlign: 'left', fontWeight: '600' }}>{adm.email}</td>
                              <td>{dateCreated}</td>
                              <td>
                                <button 
                                  onClick={() => handleDeleteAdmin(adm.id, adm.email)} 
                                  className="danger-btn small"
                                  disabled={user?.id === adm.id}
                                  style={user?.id === adm.id ? { opacity: 0.5, cursor: 'not-allowed' } : undefined}
                                >
                                  <Trash2 size={12} /> Remover
                                </button>
                              </td>
                            </tr>
                          );
                        })}
                      </tbody>
                    </table>
                  </div>
                </div>
              )}

              {/* --- BACKUP TAB --- */}
              {activeTab === 'backup' && (
                <div className="backup-card" style={{ maxWidth: '600px', background: '#fff', padding: '30px', borderRadius: 'var(--radius)', boxShadow: 'var(--shadow)' }}>
                  <h2 style={{ fontSize: '18px', fontWeight: '700', marginBottom: '15px' }}>Backup do Banco de Dados</h2>
                  <p style={{ color: 'var(--text-secondary)', fontSize: '14px', marginBottom: '20px', lineHeight: '1.5' }}>
                    Exporte todas as categorias e cenários de atendimento configurados para um arquivo JSON em um clique. Útil para migrar servidores ou salvar pontos de restauração.
                  </p>
                  
                  <button onClick={handleExportBackup} className="primary-btn" style={{ display: 'flex', gap: '8px' }}>
                    <Download size={16} /> Exportar Backup JSON
                  </button>

                  <hr style={{ margin: '30px 0', border: 'none', borderTop: '1px solid var(--border-color)' }} />

                  <h2 style={{ fontSize: '18px', fontWeight: '700', marginBottom: '15px' }}>Restaurar Banco de Dados</h2>
                  <p style={{ color: 'var(--text-secondary)', fontSize: '14px', marginBottom: '20px', lineHeight: '1.5' }}>
                    Carregue um arquivo JSON exportado previamente para restaurar toda a base. <strong>Atenção:</strong> Isso substituirá as categorias e cenários atuais.
                  </p>

                  <div style={{ display: 'flex', alignItems: 'center', gap: '15px' }}>
                    <label className="secondary-btn" style={{ cursor: 'pointer' }}>
                      <Upload size={16} /> Carregar Arquivo JSON
                      <input 
                        type="file" 
                        accept=".json"
                        onChange={handleImportBackup}
                        style={{ display: 'none' }}
                      />
                    </label>
                  </div>
                </div>
              )}
            </>
          )}
        </div>
      </main>

      {/* --- SCENARIO EDITOR MODAL --- */}
      <ScenarioEditorModal
        isOpen={isScenarioModalOpen}
        onClose={() => setIsScenarioModalOpen(false)}
        scenario={selectedScenario}
        categories={categories}
        onSave={loadData}
      />

      {/* --- CATEGORY MODAL --- */}
      {isCatModalOpen && (
        <div className="admin-modal-overlay">
          <div className="admin-modal-content" style={{ maxWidth: '600px' }}>
            <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '15px', borderBottom: '1px solid #eee', paddingBottom: '10px' }}>
              <h2 style={{ margin: 0, fontSize: '18px' }}>
                {selectedCategory ? 'Editar Categoria' : 'Nova Categoria'}
              </h2>
              <button className="icon-btn" onClick={() => setIsCatModalOpen(false)}>
                <X size={18} />
              </button>
            </div>

            <form onSubmit={handleSaveCategory} style={{ display: 'flex', flexDirection: 'column', gap: '15px' }}>
              <div className="form-group">
                <label>Nome da Categoria</label>
                <input 
                  type="text"
                  placeholder="ex: Câmeras / CFTV"
                  value={catName}
                  onChange={(e) => setCatName(e.target.value)}
                  required
                />
              </div>

              {/* Practices */}
              <div className="form-group">
                <label style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
                  <span>Boas Práticas</span>
                  <button 
                    type="button" 
                    onClick={() => setCatPractices([...catPractices, ''])}
                    className="secondary-btn small"
                    style={{ padding: '2px 8px' }}
                  >
                    + Add
                  </button>
                </label>
                <div style={{ display: 'flex', flexDirection: 'column', gap: '8px', maxHeight: '15vh', overflowY: 'auto' }}>
                  {catPractices.map((val, idx) => (
                    <div key={idx} style={{ display: 'flex', gap: '6px' }}>
                      <input 
                        type="text" 
                        placeholder="Digite instrução..."
                        value={val}
                        onChange={(e) => {
                          const copy = [...catPractices];
                          copy[idx] = e.target.value;
                          setCatPractices(copy);
                        }}
                        style={{ flex: 1 }}
                      />
                      {catPractices.length > 1 && (
                        <button 
                          type="button" 
                          onClick={() => setCatPractices(catPractices.filter((_, i) => i !== idx))}
                          className="danger-btn small"
                        >
                          <Trash2 size={12} />
                        </button>
                      )}
                    </div>
                  ))}
                </div>
              </div>

              {/* Steps */}
              <div className="form-group">
                <label style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
                  <span>Passos Recomendados</span>
                  <button 
                    type="button" 
                    onClick={() => setCatSteps([...catSteps, ''])}
                    className="secondary-btn small"
                    style={{ padding: '2px 8px' }}
                  >
                    + Add
                  </button>
                </label>
                <div style={{ display: 'flex', flexDirection: 'column', gap: '8px', maxHeight: '15vh', overflowY: 'auto' }}>
                  {catSteps.map((val, idx) => (
                    <div key={idx} style={{ display: 'flex', gap: '6px' }}>
                      <input 
                        type="text" 
                        placeholder="Digite passo..."
                        value={val}
                        onChange={(e) => {
                          const copy = [...catSteps];
                          copy[idx] = e.target.value;
                          setCatSteps(copy);
                        }}
                        style={{ flex: 1 }}
                      />
                      {catSteps.length > 1 && (
                        <button 
                          type="button" 
                          onClick={() => setCatSteps(catSteps.filter((_, i) => i !== idx))}
                          className="danger-btn small"
                        >
                          <Trash2 size={12} />
                        </button>
                      )}
                    </div>
                  ))}
                </div>
              </div>

              {/* Suggestions */}
              <div className="form-group">
                <label style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
                  <span>Sugestões de Solução</span>
                  <button 
                    type="button" 
                    onClick={() => setCatSuggestions([...catSuggestions, ''])}
                    className="secondary-btn small"
                    style={{ padding: '2px 8px' }}
                  >
                    + Add
                  </button>
                </label>
                <div style={{ display: 'flex', flexDirection: 'column', gap: '8px', maxHeight: '15vh', overflowY: 'auto' }}>
                  {catSuggestions.map((val, idx) => (
                    <div key={idx} style={{ display: 'flex', gap: '6px' }}>
                      <input 
                        type="text" 
                        placeholder="Digite sugestão..."
                        value={val}
                        onChange={(e) => {
                          const copy = [...catSuggestions];
                          copy[idx] = e.target.value;
                          setCatSuggestions(copy);
                        }}
                        style={{ flex: 1 }}
                      />
                      {catSuggestions.length > 1 && (
                        <button 
                          type="button" 
                          onClick={() => setCatSuggestions(catSuggestions.filter((_, i) => i !== idx))}
                          className="danger-btn small"
                        >
                          <Trash2 size={12} />
                        </button>
                      )}
                    </div>
                  ))}
                </div>
              </div>

              <div className="modal-buttons" style={{ borderTop: '1px solid #eee', paddingTop: '12px' }}>
                <button type="button" className="secondary-btn" onClick={() => setIsCatModalOpen(false)}>
                  Cancelar
                </button>
                <button type="submit" className="primary-btn">
                  Salvar Categoria
                </button>
              </div>
            </form>
          </div>
        </div>
      )}

      {/* --- COLLABORATOR MODAL --- */}
      {isColabModalOpen && (
        <div className="admin-modal-overlay">
          <div className="admin-modal-content">
            <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '15px', borderBottom: '1px solid #eee', paddingBottom: '10px' }}>
              <h2 style={{ margin: 0, fontSize: '18px' }}>
                {selectedColab ? 'Editar Colaborador' : 'Novo Colaborador'}
              </h2>
              <button className="icon-btn" onClick={() => setIsColabModalOpen(false)}>
                <X size={18} />
              </button>
            </div>

            <form onSubmit={handleSaveColab} style={{ display: 'flex', flexDirection: 'column', gap: '15px' }}>
              <div className="form-group">
                <label><User size={13} style={{ marginRight: '4px' }} /> Nome Completo</label>
                <input 
                  type="text"
                  placeholder="ex: Nome Completo"
                  value={colabNome}
                  onChange={(e) => setColabNome(e.target.value)}
                  disabled={colabSaving}
                  required
                />
              </div>

              <div className="form-group">
                <label><Calendar size={13} style={{ marginRight: '4px' }} /> Data de Nascimento</label>
                <input 
                  type="date"
                  value={colabNasc}
                  onChange={(e) => setColabNasc(e.target.value)}
                  disabled={colabSaving}
                  required
                />
              </div>

              <div className="form-group">
                <label><Hash size={13} style={{ marginRight: '4px' }} /> Matrícula</label>
                <input 
                  type="text"
                  placeholder="ex: 1234"
                  value={colabMatricula}
                  onChange={(e) => setColabMatricula(e.target.value.replace(/\D/g, ''))}
                  disabled={colabSaving}
                  required
                />
              </div>

              <div className="form-group">
                <label><User size={13} style={{ marginRight: '4px' }} /> E-mail de Treinamento</label>
                <input 
                  type="email"
                  placeholder="ex: colaborador@provedor.local"
                  value={colabEmail}
                  onChange={(e) => setColabEmail(e.target.value)}
                  disabled={colabSaving}
                  required
                />
              </div>

              <div className="form-group">
                <label><Key size={13} style={{ marginRight: '4px' }} /> Senha {selectedColab && '(deixe em branco para não alterar)'}</label>
                <input 
                  type="password"
                  placeholder={selectedColab ? "Nova senha (opcional)..." : "Senha provisória (mín. 6 chars)..."}
                  value={colabSenha}
                  onChange={(e) => setColabSenha(e.target.value)}
                  disabled={colabSaving}
                  required={!selectedColab}
                />
              </div>

              {colabError && <span className="id-code-error-msg">{colabError}</span>}

              <div className="modal-buttons" style={{ borderTop: '1px solid #eee', paddingTop: '12px' }}>
                <button type="button" className="secondary-btn" onClick={() => setIsColabModalOpen(false)} disabled={colabSaving}>
                  Cancelar
                </button>
                <button type="submit" className="primary-btn" disabled={colabSaving}>
                  {colabSaving ? 'Salvando...' : 'Salvar Colaborador'}
                </button>
              </div>
            </form>
          </div>
        </div>
      )}

      {/* --- COLLABORATOR PERFORMANCE REPORT --- */}
      {isReportModalOpen && (
        <div className="admin-modal-overlay" onClick={() => setIsReportModalOpen(false)}>
          <div className="admin-modal-content large" onClick={(e) => e.stopPropagation()} style={{ maxWidth: '900px' }}>
            <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '15px', borderBottom: '1px solid #eee', paddingBottom: '10px' }}>
              <h2 style={{ margin: 0, fontSize: '18px' }}>
                Histórico de Desempenho: <span style={{ color: 'var(--brand-red)' }}>{reportColab?.nome_completo}</span>
              </h2>
              <button className="icon-btn" onClick={() => setIsReportModalOpen(false)}>
                <X size={18} />
              </button>
            </div>

            <div style={{ maxHeight: '60vh', overflowY: 'auto' }}>
              {loadingReport ? (
                <div style={{ textAlign: 'center', padding: '40px' }}>Carregando resultados...</div>
              ) : reportResults.length === 0 ? (
                <div style={{ textAlign: 'center', padding: '40px', color: 'var(--text-secondary)' }}>
                  Nenhum treinamento realizado por este colaborador ainda.
                </div>
              ) : (
                <table className="colab-table" style={{ width: '100%' }}>
                  <thead>
                    <tr>
                      <th style={{ textAlign: 'left' }}>Categoria</th>
                      <th>Cenário (ID)</th>
                      <th>Assertividade</th>
                      <th>Decisões</th>
                      <th>TMA</th>
                      <th>Status</th>
                      <th>Tentativas</th>
                    </tr>
                  </thead>
                  <tbody>
                    {reportResults.map(r => {
                      const isPassed = r.passed;
                      return (
                        <tr key={r.id}>
                          <td style={{ textAlign: 'left', fontWeight: '500' }}>{r.category_name}</td>
                          <td><code>{r.scenario_id}</code></td>
                          <td style={{ fontWeight: 'bold' }}>{Math.round(Number(r.assertividade))}%</td>
                          <td>{r.correct_decisions}/{r.total_decisions}</td>
                          <td>{r.tma}</td>
                          <td>
                            <span 
                              className="badge" 
                              style={{ backgroundColor: isPassed ? '#2ecc71' : '#e74c3c' }}
                            >
                              {isPassed ? 'Aprovado' : 'Reprovado'}
                            </span>
                          </td>
                          <td>{r.attempts}</td>
                        </tr>
                      );
                    })}
                  </tbody>
                </table>
              )}
            </div>

            <div className="modal-buttons" style={{ borderTop: '1px solid #eee', paddingTop: '12px', marginTop: '15px' }}>
              <button className="secondary-btn" onClick={() => setIsReportModalOpen(false)}>
                Fechar Relatório
              </button>
            </div>
          </div>
        </div>
      )}

      {/* --- ADD ADMIN MODAL --- */}
      {isAdminModalOpen && (
        <div className="admin-modal-overlay">
          <div className="admin-modal-content">
            <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '15px', borderBottom: '1px solid #eee', paddingBottom: '10px' }}>
              <h2 style={{ margin: 0, fontSize: '18px' }}>Novo Administrador</h2>
              <button className="icon-btn" onClick={() => setIsAdminModalOpen(false)}>
                <X size={18} />
              </button>
            </div>

            <form onSubmit={handleCreateAdmin} style={{ display: 'flex', flexDirection: 'column', gap: '15px' }}>
              <div className="form-group">
                <label>E-mail do Administrador</label>
                <input 
                  type="email" 
                  placeholder="Ex: supervisor@provedor.local"
                  value={newAdminEmail}
                  onChange={(e) => setNewAdminEmail(e.target.value)}
                  disabled={adminSaving}
                  required
                />
              </div>

              <div className="form-group">
                <label>Senha Provisória</label>
                <input 
                  type="password" 
                  placeholder="Min. 6 caracteres..."
                  value={newAdminPass}
                  onChange={(e) => setNewAdminPass(e.target.value)}
                  disabled={adminSaving}
                  required
                />
              </div>

              {adminError && <span className="id-code-error-msg">{adminError}</span>}

              <div className="modal-buttons" style={{ borderTop: '1px solid #eee', paddingTop: '12px' }}>
                <button type="button" className="secondary-btn" onClick={() => setIsAdminModalOpen(false)} disabled={adminSaving}>
                  Cancelar
                </button>
                <button type="submit" className="primary-btn" disabled={adminSaving}>
                  {adminSaving ? 'Criando...' : 'Criar Admin'}
                </button>
              </div>
            </form>
          </div>
        </div>
      )}
    </div>
  );
};

// Arrow helper icon missing in imports
const ArrowRight: React.FC<{ size: number }> = ({ size }) => (
  <svg 
    width={size} 
    height={size} 
    viewBox="0 0 24 24" 
    fill="none" 
    stroke="currentColor" 
    strokeWidth="2" 
    strokeLinecap="round" 
    strokeLinejoin="round"
  >
    <line x1="5" y1="12" x2="19" y2="12"></line>
    <polyline points="12 5 19 12 12 19"></polyline>
  </svg>
);
