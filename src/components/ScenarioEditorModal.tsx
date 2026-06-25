import React, { useState, useEffect } from 'react';
import { X, Plus, Trash } from 'lucide-react';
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
}

export const ScenarioEditorModal: React.FC<ScenarioEditorModalProps> = ({
  isOpen,
  onClose,
  scenario,
  categories,
  onSave,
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
      }
    }
  }, [isOpen, scenario, categories]);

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
    } catch (e) {
      console.error(e);
      alert('Erro ao carregar os passos do cenário.');
    }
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
  };

  const handleDeleteStep = (key: string) => {
    if (key === 'start') return;
    if (window.confirm(`Tem certeza que deseja excluir o passo "${key}"?`)) {
      setSteps(prev => {
        const copy = { ...prev };
        delete copy[key];
        return copy;
      });
    }
  };

  const handleUpdateStepField = (key: string, field: keyof ChatStepInput, value: any) => {
    setSteps(prev => {
      const copy = { ...prev };
      copy[key] = {
        ...copy[key],
        [field]: value
      };
      
      // If toggled is_system_action to true, adjust options to match random options size (usually 2 or more)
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
      // To prevent orphaned steps, we can delete the existing steps and options and re-insert them,
      // or do upserts. Since it's a dialog tree of a few steps, deleting and re-inserting is very robust!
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

  if (!isOpen) return null;

  // Available nodes for routing selects
  const availableNodes = ['END', 'END_VISITA', ...Object.keys(steps)];

  return (
    <div className="admin-modal-overlay">
      <div className="admin-modal-content large">
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '20px', borderBottom: '1px solid #eee', paddingBottom: '10px' }}>
          <h2 style={{ margin: 0, fontSize: '1.25rem' }}>
            {scenario ? `Editar Cenário: ${scenario.id}` : 'Novo Cenário de Atendimento'}
          </h2>
          <button className="icon-btn" onClick={onClose} disabled={isSaving}>
            <X size={20} />
          </button>
        </div>

        <form onSubmit={handleSaveScenario} style={{ display: 'flex', flexDirection: 'column', gap: '15px' }}>
          {/* Metadata Section */}
          <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(200px, 1fr))', gap: '15px', background: '#f8fafc', padding: '15px', borderRadius: '8px' }}>
            <div className="form-group">
              <label>ID do Cenário (Único)</label>
              <input 
                type="text" 
                placeholder="ex: los_facil_1"
                value={id}
                onChange={(e) => setId(e.target.value)}
                disabled={!!scenario || isSaving}
                required
              />
            </div>

            <div className="form-group">
              <label>Título Descritivo</label>
              <input 
                type="text" 
                placeholder="ex: Cliente irritado sem sinal"
                value={title}
                onChange={(e) => setTitle(e.target.value)}
                disabled={isSaving}
                required
              />
            </div>

            <div className="form-group">
              <label>Categoria</label>
              <select 
                value={categoryName}
                onChange={(e) => setCategoryName(e.target.value)}
                disabled={isSaving}
                required
              >
                {categories.map((c, i) => (
                  <option key={i} value={c.name}>{c.name}</option>
                ))}
              </select>
            </div>

            <div className="form-group">
              <label>Dificuldade</label>
              <select 
                value={nivel}
                onChange={(e) => setNivel(Number(e.target.value) as 1|2|3)}
                disabled={isSaving}
              >
                <option value={1}>Fácil</option>
                <option value={2}>Médio</option>
                <option value={3}>Difícil</option>
              </select>
            </div>

            <div className="form-group">
              <label>Nome do Cliente Fictício</label>
              <input 
                type="text" 
                placeholder="ex: Nome do Cliente"
                value={clientName}
                onChange={(e) => setClientName(e.target.value)}
                disabled={isSaving}
                required
              />
            </div>

            <div className="form-group">
              <label>Cor de Avatar (Hex sem #) ou URL</label>
              <input 
                type="text" 
                placeholder="ex: E53935 ou URL completa"
                value={clientAvatar}
                onChange={(e) => setClientAvatar(e.target.value)}
                disabled={isSaving}
              />
            </div>
          </div>

          {/* Dialogue Nodes Header */}
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginTop: '10px', borderBottom: '1px solid #eee', paddingBottom: '8px' }}>
            <h3 style={{ fontSize: '15px', fontWeight: '700' }}>Árvore de Decisão (Nós do Chat)</h3>
            <button 
              type="button" 
              onClick={handleAddStep} 
              className="primary-btn small"
              disabled={isSaving}
            >
              <Plus size={14} /> Novo Nó
            </button>
          </div>

          {/* Dialogue Nodes List */}
          <div style={{ display: 'flex', flexDirection: 'column', gap: '15px', maxHeight: '45vh', overflowY: 'auto', paddingRight: '5px' }}>
            {Object.keys(steps).map(stepKey => {
              const step = steps[stepKey];
              const opt1 = step.options[0] || { option_text: '', points: 1, next_step_key: 'END' };
              const opt2 = step.options[1] || { option_text: '', points: 0, next_step_key: 'END' };

              return (
                <div key={stepKey} className="step-block">
                  <div className="step-block-header">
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
                    // Regular dialogue node (Client talks, Operator chooses response)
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

                      {/* Option 1 */}
                      <div style={{ background: '#fff', padding: '15px', borderRadius: '8px', border: '1px solid #e2e8f0' }}>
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
                        <div className="form-row">
                          <div className="form-group">
                            <label>Pontos (1 se correto, 0 se incorreto)</label>
                            <input 
                              type="number"
                              min={0}
                              max={1}
                              value={opt1.points}
                              onChange={(e) => handleUpdateOptionField(stepKey, 0, 'points', Number(e.target.value))}
                              disabled={isSaving}
                            />
                          </div>
                          <div className="form-group">
                            <label>Próximo Nó</label>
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
                      <div style={{ background: '#fff', padding: '15px', borderRadius: '8px', border: '1px solid #e2e8f0' }}>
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
                        <div className="form-row">
                          <div className="form-group">
                            <label>Pontos (1 se correto, 0 se incorreto)</label>
                            <input 
                              type="number"
                              min={0}
                              max={1}
                              value={opt2.points}
                              onChange={(e) => handleUpdateOptionField(stepKey, 1, 'points', Number(e.target.value))}
                              disabled={isSaving}
                            />
                          </div>
                          <div className="form-group">
                            <label>Próximo Nó</label>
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
                  ) : (
                    // System simulated action node
                    <div style={{ display: 'flex', flexDirection: 'column', gap: '12px' }}>
                      <div className="form-group">
                        <label>Mensagem de Sistema (Simula o operador enviando comando remoto)</label>
                        <input 
                          type="text" 
                          placeholder="ex: Sistema: Reiniciando sinal do roteador..."
                          value={step.system_message}
                          onChange={(e) => handleUpdateStepField(stepKey, 'system_message', e.target.value)}
                          disabled={isSaving}
                          required
                        />
                      </div>

                      <div style={{ background: '#fff', padding: '15px', borderRadius: '8px', border: '1px solid #e2e8f0' }}>
                        <div style={{ fontWeight: '700', fontSize: '12px', marginBottom: '8px', color: '#1e293b' }}>Resposta do Cliente & Próximo Nó</div>
                        <div className="form-row">
                          <div className="form-group" style={{ flex: 2 }}>
                            <label>Texto da resposta automática do cliente</label>
                            <input 
                              type="text" 
                              placeholder="ex: Legal, a luz do roteador piscou!"
                              value={opt1.option_text}
                              onChange={(e) => handleUpdateOptionField(stepKey, 0, 'option_text', e.target.value)}
                              disabled={isSaving}
                              required
                            />
                          </div>
                          <div className="form-group" style={{ flex: 1 }}>
                            <label>Próximo Nó</label>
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

          {/* Form Actions */}
          <div className="modal-buttons" style={{ borderTop: '1px solid #eee', paddingTop: '15px', marginTop: '10px' }}>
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
