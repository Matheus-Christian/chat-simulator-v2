import React from 'react';
import { X, CheckCircle, ListOrdered, Lightbulb } from 'lucide-react';

interface GuidancePopupProps {
  isOpen: boolean;
  onClose: () => void;
  categoryName: string;
  practices: string[];
  steps: string[];
  suggestions: string[];
}

export const GuidancePopup: React.FC<GuidancePopupProps> = ({
  isOpen,
  onClose,
  categoryName,
  practices,
  steps,
  suggestions,
}) => {
  return (
    <aside className={`guidance-popup ${isOpen ? 'open' : ''}`}>
      <div className="guidance-header">
        <h3 style={{ fontWeight: '700' }}>Orientações - <span id="guidance-category-name" style={{ color: 'var(--brand-red)' }}>{categoryName}</span></h3>
        <button className="icon-btn small-btn" onClick={onClose}>
          <X size={16} />
        </button>
      </div>
      <div className="guidance-content">
        <div className="guidance-section">
          <h4>
            <CheckCircle size={15} /> Boas Práticas
          </h4>
          <ul>
            {practices.length > 0 ? (
              practices.map((p, idx) => <li key={idx}>{p}</li>)
            ) : (
              <li>Demonstre empatia e proatividade.</li>
            )}
          </ul>
        </div>
        <div className="guidance-section">
          <h4>
            <ListOrdered size={15} /> Passos Recomendados
          </h4>
          <ul>
            {steps.length > 0 ? (
              steps.map((s, idx) => <li key={idx}>{s}</li>)
            ) : (
              <li>Sonde as informações antes de dar uma resposta definitiva.</li>
            )}
          </ul>
        </div>
        <div className="guidance-section">
          <h4>
            <Lightbulb size={15} /> Sugestões de Solução
          </h4>
          <ul>
            {suggestions.length > 0 ? (
              suggestions.map((s, idx) => <li key={idx}>{s}</li>)
            ) : (
              <li>Consulte o suporte do provedor para orientar o cliente.</li>
            )}
          </ul>
        </div>
      </div>
    </aside>
  );
};
