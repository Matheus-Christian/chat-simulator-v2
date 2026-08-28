import React, { useState, useEffect, useCallback } from 'react';
import { supabase } from '../lib/supabase';
import type { EvaluationQuestion } from '../types';
import { X, CheckCircle2, AlertTriangle, ChevronRight, RefreshCw, Award, BookOpen } from 'lucide-react';
import confetti from 'canvas-confetti';

interface EvaluationModalProps {
  isOpen: boolean;
  categoryName: string;
  userId: string;
  onClose: () => void;
}

export const EvaluationModal: React.FC<EvaluationModalProps> = ({
  isOpen,
  categoryName,
  userId,
  onClose,
}) => {
  const [questions, setQuestions] = useState<EvaluationQuestion[]>([]);
  const [loading, setLoading] = useState(true);
  const [currentIdx, setCurrentIdx] = useState(0);
  const [selectedAnswers, setSelectedAnswers] = useState<Record<number, number>>({});
  const [isFinished, setIsFinished] = useState(false);
  const [savingResult, setSavingResult] = useState(false);

  // Results details
  const [score, setScore] = useState(0);
  const [passed, setPassed] = useState(false);

  const loadQuestions = useCallback(async () => {
    try {
      setLoading(true);
      setCurrentIdx(0);
      setSelectedAnswers({});
      setIsFinished(false);

      const { data, error } = await supabase
        .from('evaluation_questions')
        .select('*')
        .eq('category_name', categoryName)
        .order('created_at', { ascending: true });

      if (error) throw error;
      setQuestions(data || []);
    } catch (err) {
      console.error('Error loading questions:', err);
    } finally {
      setLoading(false);
    }
  }, [categoryName]);

  useEffect(() => {
    if (isOpen && categoryName) {
      loadQuestions();
    }
  }, [isOpen, categoryName, loadQuestions]);

  if (!isOpen) return null;

  const handleSelectOption = (optIdx: number) => {
    setSelectedAnswers(prev => ({
      ...prev,
      [currentIdx]: optIdx,
    }));
  };

  const handleNext = async () => {
    if (currentIdx < questions.length - 1) {
      setCurrentIdx(prev => prev + 1);
    } else {
      // Calculate results
      let correctCount = 0;
      questions.forEach((q, idx) => {
        if (selectedAnswers[idx] === q.correct_option_idx) {
          correctCount++;
        }
      });

      const finalScore = Math.round((correctCount / questions.length) * 100);
      const isApproved = finalScore >= 80;

      setScore(finalScore);
      setPassed(isApproved);
      setIsFinished(true);

      if (isApproved) {
        // Trigger confetti celebration!
        confetti({
          particleCount: 100,
          spread: 70,
          origin: { y: 0.6 }
        });
      }

      // Save to Database
      try {
        setSavingResult(true);

        const answersPayload = questions.map((q, idx) => {
          const chosenIdx = selectedAnswers[idx];
          const chosenText = chosenIdx !== undefined ? q.options[chosenIdx] : 'Não respondida';
          const correctText = q.options[q.correct_option_idx];
          return {
            question_text: q.question_text,
            chosen_option: chosenText,
            correct_option: correctText,
            is_correct: chosenIdx === q.correct_option_idx
          };
        });

        // Gravar tentativa individual
        const { error: attemptErr } = await supabase
          .from('evaluation_attempts')
          .insert({
            user_id: userId,
            category_name: categoryName,
            score: finalScore,
            passed: isApproved,
            answers: answersPayload
          });

        if (attemptErr) throw attemptErr;

        const { data: existing, error: selectErr } = await supabase
          .from('evaluation_results')
          .select('*')
          .eq('user_id', userId)
          .eq('category_name', categoryName)
          .maybeSingle();

        if (selectErr) throw selectErr;

        if (existing) {
          const { error: updateErr } = await supabase
            .from('evaluation_results')
            .update({
              score: Math.max(Number(existing.score), finalScore),
              passed: existing.passed || isApproved,
              attempts: existing.attempts + 1,
              last_attempt: new Date().toISOString(),
            })
            .eq('id', existing.id);

          if (updateErr) throw updateErr;
        } else {
          const { error: insertErr } = await supabase
            .from('evaluation_results')
            .insert({
              user_id: userId,
              category_name: categoryName,
              score: finalScore,
              passed: isApproved,
              attempts: 1,
              last_attempt: new Date().toISOString(),
            });

          if (insertErr) throw insertErr;
        }
      } catch (e) {
        console.error('Error saving evaluation results:', e);
      } finally {
        setSavingResult(false);
      }
    }
  };

  const handleRetry = () => {
    setCurrentIdx(0);
    setSelectedAnswers({});
    setIsFinished(false);
  };

  return (
    <div className="modal-overlay" style={{ zIndex: 1000 }}>
      <div 
        className="modal-content large" 
        style={{ 
          maxWidth: '650px', 
          borderTop: passed && isFinished ? '6px solid #2ecc71' : '6px solid var(--brand-red)',
          padding: '30px',
          maxHeight: '90vh',
          display: 'flex',
          flexDirection: 'column',
          animation: 'modalIn 0.3s ease-out'
        }}
      >
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '20px', borderBottom: '1px solid #e9edef', paddingBottom: '10px' }}>
          <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
            <BookOpen size={20} style={{ color: 'var(--brand-red)' }} />
            <h2 style={{ margin: 0, fontSize: '18px', fontWeight: '700' }}>Avaliação: {categoryName}</h2>
          </div>
          <button className="icon-btn" onClick={onClose} disabled={savingResult}>
            <X size={18} />
          </button>
        </div>

        {loading ? (
          <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', padding: '50px 0', gap: '15px' }}>
            <RefreshCw className="animate-spin" size={30} style={{ color: 'var(--brand-red)' }} />
            <span style={{ fontSize: '14px', color: 'var(--text-secondary)' }}>Carregando avaliação...</span>
          </div>
        ) : questions.length === 0 ? (
          <div style={{ textAlign: 'center', padding: '40px 0', color: 'var(--text-secondary)' }}>
            <AlertTriangle size={36} style={{ color: '#f39c12', marginBottom: '15px' }} />
            <p>Nenhuma questão cadastrada para esta categoria no momento.</p>
          </div>
        ) : !isFinished ? (
          // Quiz interface
          <div style={{ display: 'flex', flexDirection: 'column', flex: 1, overflowY: 'auto' }}>
            {/* Progress bar */}
            <div style={{ marginBottom: '20px' }}>
              <div style={{ display: 'flex', justifyContent: 'space-between', fontSize: '12px', color: 'var(--text-secondary)', marginBottom: '6px', fontWeight: 600 }}>
                <span>Questão {currentIdx + 1} de {questions.length}</span>
                <span>{Math.round(((currentIdx) / questions.length) * 100)}% concluído</span>
              </div>
              <div style={{ width: '100%', height: '6px', backgroundColor: '#e2e8f0', borderRadius: '3px', overflow: 'hidden' }}>
                <div 
                  style={{ 
                    width: `${((currentIdx + 1) / questions.length) * 100}%`, 
                    height: '100%', 
                    backgroundColor: 'var(--brand-red)', 
                    transition: 'width 0.3s ease' 
                  }}
                />
              </div>
            </div>

            {/* Question Text */}
            <h3 style={{ fontSize: '16px', fontWeight: 600, marginBottom: '20px', color: 'var(--text-primary)', lineHeight: 1.5 }}>
              {questions[currentIdx].question_text}
            </h3>

            {/* Options List */}
            <div style={{ display: 'flex', flexDirection: 'column', gap: '12px', marginBottom: '25px' }}>
              {questions[currentIdx].options.map((opt, oIdx) => {
                const isSelected = selectedAnswers[currentIdx] === oIdx;
                return (
                  <button
                    key={oIdx}
                    onClick={() => handleSelectOption(oIdx)}
                    style={{
                      textAlign: 'left',
                      padding: '14px 18px',
                      borderRadius: '8px',
                      border: isSelected ? '2px solid var(--brand-red)' : '1px solid var(--border-color)',
                      backgroundColor: isSelected ? '#fff5f5' : '#fff',
                      cursor: 'pointer',
                      fontSize: '14px',
                      transition: 'all 0.2s ease',
                      fontWeight: isSelected ? 600 : 500,
                      color: isSelected ? 'var(--brand-red)' : 'var(--text-primary)',
                      display: 'flex',
                      alignItems: 'center',
                      gap: '12px',
                      boxShadow: '0 1px 2px rgba(0,0,0,0.02)'
                    }}
                    className="eval-option-card"
                  >
                    <span 
                      style={{
                        width: '22px',
                        height: '22px',
                        borderRadius: '50%',
                        border: isSelected ? '2px solid var(--brand-red)' : '2px solid #cbd5e1',
                        display: 'inline-flex',
                        alignItems: 'center',
                        justifyContent: 'center',
                        fontSize: '11px',
                        fontWeight: '700',
                        backgroundColor: isSelected ? 'var(--brand-red)' : 'transparent',
                        color: isSelected ? '#fff' : '#64748b',
                        flexShrink: 0
                      }}
                    >
                      {String.fromCharCode(65 + oIdx)}
                    </span>
                    <span style={{ lineHeight: 1.4 }}>{opt}</span>
                  </button>
                );
              })}
            </div>

            {/* Actions */}
            <div style={{ display: 'flex', justifyContent: 'flex-end', marginTop: 'auto', borderTop: '1px solid #e9edef', paddingTop: '15px' }}>
              <button
                onClick={handleNext}
                disabled={selectedAnswers[currentIdx] === undefined}
                className="btn-primary"
                style={{
                  width: 'auto',
                  padding: '10px 24px',
                  display: 'flex',
                  alignItems: 'center',
                  gap: '8px',
                  fontSize: '14px'
                }}
              >
                {currentIdx === questions.length - 1 ? 'Concluir Avaliação' : 'Próxima Pergunta'}
                <ChevronRight size={16} />
              </button>
            </div>
          </div>
        ) : (
          // Finished Screen
          <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', textAlign: 'center', overflowY: 'auto' }}>
            {passed ? (
              <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center' }}>
                <Award size={64} style={{ color: '#2ecc71', marginBottom: '15px' }} />
                <h3 style={{ fontSize: '22px', fontWeight: '800', color: '#2ecc71', marginBottom: '10px' }}>Parabéns! Você foi Aprovado!</h3>
                <p style={{ color: 'var(--text-secondary)', fontSize: '14px', marginBottom: '20px', maxWidth: '450px' }}>
                  Você obteve uma excelente assertividade de {score}% e consolidou seu conhecimento na categoria de <strong>{categoryName}</strong>.
                </p>
              </div>
            ) : (
              <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center' }}>
                <AlertTriangle size={64} style={{ color: 'var(--brand-red)', marginBottom: '15px' }} />
                <h3 style={{ fontSize: '22px', fontWeight: '800', color: 'var(--brand-red)', marginBottom: '10px' }}>Você Não Atingiu a Média</h3>
                <p style={{ color: 'var(--text-secondary)', fontSize: '14px', marginBottom: '20px', maxWidth: '450px' }}>
                  Sua assertividade foi de {score}%. O mínimo necessário para aprovação é 80% (acertar pelo menos 4 de 5 questões). Estude os cenários novamente e refaça o teste.
                </p>
              </div>
            )}

            {/* Score box */}
            <div 
              style={{ 
                display: 'flex', 
                gap: '20px', 
                backgroundColor: '#f8fafc', 
                padding: '15px 30px', 
                borderRadius: '8px', 
                border: '1px solid #e2e8f0',
                marginBottom: '25px'
              }}
            >
              <div style={{ display: 'flex', flexDirection: 'column' }}>
                <span style={{ fontSize: '11px', color: 'var(--text-secondary)', fontWeight: 600, textTransform: 'uppercase' }}>Nota Final</span>
                <span style={{ fontSize: '32px', fontWeight: '800', color: passed ? '#2ecc71' : 'var(--brand-red)' }}>{score}%</span>
              </div>
              <div style={{ width: '1px', backgroundColor: '#e2e8f0' }} />
              <div style={{ display: 'flex', flexDirection: 'column', justifyContent: 'center' }}>
                <span style={{ fontSize: '11px', color: 'var(--text-secondary)', fontWeight: 600, textTransform: 'uppercase' }}>Status</span>
                <span style={{ fontSize: '18px', fontWeight: '700', color: passed ? '#2ecc71' : 'var(--brand-red)' }}>
                  {passed ? 'APROVADO' : 'REPROVADO'}
                </span>
              </div>
            </div>

            {/* Questions Review list */}
            <div style={{ width: '100%', textAlign: 'left', marginBottom: '25px' }}>
              <h4 style={{ fontSize: '14px', fontWeight: 700, marginBottom: '15px', color: 'var(--text-primary)' }}>Revisão das Questões</h4>
              <div style={{ display: 'flex', flexDirection: 'column', gap: '15px' }}>
                {questions.map((q, idx) => {
                  const userAnswerIdx = selectedAnswers[idx];
                  const isCorrect = userAnswerIdx === q.correct_option_idx;

                  return (
                    <div 
                      key={idx} 
                      style={{ 
                        border: '1px solid #e2e8f0', 
                        borderRadius: '6px', 
                        padding: '12px 16px',
                        backgroundColor: isCorrect ? '#f0fdf4' : '#fef2f2'
                      }}
                    >
                      <div style={{ display: 'flex', alignItems: 'flex-start', gap: '10px' }}>
                        <span style={{ marginTop: '2px' }}>
                          {isCorrect ? (
                            <CheckCircle2 size={16} style={{ color: '#2ecc71' }} />
                          ) : (
                            <X size={16} style={{ color: 'var(--brand-red)' }} />
                          )}
                        </span>
                        <div>
                          <p style={{ fontSize: '13.5px', fontWeight: 600, color: 'var(--text-primary)', marginBottom: '8px' }}>
                            {idx + 1}. {q.question_text}
                          </p>
                          <p style={{ fontSize: '12.5px', color: 'var(--text-secondary)', marginBottom: '4px' }}>
                            Sua resposta: <strong style={{ color: isCorrect ? '#2ecc71' : 'var(--brand-red)' }}>{q.options[userAnswerIdx]}</strong>
                          </p>
                          {!isCorrect && (
                            <p style={{ fontSize: '12.5px', color: '#16a34a' }}>
                              Resposta correta: <strong>{q.options[q.correct_option_idx]}</strong>
                            </p>
                          )}
                        </div>
                      </div>
                    </div>
                  );
                })}
              </div>
            </div>

            {/* Finish action buttons */}
            <div style={{ display: 'flex', gap: '12px', width: '100%', borderTop: '1px solid #e9edef', paddingTop: '15px' }}>
              {!passed && (
                <button 
                  onClick={handleRetry} 
                  className="secondary-btn" 
                  style={{ flex: 1, display: 'flex', alignItems: 'center', justifyContent: 'center', gap: '8px', padding: '12px' }}
                >
                  <RefreshCw size={16} /> Refazer Avaliação
                </button>
              )}
              <button 
                onClick={onClose} 
                className="btn-primary" 
                style={{ flex: 1, padding: '12px' }}
              >
                Concluir e Voltar
              </button>
            </div>
          </div>
        )}
      </div>
    </div>
  );
};
