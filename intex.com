import { useState, useEffect, useRef } from "react";

const STAGES = ["intro", "game", "results"];

const SCENARIOS = [
  {
    id: 1,
    type: "ats",
    title: "Filtro ATS en acción",
    description: "Eres el ATS. Llegan 3 CVs para un puesto de 'Analista de Marketing Digital'. Los requisitos clave son: Google Ads, SEO, y 2+ años de experiencia. ¿Cuál pasa el filtro?",
    options: [
      {
        id: "a",
        label: "CV de Ana",
        detail: "Licenciatura en Comunicación. Habilidades: redes sociales, contenido, fotografía. Sin mencionar Google Ads ni SEO. 3 años de experiencia.",
        correct: false,
        feedback: "❌ El ATS no detectaría las palabras clave requeridas (Google Ads, SEO). Aunque Ana tiene experiencia, el sistema la filtraría automáticamente."
      },
      {
        id: "b",
        label: "CV de Carlos",
        detail: "Marketing Digital 5 años. Certificado Google Ads, experto en SEO técnico y on-page. Ha gestionado campañas de +$50k.",
        correct: true,
        feedback: "✅ ¡Correcto! Carlos tiene las palabras clave exactas (Google Ads, SEO) y supera el requisito de experiencia. El ATS lo clasificaría como candidato top."
      },
      {
        id: "c",
        label: "CV de Lucia",
        detail: "1 año de experiencia. Cursando certificación Google Ads. Conocimientos básicos de posicionamiento web y SEM.",
        correct: false,
        feedback: "❌ Lucia no cumple con los 2+ años de experiencia y no menciona SEO explícitamente. El ATS la descartaría por experiencia insuficiente."
      }
    ]
  },
  {
    id: 2,
    type: "publicacion",
    title: "Redacción de Vacante",
    description: "Debes publicar una vacante para 'Gerente de Ventas'. ¿Cuál de estas descripciones atraerá a los mejores candidatos y será más efectiva?",
    options: [
      {
        id: "a",
        label: "Descripción A",
        detail: "Se busca persona dinámica y proactiva con ganas de crecer. Empresa líder en el sector busca talento para ventas. Sueldo competitivo. Interesados enviar CV.",
        correct: false,
        feedback: "❌ Esta descripción es vaga y genérica. No especifica responsabilidades, requisitos concretos, ni rango salarial. Atraerá candidatos no calificados."
      },
      {
        id: "b",
        label: "Descripción B",
        detail: "Gerente de Ventas B2B | 3-5 años exp. | Responsabilidades: liderar equipo de 8 personas, alcanzar quota mensual $200k. Requisitos: CRM (Salesforce), inglés avanzado. Sueldo: $35-45k + comisiones.",
        correct: true,
        feedback: "✅ ¡Excelente elección! Esta vacante es clara, específica y honesta. Incluye responsabilidades, requisitos técnicos y rango salarial, lo que filtra candidatos y atrae a los idóneos."
      },
      {
        id: "c",
        label: "Descripción C",
        detail: "URGENTE: Gerente Ventas. Debe tener: 10 años experiencia, MBA, inglés nativo, disponibilidad 100%, viajes frecuentes, conocer 5 industrias diferentes, titulado en top 10 universidades.",
        correct: false,
        feedback: "❌ Esta descripción tiene requisitos poco realistas ('unicorn job'). Desalentará a candidatos calificados y reducirá enormemente el pool de talento disponible."
      }
    ]
  },
  {
    id: 3,
    type: "screening",
    title: "Screening de CVs",
    description: "Recibes 200 CVs para una posición de Desarrollador Full Stack (React + Node.js, 3 años mínimo). En el screening inicial, ¿cuál es la mejor estrategia?",
    options: [
      {
        id: "a",
        label: "Estrategia A",
        detail: "Leer cada CV completo de principio a fin, analizando toda la información incluyendo hobbies, actividades extracurriculares y referencias personales.",
        correct: false,
        feedback: "❌ Leer 200 CVs completos tomaría días. El screening inicial debe ser rápido (6-10 seg por CV) enfocándose solo en criterios eliminatorios clave."
      },
      {
        id: "b",
        label: "Estrategia B",
        detail: "Definir 3-4 criterios eliminatorios (React, Node.js, años de experiencia, tipo de proyectos) y hacer una revisión rápida de 30-60 seg buscando solo esos elementos clave.",
        correct: true,
        feedback: "✅ ¡Perfecto! El screening efectivo usa criterios claros y pre-definidos. Esto te permite procesar volumen sin sacrificar calidad, pasando de 200 a ~40 candidatos viables."
      },
      {
        id: "c",
        label: "Estrategia C",
        detail: "Seleccionar aleatoriamente 20 CVs y entrevistar a todos sin revisar el contenido, para evitar sesgos inconscientes durante el screening.",
        correct: false,
        feedback: "❌ La selección aleatoria desperdicia tiempo entrevistando candidatos que claramente no cumplen los requisitos técnicos básicos del puesto."
      }
    ]
  },
  {
    id: 4,
    type: "ats",
    title: "Optimización del ATS",
    description: "Un candidato muy calificado te comenta que aplicó pero nunca recibió respuesta. Al revisar el ATS, no aparece en el sistema. ¿Qué pudo haber ocurrido?",
    options: [
      {
        id: "a",
        label: "Error del candidato",
        detail: "El candidato seguramente olvidó enviar su CV o lo envió a la dirección incorrecta. El ATS funciona perfectamente.",
        correct: false,
        feedback: "❌ Asumir el error del candidato sin investigar es un error común. Los ATS pueden tener limitaciones técnicas que descartan buenos candidatos."
      },
      {
        id: "b",
        label: "Problema de formato",
        detail: "El CV del candidato probablemente estaba en un formato no compatible (tabla compleja, PDF con imágenes, columnas múltiples) que el ATS no pudo parsear correctamente.",
        correct: true,
        feedback: "✅ ¡Exacto! Muchos ATS tienen dificultades con CVs en formato tabla, PDF escaneados, diseños elaborados o con imágenes. Es crucial comunicar esto a candidatos y revisar la configuración del sistema."
      },
      {
        id: "c",
        label: "Falla del sistema",
        detail: "El servidor del ATS tuvo una caída temporal ese día específico y perdió algunos datos. Hay que contactar al proveedor.",
        correct: false,
        feedback: "❌ Aunque las fallas técnicas ocurren, la causa más común de candidatos 'perdidos' en ATS son problemas de formato del documento, no fallas del servidor."
      }
    ]
  },
  {
    id: 5,
    type: "publicacion",
    title: "Canales de Publicación",
    description: "Buscas un Especialista en Ciberseguridad con perfil muy técnico y escaso en el mercado. ¿Qué estrategia de publicación usarías?",
    options: [
      {
        id: "a",
        label: "Publicación masiva",
        detail: "Publicar en todos los portales de empleo posibles: Indeed, OCC, Computrabajo, Bumeran, InfoJobs, el periódico local y el tablón de la empresa.",
        correct: false,
        feedback: "❌ Para perfiles técnicos escasos, la publicación masiva genera ruido con candidatos no calificados. La calidad de aplicaciones será baja y procesarás cientos de CVs irrelevantes."
      },
      {
        id: "b",
        label: "Sourcing activo",
        detail: "Búsqueda proactiva en LinkedIn, GitHub (perfiles con repositorios de seguridad), comunidades como OWASP, foros especializados + referidos del equipo técnico actual.",
        correct: true,
        feedback: "✅ ¡Estrategia ganadora! Para perfiles escasos, el sourcing activo es clave. GitHub muestra trabajo real, las comunidades especializadas concentran al talento y los referidos técnicos tienen alta tasa de éxito."
      },
      {
        id: "c",
        label: "Solo redes sociales",
        detail: "Publicar únicamente en Instagram y TikTok de la empresa con un video viral mostrando la cultura organizacional para atraer talento joven.",
        correct: false,
        feedback: "❌ Aunque el employer branding digital ayuda, depender solo de redes sociales generalistas no es suficiente para perfiles técnicos especializados que tienen canales de búsqueda propios."
      }
    ]
  }
];

