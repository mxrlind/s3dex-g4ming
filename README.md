# S3DEX G4MING

Site do grupo: resultados, plays, notícias, ranking, MVPs e o elenco. HTML estático (sem build) + Supabase (banco, login e fotos).

## Arquivos
- `index.html`: o site inteiro
- `config.js`: URL e chave publishable do projeto Supabase
- `supabase.js`: supabase-js 2.119.1 (UMD, sem CDN)
- `fotos/`: fotos do elenco migradas do site antigo
- `supabase/schema.sql`: tabelas, regras de acesso (RLS), tempo real e bucket `midia`
- `supabase/seed.sql`: time S3DEX e os 7 jogadores
- `supabase/functions/avisos`: avisa no Discord quando sai camp novo, na véspera e 1h antes (secret `DISCORD_WEBHOOK_URL`; o pg_cron chama a cada minuto só quando tem aviso pendente)
- `supabase/functions/cadastro`: cria a conta, já confirmada, só pra e-mail liberado (dispensa o e-mail de confirmação)

## Quem pode o quê
- Qualquer pessoa vê o site, sem login.
- Pra postar, o admin libera o e-mail da pessoa e ela cria a conta em **Entrar → Criar conta** (e-mail + senha).
- O admin edita o "Quem somos" e libera e-mails em **Quem somos → Editar → Quem pode postar**.
- Cada um edita e apaga só o que postou. O admin pode tudo.

## Montar do zero
1. No Supabase, rode `supabase/schema.sql` e depois `supabase/seed.sql`.
2. Torne-se admin: `insert into public.membros (email, role) values ('seu@email.com', 'admin');`
3. Publique a função `supabase/functions/cadastro` com verify_jwt desligado (ela mesma confere a lista de membros).
4. Preencha `config.js` com a URL e a chave publishable (Project Settings → API).
5. Na Vercel: Add New → Project → importe este repositório → Deploy (sem framework, sem build).

## Camps
- **Vou jogar**: cada membro confirma presença; na primeira vez escolhe qual jogador ele é. Dá pra limitar vagas.
- **Avisar no WhatsApp**: botão na página do camp que abre o WhatsApp com a mensagem pronta pra mandar no grupo.
- **Discord**: crie um webhook no canal (Configurações do servidor → Integrações → Webhooks) e salve a URL como secret `DISCORD_WEBHOOK_URL` nas Edge Functions do Supabase.
