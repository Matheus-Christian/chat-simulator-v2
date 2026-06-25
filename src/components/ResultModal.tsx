import React from 'react';

interface ResultModalProps {
  isOpen: boolean;
  score: number;
  correctDecisions: number;
  totalDecisions: number;
  tma: string;
  onClose: () => void;
}

export const ResultModal: React.FC<ResultModalProps> = ({
  isOpen,
  score,
  correctDecisions,
  totalDecisions,
  tma,
  onClose,
}) => {
  if (!isOpen) return null;

  const accuracy = totalDecisions > 0 ? Math.round((correctDecisions / totalDecisions) * 100) : 0;
  
  let levelName = '';
  let levelClass = '';
  let feedbackText = '';

  if (accuracy >= 80) {
    levelName = 'Excelente';
    levelClass = 'level-excelente';
    feedbackText = 'Ótimo trabalho! Você fez a sondagem correta e a abordagem das suas respostas te ajudou a tomar as melhores decisões.';
  } else if (accuracy >= 60) {
    levelName = 'Bom';
    levelClass = 'level-bom';
    feedbackText = 'Bom atendimento. Você fez uma boa sondagem, mas pode melhorar ainda mais a sua comunicação.';
  } else if (accuracy >= 40) {
    levelName = 'Regular';
    levelClass = 'level-regular';
    feedbackText = 'Atenção. Foque mais na sua comunicação para tomar as melhores decisões.';
  } else {
    levelName = 'Precisa Melhorar';
    levelClass = 'level-ruim';
    feedbackText = 'Cuidado. Suas decisões não estão totalmente adequadas. Revise a abordagem de suas respostas.';
  }

  return (
    <div className="modal-overlay">
      <div className="modal-content" style={{ animation: 'modalIn 0.3s ease-out' }}>
        <h2>Atendimento Finalizado!</h2>
        
        <div className="result-highlight">
          ✅ Você acertou {correctDecisions} de {totalDecisions} decisões
        </div>

        <div className="result-stats">
          <div className="stat">
            <span className="stat-label">Pontos</span>
            <span className="stat-value">{score}</span>
          </div>
          <div className="stat">
            <span className="stat-label">Assertividade</span>
            <span className="stat-value">{accuracy}%</span>
          </div>
          <div className="stat">
            <span className="stat-label">TMA</span>
            <span className="stat-value" style={{ fontSize: '18px', paddingTop: '6px' }}>{tma}</span>
          </div>
        </div>
        
        <div className={`result-level ${levelClass}`}>
          Nível: {levelName}
        </div>

        <p className="result-feedback">
          {feedbackText}
        </p>
        
        <button onClick={onClose} className="btn-primary">
          Voltar aos Atendimentos
        </button>
      </div>
    </div>
  );
};
