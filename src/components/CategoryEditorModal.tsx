import React, { useState, useEffect } from 'react';
import { X, Trash2, Plus } from 'lucide-react';
import { supabase } from '../lib/supabase';
import type { Category } from '../types';

interface CategoryEditorModalProps {
  isOpen: boolean;
  onClose: () => void;
  category: Category | null; // null if creating new
  onSave: () => void;
}

export const CategoryEditorModal: React.FC<CategoryEditorModalProps> = ({
  isOpen,
  onClose,
  category,
  onSave,
}) => {
  const [name, setName] = useState('');
  const [practices, setPractices] = useState<string[]>(['']);
  const [steps, setSteps] = useState<string[]>(['']);
  const [suggestions, setSuggestions] = useState<string[]>(['']);
  const [isSaving, setIsSaving] = useState(false);

  useEffect(() => {
    if (isOpen) {
      if (category) {
        setName(category.name);
        setPractices(category.practices.length > 0 ? category.practices : ['']);
        setSteps(category.steps.length > 0 ? category.steps : ['']);
        setSuggestions(category.suggestions.length > 0 ? category.suggestions : ['']);
      } else {
        setName('');
        setPractices(['']);
        setSteps(['']);
        setSuggestions(['']);
      }
    }
  }, [isOpen, category]);

  const handleSave = async (e: React.FormEvent) => {
    e.preventDefault();
    const cleanName = name.trim();
    if (!cleanName) return alert('Nome da categoria é obrigatório.');

    const cleanPractices = practices.map(v => v.trim()).filter(Boolean);
    const cleanSteps = steps.map(v => v.trim()).filter(Boolean);
    const cleanSuggestions = suggestions.map(v => v.trim()).filter(Boolean);

    setIsSaving(true);
    try {
      const payload = {
        name: cleanName,
        practices: cleanPractices,
        steps: cleanSteps,
        suggestions: cleanSuggestions
      };

      if (category) {
        // Edit Category
        const { error } = await supabase
          .from('categories')
          .update(payload)
          .eq('id', category.id);
        if (error) throw error;
      } else {
        // Create Category
        const { error } = await supabase
          .from('categories')
          .insert(payload);
        if (error) throw error;
      }

      onSave();
      onClose();
    } catch (err: any) {
      console.error(err);
      alert('Erro ao salvar categoria: ' + (err.message || 'Erro inesperado.'));
    } finally {
      setIsSaving(false);
    }
  };

  if (!isOpen) return null;

  return (
    <div className="admin-modal-overlay" style={{ zIndex: 1100 }}>
      <div className="admin-modal-content" style={{ maxWidth: '600px', width: '90%', display: 'flex', flexDirection: 'column', maxHeight: '90vh' }}>
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '15px', borderBottom: '1px solid #eee', paddingBottom: '10px', flexShrink: 0 }}>
          <h2 style={{ margin: 0, fontSize: '18px', fontWeight: 700 }}>
            {category ? 'Editar Categoria' : 'Nova Categoria'}
          </h2>
          <button className="icon-btn" onClick={onClose} disabled={isSaving}>
            <X size={18} />
          </button>
        </div>

        <form onSubmit={handleSave} style={{ display: 'flex', flexDirection: 'column', gap: '15px', overflowY: 'auto', flex: 1, paddingRight: '5px' }}>
          <div className="form-group">
            <label style={{ fontSize: '12px', fontWeight: 600, marginBottom: '5px', display: 'block' }}>Nome da Categoria</label>
            <input 
              type="text"
              placeholder="ex: Câmeras / CFTV"
              value={name}
              onChange={(e) => setName(e.target.value)}
              required
              disabled={isSaving}
              style={{ width: '100%', padding: '8px 12px', borderRadius: '6px', border: '1px solid #cbd5e1' }}
            />
          </div>

          {/* Practices */}
          <div className="form-group">
            <label style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', fontSize: '12px', fontWeight: 600, marginBottom: '5px' }}>
              <span>Boas Práticas</span>
              <button 
                type="button" 
                onClick={() => setPractices([...practices, ''])}
                className="secondary-btn small"
                style={{ padding: '2px 8px', fontSize: '11px', display: 'flex', alignItems: 'center', gap: '2px' }}
                disabled={isSaving}
              >
                <Plus size={11} /> Add
              </button>
            </label>
            <div style={{ display: 'flex', flexDirection: 'column', gap: '8px', maxHeight: '15vh', overflowY: 'auto', padding: '2px' }}>
              {practices.map((val, idx) => (
                <div key={idx} style={{ display: 'flex', gap: '6px' }}>
                  <input 
                    type="text" 
                    placeholder="Digite instrução..."
                    value={val}
                    onChange={(e) => {
                      const copy = [...practices];
                      copy[idx] = e.target.value;
                      setPractices(copy);
                    }}
                    style={{ flex: 1, padding: '6px 10px', borderRadius: '4px', border: '1px solid #cbd5e1' }}
                    disabled={isSaving}
                  />
                  {practices.length > 1 && (
                    <button 
                      type="button" 
                      onClick={() => setPractices(practices.filter((_, i) => i !== idx))}
                      className="danger-btn small"
                      style={{ padding: '6px' }}
                      disabled={isSaving}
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
            <label style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', fontSize: '12px', fontWeight: 600, marginBottom: '5px' }}>
              <span>Passos Recomendados</span>
              <button 
                type="button" 
                onClick={() => setSteps([...steps, ''])}
                className="secondary-btn small"
                style={{ padding: '2px 8px', fontSize: '11px', display: 'flex', alignItems: 'center', gap: '2px' }}
                disabled={isSaving}
              >
                <Plus size={11} /> Add
              </button>
            </label>
            <div style={{ display: 'flex', flexDirection: 'column', gap: '8px', maxHeight: '15vh', overflowY: 'auto', padding: '2px' }}>
              {steps.map((val, idx) => (
                <div key={idx} style={{ display: 'flex', gap: '6px' }}>
                  <input 
                    type="text" 
                    placeholder="Digite passo..."
                    value={val}
                    onChange={(e) => {
                      const copy = [...steps];
                      copy[idx] = e.target.value;
                      setSteps(copy);
                    }}
                    style={{ flex: 1, padding: '6px 10px', borderRadius: '4px', border: '1px solid #cbd5e1' }}
                    disabled={isSaving}
                  />
                  {steps.length > 1 && (
                    <button 
                      type="button" 
                      onClick={() => setSteps(steps.filter((_, i) => i !== idx))}
                      className="danger-btn small"
                      style={{ padding: '6px' }}
                      disabled={isSaving}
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
            <label style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', fontSize: '12px', fontWeight: 600, marginBottom: '5px' }}>
              <span>Sugestões de Solução</span>
              <button 
                type="button" 
                onClick={() => setSuggestions([...suggestions, ''])}
                className="secondary-btn small"
                style={{ padding: '2px 8px', fontSize: '11px', display: 'flex', alignItems: 'center', gap: '2px' }}
                disabled={isSaving}
              >
                <Plus size={11} /> Add
              </button>
            </label>
            <div style={{ display: 'flex', flexDirection: 'column', gap: '8px', maxHeight: '15vh', overflowY: 'auto', padding: '2px' }}>
              {suggestions.map((val, idx) => (
                <div key={idx} style={{ display: 'flex', gap: '6px' }}>
                  <input 
                    type="text" 
                    placeholder="Digite sugestão..."
                    value={val}
                    onChange={(e) => {
                      const copy = [...suggestions];
                      copy[idx] = e.target.value;
                      setSuggestions(copy);
                    }}
                    style={{ flex: 1, padding: '6px 10px', borderRadius: '4px', border: '1px solid #cbd5e1' }}
                    disabled={isSaving}
                  />
                  {suggestions.length > 1 && (
                    <button 
                      type="button" 
                      onClick={() => setSuggestions(suggestions.filter((_, i) => i !== idx))}
                      className="danger-btn small"
                      style={{ padding: '6px' }}
                      disabled={isSaving}
                    >
                      <Trash2 size={12} />
                    </button>
                  )}
                </div>
              ))}
            </div>
          </div>

          <div className="modal-buttons" style={{ borderTop: '1px solid #eee', paddingTop: '15px', marginTop: '10px', flexShrink: 0 }}>
            <button type="button" className="secondary-btn" onClick={onClose} disabled={isSaving}>
              Cancelar
            </button>
            <button type="submit" className="primary-btn" disabled={isSaving}>
              {isSaving ? 'Salvando...' : 'Salvar Categoria'}
            </button>
          </div>
        </form>
      </div>
    </div>
  );
};
