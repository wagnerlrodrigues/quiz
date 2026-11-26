-- =====================================================================
-- QuizFeira — esquema do banco (Supabase / PostgreSQL)
--
-- Como usar: Supabase > SQL Editor > New query > cole este arquivo inteiro > Run.
-- Pode ser executado mais de uma vez sem problemas.
--
-- Quem pode o quê:
--   • Qualquer pessoa (sem login) ........ ver quizzes e ranking, e registrar o próprio resultado
--   • Professor (login + tabela admins) .. criar/editar/excluir quizzes e apagar resultados
-- =====================================================================


-- ---------------------------------------------------------------------
-- 1) Professores: só quem está nesta tabela pode editar
-- ---------------------------------------------------------------------
create table if not exists public.admins (
  user_id    uuid primary key references auth.users (id) on delete cascade,
  created_at timestamptz not null default now()
);
alter table public.admins enable row level security;

create or replace function public.is_admin()
returns boolean
language sql
stable
security definer
set search_path = public, pg_temp
as $$
  select exists (select 1 from public.admins where user_id = auth.uid());
$$;


-- ---------------------------------------------------------------------
-- 2) Quizzes (as perguntas ficam num campo JSON dentro de cada quiz)
-- ---------------------------------------------------------------------
create table if not exists public.quizzes (
  id          uuid primary key default gen_random_uuid(),
  title       text not null check (char_length(title) between 1 and 120),
  theme       text not null default '' check (char_length(theme) <= 160),
  description text not null default '' check (char_length(description) <= 600),
  questions   jsonb not null default '[]'::jsonb
              check (jsonb_typeof(questions) = 'array' and jsonb_array_length(questions) <= 200),
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);

create or replace function public.touch_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

drop trigger if exists quizzes_touch on public.quizzes;
create trigger quizzes_touch
  before update on public.quizzes
  for each row execute function public.touch_updated_at();


-- ---------------------------------------------------------------------
-- 3) Resultados (ranking e histórico de participação)
-- ---------------------------------------------------------------------
create table if not exists public.results (
  id              uuid primary key default gen_random_uuid(),
  quiz_id         uuid not null references public.quizzes (id) on delete cascade,
  player_name     text not null,
  score           integer not null check (score >= 0),
  correct_count   integer not null check (correct_count >= 0),
  wrong_count     integer not null check (wrong_count >= 0),
  total_questions integer not null check (total_questions > 0),
  avg_time_sec    numeric(8,2) not null default 0 check (avg_time_sec >= 0),
  details         jsonb,
  created_at      timestamptz not null default now()
);

create index if not exists results_quiz_score_idx   on public.results (quiz_id, score desc, avg_time_sec asc);
create index if not exists results_quiz_created_idx on public.results (quiz_id, created_at desc);

-- Validação no servidor: barra nomes vazios/enormes e pontuações impossíveis.
-- (Não impede 100% de trapaça, mas evita lixo e valores absurdos no ranking.)
create or replace function public.results_validate()
returns trigger
language plpgsql
as $$
declare
  qs        jsonb;
  n         int;
  max_pts   numeric;
  max_time  numeric;
  max_bonus numeric;
