# S3DEX G4MING

Site do grupo: resultados, plays, notícias, ranking, MVPs e o elenco. HTML estático (sem build) + Supabase (banco, login e fotos).

## Arquivos
- `index.html`: o site inteiro
- `config.js`: URL e chave publishable do projeto Supabase
- `supabase.js`: supabase-js 2.119.1 (UMD, sem CDN)
- `fotos/`: fotos do elenco migradas do site antigo
- `supabase/schema.sql`: tabelas, regras de acesso (RLS), tempo real e bucket `midia`
- `supabase/seed.sql`: time S3DEX e os 7 jogadores

## Quem pode o quê
- Qualquer pessoa vê o site, sem login.
- Pra postar, a pessoa cria conta em **Entrar** (e-mail + senha) e o e-mail precisa estar liberado pelo admin.
- O admin edita o "Quem somos" e libera e-mails em **Quem somos → Editar → Quem pode postar**.
- Cada um edita e apaga só o que postou. O admin pode tudo.

## Montar do zero
1. No Supabase, rode `supabase/schema.sql` e depois `supabase/seed.sql`.
2. Torne-se admin: `insert into public.membros (email, role) values ('seu@email.com', 'admin');`
3. Em Authentication → Sign In / Providers → Email, desligue **Confirm email** (o e-mail grátis do Supabase não manda pra quem não é da equipe do projeto).
4. Preencha `config.js` com a URL e a chave publishable (Project Settings → API).
5. Na Vercel: Add New → Project → importe este repositório → Deploy (sem framework, sem build).
