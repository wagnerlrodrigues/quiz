# QuizFeira — versão interativa (Supabase + GitHub Pages)

Quiz de perguntas e respostas para a feira de ciências (tema **IA e meio ambiente**).
Cada aluno joga no próprio aparelho e o **ranking é compartilhado e atualiza ao vivo** em todos os aparelhos.

| Quem | O que pode fazer |
|---|---|
| **Aluno** (sem login) | Escolher um quiz, digitar o nome, jogar, ver o ranking, o histórico e a revisão das questões |
| **Professor** (com login) | Tudo isso + criar, editar, duplicar e excluir quizzes, importar/exportar CSV, exportar o ranking e limpar o histórico |

Sem internet o site continua abrindo (usa a última cópia dos quizzes) e **os resultados feitos offline ficam guardados no aparelho e são enviados sozinhos** quando a conexão volta.

---

## O que tem na pasta

```
index.html          o site inteiro (HTML + CSS + JS)
config.js           <- você preenche com os dados do Supabase (passo 5)
sw.js               permite abrir o site mesmo sem internet
vendor/supabase.js  biblioteca do Supabase (já incluída, não precisa baixar nada)
supabase/schema.sql tabelas, regras de segurança e tempo real  (passo 2)
supabase/seed.sql   quiz de exemplo, opcional                  (passo 2)
```

Se o `config.js` ficar vazio, o site funciona em **modo local** (dados só no aparelho), como a versão anterior. Isso é útil para testar.

---

## Passo a passo

### 1. Criar o projeto no Supabase
1. Entre em <https://supabase.com>, crie uma conta e clique em **New project**.
2. Escolha um nome, defina uma senha do banco (guarde) e, em *Region*, a mais próxima (ex.: South America — São Paulo).
3. Espere o projeto terminar de ser criado.

### 2. Criar as tabelas e as regras de segurança
1. No menu lateral: **SQL Editor → New query**.
2. Abra o arquivo `supabase/schema.sql`, copie **tudo**, cole e clique em **Run**. Deve aparecer *Success*.
3. (Opcional) Repita com `supabase/seed.sql` para já ter o quiz de exemplo.

> Pode rodar os arquivos mais de uma vez sem problema.

### 3. Criar a conta do professor
1. **Authentication → Users → Add user → Create new user**.
2. Informe e-mail e senha e marque **Auto Confirm User**.
3. (Recomendado) Em **Authentication**, nas configurações de *Sign In / Providers*, desligue **Allow new users to sign up**, para ninguém criar conta por conta própria.

### 4. Dar permissão de professor a essa conta
Só ter login **não** basta: a conta precisa estar na tabela `admins`. No **SQL Editor**, rode (troque pelo e-mail do passo 3):

```sql
insert into public.admins (user_id)
select id from auth.users where email = 'professor@suaescola.com'
on conflict do nothing;
```

Para adicionar outro professor depois, repita com o e-mail dele.

### 5. Conectar o site ao Supabase
1. No Supabase: **Project Settings → API** (ou *API Keys*).
2. Copie a **Project URL** e a chave **anon** (em projetos novos pode aparecer como **publishable**).
3. Edite o `config.js`:

```js
window.QUIZFEIRA_CONFIG = {
  SUPABASE_URL: 'https://xxxxxxxx.supabase.co',
  SUPABASE_ANON_KEY: 'cole-aqui-a-chave-anon'
};
```

> ⚠️ Use **somente** a chave anon/publishable. Ela é pública por natureza e pode ficar no GitHub, porque a proteção está nas regras do banco. **Nunca** coloque a chave `service_role` / `secret`.

### 6. Testar no seu computador (opcional)
Na pasta do projeto:

```bash
python3 -m http.server 8000
```
Abra <http://localhost:8000>. O indicador no topo deve mostrar **🟢 Online**.
Clique no cadeado 🔐, entre com a conta do professor e crie um quiz.

### 7. Publicar no GitHub Pages
1. Crie um repositório no GitHub (ex.: `quizfeira`). Em contas gratuitas, o GitHub Pages exige repositório **público**.
2. Envie os arquivos:
   ```bash
   git init
   git add .
   git commit -m "QuizFeira"
   git branch -M main
   git remote add origin https://github.com/SEU-USUARIO/quizfeira.git
   git push -u origin main
   ```
   (ou, pelo site do GitHub: **Add file → Upload files** e arraste o conteúdo da pasta)
