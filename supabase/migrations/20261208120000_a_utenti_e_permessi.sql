-- =====================================================================
-- Area A – Utenti, ruoli, permessi speciali e registro delle modifiche
-- Riferimenti: PROGETTO.md "Ruoli e visibilità"; SCHEDE_FASE_1.md scheda 1
--
-- Contenuto:
--   * utenti            : nome e stato (attivo) di chi usa l'app
--   * utenti_permessi   : email e i tre interruttori (dati riservati)
--   * utenti_ruoli      : uno o più ruoli per utente
--   * registro_modifiche: chi, quando, prima e dopo, per ogni modifica
--   * funzioni di controllo riusate dalle regole di visibilità (RLS)
--
-- Gli accordi assegnati agli utenti (utenti_accordi) e la regola
-- "può vedere i costi di un accordo" arrivano con l'area B, perché
-- dipendono dalla tabella degli accordi.
--
-- Regole valide per tutto il database:
--   * nessuna cancellazione: a nessuno è concesso DELETE;
--   * nessun accesso a chi non ha fatto il login (ruolo anon);
--   * ogni tabella ha RLS attiva, GRANT espliciti e policy.
-- =====================================================================

-- ---------------------------------------------------------------------
-- Ruoli possibili (elenco chiuso, PROGETTO.md "Cosa può fare ogni ruolo")
-- ---------------------------------------------------------------------
create type public.ruolo_utente as enum (
  'amministratore',
  'report',
  'live',
  'magazzino',
  'spedizioni',
  'vendite',
  'vetrina'   -- usato dalla fase 2 (decisione 4), presente ora nell'elenco
);

-- ---------------------------------------------------------------------
-- Registro delle modifiche (CLAUDE.md regola 5)
-- Lo riempie solo il database, tramite la funzione registra_modifica().
-- ---------------------------------------------------------------------
create table public.registro_modifiche (
  id          bigint generated always as identity primary key,
  quando      timestamptz not null default now(),
  chi         uuid,                       -- utente che ha fatto la modifica (vuoto = sistema)
  tabella     text not null,
  id_riga     text not null,
  operazione  text not null check (operazione in ('inserimento', 'modifica')),
  prima       jsonb,
  dopo        jsonb
);

create index registro_modifiche_tabella_riga_idx
  on public.registro_modifiche (tabella, id_riga, quando);

comment on table public.registro_modifiche is
  'Storico di chi ha cambiato cosa, quando, con valore prima e dopo. Scritto solo dal database.';

-- Funzione generica da collegare come trigger alle tabelle da registrare.
-- Argomenti del trigger: i nomi delle colonne che identificano la riga.
create function public.registra_modifica()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_prima   jsonb;
  v_dopo    jsonb := to_jsonb(new);
  v_chiave  text  := '';
  i         int;
begin
  if tg_op = 'UPDATE' then
    v_prima := to_jsonb(old);
    if v_prima = v_dopo then
      return new;                      -- nessun cambiamento reale: niente da registrare
    end if;
  end if;

  for i in 0 .. tg_nargs - 1 loop
    v_chiave := v_chiave
      || case when i > 0 then '|' else '' end
      || coalesce(v_dopo ->> tg_argv[i], '');
  end loop;

  insert into public.registro_modifiche (chi, tabella, id_riga, operazione, prima, dopo)
  values (
    auth.uid(),
    tg_table_name,
    v_chiave,
    case tg_op when 'INSERT' then 'inserimento' else 'modifica' end,
    v_prima,
    v_dopo
  );
  return new;
end;
$$;

-- ---------------------------------------------------------------------
-- Utenti: dati visibili ai colleghi (nome, attivo)
-- L'id è lo stesso dell'utente di login di Supabase (auth.users).
-- ---------------------------------------------------------------------
create table public.utenti (
  id         uuid primary key references auth.users (id),
  nome       text not null check (btrim(nome) <> ''),
  attivo     boolean not null default true,
  creato_il  timestamptz not null default now()
);

comment on table public.utenti is
  'Chi usa il gestionale. Non si cancella mai: si disattiva (attivo = false).';

-- ---------------------------------------------------------------------
-- Utenti: dati riservati (email e permessi speciali)
-- Separati da "utenti" perché li vedono solo l'interessato e l'Amministratore.
-- ---------------------------------------------------------------------
create table public.utenti_permessi (
  utente_id              uuid primary key references public.utenti (id),
  email                  text not null check (email like '%_@_%'),
  modifica_prezzi        boolean not null default false,
  vede_costi             boolean not null default false,
  rettifiche_inventario  boolean not null default false
);

