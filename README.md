# Portal financeiro

Painel pessoal de contas e vencimentos: faturas de cartão com os lançamentos, financiamentos com boleto, contas do mês, o que já foi pago e o que vem nos próximos 12 meses.

- **Página:** estática, publicada pelo GitHub Pages (`index.html`).
- **Dados, login e arquivos:** Supabase. Nada fica no repositório.

## Configuração (uma vez só)

1. **Banco:** no Supabase, abra o **SQL Editor**, cole o conteúdo de [`supabase/schema.sql`](supabase/schema.sql) e clique em **Run**.
2. **Seu usuário:** em **Authentication › Users**, clique em **Add user › Send invitation** e informe seu e-mail. O convite chega por e-mail; ao abrir o link, o site pede para você criar a senha. (Ou use **Create new user** com e-mail e senha e marque **Auto Confirm User**.)
3. **Fechar cadastros:** em **Authentication › Sign In / Providers**, desligue **Allow new users to sign up**. Assim só o seu usuário existe.
4. **Endereço do site:** em **Authentication › URL Configuration**, coloque em **Site URL** o endereço do GitHub Pages (ex.: `https://SEU-USUARIO.github.io/portal-financeiro/`). Isso é usado no "Esqueci minha senha".
5. **Chaves:** copie a **Project URL** e a chave pública (**anon** ou **publishable**), no botão **Connect** do painel ou em **Project Settings › API Keys**, para o arquivo [`config.js`](config.js).
6. **GitHub Pages:** em **Settings › Pages** deste repositório, escolha **Deploy from a branch**, branch `main`, pasta `/ (root)`.
7. **Dados:** abra o site, entre com seu e-mail e senha e use **Backup e importação › Importar dados** com o arquivo de importação.

## Segurança

- A chave em `config.js` é pública por natureza (vai para o navegador). Quem protege os dados são as regras do banco: cada linha só pode ser lida ou alterada pelo usuário dono, e sem login nada é retornado.
- **Nunca** coloque a chave `service_role` / `secret` neste repositório.
- Boletos e comprovantes ficam numa pasta privada do Supabase Storage, separada por usuário, e abrem por links que expiram em 10 minutos.
- Use **Backup e importação › Baixar backup** de tempos em tempos para guardar uma cópia das contas.
