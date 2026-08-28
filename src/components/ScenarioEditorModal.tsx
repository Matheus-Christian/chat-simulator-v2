import React, { useState, useEffect, useRef, useCallback } from 'react';
import { X, Plus, Trash, Eye, List, MessageSquare } from 'lucide-react';
import { supabase } from '../lib/supabase';
import type { Scenario } from '../types';

interface ChatOptionInput {
  id?: string;
  option_text: string;
  points: number;
  next_step_key: string;
}

interface ChatStepInput {
  id?: string;
  step_key: string;
  client_message: string;
  is_system_action: boolean;
  system_message: string;
  options: ChatOptionInput[];
}

interface ScenarioEditorModalProps {
  isOpen: boolean;
  onClose: () => void;
  scenario: Scenario | null; // null if creating new
  categories: { name: string }[];
  onSave: () => void;
  initialNodeKey?: string;
}

export const ScenarioEditorModal: React.FC<ScenarioEditorModalProps> = ({
  isOpen,
  onClose,
  scenario,
  categories,
  onSave,
  initialNodeKey,
}) => {
  const [id, setId] = useState('');
  const [title, setTitle] = useState('');
  const [categoryName, setCategoryName] = useState('');
  const [nivel, setNivel] = useState<1 | 2 | 3>(1);
  const [clientName, setClientName] = useState('');
  const [clientAvatar, setClientAvatar] = useState('');

  // Steps map
  const [steps, setSteps] = useState<Record<string, ChatStepInput>>({});
  const [isSaving, setIsSaving] = useState(false);

  // Tree View State
  const [viewMode, setViewMode] = useState<'tree' | 'list' | 'chat'>('tree');
  const [selectedNodeKey, setSelectedNodeKey] = useState<string>('start');
  const [paths, setPaths] = useState<Array<{ d: string; isCorrect: boolean; key: string }>>([]);

  const boardRef = useRef<HTMLDivElement>(null);
  const boardContentRef = useRef<HTMLDivElement>(null);

  useEffect(() => {
    if (isOpen) {
      if (scenario) {
        // Edit Mode: load details
        setId(scenario.id);
        setTitle(scenario.title);
        setCategoryName(scenario.category_name);
        setNivel(scenario.nivel);
        setClientName(scenario.client_name);
        setClientAvatar(scenario.client_avatar || '');

        // Fetch steps
        loadScenarioSteps(scenario.id);
      } else {
        // Create Mode: set defaults
        setId('');
        setTitle('');
        setCategoryName(categories[0]?.name || '');
        setNivel(1);
        setClientName('');
        setClientAvatar('');
        setSteps({
          start: {
            step_key: 'start',
            client_message: '',
            is_system_action: false,
            system_message: '',
            options: [
              { option_text: '', points: 1, next_step_key: 'END' },
              { option_text: '', points: 0, next_step_key: 'END' }
            ]
          }
        });
        setSelectedNodeKey(initialNodeKey || 'start');
      }
    }
  }, [isOpen, scenario, categories, initialNodeKey]);

  const loadScenarioSteps = async (scenId: string) => {
    try {
      const { data, error } = await supabase
        .from('chat_steps')
        .select(`
          id,
          step_key,
          client_message,
          is_system_action,
          system_message,
          options: chat_options (
            id,
            option_text,
            points,
            next_step_key
          )
        `)
        .eq('scenario_id', scenId);

      if (error) throw error;

      const stepsMap: Record<string, ChatStepInput> = {};
      data?.forEach(step => {
        stepsMap[step.step_key] = {
          id: step.id,
          step_key: step.step_key,
          client_message: step.client_message || '',
          is_system_action: step.is_system_action,
          system_message: step.system_message || '',
          options: (step.options as any[] || []).map(o => ({
            id: o.id,
            option_text: o.option_text,
            points: Number(o.points) || 0,
            next_step_key: o.next_step_key
          }))
        };
      });

      // Ensure 'start' exists
      if (!stepsMap.start) {
        stepsMap.start = {
          step_key: 'start',
          client_message: '',
          is_system_action: false,
          system_message: '',
          options: [
            { option_text: '', points: 1, next_step_key: 'END' },
            { option_text: '', points: 0, next_step_key: 'END' }
          ]
        };
      }

      setSteps(stepsMap);
      setSelectedNodeKey(initialNodeKey || 'start');
    } catch (e) {
      console.error(e);
      alert('Erro ao carregar os passos do cenário.');
    }
  };

  const renderChatNode = (nodeKey: string, depth: number = 0, visited = new Set<string>()): React.ReactNode => {
    if (nodeKey === 'END') {
      return (
        <div key={nodeKey + '-' + depth} style={{ display: 'flex', justifyContent: 'center', margin: '10px 0', width: '100%' }}>
          <div style={{ background: '#f0fdf4', border: '1px dashed #2ecc71', padding: '6px 12px', borderRadius: '8px', color: '#15803d', fontSize: '12px', fontWeight: 600 }}>
            🏁 FIM (Sucesso)
          </div>
        </div>
      );
    }
    if (nodeKey === 'END_VISITA') {
      return (
        <div key={nodeKey + '-' + depth} style={{ display: 'flex', justifyContent: 'center', margin: '10px 0', width: '100%' }}>
          <div style={{ background: '#fffbeb', border: '1px dashed #f39c12', padding: '6px 12px', borderRadius: '8px', color: '#b45309', fontSize: '12px', fontWeight: 600 }}>
            🔧 FIM (Visita Técnica)
          </div>
        </div>
      );
    }

    if (visited.has(nodeKey)) {
      return (
        <div key={nodeKey + '-' + depth + '-loop'} style={{ display: 'flex', justifyContent: 'center', margin: '5px 0', width: '100%' }}>
          <div style={{ background: '#fef2f2', border: '1px solid #f87171', padding: '4px 10px', borderRadius: '6px', color: '#991b1b', fontSize: '11px' }}>
            🔁 Loop detectado: volta para o nó <code>{nodeKey}</code>
          </div>
        </div>
      );
    }

    const step = steps[nodeKey];
    if (!step) {
      return (
        <div key={nodeKey + '-' + depth + '-missing'} style={{ display: 'flex', justifyContent: 'center', margin: '10px 0', width: '100%' }}>
          <div style={{ background: '#fffbeb', border: '1px solid #fbbf24', padding: '10px', borderRadius: '8px', display: 'flex', flexDirection: 'column', alignItems: 'center', gap: '6px' }}>
            <span style={{ fontSize: '12px', color: '#b45309' }}>Nó inexistente: <strong>{nodeKey}</strong></span>
            <button 
              type="button" 
              className="primary-btn small" 
              onClick={() => {
                setSteps(prev => ({
                  ...prev,
                  [nodeKey]: {
                    step_key: nodeKey,
                    client_message: '',
                    is_system_action: false,
                    system_message: '',
                    options: [
                      { option_text: '', points: 1, next_step_key: 'END' },
                      { option_text: '', points: 0, next_step_key: 'END' }
                    ]
                  }
                }));
              }}
              style={{ padding: '4px 8px', fontSize: '11px' }}
            >
              + Criar Nó "{nodeKey}"
            </button>
          </div>
        </div>
      );
    }

    const newVisited = new Set(visited);
    newVisited.add(nodeKey);

    return (
      <div 
        key={nodeKey + '-' + depth} 
        style={{ 
          display: 'flex', 
          flexDirection: 'column', 
          gap: '12px', 
          borderLeft: '2px solid #cbd5e1', 
          paddingLeft: '15px', 
          marginLeft: depth > 0 ? '15px' : '0px', 
          marginTop: '10px', 
          marginBottom: '10px',
          width: '100%',
          maxWidth: '100%',
          boxSizing: 'border-box'
        }}
      >
        {/* Node Badge Label */}
        <div style={{ display: 'flex', alignItems: 'center', gap: '10px', fontSize: '11px', color: '#64748b' }}>
          <span style={{ fontWeight: 700, backgroundColor: '#e2e8f0', padding: '2px 6px', borderRadius: '4px', fontFamily: 'monospace' }}>
            Nó: {nodeKey}
          </span>
          <label style={{ cursor: 'pointer', display: 'flex', alignItems: 'center', gap: '4px', fontWeight: 600 }}>
            <input 
              type="checkbox"
              checked={step.is_system_action}
              onChange={(e) => handleUpdateStepField(nodeKey, 'is_system_action', e.target.checked)}
              disabled={isSaving}
            />
            Ação automática?
          </label>
        </div>

        {step.is_system_action ? (
          // System action message
          <div style={{ display: 'flex', flexDirection: 'column', gap: '8px', width: '100%' }}>
            {/* System Bubble */}
            <div style={{ alignSelf: 'center', background: '#e2e8f0', color: '#334155', borderRadius: '8px', padding: '8px 12px', fontSize: '13px', width: '90%', maxWidth: '500px' }}>
              <div style={{ fontWeight: 600, fontSize: '11px', textTransform: 'uppercase', marginBottom: '4px', opacity: 0.8 }}>Mensagem de Sistema (Ação)</div>
              <input 
                type="text"
                value={step.system_message}
                onChange={(e) => handleUpdateStepField(nodeKey, 'system_message', e.target.value)}
                placeholder="Ação automática (ex: Reiniciando sinal...)"
                style={{ width: '100%', background: 'transparent', border: 'none', borderBottom: '1px solid #cbd5e1', outline: 'none', padding: '2px 0', fontSize: '13px' }}
                disabled={isSaving}
                required
              />
            </div>

            {/* Client Response Bubble (Auto action has 1 response) */}
            {step.options.slice(0, 1).map((opt, oIdx) => (
              <div key={oIdx} style={{ display: 'flex', flexDirection: 'column', gap: '8px', width: '100%' }}>
                {/* Client bubble (left side) */}
                <div style={{ alignSelf: 'flex-start', background: '#fff', borderRadius: '12px 12px 12px 0', padding: '10px 14px', boxShadow: '0 1px 2px rgba(0,0,0,0.1)', maxWidth: '85%', minWidth: '200px' }}>
                  <div style={{ fontWeight: 600, fontSize: '11px', color: '#df2020', marginBottom: '4px' }}>Resposta Automática do Cliente</div>
                  <textarea
                    rows={2}
                    value={opt.option_text}
                    onChange={(e) => handleUpdateOptionField(nodeKey, oIdx, 'option_text', e.target.value)}
                    placeholder="O que o cliente responde..."
                    style={{ width: '100%', border: 'none', outline: 'none', resize: 'none', fontSize: '13px' }}
                    disabled={isSaving}
                    required
                  />
                  <div style={{ display: 'flex', alignItems: 'center', gap: '8px', marginTop: '6px', borderTop: '1px solid #f1f5f9', paddingTop: '6px' }}>
                    <span style={{ fontSize: '10px', color: '#64748b' }}>Próximo nó:</span>
                    <select
                      value={opt.next_step_key}
                      onChange={(e) => handleUpdateOptionField(nodeKey, oIdx, 'next_step_key', e.target.value)}
                      style={{ fontSize: '11px', padding: '2px', border: '1px solid #cbd5e1', borderRadius: '4px' }}
                      disabled={isSaving}
                    >
                      {availableNodes.map((n, i) => (
                        <option key={i} value={n}>{n === 'END' ? 'FIM (Sucesso)' : n === 'END_VISITA' ? 'FIM (Visita)' : n}</option>
                      ))}
                    </select>
                  </div>
                </div>

                {/* Recursion for next step */}
                {renderChatNode(opt.next_step_key, depth + 1, newVisited)}
              </div>
            ))}
          </div>
        ) : (
          // Regular customer step
          <div style={{ display: 'flex', flexDirection: 'column', gap: '12px', width: '100%' }}>
            {/* Client Bubble (left side) */}
            <div style={{ alignSelf: 'flex-start', background: '#fff', borderRadius: '12px 12px 12px 0', padding: '10px 14px', boxShadow: '0 1px 2px rgba(0,0,0,0.1)', maxWidth: '85%', minWidth: '240px' }}>
              <div style={{ fontWeight: 600, fontSize: '11px', color: '#df2020', marginBottom: '4px' }}>Mensagem do Cliente</div>
              <textarea
                rows={2}
                value={step.client_message}
                onChange={(e) => handleUpdateStepField(nodeKey, 'client_message', e.target.value)}
                placeholder="Olá, preciso de ajuda com..."
                style={{ width: '100%', border: 'none', outline: 'none', resize: 'none', fontSize: '13px' }}
                disabled={isSaving}
                required
              />
            </div>

            {/* Operator Choices (right side) */}
            <div style={{ display: 'flex', flexDirection: 'column', gap: '15px', width: '100%', alignItems: 'flex-end' }}>
              {step.options.map((opt, oIdx) => (
                <div 
                  key={oIdx} 
                  style={{ 
                    display: 'flex', 
                    flexDirection: 'column', 
                    alignItems: 'flex-end', 
                    width: '100%'
                  }}
                >
                  {/* Operator option bubble */}
                  <div style={{ background: '#fff8a6', borderRadius: '12px 12px 0 12px', padding: '10px 14px', boxShadow: '0 1px 2px rgba(0,0,0,0.1)', maxWidth: '85%', minWidth: '240px' }}>
                    <div style={{ fontWeight: 600, fontSize: '11px', color: '#657f00', marginBottom: '4px' }}>Opção de Resposta {oIdx + 1}</div>
                    <textarea
                      rows={2}
                      value={opt.option_text}
                      onChange={(e) => handleUpdateOptionField(nodeKey, oIdx, 'option_text', e.target.value)}
                      placeholder="Texto da escolha do operador..."
                      style={{ width: '100%', border: 'none', outline: 'none', resize: 'none', background: 'transparent', fontSize: '13px' }}
                      disabled={isSaving}
                      required
                    />
                    <div style={{ display: 'flex', flexWrap: 'wrap', alignItems: 'center', gap: '10px', marginTop: '6px', borderTop: '1px solid rgba(0,0,0,0.05)', paddingTop: '6px', fontSize: '10px' }}>
                      <label style={{ display: 'flex', alignItems: 'center', gap: '3px', cursor: 'pointer' }}>
                        <span>Pontos:</span>
                        <input 
                          type="number"
                          min={0}
                          max={1}
                          value={opt.points}
                          onChange={(e) => handleUpdateOptionField(nodeKey, oIdx, 'points', Number(e.target.value))}
                          style={{ width: '35px', padding: '1px', border: '1px solid #cbd5e1', borderRadius: '3px', fontSize: '10px' }}
                          disabled={isSaving}
                        />
                      </label>
                      <label style={{ display: 'flex', alignItems: 'center', gap: '3px' }}>
                        <span>➔ Próximo:</span>
                        <select
                          value={opt.next_step_key}
                          onChange={(e) => handleUpdateOptionField(nodeKey, oIdx, 'next_step_key', e.target.value)}
                          style={{ fontSize: '10px', padding: '1px', border: '1px solid #cbd5e1', borderRadius: '3px' }}
                          disabled={isSaving}
                        >
                          {availableNodes.map((n, i) => (
                            <option key={i} value={n}>{n === 'END' ? 'FIM (Sucesso)' : n === 'END_VISITA' ? 'FIM (Visita)' : n}</option>
                          ))}
                        </select>
                      </label>
                    </div>
                  </div>

                  {/* Render recursion under the option */}
                  <div style={{ width: '95%', alignSelf: 'flex-start', marginTop: '8px' }}>
                    {renderChatNode(opt.next_step_key, depth + 1, newVisited)}
                  </div>
                </div>
              ))}
            </div>
          </div>
        )}
      </div>
    );
  };

  const handleAddStep = () => {
    const key = prompt('Digite o ID deste novo passo (ex: p2, p3_ruim):');
    if (!key) return;
    const cleanKey = key.trim().toLowerCase().replace(/[^a-z0-9_]/g, '');
    if (!cleanKey) return alert('ID inválido.');

    if (steps[cleanKey]) {
      return alert('Este ID de passo já existe neste cenário.');
    }

    setSteps(prev => ({
      ...prev,
      [cleanKey]: {
        step_key: cleanKey,
        client_message: '',
        is_system_action: false,
        system_message: '',
        options: [
          { option_text: '', points: 1, next_step_key: 'END' },
          { option_text: '', points: 0, next_step_key: 'END' }
        ]
      }
    }));
    setSelectedNodeKey(cleanKey);
  };

  const handleDeleteStep = (key: string) => {
    if (key === 'start') return;
    if (window.confirm(`Tem certeza que deseja excluir o passo "${key}"?`)) {
      setSteps(prev => {
        const copy = { ...prev };
        delete copy[key];
        return copy;
      });
      if (selectedNodeKey === key) {
        setSelectedNodeKey('start');
      }
    }
  };

  const handleUpdateStepField = (key: string, field: keyof ChatStepInput, value: any) => {
    setSteps(prev => {
      const copy = { ...prev };
      copy[key] = {
        ...copy[key],
        [field]: value
      };
      return copy;
    });
  };

  const handleUpdateOptionField = (stepKey: string, optIndex: number, field: keyof ChatOptionInput, value: any) => {
    setSteps(prev => {
      const copy = { ...prev };
      const step = { ...copy[stepKey] };
      const opts = [...step.options];
      
      if (!opts[optIndex]) {
        opts[optIndex] = { option_text: '', points: 0, next_step_key: 'END' };
      }
      
      opts[optIndex] = {
        ...opts[optIndex],
        [field]: value
      };
      
      step.options = opts;
      copy[stepKey] = step;
      return copy;
    });
  };

  const handleSaveScenario = async (e: React.FormEvent) => {
    e.preventDefault();
    if (isSaving) return;

    const cleanId = id.trim().toLowerCase().replace(/[^a-z0-9_]/g, '');
    if (!cleanId) return alert('ID do cenário é obrigatório (apenas letras, números e underline).');
    if (!title.trim()) return alert('Título do cenário é obrigatório.');
    if (!clientName.trim()) return alert('Nome do cliente é obrigatório.');

    setIsSaving(true);

    try {
      // 1. Save Scenario metadata
      const scenarioData = {
        id: cleanId,
        title: title.trim(),
        category_name: categoryName,
        nivel,
        client_name: clientName.trim(),
        client_avatar: clientAvatar.trim() || null
      };

      if (scenario) {
        // Update scenario
        const { error } = await supabase
          .from('scenarios')
          .update(scenarioData)
          .eq('id', scenario.id);
        if (error) throw error;
      } else {
        // Insert new scenario
        const { error } = await supabase
          .from('scenarios')
          .insert(scenarioData);
        if (error) throw error;
      }

      // 2. Synchronize steps and options
      const { error: deleteErr } = await supabase
        .from('chat_steps')
        .delete()
        .eq('scenario_id', cleanId);

      if (deleteErr) throw deleteErr;

      // Now insert new steps and options
      for (const [stepKey, stepData] of Object.entries(steps)) {
        // Insert Step
        const { data: insertedStep, error: stepInsertErr } = await supabase
          .from('chat_steps')
          .insert({
            scenario_id: cleanId,
            step_key: stepKey,
            client_message: stepData.client_message.trim() || null,
            is_system_action: stepData.is_system_action,
            system_message: stepData.system_message.trim() || null
          })
          .select('id')
          .single();

        if (stepInsertErr) throw stepInsertErr;

        // Insert Options
        if (stepData.options && stepData.options.length > 0) {
          const optionsPayload = stepData.options
            .filter(o => o.option_text.trim()) // only save options with text
            .map(o => ({
              step_id: insertedStep.id,
              option_text: o.option_text.trim(),
              points: Number(o.points) || 0,
              next_step_key: o.next_step_key
            }));

          if (optionsPayload.length > 0) {
            const { error: optsInsertErr } = await supabase
              .from('chat_options')
              .insert(optionsPayload);
            if (optsInsertErr) throw optsInsertErr;
          }
        }
      }

      alert('Cenário salvo com sucesso!');
      onSave();
      onClose();
    } catch (e: any) {
      console.error(e);
      alert('Erro ao salvar cenário: ' + (e.message || 'Verifique as chaves e dados.'));
    } finally {
      setIsSaving(false);
    }
  };

  // --- Tree Drawing Lines logic ---
  const updatePaths = useCallback(() => {
    const boardEl = boardContentRef.current;
    if (!boardEl) return;
    const boardRect = boardEl.getBoundingClientRect();

    const newPaths: any[] = [];

    // Find all elements with data-port-source
    const sourceEls = boardEl.querySelectorAll('[data-port-source]');
    sourceEls.forEach(srcEl => {
      const sourceKey = srcEl.getAttribute('data-port-source') || '';
      const targetKey = srcEl.getAttribute('data-port-target-key') || '';

      if (!targetKey) return;

      const targetEl = boardEl.querySelector(`[data-port-target="${targetKey}"]`);
      if (targetEl) {
        const srcRect = srcEl.getBoundingClientRect();
        const tgtRect = targetEl.getBoundingClientRect();

        // Calculate positions relative to the board content
        const startX = srcRect.right - boardRect.left;
        const startY = srcRect.top + srcRect.height / 2 - boardRect.top;

        const endX = tgtRect.left - boardRect.left;
        const endY = tgtRect.top + tgtRect.height / 2 - boardRect.top;

        // Draw horizontal cubic bezier curve
        const controlOffset = Math.max(30, Math.abs(endX - startX) * 0.35);
        const d = `M ${startX} ${startY} C ${startX + controlOffset} ${startY}, ${endX - controlOffset} ${endY}, ${endX} ${endY}`;

        const isCorrect = srcEl.getAttribute('data-is-correct') === 'true';

        newPaths.push({
          d,
          isCorrect,
          key: `${sourceKey}->${targetKey}`
        });
      }
    });

    setPaths(newPaths);
  }, []);

  useEffect(() => {
    if (isOpen && viewMode === 'tree') {
      const timer = setTimeout(() => {
        updatePaths();
      }, 150);

      window.addEventListener('resize', updatePaths);
      return () => {
        clearTimeout(timer);
        window.removeEventListener('resize', updatePaths);
      };
    }
  }, [isOpen, viewMode, steps, selectedNodeKey, updatePaths]);

  if (!isOpen) return null;

  // Sorting keys so 'start' is always first
  const sortedStepKeys = Object.keys(steps).sort((a, b) => {
    if (a === 'start') return -1;
    if (b === 'start') return 1;
    return a.localeCompare(b);
  });

  // Available nodes for routing selects
  const availableNodes = ['END', 'END_VISITA', ...Object.keys(steps)];

  // BFS depth calculation for columns levels mapping
  const computeColumns = () => {
    const levels: string[][] = [];
    const visited = new Set<string>();
    const queue: { key: string; level: number }[] = [{ key: 'start', level: 0 }];

    while (queue.length > 0) {
      const { key, level } = queue.shift()!;
      if (key === 'END' || key === 'END_VISITA') continue;

      if (visited.has(key)) continue;
      if (!steps[key]) continue;
      visited.add(key);

      if (!levels[level]) levels[level] = [];
      if (!levels[level].includes(key)) {
        levels[level].push(key);
      }

      const step = steps[key];
      step.options.forEach(opt => {
        const next = opt.next_step_key;
        if (next && next !== 'END' && next !== 'END_VISITA') {
          queue.push({ key: next, level: level + 1 });
        }
      });
    }

    // Add disconnected steps to level 1
    const disconnected: string[] = [];
    Object.keys(steps).forEach(key => {
      if (!visited.has(key)) {
        disconnected.push(key);
      }
    });

    if (disconnected.length > 0) {
      if (!levels[1]) levels[1] = [];
      disconnected.forEach(k => {
        if (!levels[1].includes(k)) levels[1].push(k);
      });
    }

    const activeLevels = levels.filter(lvl => lvl && lvl.length > 0);
    // Append terminal nodes as the final column
    activeLevels.push(['END', 'END_VISITA']);
    return activeLevels;
  };

  const treeColumns = computeColumns();

  // Selected node details helper
  const editingNode = steps[selectedNodeKey] || steps.start || {
    step_key: 'start',
    client_message: '',
    is_system_action: false,
    system_message: '',
    options: [
      { option_text: '', points: 1, next_step_key: 'END' },
      { option_text: '', points: 0, next_step_key: 'END' }
    ]
  };

  const editingOpt1 = editingNode.options[0] || { option_text: '', points: 1, next_step_key: 'END' };
  const editingOpt2 = editingNode.options[1] || { option_text: '', points: 0, next_step_key: 'END' };

  return (
    <div className="admin-modal-overlay">
      <div className="admin-modal-content large" style={{ display: 'flex', flexDirection: 'column', maxHeight: '95vh', width: '95%', maxWidth: '1280px', padding: '24px' }}>
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '15px', borderBottom: '1px solid #eee', paddingBottom: '12px' }}>
          <h2 style={{ margin: 0, fontSize: '1.15rem', fontWeight: 700 }}>
            {scenario ? `Editar Cenário: ${scenario.id}` : 'Novo Cenário de Atendimento'}
          </h2>
          
          <div style={{ display: 'flex', alignItems: 'center', gap: '15px' }}>
            <div style={{ display: 'flex', border: '1px solid #cbd5e1', borderRadius: '6px', overflow: 'hidden' }}>
              <button
                type="button"
                onClick={() => setViewMode('tree')}
                className={`toggle-btn ${viewMode === 'tree' ? 'active' : ''}`}
                style={{
                  padding: '6px 12px',
                  border: 'none',
                  background: viewMode === 'tree' ? 'var(--admin-sidebar-bg)' : '#fff',
                  color: viewMode === 'tree' ? '#fff' : 'var(--text-primary)',
                  cursor: 'pointer',
                  fontSize: '12px',
                  fontWeight: 600,
                  display: 'flex',
                  alignItems: 'center',
                  gap: '4px'
                }}
              >
                <Eye size={13} /> Árvore
              </button>
              <button
                type="button"
                onClick={() => setViewMode('list')}
                className={`toggle-btn ${viewMode === 'list' ? 'active' : ''}`}
                style={{
                  padding: '6px 12px',
                  border: 'none',
                  background: viewMode === 'list' ? 'var(--admin-sidebar-bg)' : '#fff',
                  color: viewMode === 'list' ? '#fff' : 'var(--text-primary)',
                  cursor: 'pointer',
                  fontSize: '12px',
                  fontWeight: 600,
                  display: 'flex',
                  alignItems: 'center',
                  gap: '4px'
                }}
              >
                <List size={13} /> Lista
              </button>
              <button
                type="button"
                onClick={() => setViewMode('chat')}
                className={`toggle-btn ${viewMode === 'chat' ? 'active' : ''}`}
                style={{
                  padding: '6px 12px',
                  border: 'none',
                  background: viewMode === 'chat' ? 'var(--admin-sidebar-bg)' : '#fff',
                  color: viewMode === 'chat' ? '#fff' : 'var(--text-primary)',
                  cursor: 'pointer',
                  fontSize: '12px',
                  fontWeight: 600,
                  display: 'flex',
                  alignItems: 'center',
                  gap: '4px'
                }}
              >
                <MessageSquare size={13} /> Conversa
              </button>
            </div>
            
            <button className="icon-btn" onClick={onClose} disabled={isSaving} style={{ color: 'var(--text-secondary)' }}>
              <X size={20} />
            </button>
          </div>
        </div>

        <form onSubmit={handleSaveScenario} style={{ display: 'flex', flexDirection: 'column', gap: '15px', flex: 1, overflow: 'hidden' }}>
          {/* Metadata Section */}
          <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(180px, 1fr))', gap: '12px', background: '#f8fafc', padding: '12px', borderRadius: '8px', border: '1px solid #e2e8f0', flexShrink: 0 }}>
            <div className="form-group" style={{ margin: 0 }}>
              <label style={{ fontSize: '11px', fontWeight: 600 }}>ID do Cenário (Único)</label>
              <input 
                type="text" 
                placeholder="ex: los_facil_1"
                value={id}
                onChange={(e) => setId(e.target.value)}
                disabled={!!scenario || isSaving}
                required
                style={{ padding: '6px 10px', fontSize: '13px' }}
              />
            </div>

            <div className="form-group" style={{ margin: 0 }}>
              <label style={{ fontSize: '11px', fontWeight: 600 }}>Título Descritivo</label>
              <input 
                type="text" 
                placeholder="ex: Sem sinal LOS vermelho"
                value={title}
                onChange={(e) => setTitle(e.target.value)}
                disabled={isSaving}
                required
                style={{ padding: '6px 10px', fontSize: '13px' }}
              />
            </div>

            <div className="form-group" style={{ margin: 0 }}>
              <label style={{ fontSize: '11px', fontWeight: 600 }}>Categoria</label>
              <select 
                value={categoryName}
                onChange={(e) => setCategoryName(e.target.value)}
                disabled={isSaving}
                required
                style={{ padding: '6px 10px', fontSize: '13px' }}
              >
                {categories.map((c, i) => (
                  <option key={i} value={c.name}>{c.name}</option>
                ))}
              </select>
            </div>

            <div className="form-group" style={{ margin: 0 }}>
              <label style={{ fontSize: '11px', fontWeight: 600 }}>Dificuldade</label>
              <select 
                value={nivel}
                onChange={(e) => setNivel(Number(e.target.value) as 1|2|3)}
                disabled={isSaving}
                style={{ padding: '6px 10px', fontSize: '13px' }}
              >
                <option value={1}>Fácil</option>
                <option value={2}>Médio</option>
                <option value={3}>Difícil</option>
              </select>
            </div>

            <div className="form-group" style={{ margin: 0 }}>
              <label style={{ fontSize: '11px', fontWeight: 600 }}>Nome do Cliente</label>
              <input 
                type="text" 
                placeholder="ex: Mariana Santos"
                value={clientName}
                onChange={(e) => setClientName(e.target.value)}
                disabled={isSaving}
                required
                style={{ padding: '6px 10px', fontSize: '13px' }}
              />
            </div>

            <div className="form-group" style={{ margin: 0 }}>
              <label style={{ fontSize: '11px', fontWeight: 600 }}>Avatar Cor ou URL</label>
              <input 
                type="text" 
                placeholder="ex: E53935 ou URL"
                value={clientAvatar}
                onChange={(e) => setClientAvatar(e.target.value)}
                disabled={isSaving}
                style={{ padding: '6px 10px', fontSize: '13px' }}
              />
            </div>
          </div>

          {/* Dialogue Nodes Section */}
          <div style={{ flex: 1, display: 'flex', flexDirection: 'column', overflow: 'hidden' }}>
            
            {viewMode === 'list' ? (
              // ==========================================
              // 1. CLASSIC LIST VIEW (with sorted keys)
              // ==========================================
              <div style={{ display: 'flex', flexDirection: 'column', gap: '15px', flex: 1, overflowY: 'auto' }}>
                <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', borderBottom: '1px solid #eee', paddingBottom: '8px', flexShrink: 0 }}>
                  <h3 style={{ fontSize: '14px', fontWeight: '700', margin: 0 }}>Árvore de Decisão (Nós do Chat)</h3>
                  <button 
                    type="button" 
                    onClick={handleAddStep} 
                    className="primary-btn small"
                    disabled={isSaving}
                  >
                    <Plus size={14} /> Novo Nó
                  </button>
                </div>

                <div style={{ display: 'flex', flexDirection: 'column', gap: '15px', paddingRight: '5px' }}>
                  {sortedStepKeys.map(stepKey => {
                    const step = steps[stepKey];
                    const opt1 = step.options[0] || { option_text: '', points: 1, next_step_key: 'END' };
                    const opt2 = step.options[1] || { option_text: '', points: 0, next_step_key: 'END' };

                    return (
                      <div key={stepKey} className="step-block" style={{ border: '1px solid #cbd5e1', borderRadius: '8px', padding: '15px', background: '#f8fafc' }}>
                        <div className="step-block-header" style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '10px' }}>
                          <span style={{ fontSize: '13px', fontWeight: '700', color: 'var(--text-primary)' }}>Nó ID: <code>{stepKey}</code></span>
                          
                          <div style={{ display: 'flex', alignItems: 'center', gap: '15px' }}>
                            <label style={{ fontSize: '12px', display: 'flex', alignItems: 'center', gap: '5px', cursor: 'pointer', margin: 0 }}>
                              <input 
                                type="checkbox"
                                checked={step.is_system_action}
                                onChange={(e) => handleUpdateStepField(stepKey, 'is_system_action', e.target.checked)}
                                disabled={isSaving}
                              />
                              Ação automática?
                            </label>
                            {stepKey !== 'start' && (
                              <button 
                                type="button" 
                                onClick={() => handleDeleteStep(stepKey)} 
                                className="danger-btn small"
                                style={{ padding: '4px' }}
                                disabled={isSaving}
                              >
                                <Trash size={12} />
                              </button>
                            )}
                          </div>
                        </div>

                        {!step.is_system_action ? (
                          <div style={{ display: 'flex', flexDirection: 'column', gap: '12px' }}>
                            <div className="form-group">
                              <label>Mensagem do Cliente (Aparece na tela de chat)</label>
                              <textarea 
                                rows={2} 
                                value={step.client_message}
                                onChange={(e) => handleUpdateStepField(stepKey, 'client_message', e.target.value)}
                                placeholder="Olá, preciso de ajuda com..."
                                disabled={isSaving}
                                required
                              />
                            </div>

                            <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '12px' }}>
                              {/* Option 1 */}
                              <div style={{ background: '#fff', padding: '12px', borderRadius: '8px', border: '1px solid #cbd5e1' }}>
                                <div style={{ fontWeight: '700', fontSize: '12px', marginBottom: '8px', color: '#1e293b' }}>Opção de Resposta 1</div>
                                <input 
                                  type="text" 
                                  placeholder="Texto exibido para o operador escolher"
                                  value={opt1.option_text}
                                  onChange={(e) => handleUpdateOptionField(stepKey, 0, 'option_text', e.target.value)}
                                  style={{ width: '100%', marginBottom: '10px' }}
                                  disabled={isSaving}
                                  required
                                />
                                <div className="form-row" style={{ display: 'flex', gap: '10px' }}>
                                  <div className="form-group" style={{ flex: 1, margin: 0 }}>
                                    <label style={{ fontSize: '10px' }}>Pontos (1: correto, 0: incorreto)</label>
                                    <input 
                                      type="number"
                                      min={0}
                                      max={1}
                                      value={opt1.points}
                                      onChange={(e) => handleUpdateOptionField(stepKey, 0, 'points', Number(e.target.value))}
                                      disabled={isSaving}
                                    />
                                  </div>
                                  <div className="form-group" style={{ flex: 1, margin: 0 }}>
                                    <label style={{ fontSize: '10px' }}>Próximo Nó</label>
                                    <select 
                                      value={opt1.next_step_key}
                                      onChange={(e) => handleUpdateOptionField(stepKey, 0, 'next_step_key', e.target.value)}
                                      disabled={isSaving}
                                    >
                                      {availableNodes.map((node, i) => (
                                        <option key={i} value={node}>
                                          {node === 'END' ? 'FIM (Sucesso)' : node === 'END_VISITA' ? 'FIM (Visita Técnica)' : node}
                                        </option>
                                      ))}
                                    </select>
                                  </div>
                                </div>
                              </div>

                              {/* Option 2 */}
                              <div style={{ background: '#fff', padding: '12px', borderRadius: '8px', border: '1px solid #cbd5e1' }}>
                                <div style={{ fontWeight: '700', fontSize: '12px', marginBottom: '8px', color: '#1e293b' }}>Opção de Resposta 2</div>
                                <input 
                                  type="text" 
                                  placeholder="Texto exibido para o operador escolher"
                                  value={opt2.option_text}
                                  onChange={(e) => handleUpdateOptionField(stepKey, 1, 'option_text', e.target.value)}
                                  style={{ width: '100%', marginBottom: '10px' }}
                                  disabled={isSaving}
                                  required
                                />
                                <div className="form-row" style={{ display: 'flex', gap: '10px' }}>
                                  <div className="form-group" style={{ flex: 1, margin: 0 }}>
                                    <label style={{ fontSize: '10px' }}>Pontos (1: correto, 0: incorreto)</label>
                                    <input 
                                      type="number"
                                      min={0}
                                      max={1}
                                      value={opt2.points}
                                      onChange={(e) => handleUpdateOptionField(stepKey, 1, 'points', Number(e.target.value))}
                                      disabled={isSaving}
                                    />
                                  </div>
                                  <div className="form-group" style={{ flex: 1, margin: 0 }}>
                                    <label style={{ fontSize: '10px' }}>Próximo Nó</label>
                                    <select 
                                      value={opt2.next_step_key}
                                      onChange={(e) => handleUpdateOptionField(stepKey, 1, 'next_step_key', e.target.value)}
                                      disabled={isSaving}
                                    >
                                      {availableNodes.map((node, i) => (
                                        <option key={i} value={node}>
                                          {node === 'END' ? 'FIM (Sucesso)' : node === 'END_VISITA' ? 'FIM (Visita Técnica)' : node}
                                        </option>
                                      ))}
                                    </select>
                                  </div>
                                </div>
                              </div>
                            </div>
                          </div>
                        ) : (
                          <div style={{ display: 'flex', flexDirection: 'column', gap: '12px' }}>
                            <div className="form-group">
                              <label>Mensagem de Sistema (Comando remoto simulado)</label>
                              <input 
                                type="text" 
                                placeholder="ex: Sistema: Reiniciando sinal do roteador..."
                                value={step.system_message}
                                onChange={(e) => handleUpdateStepField(stepKey, 'system_message', e.target.value)}
                                disabled={isSaving}
                                required
                              />
                            </div>

                            <div style={{ background: '#fff', padding: '12px', borderRadius: '8px', border: '1px solid #cbd5e1' }}>
                              <div style={{ fontWeight: '700', fontSize: '12px', marginBottom: '8px', color: '#1e293b' }}>Resposta do Cliente & Próximo Nó</div>
                              <div className="form-row" style={{ display: 'flex', gap: '10px' }}>
                                <div className="form-group" style={{ flex: 2, margin: 0 }}>
                                  <label style={{ fontSize: '10px' }}>Texto da resposta automática do cliente</label>
                                  <input 
                                    type="text" 
                                    placeholder="ex: Legal, a luz do roteador piscou!"
                                    value={opt1.option_text}
                                    onChange={(e) => handleUpdateOptionField(stepKey, 0, 'option_text', e.target.value)}
                                    disabled={isSaving}
                                    required
                                  />
                                </div>
                                <div className="form-group" style={{ flex: 1, margin: 0 }}>
                                  <label style={{ fontSize: '10px' }}>Próximo Nó</label>
                                  <select 
                                    value={opt1.next_step_key}
                                    onChange={(e) => handleUpdateOptionField(stepKey, 0, 'next_step_key', e.target.value)}
                                    disabled={isSaving}
                                  >
                                    {availableNodes.map((node, i) => (
                                      <option key={i} value={node}>
                                        {node === 'END' ? 'FIM (Sucesso)' : node === 'END_VISITA' ? 'FIM (Visita Técnica)' : node}
                                      </option>
                                    ))}
                                  </select>
                                </div>
                              </div>
                            </div>
                          </div>
                        )}
                      </div>
                    );
                  })}
                </div>
              </div>
            ) : viewMode === 'tree' ? (
              // ==========================================
              // 2. DYNAMIC DECISION TREE VIEW (Visual Board & Editor Split)
              // ==========================================
              <div style={{ display: 'flex', gap: '20px', flex: 1, overflow: 'hidden' }} className="tree-split-layout">
                {/* Left Board Canvas */}
                <div 
                  className="tree-board" 
                  ref={boardRef}
                  style={{
                    flex: 1,
                    overflow: 'auto',
                    backgroundColor: '#f1f5f9',
                    borderRadius: '8px',
                    border: '1px solid #cbd5e1',
                    position: 'relative',
                    minHeight: '400px'
                  }}
                >
                  <div style={{ position: 'absolute', top: '15px', left: '15px', zIndex: 10 }}>
                    <button 
                      type="button" 
                      onClick={handleAddStep} 
                      className="primary-btn small"
                      disabled={isSaving}
                      style={{ padding: '6px 12px', fontSize: '12px', boxShadow: '0 2px 4px rgba(0,0,0,0.1)' }}
                    >
                      <Plus size={14} /> Novo Nó
                    </button>
                  </div>

                  <div 
                    id="tree-board-content" 
                    ref={boardContentRef}
                    style={{
                      display: 'flex',
                      gap: '80px',
                      padding: '50px 40px',
                      width: 'max-content',
                      height: 'max-content',
                      minHeight: '100%',
                      position: 'relative',
                      alignItems: 'center'
                    }}
                  >
                    {/* SVG Connector Lines */}
                    <svg 
                      className="tree-svg-connections"
                      style={{
                        position: 'absolute',
                        top: 0,
                        left: 0,
                        width: '100%',
                        height: '100%',
                        pointerEvents: 'none',
                        zIndex: 1
                      }}
                    >
                      {paths.map(p => (
                        <path
                          key={p.key}
                          d={p.d}
                          fill="none"
                          stroke={p.isCorrect ? '#2ecc71' : '#94a3b8'}
                          strokeWidth={2}
                          markerEnd="url(#arrow)"
                        />
                      ))}
                      <defs>
                        <marker
                          id="arrow"
                          viewBox="0 0 10 10"
                          refX="6"
                          refY="5"
                          markerWidth="6"
                          markerHeight="6"
                          orient="auto-start-reverse"
                        >
                          <path d="M 0 0 L 10 5 L 0 10 z" fill="#94a3b8" />
                        </marker>
                      </defs>
                    </svg>

                    {/* Columns layout by depth levels */}
                    {treeColumns.map((levelKeys, colIdx) => (
                      <div 
                        key={colIdx} 
                        className="tree-column"
                        style={{
                          display: 'flex',
                          flexDirection: 'column',
                          gap: '24px',
                          zIndex: 2,
                          width: '260px'
                        }}
                      >
                        <div style={{ textAlign: 'center', fontSize: '11px', color: '#64748b', fontWeight: 600, textTransform: 'uppercase', marginBottom: '-8px' }}>
                          {colIdx === treeColumns.length - 1 ? 'Conclusões' : `Nível ${colIdx + 1}`}
                        </div>

                        {levelKeys.map(nodeKey => {
                          if (nodeKey === 'END') {
                            return (
                              <div 
                                key={nodeKey} 
                                className="tree-node-card terminal end"
                                data-port-target="END"
                                style={{
                                  background: '#f0fdf4',
                                  border: '2px dashed #2ecc71',
                                  borderRadius: '8px',
                                  padding: '12px 16px',
                                  textAlign: 'center',
                                  color: '#15803d',
                                  boxShadow: '0 2px 4px rgba(0,0,0,0.02)'
                                }}
                              >
                                <div style={{ fontWeight: '700', fontSize: '12.5px' }}>FIM (Sucesso)</div>
                                <span style={{ fontSize: '10px', opacity: 0.8 }}>Conclusão normal</span>
                              </div>
                            );
                          }

                          if (nodeKey === 'END_VISITA') {
                            return (
                              <div 
                                key={nodeKey} 
                                className="tree-node-card terminal end-visita"
                                data-port-target="END_VISITA"
                                style={{
                                  background: '#fffbeb',
                                  border: '2px dashed #f39c12',
                                  borderRadius: '8px',
                                  padding: '12px 16px',
                                  textAlign: 'center',
                                  color: '#b45309',
                                  boxShadow: '0 2px 4px rgba(0,0,0,0.02)'
                                }}
                              >
                                <div style={{ fontWeight: '700', fontSize: '12.5px' }}>FIM (Visita)</div>
                                <span style={{ fontSize: '10px', opacity: 0.8 }}>Taxa e agendamento</span>
                              </div>
                            );
                          }

                          const step = steps[nodeKey];
                          if (!step) return null;
                          const isSelected = selectedNodeKey === nodeKey;

                          return (
                            <div 
                              key={nodeKey} 
                              onClick={() => setSelectedNodeKey(nodeKey)}
                              className={`tree-node-card ${isSelected ? 'selected' : ''}`}
                              data-port-target={nodeKey}
                              id={`node-card-${nodeKey}`}
                              style={{
                                background: 'white',
                                border: isSelected ? '2px solid var(--brand-red)' : '2px solid #cbd5e1',
                                borderRadius: '8px',
                                padding: '14px',
                                cursor: 'pointer',
                                transition: 'all 0.2s ease',
                                boxShadow: isSelected 
                                  ? '0 0 0 3px rgba(209, 11, 23, 0.15), 0 4px 6px -1px rgba(0,0,0,0.05)'
                                  : '0 4px 6px -1px rgba(0,0,0,0.05)'
                              }}
                            >
                              <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '8px' }}>
                                <span style={{ fontSize: '11px', fontWeight: '700', color: isSelected ? 'var(--brand-red)' : '#64748b' }}>
                                  ID: <code>{nodeKey}</code>
                                </span>
                                {step.is_system_action && (
                                  <span style={{ fontSize: '8.5px', backgroundColor: '#e2e8f0', color: '#475569', padding: '1px 4px', borderRadius: '4px', fontWeight: '700' }}>
                                    AUTO
                                  </span>
                                )}
                              </div>

                              <div style={{ fontSize: '12px', color: '#1e293b', whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis', marginBottom: '10px', fontWeight: 500 }}>
                                {step.is_system_action ? (step.system_message || '(Sem instrução)') : (step.client_message || '(Mensagem vazia)')}
                              </div>

                              {/* Connections Ports */}
                              <div style={{ display: 'flex', flexDirection: 'column', gap: '6px', fontSize: '10.5px', borderTop: '1px solid #f1f5f9', paddingTop: '8px' }}>
                                {step.options.map((opt, oIdx) => (
                                  <div 
                                    key={oIdx}
                                    data-port-source={`${nodeKey}-${oIdx}`}
                                    data-port-target-key={opt.next_step_key}
                                    data-is-correct={opt.points > 0 ? 'true' : 'false'}
                                    style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', color: '#64748b' }}
                                  >
                                    <span style={{ whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis', maxWidth: '140px' }}>
                                      {oIdx + 1}. {opt.option_text || '(vazio)'}
                                    </span>
                                    <span style={{ fontSize: '9px', backgroundColor: '#f1f5f9', padding: '1px 3px', borderRadius: '3px', fontWeight: 600, color: '#475569', border: '1px solid #e2e8f0', marginLeft: '6px' }}>
                                      ➔ {opt.next_step_key === 'END' ? 'FIM' : opt.next_step_key === 'END_VISITA' ? 'VISITA' : opt.next_step_key}
                                    </span>
                                  </div>
                                ))}
                              </div>
                            </div>
                          );
                        })}
                      </div>
                    ))}
                  </div>
                </div>

                {/* Right Form Editor Panel */}
                <div 
                  className="tree-editor-panel"
                  style={{
                    width: '380px',
                    flexShrink: 0,
                    borderLeft: '1px solid #e2e8f0',
                    paddingLeft: '20px',
                    display: 'flex',
                    flexDirection: 'column',
                    overflowY: 'auto',
                    height: '100%'
                  }}
                >
                  <div style={{ borderBottom: '1px solid #e2e8f0', paddingBottom: '10px', marginBottom: '15px' }}>
                    <h3 style={{ fontSize: '14px', fontWeight: '700', margin: 0, display: 'flex', alignItems: 'center', gap: '6px' }}>
                      Editar Nó: <span style={{ color: 'var(--brand-red)', fontFamily: 'monospace' }}>{selectedNodeKey}</span>
                    </h3>
                  </div>

                  <div style={{ display: 'flex', flexDirection: 'column', gap: '15px', flex: 1 }}>
                    <div style={{ display: 'flex', alignItems: 'center', gap: '10px' }}>
                      <label style={{ fontSize: '13px', display: 'flex', alignItems: 'center', gap: '6px', cursor: 'pointer', margin: 0, fontWeight: 600 }}>
                        <input 
                          type="checkbox"
                          checked={editingNode.is_system_action}
                          onChange={(e) => handleUpdateStepField(selectedNodeKey, 'is_system_action', e.target.checked)}
                          disabled={isSaving}
                        />
                        Ação automática do sistema?
                      </label>
                    </div>

                    {!editingNode.is_system_action ? (
                      // Regular node inputs
                      <div style={{ display: 'flex', flexDirection: 'column', gap: '15px' }}>
                        <div className="form-group" style={{ margin: 0 }}>
                          <label style={{ fontSize: '11px', fontWeight: 600 }}>Mensagem do Cliente (Exibido no Chat)</label>
                          <textarea 
                            rows={3} 
                            value={editingNode.client_message}
                            onChange={(e) => handleUpdateStepField(selectedNodeKey, 'client_message', e.target.value)}
                            placeholder="Olá, preciso de ajuda com..."
                            disabled={isSaving}
                            required
                          />
                        </div>

                        {/* Option 1 */}
                        <div style={{ background: '#f8fafc', padding: '14px', borderRadius: '8px', border: '1px solid #e2e8f0' }}>
                          <div style={{ fontWeight: '700', fontSize: '11.5px', marginBottom: '8px', color: '#1e293b' }}>Opção de Resposta 1</div>
                          <input 
                            type="text" 
                            placeholder="Texto exibido para o operador escolher"
                            value={editingOpt1.option_text}
                            onChange={(e) => handleUpdateOptionField(selectedNodeKey, 0, 'option_text', e.target.value)}
                            style={{ width: '100%', marginBottom: '10px', padding: '6px 10px', fontSize: '13px' }}
                            disabled={isSaving}
                            required
                          />
                          <div style={{ display: 'flex', gap: '10px' }}>
                            <div className="form-group" style={{ flex: 1, margin: 0 }}>
                              <label style={{ fontSize: '10px', fontWeight: 600 }}>Pontos (0 ou 1)</label>
                              <input 
                                type="number"
                                min={0}
                                max={1}
                                value={editingOpt1.points}
                                onChange={(e) => handleUpdateOptionField(selectedNodeKey, 0, 'points', Number(e.target.value))}
                                disabled={isSaving}
                                style={{ padding: '6px 10px', fontSize: '13px' }}
                              />
                            </div>
                            <div className="form-group" style={{ flex: 1, margin: 0 }}>
                              <label style={{ fontSize: '10px', fontWeight: 600 }}>Próximo Nó</label>
                              <select 
                                value={editingOpt1.next_step_key}
                                onChange={(e) => handleUpdateOptionField(selectedNodeKey, 0, 'next_step_key', e.target.value)}
                                disabled={isSaving}
                                style={{ padding: '6px 10px', fontSize: '13px' }}
                              >
                                {availableNodes.map((node, i) => (
                                  <option key={i} value={node}>
                                    {node === 'END' ? 'FIM (Sucesso)' : node === 'END_VISITA' ? 'FIM (Visita)' : node}
                                  </option>
                                ))}
                              </select>
                            </div>
                          </div>
                        </div>

                        {/* Option 2 */}
                        <div style={{ background: '#f8fafc', padding: '14px', borderRadius: '8px', border: '1px solid #e2e8f0' }}>
                          <div style={{ fontWeight: '700', fontSize: '11.5px', marginBottom: '8px', color: '#1e293b' }}>Opção de Resposta 2</div>
                          <input 
                            type="text" 
                            placeholder="Texto exibido para o operador escolher"
                            value={editingOpt2.option_text}
                            onChange={(e) => handleUpdateOptionField(selectedNodeKey, 1, 'option_text', e.target.value)}
                            style={{ width: '100%', marginBottom: '10px', padding: '6px 10px', fontSize: '13px' }}
                            disabled={isSaving}
                            required
                          />
                          <div style={{ display: 'flex', gap: '10px' }}>
                            <div className="form-group" style={{ flex: 1, margin: 0 }}>
                              <label style={{ fontSize: '10px', fontWeight: 600 }}>Pontos (0 ou 1)</label>
                              <input 
                                type="number"
                                min={0}
                                max={1}
                                value={editingOpt2.points}
                                onChange={(e) => handleUpdateOptionField(selectedNodeKey, 1, 'points', Number(e.target.value))}
                                disabled={isSaving}
                                style={{ padding: '6px 10px', fontSize: '13px' }}
                              />
                            </div>
                            <div className="form-group" style={{ flex: 1, margin: 0 }}>
                              <label style={{ fontSize: '10px', fontWeight: 600 }}>Próximo Nó</label>
                              <select 
                                value={editingOpt2.next_step_key}
                                onChange={(e) => handleUpdateOptionField(selectedNodeKey, 1, 'next_step_key', e.target.value)}
                                disabled={isSaving}
                                style={{ padding: '6px 10px', fontSize: '13px' }}
                              >
                                {availableNodes.map((node, i) => (
                                  <option key={i} value={node}>
                                    {node === 'END' ? 'FIM (Sucesso)' : node === 'END_VISITA' ? 'FIM (Visita)' : node}
                                  </option>
                                ))}
                              </select>
                            </div>
                          </div>
                        </div>
                      </div>
                    ) : (
                      // System action inputs
                      <div style={{ display: 'flex', flexDirection: 'column', gap: '15px' }}>
                        <div className="form-group" style={{ margin: 0 }}>
                          <label style={{ fontSize: '11px', fontWeight: 600 }}>Mensagem de Sistema (Ação do Operador)</label>
                          <input 
                            type="text" 
                            placeholder="ex: Sistema: Reiniciando sinal do roteador..."
                            value={editingNode.system_message}
                            onChange={(e) => handleUpdateStepField(selectedNodeKey, 'system_message', e.target.value)}
                            disabled={isSaving}
                            required
                            style={{ padding: '6px 10px', fontSize: '13px' }}
                          />
                        </div>

                        <div style={{ background: '#f8fafc', padding: '14px', borderRadius: '8px', border: '1px solid #e2e8f0' }}>
                          <div style={{ fontWeight: '700', fontSize: '11.5px', marginBottom: '8px', color: '#1e293b' }}>Resposta Automática do Cliente</div>
                          <input 
                            type="text" 
                            placeholder="ex: Legal, a luz do roteador piscou!"
                            value={editingOpt1.option_text}
                            onChange={(e) => handleUpdateOptionField(selectedNodeKey, 0, 'option_text', e.target.value)}
                            disabled={isSaving}
                            required
                            style={{ width: '100%', marginBottom: '10px', padding: '6px 10px', fontSize: '13px' }}
                          />
                          <div className="form-group" style={{ margin: 0 }}>
                            <label style={{ fontSize: '10px', fontWeight: 600 }}>Próximo Nó</label>
                            <select 
                              value={editingOpt1.next_step_key}
                              onChange={(e) => handleUpdateOptionField(selectedNodeKey, 0, 'next_step_key', e.target.value)}
                              disabled={isSaving}
                              style={{ padding: '6px 10px', fontSize: '13px' }}
                            >
                              {availableNodes.map((node, i) => (
                                <option key={i} value={node}>
                                  {node === 'END' ? 'FIM (Sucesso)' : node === 'END_VISITA' ? 'FIM (Visita)' : node}
                                </option>
                              ))}
                            </select>
                          </div>
                        </div>
                      </div>
                    )}
                  </div>

                  {/* Danger delete button */}
                  {selectedNodeKey !== 'start' && (
                    <div style={{ marginTop: 'auto', borderTop: '1px solid #e2e8f0', paddingTop: '15px' }}>
                      <button 
                        type="button" 
                        onClick={() => handleDeleteStep(selectedNodeKey)} 
                        className="danger-btn"
                        style={{ width: '100%', padding: '10px', display: 'flex', alignItems: 'center', justifyContent: 'center', gap: '8px' }}
                        disabled={isSaving}
                      >
                        <Trash size={14} /> Excluir Nó de Diálogo
                      </button>
                    </div>
                  )}
                </div>
              </div>
            ) : (
              // ==========================================
              // 3. CHAT MODE VIEW (linear Whatsapp style)
              // ==========================================
              <div style={{ display: 'flex', flexDirection: 'column', gap: '15px', flex: 1, overflowY: 'auto', background: '#efeae2', borderRadius: '8px', padding: '20px', border: '1px solid #cbd5e1' }}>
                <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', borderBottom: '1px solid rgba(0,0,0,0.1)', paddingBottom: '10px', flexShrink: 0 }} onClick={(e) => e.stopPropagation()}>
                  <h3 style={{ fontSize: '14px', fontWeight: '700', margin: 0, color: 'var(--text-primary)' }}>Fluxo de Conversa</h3>
                  <button 
                    type="button" 
                    onClick={handleAddStep} 
                    className="primary-btn small"
                    disabled={isSaving}
                  >
                    <Plus size={14} /> Novo Nó
                  </button>
                </div>
                
                <div style={{ display: 'flex', flexDirection: 'column', gap: '10px', flex: 1 }}>
                  {renderChatNode('start')}
                  
                  {/* Disconnected nodes */}
                  {Object.keys(steps).some(k => k !== 'start' && !JSON.stringify(steps).includes(`"next_step_key":"${k}"`)) && (
                    <div style={{ borderTop: '2px dashed #cbd5e1', marginTop: '30px', paddingTop: '15px' }}>
                      <div style={{ fontSize: '12px', fontWeight: 700, color: '#64748b', marginBottom: '10px' }}>Nós Desconectados:</div>
                      {Object.keys(steps).filter(k => k !== 'start' && !JSON.stringify(steps).includes(`"next_step_key":"${k}"`)).map(k => (
                        <div key={k} style={{ marginBottom: '15px', border: '1px solid #cbd5e1', borderRadius: '8px', padding: '10px', background: '#fff' }}>
                          {renderChatNode(k)}
                        </div>
                      ))}
                    </div>
                  )}
                </div>
              </div>
            )}

          </div>

          {/* Form Actions */}
          <div className="modal-buttons" style={{ borderTop: '1px solid #eee', paddingTop: '15px', marginTop: '5px', flexShrink: 0 }}>
            <button 
              type="button" 
              className="secondary-btn" 
              onClick={onClose}
              disabled={isSaving}
            >
              Cancelar
            </button>
            <button 
              type="submit" 
              className="primary-btn"
              disabled={isSaving}
            >
              {isSaving ? 'Salvando...' : 'Salvar Cenário'}
            </button>
          </div>
        </form>
      </div>
    </div>
  );
};
