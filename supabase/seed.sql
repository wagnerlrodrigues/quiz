-- =====================================================================
-- QuizFeira — quiz de exemplo (OPCIONAL)
-- Cole no SQL Editor depois do schema.sql. Só cria o quiz se ele ainda não existir.
-- =====================================================================
insert into public.quizzes (title, theme, description, questions)
select 'IA & Meio Ambiente — Feira de Ciências',
       'Inteligência Artificial e sustentabilidade',
       'Quiz de exemplo pronto para usar no estande da feira.',
       $json$[
 {
  "id": "demo-1",
  "text": "Qual gás é o principal responsável pelo efeito estufa?",
  "type": "texto",
  "image": "",
  "options": [
   "Gás carbônico (CO₂)",
   "Gás hélio",
   "Gás nitrogênio",
   "Gás nobre"
  ],
  "optionImages": [
   "",
   "",
   "",
   ""
  ],
  "correctIndex": 0,
  "points": 100,
  "timeLimit": 20
 },
 {
  "id": "demo-2",
  "text": "O que significa a sigla \"IA\"?",
  "type": "texto",
  "image": "",
  "options": [
   "Inteligência Artificial",
   "Internet Avançada",
   "Informação Automática",
   "Interface Analógica"
  ],
  "optionImages": [
   "",
   "",
   "",
   ""
  ],
  "correctIndex": 0,
  "points": 100,
  "timeLimit": 20
 },
 {
  "id": "demo-3",
  "text": "Qual dessas é uma fonte de energia renovável?",
  "type": "texto",
  "image": "",
  "options": [
   "Carvão mineral",
   "Energia solar",
   "Petróleo",
   "Gás natural"
  ],
  "optionImages": [
   "",
   "",
   "",
   ""
  ],
  "correctIndex": 1,
  "points": 100,
  "timeLimit": 20
 },
 {
  "id": "demo-4",
  "text": "Como a IA pode ajudar no combate ao desmatamento?",
  "type": "texto",
  "image": "",
  "options": [
   "Analisando imagens de satélite para detectar áreas desmatadas",
   "Aumentando a extração de madeira",
   "Substituindo fiscais por robôs cortadores",
   ""
  ],
  "optionImages": [
   "",
   "",
   "",
   ""
  ],
  "correctIndex": 0,
  "points": 100,
  "timeLimit": 20
 },
 {
  "id": "demo-5",
  "text": "O que é \"aprendizado de máquina\" (machine learning)?",
  "type": "texto",
  "image": "",
  "options": [
   "Um tipo de máquina industrial",
   "Um método pelo qual computadores aprendem padrões a partir de dados",
   "Um sistema de reciclagem",
   "Um tipo de motor elétrico"
  ],
  "optionImages": [
   "",
   "",
   "",
   ""
  ],
  "correctIndex": 1,
  "points": 100,
  "timeLimit": 20
 },
 {
  "id": "demo-6",
  "text": "Qual prática ajuda a reduzir a pegada de carbono no dia a dia?",
  "type": "texto",
  "image": "",
  "options": [
   "Usar transporte coletivo ou bicicleta",
   "Deixar aparelhos ligados sem uso",
   "Aumentar o consumo de descartáveis",
   ""
  ],
  "optionImages": [
   "",
   "",
   "",
   ""
  ],
  "correctIndex": 0,
  "points": 100,
  "timeLimit": 20
 },
 {
  "id": "demo-7",
  "text": "Sensores e IA podem ser usados para monitorar qual recurso natural?",
  "type": "texto",
  "image": "",
  "options": [
   "Apenas o clima",
   "Apenas a fauna",
   "Qualidade da água, ar e solo",
   "Nenhum recurso natural"
  ],
  "optionImages": [
   "",
   "",
   "",
   ""
  ],
  "correctIndex": 2,
  "points": 100,
  "timeLimit": 20
 },
 {
  "id": "demo-8",
  "text": "O que é economia circular?",
  "type": "texto",
  "image": "",
  "options": [
   "Um modelo que reaproveita e recicla materiais para reduzir desperdício",
   "Um tipo de moeda digital",
   "Um sistema bancário",
   "Uma forma de transporte"
  ],
  "optionImages": [
   "",
   "",
   "",
   ""
  ],
  "correctIndex": 0,
  "points": 100,
  "timeLimit": 20
 }
]$json$::jsonb
where not exists (
  select 1 from public.quizzes where title = 'IA & Meio Ambiente — Feira de Ciências'
);
