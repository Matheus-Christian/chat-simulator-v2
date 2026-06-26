import React, { useState, useEffect, useRef } from 'react';
import { useAuth } from '../context/AuthContext';
import { supabase } from '../lib/supabase';
import { Sidebar } from '../components/Sidebar';
import { ChatList } from '../components/ChatList';
import { ChatArea } from '../components/ChatArea';
import { GuidancePopup } from '../components/GuidancePopup';
import { ResultModal } from '../components/ResultModal';
import { EvaluationModal } from '../components/EvaluationModal';
import type { Category, Scenario, SimulationResult, ChatStepWithOptions, ChatOption, EvaluationResult } from '../types';
import logoImg from '../assets/logo.png';

interface Message {
  text: string;
  type: 'in' | 'out';
  time: string;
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
  
  // Mobile states
  const [isMobile, setIsMobile] = useState(window.innerWidth <= 768);
  const [sidebarHidden, setSidebarHidden] = useState(false);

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

  // Sound and History metrics computed from results
  const lastAccuracy = results.length > 0
    ? Math.round(Number(results[results.length - 1].assertividade))
    : 0;

  const bestAccuracy = results.length > 0
    ? Math.round(Math.max(...results.map(r => Number(r.assertividade))))
    : 0;

  const handleClearHistory = async () => {
    if (!user) return;
    if (window.confirm('Deseja realmente apagar todo o seu histórico de simulações do banco de dados?')) {
      try {
        const { error } = await supabase
          .from('simulation_results')
          .delete()
          .eq('user_id', user.id);

        if (error) throw error;
        setResults([]);
        alert('Histórico apagado com sucesso.');
      } catch (err) {
        console.error(err);
        alert('Erro ao apagar histórico.');
      }
    }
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

      startTmaTimer();
      processStep('start', stepsMap);

    } catch (e) {
      console.error('Error fetching steps:', e);
      alert('Erro ao carregar os dados deste atendimento.');
    }
  };

  // Core Game State Machine
  const processStep = (stepId: string, stepsMap: Record<string, ChatStepWithOptions>) => {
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
          setMessages(prev => [...prev, { text: step.system_message!, type: 'out', time: getFormattedTime() }]);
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
            
            setMessages(prev => [...prev, { text: randomOpt.option_text, type: 'in', time: getFormattedTime() }]);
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
          setMessages(prev => [...prev, { text: step.client_message!, type: 'in', time: getFormattedTime() }]);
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
    setMessages(prev => [...prev, { text: option.option_text, type: 'out', time: getFormattedTime() }]);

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

    if (isMobile) {
      setSidebarHidden(false);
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

  return (
    <div className="app-container">
      {/* Sidebar (List panel) */}
      <Sidebar
        user={user!}
        searchQuery={searchQuery}
        setSearchQuery={setSearchQuery}
        soundEnabled={soundEnabled}
        setSoundEnabled={setSoundEnabled}
        lastAccuracy={lastAccuracy}
        bestAccuracy={bestAccuracy}
        onClearHistory={handleClearHistory}
        onLogout={logout}
        className={isMobile && sidebarHidden ? 'hidden' : ''}
      >
        {loadingData ? (
          <div style={{ textAlign: 'center', color: 'var(--text-secondary)', padding: '40px 20px', fontSize: '13px' }}>
            Carregando atendimentos...
          </div>
        ) : (
          <ChatList
            categories={categories}
            scenarios={scenarios}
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
    </div>
  );
};