create unique index utenti_permessi_email_unica
  on public.utenti_permessi (lower(email));

comment on table public.utenti_permessi is
  'Email e interruttori speciali (modifica prezzi, vede costi, rettifiche inventario). Solo l''Amministratore li cambia.';

-- ---------------------------------------------------------------------
-- Ruoli degli utenti. Un ruolo tolto non si cancella: attivo = false.
-- ---------------------------------------------------------------------
create table public.utenti_ruoli (
  utente_id  uuid not null references public.utenti (id),
  ruolo      public.ruolo_utente not null,
  attivo     boolean not null default true,
  primary key (utente_id, ruolo)
);

comment on table public.utenti_ruoli is
  'Ruoli di ogni utente (uno o più). Per togliere un ruolo si mette attivo = false.';

-- ---------------------------------------------------------------------
-- Funzioni di controllo (usate dalle policy di tutte le aree)
-- security definer: leggono le tabelle dei permessi anche se l'utente
-- non può leggerle direttamente.
-- ---------------------------------------------------------------------

-- L'utente collegato esiste ed è attivo?
create function public.utente_attivo()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.utenti u
    where u.id = auth.uid() and u.attivo
  );
$$;

-- L'utente collegato, attivo, ha questo ruolo attivo?
create function public.ha_ruolo(p_ruolo public.ruolo_utente)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.utenti u
    join public.utenti_ruoli r on r.utente_id = u.id
    where u.id = auth.uid()
      and u.attivo
      and r.attivo
      and r.ruolo = p_ruolo
  );
$$;

-- È l'Amministratore?
create function public.e_amministratore()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select public.ha_ruolo('amministratore');
$$;

-- Può scrivere il prezzo di vendita manuale? (Amministratore o interruttore)
create function public.puo_modificare_prezzi()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select public.e_amministratore()
      or exists (
        select 1
        from public.utenti u
        join public.utenti_permessi p on p.utente_id = u.id
        where u.id = auth.uid() and u.attivo and p.modifica_prezzi
      );
$$;

-- Può fare rettifiche inventariali? (Amministratore o interruttore)
create function public.puo_rettificare_inventario()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select public.e_amministratore()
      or exists (
        select 1
        from public.utenti u
        join public.utenti_permessi p on p.utente_id = u.id
        where u.id = auth.uid() and u.attivo and p.rettifiche_inventario
      );
$$;

-- ---------------------------------------------------------------------
-- Sicurezza: deve restare sempre almeno un Amministratore attivo,
-- così nessuno può chiudere fuori tutti per errore.
-- ---------------------------------------------------------------------
create function public.controlla_amministratore_rimasto()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if not exists (
    select 1
    from public.utenti u
    join public.utenti_ruoli r on r.utente_id = u.id
    where u.attivo and r.attivo and r.ruolo = 'amministratore'
  ) and exists (select 1 from public.utenti_ruoli where ruolo = 'amministratore') then
    raise exception 'Deve restare almeno un Amministratore attivo';
  end if;
  return null;
end;
$$;

create constraint trigger amministratore_rimasto_ruoli
  after update on public.utenti_ruoli
  deferrable initially deferred
  for each row execute function public.controlla_amministratore_rimasto();

create constraint trigger amministratore_rimasto_utenti
  after update on public.utenti
  deferrable initially deferred
  for each row execute function public.controlla_amministratore_rimasto();

-- Chiavi che non devono cambiare dopo l'inserimento
create function public.blocca_cambio_chiave()
returns trigger
language plpgsql
set search_path = ''
as $$
declare
  i int;
begin
  for i in 0 .. tg_nargs - 1 loop
    if (to_jsonb(old) -> tg_argv[i]) is distinct from (to_jsonb(new) -> tg_argv[i]) then
      raise exception 'Il campo % non si può modificare', tg_argv[i];
    end if;
  end loop;
  return new;
end;
$$;

create trigger utenti_chiave_fissa
  before update on public.utenti
  for each row execute function public.blocca_cambio_chiave('id', 'creato_il');

create trigger utenti_permessi_chiave_fissa
  before update on public.utenti_permessi
  for each row execute function public.blocca_cambio_chiave('utente_id');

create trigger utenti_ruoli_chiave_fissa
  before update on public.utenti_ruoli
  for each row execute function public.blocca_cambio_chiave('utente_id', 'ruolo');

