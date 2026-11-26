// =====================================================================
// Configuração do QuizFeira
//
// Deixe os dois campos vazios para usar o "modo local" (dados só neste aparelho).
// Para o modo interativo (ranking compartilhado), preencha com os dados do seu
// projeto no Supabase: Project Settings > API.
//
//   SUPABASE_URL      -> "Project URL", algo como https://abcdxyz.supabase.co
//   SUPABASE_ANON_KEY -> chave "anon" (também chamada "publishable")
//
// ATENÇÃO: use SOMENTE a chave anon/publishable. Ela é pública por natureza e
// pode ficar no GitHub, porque a segurança vem das regras do banco (schema.sql).
// NUNCA coloque aqui a chave "service_role" / "secret".
// =====================================================================
window.QUIZFEIRA_CONFIG = {
  SUPABASE_URL: 'https://eogqoewmrwrfkuyqhgre.supabase.co',
  SUPABASE_ANON_KEY: 'sb_publishable_RPTfAyEV7SlReCNzBRZoWQ_aFj1m7-e'
};