3. No repositório: **Settings → Pages → Build and deployment → Source: Deploy from a branch → `main` / `(root)` → Save**.
4. Em cerca de 1 minuto o site estará em `https://SEU-USUARIO.github.io/quizfeira/`.

Pronto: abra o endereço em outro aparelho, jogue e veja o ranking aparecer nos dois.

---

## Recursos pensados para o dia da feira

- **🔗 Link do quiz** (botão em cada card): copia um endereço que abre direto na tela "digite seu nome". Gere um **QR Code** com ele (qualquer gerador gratuito) e cole no estande.
- **📺 Modo telão** (dentro do Ranking): top 10 em letras grandes, tela cheia, atualizando sozinho. Ideal para projetar ou deixar numa TV.
- **Exportar ranking (CSV)** (professor): abre direto no Excel/Planilhas, com nome, pontos, acertos e tempo médio.
- **Enviar backup antigo para a nuvem** (professor, ⚙️): se você já criou quizzes no modo local, exporte o backup `.json` lá e envie aqui — os quizzes e os resultados vão junto.
- Indicador no topo: 🟢 Online · 🟠 Sem conexão · 🟠 N a enviar (resultados aguardando internet).

---

## Antes do evento (checklist)

- [ ] Abrir o site em 2 aparelhos diferentes, jogar com cada um e conferir o ranking em ambos.
- [ ] Testar **sem internet**: abra o site uma vez com internet, desligue o Wi-Fi, jogue e religue — o resultado deve aparecer no ranking.
- [ ] Abrir os links das imagens (se usar) nos aparelhos do evento, com a internet de lá.
- [ ] **Entrar no painel do Supabase alguns dias antes.** Projetos gratuitos podem ser pausados depois de cerca de uma semana sem uso; se isso acontecer, é só clicar em *Restore*.
- [ ] **Não edite um quiz enquanto alguém está jogando.** Se o número de perguntas mudar no meio da partida, o servidor recusa esse resultado (a mensagem pede para jogar de novo).
- [ ] Fazer um backup: ⚙️ → *Exportar quizzes (.json)* e, por quiz, *Exportar* (CSV).

---

## Limites e segurança (sendo bem direto)

- O servidor **valida** cada resultado: nome de 1 a 40 caracteres, número de perguntas igual ao do quiz, acertos + erros = total, pontuação dentro do máximo possível. Quem não é professor também **não** consegue alterar nem apagar nada.
- Mesmo assim, como a correção das respostas acontece no navegador, um participante técnico poderia ler as respostas certas no código da página ou enviar uma pontuação alta (porém possível). Para uma feira escolar isso costuma ser aceitável; se precisar de algo à prova de fraude, o caminho é mover a correção para uma *Edge Function* do Supabase.
- O ranking é público para quem tiver o link. Peça aos alunos para usarem só o primeiro nome ou um apelido.
- Plano gratuito do Supabase tem limites de uso; para centenas de alunos jogando ao mesmo tempo, vale conferir o painel *Usage* depois do primeiro teste grande.

---

## Problemas comuns

| Sintoma | O que fazer |
|---|---|
| Aparece **💾 Modo local** em vez de Online | `config.js` vazio ou com erro de digitação. Confira URL e chave. |
| Login funciona, mas aparece ⚠️ e não deixa criar quiz | A conta não está na tabela `admins` (refaça o passo 4 com o e-mail certo). |
| "Não foi possível salvar: new row violates row-level security" | Mesmo caso acima: falta a permissão de professor. |
| Ranking não atualiza sozinho | Rode de novo o `schema.sql` (ele liga o tempo real). O site também consulta a cada ~20 s como reserva. Em condições normais a atualização chega em poucos segundos (até ~4 s). |
| Imagens não carregam | O link precisa ser direto da imagem (`https://...jpg/png/webp`) e permitir uso em outros sites. O editor mostra ✅/❌ ao lado de cada link. |
| Atualizei o código no GitHub mas o site mostra a versão velha | Aguarde 1–2 minutos e recarregue com Ctrl+Shift+R. |