-- ---------------------------------------------------------------------
-- Registro delle modifiche su utenti, permessi e ruoli
-- ---------------------------------------------------------------------
create trigger utenti_registro
  after insert or update on public.utenti
  for each row execute function public.registra_modifica('id');

create trigger utenti_permessi_registro
  after insert or update on public.utenti_permessi
  for each row execute function public.registra_modifica('utente_id');

create trigger utenti_ruoli_registro
  after insert or update on public.utenti_ruoli
  for each row execute function public.registra_modifica('utente_id', 'ruolo');

-- ---------------------------------------------------------------------
-- Permessi (GRANT): nessuno può cancellare, anon non vede nulla
-- ---------------------------------------------------------------------
revoke all on table
  public.utenti, public.utenti_permessi, public.utenti_ruoli, public.registro_modifiche
from anon, authenticated;

grant select on table public.utenti to authenticated;
grant insert (id, nome, attivo) on table public.utenti to authenticated;
grant update (nome, attivo)     on table public.utenti to authenticated;

grant select on table public.utenti_permessi to authenticated;
grant insert (utente_id, email, modifica_prezzi, vede_costi, rettifiche_inventario)
  on table public.utenti_permessi to authenticated;
grant update (email, modifica_prezzi, vede_costi, rettifiche_inventario)
  on table public.utenti_permessi to authenticated;

grant select on table public.utenti_ruoli to authenticated;
grant insert (utente_id, ruolo, attivo) on table public.utenti_ruoli to authenticated;
grant update (attivo)                   on table public.utenti_ruoli to authenticated;

grant select on table public.registro_modifiche to authenticated;

-- Le funzioni non sono eseguibili da chi non ha fatto il login
revoke execute on function
  public.registra_modifica(),
  public.controlla_amministratore_rimasto(),
  public.blocca_cambio_chiave(),
  public.utente_attivo(),
  public.ha_ruolo(public.ruolo_utente),
  public.e_amministratore(),
  public.puo_modificare_prezzi(),
  public.puo_rettificare_inventario()
from public, anon;

grant execute on function
  public.utente_attivo(),
  public.ha_ruolo(public.ruolo_utente),
  public.e_amministratore(),
  public.puo_modificare_prezzi(),
  public.puo_rettificare_inventario()
to authenticated;

-- ---------------------------------------------------------------------
-- Regole di visibilità (RLS)
-- ---------------------------------------------------------------------
alter table public.utenti             enable row level security;
alter table public.utenti_permessi    enable row level security;
alter table public.utenti_ruoli       enable row level security;
alter table public.registro_modifiche enable row level security;

-- utenti: ogni utente attivo vede nomi e stato dei colleghi
-- (servono per "chi ha registrato", streamer, approvatori)
create policy utenti_lettura on public.utenti
  for select to authenticated
  using (public.utente_attivo());

create policy utenti_inserimento on public.utenti
  for insert to authenticated
  with check (public.e_amministratore());

create policy utenti_modifica on public.utenti
  for update to authenticated
  using (public.e_amministratore())
  with check (public.e_amministratore());

-- utenti_permessi: ognuno vede i propri, l'Amministratore tutti
create policy utenti_permessi_lettura on public.utenti_permessi
  for select to authenticated
  using ((utente_id = auth.uid() and public.utente_attivo()) or public.e_amministratore());

create policy utenti_permessi_inserimento on public.utenti_permessi
  for insert to authenticated
  with check (public.e_amministratore());

create policy utenti_permessi_modifica on public.utenti_permessi
  for update to authenticated
  using (public.e_amministratore())
  with check (public.e_amministratore());

-- utenti_ruoli: ognuno vede i propri, l'Amministratore tutti
create policy utenti_ruoli_lettura on public.utenti_ruoli
  for select to authenticated
  using ((utente_id = auth.uid() and public.utente_attivo()) or public.e_amministratore());

create policy utenti_ruoli_inserimento on public.utenti_ruoli
  for insert to authenticated
  with check (public.e_amministratore());

create policy utenti_ruoli_modifica on public.utenti_ruoli
  for update to authenticated
  using (public.e_amministratore())
  with check (public.e_amministratore());

-- registro_modifiche: lo legge solo l'Amministratore; nessuno lo scrive a mano
create policy registro_modifiche_lettura on public.registro_modifiche
  for select to authenticated
  using (public.e_amministratore());
