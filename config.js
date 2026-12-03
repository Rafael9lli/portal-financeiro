// Configuração do Supabase. Os dois valores ficam em Project Settings › API (ou "Connect") no painel do Supabase.
// A chave aqui é a pública ("anon" ou "publishable"): ela pode ficar no site, porque os dados
// só abrem com o seu login. Nunca coloque aqui a chave "service_role" ou "secret".
window.PORTAL_CONFIG = {
  supabaseUrl: '',  // ex.: 'https://abcdefghijklmno.supabase.co'
  supabaseKey: ''   // ex.: 'eyJhbGciOi...' ou 'sb_publishable_...'
};