begin
  new.player_name := btrim(regexp_replace(new.player_name, '\s+', ' ', 'g'));
  if char_length(new.player_name) not between 1 and 40 then
    raise exception 'Nome inválido (use de 1 a 40 caracteres).';
  end if;

  -- Professores podem importar/migrar resultados sem validação extra.
  if public.is_admin() then
    return new;
  end if;

  new.created_at := now();   -- ninguém de fora escolhe a data do resultado

  select questions into qs from public.quizzes where id = new.quiz_id;
  if qs is null then
    raise exception 'Quiz inexistente.';
  end if;
  n := jsonb_array_length(qs);

  select coalesce(sum(greatest((e ->> 'points')::numeric, 0)), 0),
         coalesce(max((e ->> 'timeLimit')::numeric), 0)
    into max_pts, max_time
    from jsonb_array_elements(qs) e;

  -- bônus de sequência: +10 por acerto seguido, limitado a +50 por questão
  select coalesce(sum(least(10 * k, 50)), 0)
    into max_bonus
    from generate_series(0, n - 1) k;

  if new.total_questions <> n then
    raise exception 'O quiz foi alterado durante a partida. Jogue novamente.';
  end if;
  if new.correct_count + new.wrong_count <> n then
    raise exception 'Acertos e erros não conferem com o número de questões.';
  end if;
  if new.score > max_pts + max_bonus then
    raise exception 'Pontuação impossível para este quiz.';
  end if;
  if new.avg_time_sec > max_time then
    raise exception 'Tempo médio inválido.';
  end if;
  if new.details is not null and (
       jsonb_typeof(new.details) <> 'array'
    or jsonb_array_length(new.details) > n
    or octet_length(new.details::text) > 200000
  ) then
    raise exception 'Detalhes da partida inválidos.';
  end if;

  return new;
end;
$$;

drop trigger if exists results_validate_trg on public.results;
create trigger results_validate_trg
  before insert on public.results
  for each row execute function public.results_validate();


-- ---------------------------------------------------------------------
-- 4) Estatísticas por quiz (contagem de participações e recorde)
-- ---------------------------------------------------------------------
create or replace view public.quiz_stats
with (security_invoker = true)
as
  select quiz_id,
         count(*)::int   as plays,
         max(score)::int as best
  from public.results
  group by quiz_id;


-- ---------------------------------------------------------------------
-- 5) Segurança em nível de linha (RLS) e permissões
-- ---------------------------------------------------------------------
alter table public.quizzes enable row level security;
alter table public.results enable row level security;

-- Começa tudo fechado e libera só o necessário
revoke all on public.quizzes, public.results, public.admins from anon, authenticated;

grant select                 on public.quizzes    to anon, authenticated;
grant insert, update, delete on public.quizzes    to authenticated;
grant select, insert         on public.results    to anon, authenticated;
grant delete                 on public.results    to authenticated;
grant select                 on public.admins     to authenticated;
grant select                 on public.quiz_stats to anon, authenticated;

revoke all on function public.is_admin() from public;
grant execute on function public.is_admin() to anon, authenticated;

-- quizzes
drop policy if exists quizzes_read         on public.quizzes;
drop policy if exists quizzes_admin_insert on public.quizzes;
drop policy if exists quizzes_admin_update on public.quizzes;
drop policy if exists quizzes_admin_delete on public.quizzes;

create policy quizzes_read         on public.quizzes for select to anon, authenticated using (true);
create policy quizzes_admin_insert on public.quizzes for insert to authenticated with check (public.is_admin());
create policy quizzes_admin_update on public.quizzes for update to authenticated using (public.is_admin()) with check (public.is_admin());
create policy quizzes_admin_delete on public.quizzes for delete to authenticated using (public.is_admin());

-- results (qualquer um lê e registra; ninguém altera; só professor apaga)
drop policy if exists results_read         on public.results;
drop policy if exists results_insert       on public.results;
drop policy if exists results_admin_delete on public.results;

create policy results_read         on public.results for select to anon, authenticated using (true);
create policy results_insert       on public.results for insert to anon, authenticated with check (true);
create policy results_admin_delete on public.results for delete to authenticated using (public.is_admin());

-- admins (cada pessoa só enxerga a própria linha; quem adiciona professor é você, pelo SQL Editor)
drop policy if exists admins_read_own on public.admins;
create policy admins_read_own on public.admins for select to authenticated using (user_id = auth.uid());


-- ---------------------------------------------------------------------
-- 6) Tempo real: o ranking atualiza sozinho em todos os aparelhos
-- ---------------------------------------------------------------------
do $$
begin
  if exists (select 1 from pg_publication where pubname = 'supabase_realtime') then
    begin
      alter publication supabase_realtime add table public.results;
    exception when duplicate_object then null;
    end;
    begin
      alter publication supabase_realtime add table public.quizzes;
    exception when duplicate_object then null;
    end;
  end if;
end;
$$;
