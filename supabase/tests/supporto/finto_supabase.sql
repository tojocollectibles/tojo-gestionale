-- =====================================================================
-- "Finto Supabase" per i test in locale.
-- Ricrea solo i pezzi di Supabase che le migrazioni usano:
--   * i ruoli anon, authenticated, service_role
--   * lo schema auth con la tabella auth.users e la funzione auth.uid()
-- NON va mai applicato a un progetto Supabase vero.
-- =====================================================================

create role anon nologin noinherit;
create role authenticated nologin noinherit;
create role service_role nologin noinherit bypassrls;

grant usage on schema public to anon, authenticated, service_role;

create schema auth;
grant usage on schema auth to anon, authenticated, service_role;

create table auth.users (
  id    uuid primary key default gen_random_uuid(),
  email text
);

-- Come in Supabase: l'utente collegato si legge dal token (claim "sub")
create function auth.uid()
returns uuid
language sql
stable
as $$
  select coalesce(
    nullif(current_setting('request.jwt.claim.sub', true), ''),
    (nullif(current_setting('request.jwt.claims', true), '')::jsonb ->> 'sub')
  )::uuid;
$$;

grant execute on function auth.uid() to anon, authenticated, service_role;

-- ---------------------------------------------------------------------
-- Strumenti per scrivere i test
-- ---------------------------------------------------------------------
create schema test;
grant usage on schema test to anon, authenticated;

-- Entra come un utente (o come visitatore senza login, se p_utente è null)
create function test.entra_come(p_utente uuid)
returns void
language plpgsql
as $$
begin
  perform set_config('request.jwt.claims',
    case when p_utente is null then ''
         else json_build_object('sub', p_utente, 'role', 'authenticated')::text end,
    false);
  if p_utente is null then
    execute 'set role anon';
  else
    execute 'set role authenticated';
  end if;
end;
$$;

-- Torna amministratore del database (fuori dalle regole RLS)
create function test.esci()
returns void
language plpgsql
as $$
begin
  execute 'reset role';
  perform set_config('request.jwt.claims', '', false);
end;
$$;

-- Ferma i test se la condizione è falsa
create function test.verifica(p_condizione boolean, p_messaggio text)
returns void
language plpgsql
as $$
begin
  if p_condizione is distinct from true then
    raise exception 'TEST FALLITO: %', p_messaggio;
  end if;
  raise notice 'ok - %', p_messaggio;
end;
$$;

-- Il comando deve dare errore (permesso negato, regola violata, ...)
create function test.deve_fallire(p_sql text, p_messaggio text)
returns void
language plpgsql
as $$
begin
  begin
    set constraints all immediate;
    execute p_sql;
  exception when others then
    raise notice 'ok - % (errore atteso: %)', p_messaggio, sqlerrm;
    return;
  end;
  raise exception 'TEST FALLITO: % (il comando è riuscito ma doveva fallire)', p_messaggio;
end;
$$;

-- Quante righe tocca un comando (per controllare modifiche bloccate in silenzio)
create function test.righe_toccate(p_sql text)
returns int
language plpgsql
as $$
declare
  n int;
begin
  execute p_sql;
  get diagnostics n = row_count;
  return n;
end;
$$;

grant execute on all functions in schema test to anon, authenticated;