const TYPE_COLORS = {
  ats: { bg: "#0f2027", accent: "#00d4ff", label: "ATS" },
  publicacion: { bg: "#0a1628", accent: "#ff6b35", label: "PUBLICACIÓN" },
  screening: { bg: "#0d1f0d", accent: "#39ff14", label: "SCREENING" }
};

export default function RecruitmentGame() {
  const [stage, setStage] = useState("intro");
  const [currentQ, setCurrentQ] = useState(0);
  const [selected, setSelected] = useState(null);
  const [score, setScore] = useState(0);
  const [answers, setAnswers] = useState([]);
  const [showFeedback, setShowFeedback] = useState(false);
  const [animIn, setAnimIn] = useState(false);

  useEffect(() => {
    setTimeout(() => setAnimIn(true), 100);
  }, [currentQ, stage]);

  const question = SCENARIOS[currentQ];
  const theme = question ? TYPE_COLORS[question.type] : TYPE_COLORS.ats;

  const handleSelect = (optId) => {
    if (showFeedback) return;
    setSelected(optId);
    const opt = question.options.find(o => o.id === optId);
    setShowFeedback(true);
    if (opt.correct) setScore(s => s + 1);
    setAnswers(prev => [...prev, { questionId: question.id, correct: opt.correct }]);
  };

  const handleNext = () => {
    setAnimIn(false);
    setTimeout(() => {
      setSelected(null);
      setShowFeedback(false);
      if (currentQ + 1 >= SCENARIOS.length) {
        setStage("results");
      } else {
        setCurrentQ(c => c + 1);
      }
    }, 300);
  };

  const restart = () => {
    setStage("intro");
    setCurrentQ(0);
    setSelected(null);
    setScore(0);
    setAnswers([]);
    setShowFeedback(false);
    setAnimIn(false);
  };

  const resultTier = score >= 4 ? "experto" : score >= 2 ? "intermedio" : "novato";
  const tiers = {
    experto: { emoji: "🏆", label: "Recruiter Experto", msg: "¡Dominas el proceso de reclutamiento! Tu instinto para evaluar candidatos y estrategias es sobresaliente.", color: "#ffd700" },
    intermedio: { emoji: "📈", label: "Recruiter en Crecimiento", msg: "Tienes buenas bases. Con práctica y atención a los detalles del ATS y la redacción de vacantes, llegarás lejos.", color: "#00d4ff" },
    novato: { emoji: "🌱", label: "Recruiter en Formación", msg: "Estás comenzando este camino. Cada error es aprendizaje. ¡El reclutamiento efectivo se construye con experiencia!", color: "#39ff14" }
  };

  return (
    <div style={{
      minHeight: "100vh",
      background: "#060d1a",
      fontFamily: "'Courier New', monospace",
      color: "#e8e8e8",
      padding: "0",
      margin: "0",
      display: "flex",
      flexDirection: "column",
      alignItems: "center",
      justifyContent: "center",
      position: "relative",
      overflow: "hidden"
    }}>
      {/* Grid background */}
      <div style={{
        position: "fixed", inset: 0, zIndex: 0,
        backgroundImage: "linear-gradient(rgba(0,212,255,0.04) 1px, transparent 1px), linear-gradient(90deg, rgba(0,212,255,0.04) 1px, transparent 1px)",
        backgroundSize: "40px 40px"
      }} />

      {/* Corner decorations */}
      <div style={{ position: "fixed", top: 16, left: 16, color: "#00d4ff33", fontSize: "10px", letterSpacing: "2px", zIndex: 1 }}>RRHH//GAME_v2.4</div>
      <div style={{ position: "fixed", top: 16, right: 16, color: "#00d4ff33", fontSize: "10px", letterSpacing: "2px", zIndex: 1 }}>SISTEMA_ACTIVO</div>

      <div style={{
        position: "relative", zIndex: 2,
        width: "100%", maxWidth: "720px",
        padding: "20px",
        opacity: animIn ? 1 : 0,
        transform: animIn ? "translateY(0)" : "translateY(20px)",
        transition: "opacity 0.4s ease, transform 0.4s ease"
      }}>

        {/* INTRO */}
        {stage === "intro" && (
          <div style={{ textAlign: "center" }}>
            <div style={{ fontSize: "11px", letterSpacing: "6px", color: "#00d4ff", marginBottom: "12px", textTransform: "uppercase" }}>
              SIMULADOR DE RECLUTAMIENTO
            </div>
            <h1 style={{
              fontSize: "clamp(28px, 6vw, 52px)", fontWeight: "900",
              lineHeight: "1.1", margin: "0 0 8px",
              fontFamily: "'Georgia', serif",
              background: "linear-gradient(135deg, #fff 40%, #00d4ff)",
              WebkitBackgroundClip: "text", WebkitTextFillColor: "transparent"
            }}>
              THE RECRUITER
            </h1>
            <div style={{ fontSize: "clamp(14px, 3vw, 20px)", color: "#ff6b35", letterSpacing: "3px", marginBottom: "32px" }}>CHALLENGE</div>

            <div style={{
              background: "rgba(0,212,255,0.05)", border: "1px solid rgba(0,212,255,0.2)",
              borderRadius: "8px", padding: "24px", marginBottom: "32px", textAlign: "left"
            }}>
              <div style={{ fontSize: "12px", color: "#00d4ff", letterSpacing: "3px", marginBottom: "16px" }}>// BRIEFING</div>
              <p style={{ margin: "0 0 16px", lineHeight: "1.8", fontSize: "15px", color: "#ccc" }}>
                Dominar el <strong style={{ color: "#fff" }}>proceso de reclutamiento</strong> requiere entender cómo funcionan los sistemas, 
                qué buscan los ATS, cómo redactar vacantes efectivas y cómo hacer screening inteligente.
              </p>
              <p style={{ margin: 0, lineHeight: "1.8", fontSize: "15px", color: "#ccc" }}>
                En cada escenario tomarás decisiones reales. No hay trampa: solo lógica, conocimiento y criterio recruiter.
              </p>
            </div>

            <div style={{ display: "flex", gap: "16px", justifyContent: "center", flexWrap: "wrap", marginBottom: "32px" }}>
              {[
                { icon: "🤖", label: "ATS", desc: "Sistemas de seguimiento" },
                { icon: "📋", label: "Vacantes", desc: "Publicación efectiva" },
                { icon: "🔍", label: "Screening", desc: "Filtrado de CVs" }
              ].map(t => (
                <div key={t.label} style={{
                  background: "rgba(255,255,255,0.03)", border: "1px solid rgba(255,255,255,0.08)",
                  borderRadius: "6px", padding: "16px 20px", textAlign: "center", minWidth: "120px"
                }}>
                  <div style={{ fontSize: "24px", marginBottom: "6px" }}>{t.icon}</div>
                  <div style={{ fontSize: "12px", fontWeight: "bold", color: "#fff", letterSpacing: "1px" }}>{t.label}</div>
                  <div style={{ fontSize: "10px", color: "#888", marginTop: "4px" }}>{t.desc}</div>
                </div>
              ))}
            </div>

            <div style={{ display: "flex", gap: "24px", justifyContent: "center", marginBottom: "24px" }}>
              <div style={{ textAlign: "center" }}>
                <div style={{ fontSize: "28px", fontWeight: "900", color: "#00d4ff" }}>{SCENARIOS.length}</div>
                <div style={{ fontSize: "10px", color: "#888", letterSpacing: "2px" }}>ESCENARIOS</div>
              </div>
              <div style={{ textAlign: "center" }}>
                <div style={{ fontSize: "28px", fontWeight: "900", color: "#ff6b35" }}>3</div>
                <div style={{ fontSize: "10px", color: "#888", letterSpacing: "2px" }}>MÓDULOS</div>
              </div>
              <div style={{ textAlign: "center" }}>
                <div style={{ fontSize: "28px", fontWeight: "900", color: "#39ff14" }}>~8</div>
                <div style={{ fontSize: "10px", color: "#888", letterSpacing: "2px" }}>MINUTOS</div>
              </div>
            </div>

            <button onClick={() => { setAnimIn(false); setTimeout(() => { setStage("game"); setAnimIn(true); }, 300); }} style={{
              background: "linear-gradient(135deg, #00d4ff, #0088cc)",
              border: "none", color: "#000", fontSize: "14px", fontWeight: "900",
              letterSpacing: "4px", padding: "18px 48px", cursor: "pointer",
              borderRadius: "4px", textTransform: "uppercase", fontFamily: "inherit",
              boxShadow: "0 0 30px rgba(0,212,255,0.4)",
              transition: "transform 0.2s, box-shadow 0.2s"
            }}
              onMouseEnter={e => { e.target.style.transform = "scale(1.04)"; e.target.style.boxShadow = "0 0 50px rgba(0,212,255,0.7)"; }}
              onMouseLeave={e => { e.target.style.transform = "scale(1)"; e.target.style.boxShadow = "0 0 30px rgba(0,212,255,0.4)"; }}
            >
              INICIAR SIMULACIÓN →
            </button>
          </div>
        )}

        {/* GAME */}
        {stage === "game" && question && (
          <div>
            {/* Header */}
            <div style={{ display: "flex", justifyContent: "space-between", alignItems: "center", marginBottom: "24px" }}>
              <div style={{ display: "flex", gap: "6px" }}>
                {SCENARIOS.map((_, i) => (
                  <div key={i} style={{
                    width: "32px", height: "4px", borderRadius: "2px",
                    background: i < currentQ ? "#39ff14" : i === currentQ ? theme.accent : "rgba(255,255,255,0.1)",
                    transition: "background 0.3s"
                  }} />
                ))}
              </div>
              <div style={{
                background: `rgba(0,0,0,0.5)`, border: `1px solid ${theme.accent}33`,
                borderRadius: "4px", padding: "6px 14px",
                fontSize: "11px", letterSpacing: "2px", color: theme.accent
              }}>
                {TYPE_COLORS[question.type].label}
              </div>
            </div>

            {/* Question card */}
            <div style={{
              background: "rgba(255,255,255,0.02)", border: `1px solid ${theme.accent}22`,
              borderRadius: "10px", padding: "28px", marginBottom: "20px",
              borderLeft: `3px solid ${theme.accent}`
            }}>
              <div style={{ fontSize: "11px", color: theme.accent, letterSpacing: "3px", marginBottom: "10px" }}>
                ESCENARIO {currentQ + 1} / {SCENARIOS.length}
              </div>
              <h2 style={{ margin: "0 0 14px", fontSize: "clamp(18px, 4vw, 24px)", fontFamily: "'Georgia', serif", color: "#fff" }}>
                {question.title}
              </h2>
              <p style={{ margin: 0, color: "#bbb", lineHeight: "1.8", fontSize: "14px" }}>
                {question.description}
              </p>
            </div>

            {/* Options */}
            <div style={{ display: "flex", flexDirection: "column", gap: "12px" }}>
              {question.options.map(opt => {
                const isSelected = selected === opt.id;
                const isCorrect = opt.correct;
                let borderColor = "rgba(255,255,255,0.1)";
                let bgColor = "rgba(255,255,255,0.02)";
                let labelColor = "#888";

                if (showFeedback) {
                  if (isCorrect) { borderColor = "#39ff14"; bgColor = "rgba(57,255,20,0.06)"; }
                  else if (isSelected && !isCorrect) { borderColor = "#ff4444"; bgColor = "rgba(255,68,68,0.06)"; }
                } else if (isSelected) {
                  borderColor = theme.accent; bgColor = `rgba(0,212,255,0.06)`;
                }

                return (
                  <div key={opt.id} onClick={() => handleSelect(opt.id)} style={{
                    border: `1px solid ${borderColor}`,
                    background: bgColor, borderRadius: "8px", padding: "18px 20px",
                    cursor: showFeedback ? "default" : "pointer",
                    transition: "all 0.25s ease",
                    transform: isSelected && !showFeedback ? "translateX(4px)" : "translateX(0)"
                  }}
                    onMouseEnter={e => { if (!showFeedback) e.currentTarget.style.borderColor = theme.accent + "88"; }}
                    onMouseLeave={e => { if (!showFeedback && !isSelected) e.currentTarget.style.borderColor = "rgba(255,255,255,0.1)"; }}
                  >
                    <div style={{ display: "flex", gap: "14px", alignItems: "flex-start" }}>
                      <div style={{
                        minWidth: "26px", height: "26px", borderRadius: "4px",
                        border: `1px solid ${borderColor}`, display: "flex",
                        alignItems: "center", justifyContent: "center",
                        fontSize: "11px", fontWeight: "bold",
                        color: showFeedback && isCorrect ? "#39ff14" : showFeedback && isSelected ? "#ff4444" : theme.accent,
                        background: "rgba(0,0,0,0.3)"
                      }}>
                        {showFeedback && isCorrect ? "✓" : showFeedback && isSelected && !isCorrect ? "✗" : opt.id.toUpperCase()}
                      </div>
                      <div style={{ flex: 1 }}>
                        <div style={{ fontWeight: "bold", marginBottom: "6px", fontSize: "14px", color: "#fff" }}>{opt.label}</div>
                        <div style={{ fontSize: "13px", color: "#999", lineHeight: "1.7" }}>{opt.detail}</div>
                        {showFeedback && (isCorrect || isSelected) && (
                          <div style={{
                            marginTop: "12px", padding: "10px 14px",
                            background: isCorrect ? "rgba(57,255,20,0.08)" : "rgba(255,68,68,0.08)",
                            borderRadius: "4px", fontSize: "12px", lineHeight: "1.7",
                            color: isCorrect ? "#39ff14" : "#ff8888",
                            borderLeft: `2px solid ${isCorrect ? "#39ff14" : "#ff4444"}`
                          }}>
                            {opt.feedback}
                          </div>
                        )}
                      </div>
                    </div>
                  </div>
                );
              })}
            </div>

            {/* Next button */}
            {showFeedback && (
              <div style={{ textAlign: "right", marginTop: "20px" }}>
                <button onClick={handleNext} style={{
                  background: theme.accent, border: "none",
                  color: "#000", fontSize: "12px", fontWeight: "900",
                  letterSpacing: "3px", padding: "14px 36px", cursor: "pointer",
                  borderRadius: "4px", textTransform: "uppercase", fontFamily: "inherit",
                  boxShadow: `0 0 20px ${theme.accent}55`,
                  transition: "transform 0.2s"
                }}
                  onMouseEnter={e => e.target.style.transform = "scale(1.04)"}
                  onMouseLeave={e => e.target.style.transform = "scale(1)"}
                >
                  {currentQ + 1 >= SCENARIOS.length ? "VER RESULTADOS →" : "SIGUIENTE →"}
                </button>
              </div>
            )}
          </div>
        )}

        {/* RESULTS */}
        {stage === "results" && (
          <div style={{ textAlign: "center" }}>
            <div style={{ fontSize: "11px", letterSpacing: "6px", color: "#00d4ff", marginBottom: "16px" }}>
              SIMULACIÓN COMPLETADA
            </div>
            <div style={{ fontSize: "64px", marginBottom: "12px" }}>{tiers[resultTier].emoji}</div>
            <h2 style={{
              fontSize: "clamp(20px, 5vw, 32px)", margin: "0 0 8px",
              fontFamily: "'Georgia', serif", color: tiers[resultTier].color
            }}>
              {tiers[resultTier].label}
            </h2>

            <div style={{ display: "flex", alignItems: "center", justifyContent: "center", gap: "8px", marginBottom: "24px" }}>
              <span style={{ fontSize: "48px", fontWeight: "900", color: "#fff" }}>{score}</span>
              <span style={{ fontSize: "24px", color: "#555" }}>/</span>
              <span style={{ fontSize: "24px", color: "#555" }}>{SCENARIOS.length}</span>
            </div>

            <div style={{
              background: "rgba(255,255,255,0.03)", border: "1px solid rgba(255,255,255,0.08)",
              borderRadius: "8px", padding: "20px", marginBottom: "24px"
            }}>
              <p style={{ margin: 0, color: "#ccc", lineHeight: "1.8", fontSize: "14px" }}>
                {tiers[resultTier].msg}
              </p>
            </div>

            {/* Score breakdown */}
            <div style={{ display: "flex", flexDirection: "column", gap: "8px", marginBottom: "28px", textAlign: "left" }}>
              {SCENARIOS.map((sc, i) => {
                const ans = answers[i];
                return (
                  <div key={sc.id} style={{
                    display: "flex", alignItems: "center", gap: "12px",
                    padding: "10px 14px", borderRadius: "6px",
                    background: ans?.correct ? "rgba(57,255,20,0.05)" : "rgba(255,68,68,0.05)",
                    border: `1px solid ${ans?.correct ? "rgba(57,255,20,0.2)" : "rgba(255,68,68,0.2)"}`
                  }}>
                    <span style={{ fontSize: "16px" }}>{ans?.correct ? "✅" : "❌"}</span>
                    <span style={{ fontSize: "11px", color: TYPE_COLORS[sc.type].accent, letterSpacing: "2px", minWidth: "90px" }}>
                      {TYPE_COLORS[sc.type].label}
                    </span>
                    <span style={{ fontSize: "13px", color: "#ccc" }}>{sc.title}</span>
                  </div>
                );
              })}
            </div>

            {/* Key takeaways */}
            <div style={{
              background: "rgba(0,212,255,0.04)", border: "1px solid rgba(0,212,255,0.15)",
              borderRadius: "8px", padding: "20px", marginBottom: "28px", textAlign: "left"
            }}>
              <div style={{ fontSize: "11px", color: "#00d4ff", letterSpacing: "3px", marginBottom: "14px" }}>
                // APRENDIZAJES CLAVE
              </div>
              {[
                "Los ATS filtran por palabras clave exactas — optimiza tus job descriptions.",
                "Una vacante bien redactada ahorra tiempo: filtra antes de que apliquen.",
                "El screening inicial debe ser rápido y basado en criterios eliminatorios.",
                "Para perfiles escasos, el sourcing activo supera la publicación masiva."
              ].map((tip, i) => (
                <div key={i} style={{ display: "flex", gap: "10px", marginBottom: "10px", fontSize: "13px", color: "#bbb", lineHeight: "1.7" }}>
                  <span style={{ color: "#00d4ff", minWidth: "16px" }}>→</span>
                  <span>{tip}</span>
                </div>
              ))}
            </div>

            <button onClick={restart} style={{
              background: "transparent", border: "1px solid rgba(0,212,255,0.4)",
              color: "#00d4ff", fontSize: "12px", fontWeight: "bold",
              letterSpacing: "3px", padding: "14px 36px", cursor: "pointer",
              borderRadius: "4px", textTransform: "uppercase", fontFamily: "inherit",
              transition: "all 0.2s"
            }}
              onMouseEnter={e => { e.target.style.background = "rgba(0,212,255,0.1)"; e.target.style.boxShadow = "0 0 20px rgba(0,212,255,0.3)"; }}
              onMouseLeave={e => { e.target.style.background = "transparent"; e.target.style.boxShadow = "none"; }}
            >
              ↺ JUGAR DE NUEVO
            </button>
          </div>
        )}
      </div>
    </div>
  );
}
