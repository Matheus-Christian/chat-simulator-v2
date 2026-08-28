import React, { useState, useEffect, useRef } from 'react';
import { useAuth } from '../context/AuthContext';
import { supabase } from '../lib/supabase';
import { Sidebar } from '../components/Sidebar';
import { ChatList } from '../components/ChatList';
import { CollaboratorReportModal } from '../components/CollaboratorReportModal';
import { ChatArea } from '../components/ChatArea';
import { GuidancePopup } from '../components/GuidancePopup';
import { ResultModal } from '../components/ResultModal';
import { EvaluationModal } from '../components/EvaluationModal';
import { ScenarioEditorModal } from '../components/ScenarioEditorModal';
import { CategoryEditorModal } from '../components/CategoryEditorModal';
import type { Category, Scenario, SimulationResult, ChatStepWithOptions, ChatOption, EvaluationResult } from '../types';
import logoImg from '../assets/logo.png';

interface Message {
  text: string;
  type: 'in' | 'out';
  time: string;
  stepKey?: string;
  optionId?: string;
}

export const SimulatorPage: React.FC = () => {
  const { user, logout } = useAuth();
  
  // WhatsApp Web-like loading state
  const [appLoading, setAppLoading] = useState(true);
  const [fadeAway, setFadeAway] = useState(false);
  const [progress, setProgress] = useState(0);
  
  // Data lists
  const [categories, setCategories] = useState<Category[]>([]);
  const [scenarios, setScenarios] = useState<Scenario[]>([]);
  const [results, setResults] = useState<SimulationResult[]>([]);
  const [evaluationResults, setEvaluationResults] = useState<EvaluationResult[]>([]);
  const [scenariosUnread, setScenariosUnread] = useState<Record<string, boolean>>({});
  const [loadingData, setLoadingData] = useState(true);

  // Evaluation modal state
  const [evalModalOpen, setEvalModalOpen] = useState(false);
  const [evalCategoryName, setEvalCategoryName] = useState<string>('');

  // Edit mode states
  const [editMode, setEditMode] = useState(false);
  const [activeStepKey, setActiveStepKey] = useState<string | null>(null);

  // Category Editor Modal State
  const [isCatModalOpen, setIsCatModalOpen] = useState(false);
  const [selectedCategoryForEdit, setSelectedCategoryForEdit] = useState<Category | null>(null);

  // Scenario Editor Modal State
  const [isScenarioModalOpen, setIsScenarioModalOpen] = useState(false);
  const [selectedScenarioForEdit, setSelectedScenarioForEdit] = useState<Scenario | null>(null);
  const [focusedNodeKey, setFocusedNodeKey] = useState<string>('start');

  // Active game states
  const [activeScenario, setActiveScenario] = useState<Scenario | null>(null);
  const [messages, setMessages] = useState<Message[]>([]);
  const [isTyping, setIsTyping] = useState(false);
  const [clientStatus, setClientStatus] = useState('online');
  const [tmaSeconds, setTmaSeconds] = useState(0);
  const [protocol, setProtocol] = useState('------');
  const [currentOptions, setCurrentOptions] = useState<ChatOption[]>([]);
  
  // Game scores
  const [score, setScore] = useState(0);
  const [correctDecisions, setCorrectDecisions] = useState(0);
  const [totalDecisions, setTotalDecisions] = useState(0);

  // Settings / Modals
  const [soundEnabled, setSoundEnabled] = useState(true);
  const [searchQuery, setSearchQuery] = useState('');
  const [isGuidanceOpen, setIsGuidanceOpen] = useState(false);
  const [isResultOpen, setIsResultOpen] = useState(false);
  const [collaboratorReportOpen, setCollaboratorReportOpen] = useState(false);
  
  // Mobile states
  const [isMobile, setIsMobile] = useState(window.innerWidth <= 768);
  const [sidebarHidden, setSidebarHidden] = useState(false);

  const messagesRef = useRef<Message[]>([]);
  useEffect(() => {
    messagesRef.current = messages;
  }, [messages]);

  // Refs for timers
  const tmaIntervalRef = useRef<ReturnType<typeof setInterval> | null>(null);
  const activeStepsRef = useRef<Record<string, ChatStepWithOptions>>({});
  const totalDecisionsRef = useRef(0);
  const correctDecisionsRef = useRef(0);
  const scoreRef = useRef(0);

  // Listen to resize
  useEffect(() => {
    const handleResize = () => {
      const mobile = window.innerWidth <= 768;
      setIsMobile(mobile);
      if (!mobile) setSidebarHidden(false);
    };
    window.addEventListener('resize', handleResize);
    return () => window.removeEventListener('resize', handleResize);
  }, []);

  // WhatsApp loading progress simulation
  useEffect(() => {
    if (!loadingData) {
      const interval = setInterval(() => {
        setProgress(prev => {
          if (prev >= 100) {
            clearInterval(interval);
            setTimeout(() => {
              setFadeAway(true);
              setTimeout(() => setAppLoading(false), 300);
            }, 300);
            return 100;
          }
          const next = prev + Math.floor(Math.random() * 4) + 1;
          return next > 100 ? 100 : next;
        });
      }, 100);
      return () => clearInterval(interval);
    }
  }, [loadingData]);

  // Load initial data
  const loadInitialData = async () => {
    if (!user) return;
    try {
      setLoadingData(true);
      
      // Load Categories
      const { data: cats, error: catsErr } = await supabase
        .from('categories')
        .select('*')
        .order('name');
      if (catsErr) throw catsErr;
      setCategories(cats || []);

      // Load Scenarios
      const { data: scens, error: scensErr } = await supabase
        .from('scenarios')
        .select('*')
        .order('title');
      if (scensErr) throw scensErr;
      setScenarios(scens || []);

      // Load collaborator's results
      const { data: resData, error: resErr } = await supabase
        .from('simulation_results')
        .select('*')
        .eq('user_id', user.id);
      if (resErr) throw resErr;
      setResults(resData || []);

      // Load collaborator's evaluation results
      const { data: evalResData, error: evalResErr } = await supabase
        .from('evaluation_results')
        .select('*')
        .eq('user_id', user.id);
      if (evalResErr) throw evalResErr;
      setEvaluationResults(evalResData || []);

      // Set all as unread initially
      const unreadMap: Record<string, boolean> = {};
      scens?.forEach(s => {
        unreadMap[s.id] = true;
      });
      setScenariosUnread(unreadMap);

    } catch (e) {
      console.error('Error loading initial simulator data:', e);
    } finally {
      setLoadingData(false);
    }
  };

  useEffect(() => {
    loadInitialData();
  }, [user]);

  // Clean timer on unmount
  useEffect(() => {
    return () => stopTmaTimer();
  }, []);

  const startTmaTimer = () => {
    stopTmaTimer();
    setTmaSeconds(0);
    tmaIntervalRef.current = setInterval(() => {
      setTmaSeconds(prev => prev + 1);
    }, 1000);
  };

  const stopTmaTimer = () => {
    if (tmaIntervalRef.current) {
      clearInterval(tmaIntervalRef.current);
      tmaIntervalRef.current = null;
    }
  };

  const getTmaText = () => {
    const minutes = Math.floor(tmaSeconds / 60);
    const seconds = tmaSeconds % 60;
    return `${minutes.toString().padStart(2, '0')}:${seconds.toString().padStart(2, '0')}`;
  };

  const getFormattedTime = () => {
    return new Date().toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' });
  };



  // Start Chat / Load scenario steps
  const handleSelectScenario = async (scen: Scenario) => {
    stopTmaTimer();
    setActiveScenario(scen);
    setMessages([]);
    setCurrentOptions([]);
    setIsTyping(false);
    setClientStatus('online');
    setScore(0);
    setCorrectDecisions(0);
    setTotalDecisions(0);
    scoreRef.current = 0;
    correctDecisionsRef.current = 0;
    totalDecisionsRef.current = 0;
    setProtocol(Math.floor(100000000 + Math.random() * 900000000).toString());
    setIsGuidanceOpen(false);
    
    if (isMobile) {
      setSidebarHidden(true);
    }

    // Mark as read locally
    setScenariosUnread(prev => ({ ...prev, [scen.id]: false }));

    try {
      // Fetch scenario steps and nested options in one call
      const { data: stepsData, error: stepsErr } = await supabase
        .from('chat_steps')
        .select(`
          id,
          scenario_id,
          step_key,
          client_message,
          is_system_action,
          system_message,
          options: chat_options (
            id,
            step_id,
            option_text,
            points,
            next_step_key
          )
        `)
        .eq('scenario_id', scen.id);

      if (stepsErr) throw stepsErr;

      // Map to Record<step_key, Step>
      const stepsMap: Record<string, ChatStepWithOptions> = {};
      stepsData?.forEach(step => {
        stepsMap[step.step_key] = {
          id: step.id,
          scenario_id: step.scenario_id,
          step_key: step.step_key,
          client_message: step.client_message,
          is_system_action: step.is_system_action,
          system_message: step.system_message,
          options: (step.options as any) || []
        };
      });

      activeStepsRef.current = stepsMap;
      setActiveStepKey('start');

      startTmaTimer();
      processStep('start', stepsMap);

    } catch (e) {
      console.error('Error fetching steps:', e);
      alert('Erro ao carregar os dados deste atendimento.');
    }
  };

  // Core Game State Machine
  const processStep = (stepId: string, stepsMap: Record<string, ChatStepWithOptions>) => {
    setActiveStepKey(stepId);
    if (stepId === 'END' || stepId === 'END_VISITA') {
      finishChat();
      return;
    }

    const step = stepsMap[stepId];
    if (!step) {
      console.error(`Step ${stepId} not found in scenario tree.`);
      return;
    }

    setCurrentOptions([]); // Clean operator answers

    if (step.is_system_action) {
      // Operator action simulated by code
      setTimeout(() => {
        // Render operator message
        if (step.system_message) {
          setMessages(prev => [...prev, { text: step.system_message!, type: 'out', time: getFormattedTime(), stepKey: stepId }]);
        }

        // Wait 1s, show typing indicator, client responds
        setTimeout(() => {
          setIsTyping(true);
          setClientStatus('digitando...');

          // Pick random client response from options
          setTimeout(() => {
            setIsTyping(false);
            setClientStatus('online');

            const optionsList = step.options || [];
            if (optionsList.length === 0) {
              console.error('No options found in system action step.');
              return;
            }
            const randomOpt = optionsList[Math.floor(Math.random() * optionsList.length)];
            
            setMessages(prev => [...prev, { text: randomOpt.option_text, type: 'in', time: getFormattedTime(), stepKey: stepId, optionId: randomOpt.id }]);
            processStep(randomOpt.next_step_key, stepsMap);

          }, 2000);
        }, 1000);
      }, 500);

    } else {
      // Normal operator choice
      setIsTyping(true);
      setClientStatus('digitando...');

      setTimeout(() => {
        setIsTyping(false);
        setClientStatus('online');

        if (step.client_message) {
          setMessages(prev => [...prev, { text: step.client_message!, type: 'in', time: getFormattedTime(), stepKey: stepId }]);
        }

        // Embaralhar as opções
        const shuffled = [...(step.options || [])].sort(() => Math.random() - 0.5);
        setCurrentOptions(shuffled);
      }, 1500);
    }
  };

  const handleSelectOption = (option: ChatOption) => {
    setCurrentOptions([]); // Clear immediately
    
    // Add operators message
    setMessages(prev => [...prev, { text: option.option_text, type: 'out', time: getFormattedTime(), stepKey: activeStepKey || undefined, optionId: option.id }]);

    const newTotalDecisions = totalDecisionsRef.current + 1;
    const isCorrect = option.points > 0;
    const newCorrectDecisions = isCorrect ? correctDecisionsRef.current + 1 : correctDecisionsRef.current;
    const newScore = scoreRef.current + option.points;

    totalDecisionsRef.current = newTotalDecisions;
    correctDecisionsRef.current = newCorrectDecisions;
    scoreRef.current = newScore;

    setTotalDecisions(newTotalDecisions);
    setCorrectDecisions(newCorrectDecisions);
    setScore(newScore);

    setTimeout(() => {
      processStep(option.next_step_key, activeStepsRef.current);
    }, 500);
  };

  const finishChat = () => {
    stopTmaTimer();
    setClientStatus('Atendimento finalizado');
    setCurrentOptions([]);

    // Save result to DB
    setTimeout(async () => {
      setIsResultOpen(true);
      await saveProgressToDatabase();
    }, 1000);
  };

  const saveProgressToDatabase = async () => {
    if (!user || !activeScenario) return;

    const currentTotalDecisions = totalDecisionsRef.current;
    const currentCorrectDecisions = correctDecisionsRef.current;

    const currentAccuracy = currentTotalDecisions > 0 ? Math.round((currentCorrectDecisions / currentTotalDecisions) * 100) : 0;
    const isPassed = currentAccuracy >= 80;
    const tmaFormatted = getTmaText();

    try {
      // Check if result already exists for user/scenario
      const { data: existing, error: selectErr } = await supabase
        .from('simulation_results')
        .select('*')
        .eq('user_id', user.id)
        .eq('scenario_id', activeScenario.id)
        .maybeSingle();

      if (selectErr) throw selectErr;

      let finalAccuracy = currentAccuracy;
      let finalPassed = isPassed;
      let finalAttempts = 1;

      if (existing) {
        finalAccuracy = Math.max(Number(existing.assertividade), currentAccuracy);
        finalPassed = existing.passed || isPassed;
        finalAttempts = existing.attempts + 1;

        // Update
        const { error: updateErr } = await supabase
          .from('simulation_results')
          .update({
            assertividade: finalAccuracy,
            tma: tmaFormatted, // save latest tma
            passed: finalPassed,
            correct_decisions: currentCorrectDecisions,
            total_decisions: currentTotalDecisions,
            attempts: finalAttempts,
            last_attempt: new Date().toISOString()
          })
          .eq('id', existing.id);

        if (updateErr) throw updateErr;
      } else {
        // Insert
        const { error: insertErr } = await supabase
          .from('simulation_results')
          .insert({
            user_id: user.id,
            category_name: activeScenario.category_name,
            scenario_id: activeScenario.id,
            assertividade: finalAccuracy,
            tma: tmaFormatted,
            passed: finalPassed,
            correct_decisions: currentCorrectDecisions,
            total_decisions: currentTotalDecisions,
            attempts: finalAttempts,
            last_attempt: new Date().toISOString()
          });

        if (insertErr) throw insertErr;
      }

      // Gravidade do log da tentativa individual
      const { error: attemptErr } = await supabase
        .from('simulation_attempts')
        .insert({
          user_id: user.id,
          scenario_id: activeScenario.id,
          accuracy: currentAccuracy,
          tma: tmaFormatted,
          passed: isPassed,
          score: currentCorrectDecisions,
          chat_log: messagesRef.current
        });

      if (attemptErr) throw attemptErr;

      // Reload results from database
      const { data: refreshedResults } = await supabase
        .from('simulation_results')
        .select('*')
        .eq('user_id', user.id);
      setResults(refreshedResults || []);

    } catch (e) {
      console.error('Error saving progress:', e);
    }
  };

  const handleCloseResultModal = () => {
    setIsResultOpen(false);
    setActiveScenario(null);
    setMessages([]);
    setCurrentOptions([]);
    setProtocol('------');
    setTmaSeconds(0);
    setScore(0);
    setCorrectDecisions(0);
    setTotalDecisions(0);
    scoreRef.current = 0;
    correctDecisionsRef.current = 0;
    totalDecisionsRef.current = 0;
    setActiveStepKey(null);

    if (isMobile) {
      setSidebarHidden(false);
    }
  };

  // Category CRUD
  const handleEditCategory = (cat: Category) => {
    setSelectedCategoryForEdit(cat);
    setIsCatModalOpen(true);
  };

  const handleDeleteCategory = async (name: string) => {
    if (window.confirm(`Excluir a categoria "${name}" apagará todos os seus cenários associados. Continuar?`)) {
      try {
        const { error } = await supabase
          .from('categories')
          .delete()
          .eq('name', name);
        if (error) throw error;
        alert('Categoria excluída com sucesso.');
        loadInitialData();
      } catch (err: any) {
        console.error(err);
        alert('Erro ao excluir categoria: ' + err.message);
      }
    }
  };

  const handleToggleCategoryActive = async (cat: Category) => {
    const nextActive = cat.active === false ? true : false;
    try {
      const { error } = await supabase
        .from('categories')
        .update({ active: nextActive })
        .eq('id', cat.id);

      if (error) throw error;
      
      // Update local state categories
      setCategories(prev => prev.map(c => c.id === cat.id ? { ...c, active: nextActive } : c));
    } catch (err: any) {
      console.error('Error toggling category active status:', err);
      alert('Erro ao alterar status da categoria: ' + err.message);
    }
  };

  const handleNewCategory = () => {
    setSelectedCategoryForEdit(null);
    setIsCatModalOpen(true);
  };

  // Scenario CRUD
  const handleEditScenario = (scen: Scenario) => {
    setSelectedScenarioForEdit(scen);
    setFocusedNodeKey('start');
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
        alert('Cenário excluído com sucesso.');
        if (activeScenario?.id === id) {
          setActiveScenario(null);
          setMessages([]);
          setCurrentOptions([]);
          setActiveStepKey(null);
        }
        loadInitialData();
      } catch (err: any) {
        console.error(err);
        alert('Erro ao excluir cenário: ' + err.message);
      }
    }
  };

  const handleNewScenario = () => {
    if (categories.length === 0) {
      alert('Você precisa cadastrar pelo menos uma categoria antes.');
      return;
    }
    setSelectedScenarioForEdit(null);
    setFocusedNodeKey('start');
    setIsScenarioModalOpen(true);
  };

  const handleEditNode = (nodeKey: string) => {
    if (!activeScenario) return;
    setSelectedScenarioForEdit(activeScenario);
    setFocusedNodeKey(nodeKey);
    setIsScenarioModalOpen(true);
  };

  const reloadActiveScenarioSteps = async () => {
    if (!activeScenario) return;
    try {
      const { data: stepsData, error: stepsErr } = await supabase
        .from('chat_steps')
        .select(`
          id,
          scenario_id,
          step_key,
          client_message,
          is_system_action,
          system_message,
          options: chat_options (
            id,
            step_id,
            option_text,
            points,
            next_step_key
          )
        `)
        .eq('scenario_id', activeScenario.id);

      if (stepsErr) throw stepsErr;

      const stepsMap: Record<string, ChatStepWithOptions> = {};
      stepsData?.forEach(step => {
        stepsMap[step.step_key] = {
          id: step.id,
          scenario_id: step.scenario_id,
          step_key: step.step_key,
          client_message: step.client_message,
          is_system_action: step.is_system_action,
          system_message: step.system_message,
          options: (step.options as any) || []
        };
      });

      activeStepsRef.current = stepsMap;
    } catch (e) {
      console.error('Error reloading active steps:', e);
    }
  };

  const handleSaveInlineMessage = async (index: number, newText: string, stepKey?: string, optionId?: string) => {
    if (!activeScenario) return;

    try {
      if (optionId) {
        // Edit in chat_options
        const { error } = await supabase
          .from('chat_options')
          .update({ option_text: newText })
          .eq('id', optionId);

        if (error) throw error;
      } else if (stepKey) {
        // Edit in chat_steps (either client message or system message)
        const step = activeStepsRef.current[stepKey];
        if (!step) return;

        const updateData: any = {};
        if (step.is_system_action) {
          updateData.system_message = newText;
        } else {
          updateData.client_message = newText;
        }

        const { error } = await supabase
          .from('chat_steps')
          .update(updateData)
          .eq('scenario_id', activeScenario.id)
          .eq('step_key', stepKey);

        if (error) throw error;
      }

      // Update local messages array
      setMessages(prev => prev.map((m, i) => i === index ? { ...m, text: newText } : m));

      // Reload active steps in background
      await reloadActiveScenarioSteps();
    } catch (err: any) {
      console.error('Error saving inline message:', err);
      alert('Erro ao salvar mensagem: ' + err.message);
    }
  };

  const handleSaveActiveNodeInline = async (stepKey: string, text: string, optionsPayload: any[]) => {
    if (!activeScenario) return;

    try {
      const step = activeStepsRef.current[stepKey];
      if (!step) return;

      // 1. Update the step text (client_message or system_message)
      const stepUpdate: any = {};
      if (step.is_system_action) {
        stepUpdate.system_message = text;
      } else {
        stepUpdate.client_message = text;
      }

      const { error: stepErr } = await supabase
        .from('chat_steps')
        .update(stepUpdate)
        .eq('scenario_id', activeScenario.id)
        .eq('step_key', stepKey);

      if (stepErr) throw stepErr;

      // 2. Update options text, points, next_step_key
      for (const opt of optionsPayload) {
        if (!opt.id) continue;
        const { error: optErr } = await supabase
          .from('chat_options')
          .update({
            option_text: opt.option_text,
            points: opt.points,
            next_step_key: opt.next_step_key
          })
          .eq('id', opt.id);

        if (optErr) throw optErr;
      }

      // 3. Reload active scenario steps
      await reloadActiveScenarioSteps();

      // 4. Update local messages array for any matching step key
      setMessages(prev => prev.map(m => {
        if (m.stepKey === stepKey) {
          if (m.optionId) {
            // It's an option. Find updated option text
            const updatedOpt = optionsPayload.find(o => o.id === m.optionId);
            if (updatedOpt) {
              return { ...m, text: updatedOpt.option_text };
            }
          } else {
            // It's the step message itself (client or system message)
            return { ...m, text };
          }
        }
        return m;
      }));

      // 5. Update active operator options in the UI
      const updatedStep = activeStepsRef.current[stepKey];
      if (updatedStep) {
        setCurrentOptions(updatedStep.options || []);
      }
    } catch (err: any) {
      console.error('Error saving active node inline:', err);
      alert('Erro ao salvar nó: ' + err.message);
    }
  };

  // Find active scenario's category
  const activeCategory = categories.find(c => c.name === activeScenario?.category_name);

  if (appLoading) {
    return (
      <div className={`whatsapp-loading-screen ${fadeAway ? 'fade-out' : ''}`}>
        <div className="whatsapp-loading-content">
          <img src={logoImg} alt="Sebratel" className="whatsapp-loading-logo" />
          <div className="whatsapp-progress-container">
            <div className="whatsapp-progress-bar" style={{ width: `${progress}%` }}></div>
          </div>
          <span className="whatsapp-loading-subtitle">Carregando suas conversas...</span>
        </div>
        <div className="whatsapp-loading-footer">
          <span style={{ display: 'flex', alignItems: 'center', gap: '6px' }}>
            <span style={{ fontSize: '12px' }}>🔒</span> Criptografado de ponta a ponta
          </span>
        </div>
        <style>{`
          .whatsapp-loading-screen {
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: space-between;
            height: 100vh;
            width: 100vw;
            background-color: #f0f2f5;
            padding: 50px 20px;
            box-sizing: border-box;
            font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Helvetica, Arial, sans-serif;
            position: fixed;
            top: 0;
            left: 0;
            z-index: 9999;
          }
          .whatsapp-loading-content {
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
            flex-grow: 1;
            gap: 24px;
          }
          .whatsapp-loading-logo {
            height: 48px;
            width: auto;
            object-fit: contain;
          }
          .whatsapp-progress-container {
            width: 360px;
            max-width: 80vw;
            height: 3px;
            background-color: #e9edef;
            border-radius: 1.5px;
            overflow: hidden;
            margin-top: 10px;
          }
          .whatsapp-progress-bar {
            height: 100%;
            background-color: var(--brand-red, #df2020);
            transition: width 0.15s ease-out;
          }
          .whatsapp-loading-subtitle {
            font-size: 13px;
            color: #8696a0;
            font-weight: 500;
          }
          .whatsapp-loading-footer {
            font-size: 12px;
            color: #8696a0;
            margin-bottom: 20px;
          }
          @keyframes fadeOut {
            from { opacity: 1; }
            to { opacity: 0; }
          }
          .whatsapp-loading-screen.fade-out {
            animation: fadeOut 0.3s ease-out forwards;
          }
        `}</style>
      </div>
    );
  }

  const visibleCategories = user?.role === 'admin'
    ? categories
    : categories.filter(c => c.active !== false);

  const visibleScenarios = user?.role === 'admin'
    ? scenarios
    : scenarios.filter(s => {
        const cat = categories.find(c => c.name === s.category_name);
        return cat?.active !== false;
      });

  return (
    <div className="app-container">
      {/* Sidebar (List panel) */}
      <Sidebar
        user={user!}
        searchQuery={searchQuery}
        setSearchQuery={setSearchQuery}
        soundEnabled={soundEnabled}
        setSoundEnabled={setSoundEnabled}
        onLogout={logout}
        className={isMobile && sidebarHidden ? 'hidden' : ''}
        editMode={editMode}
        setEditMode={setEditMode}
        onNewCategory={handleNewCategory}
        onNewScenario={handleNewScenario}
        onOpenHistory={() => setCollaboratorReportOpen(true)}
      >
        {loadingData ? (
          <div style={{ textAlign: 'center', color: 'var(--text-secondary)', padding: '40px 20px', fontSize: '13px' }}>
            Carregando atendimentos...
          </div>
        ) : (
          <ChatList
            categories={visibleCategories}
            scenarios={visibleScenarios}
            results={results}
            evaluationResults={evaluationResults}
            user={user!}
            searchQuery={searchQuery}
            activeScenarioId={activeScenario?.id || null}
            onSelectScenario={handleSelectScenario}
            scenariosUnread={scenariosUnread}
            onOpenEvaluation={(catName) => {
              setEvalCategoryName(catName);
              setEvalModalOpen(true);
            }}
            editMode={editMode}
            onEditCategory={handleEditCategory}
            onDeleteCategory={handleDeleteCategory}
            onEditScenario={handleEditScenario}
            onDeleteScenario={handleDeleteScenario}
            onToggleCategoryActive={handleToggleCategoryActive}
          />
        )}
      </Sidebar>

      {/* Main Chat Area */}
      <ChatArea
        activeScenario={activeScenario}
        messages={messages}
        isTyping={isTyping}
        clientStatus={clientStatus}
        tmaText={getTmaText()}
        protocolText={protocol}
        soundEnabled={soundEnabled}
        onOpenGuidance={() => setIsGuidanceOpen(!isGuidanceOpen)}
        isGuidanceDisabled={!activeScenario}
        options={currentOptions}
        onSelectOption={handleSelectOption}
        onBackMobile={() => setSidebarHidden(false)}
        editMode={editMode}
        isAdmin={user!.role === 'admin'}
        onEditNode={handleEditNode}
        activeStepKey={activeStepKey}
        activeStepObject={activeStepKey ? activeStepsRef.current[activeStepKey] : null}
        onSaveInlineMessage={handleSaveInlineMessage}
        onSaveActiveNodeInline={handleSaveActiveNodeInline}
      />

      {/* Guidance drawer */}
      <GuidancePopup
        isOpen={isGuidanceOpen}
        onClose={() => setIsGuidanceOpen(false)}
        categoryName={activeScenario?.category_name || ''}
        practices={activeCategory?.practices || []}
        steps={activeCategory?.steps || []}
        suggestions={activeCategory?.suggestions || []}
      />

      {/* Result Modal */}
      <ResultModal
        isOpen={isResultOpen}
        score={score}
        correctDecisions={correctDecisions}
        totalDecisions={totalDecisions}
        tma={getTmaText()}
        onClose={handleCloseResultModal}
      />

      {/* Evaluation Modal */}
      <EvaluationModal
        isOpen={evalModalOpen}
        categoryName={evalCategoryName}
        userId={user!.id}
        onClose={() => {
          setEvalModalOpen(false);
          loadInitialData();
        }}
      />

      {/* Category Editor Modal */}
      <CategoryEditorModal
        isOpen={isCatModalOpen}
        onClose={() => setIsCatModalOpen(false)}
        category={selectedCategoryForEdit}
        onSave={loadInitialData}
      />

      {/* Scenario Editor Modal */}
      <ScenarioEditorModal
        isOpen={isScenarioModalOpen}
        onClose={() => setIsScenarioModalOpen(false)}
        scenario={selectedScenarioForEdit}
        categories={categories}
        onSave={loadInitialData}
        initialNodeKey={focusedNodeKey}
      />

      {/* Collaborator Personal Report Modal */}
      <CollaboratorReportModal
        isOpen={collaboratorReportOpen}
        onClose={() => {
          setCollaboratorReportOpen(false);
          loadInitialData();
        }}
        userId={user!.id}
        userName={user!.nome_completo || user!.email}
      />
    </div>
  );
};
