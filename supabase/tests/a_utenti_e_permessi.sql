-- =====================================================================
-- Test area A – utenti, ruoli, permessi speciali, registro modifiche
-- Ogni test eseguito in una transazione annullata alla fine (nessun residuo).
-- =====================================================================
begin;

-- Utenti di prova (come se fossero stati creati nel login di Supabase)
insert into auth.users (id, email) values
  ('00000000-0000-0000-0000-00000000000a', 'giovanni@prova.test'),
  ('00000000-0000-0000-0000-00000000000b', 'magazzino@prova.test'),
  ('00000000-0000-0000-0000-00000000000c', 'report@prova.test'),
  ('00000000-0000-0000-0000-00000000000d', 'ex@prova.test'),
  ('00000000-0000-0000-0000-00000000000e', 'nuovo@prova.test');

-- Primo Amministratore: si crea dall'editor SQL di Supabase (fuori dalle regole)
insert into public.utenti (id, nome) values
  ('00000000-0000-0000-0000-00000000000a', 'Giovanni');
insert into public.utenti_permessi (utente_id, email) values
  ('00000000-0000-0000-0000-00000000000a', 'giovanni@prova.test');
insert into public.utenti_ruoli (utente_id, ruolo) values
  ('00000000-0000-0000-0000-00000000000a', 'amministratore');

-- ---------------------------------------------------------------------
-- 1. L'Amministratore crea gli altri utenti dall'app
-- ---------------------------------------------------------------------
select test.entra_come('00000000-0000-0000-0000-00000000000a');

select test.verifica(public.e_amministratore(), 'Giovanni è riconosciuto come Amministratore');

insert into public.utenti (id, nome) values
  ('00000000-0000-0000-0000-00000000000b', 'Marco Magazzino'),
  ('00000000-0000-0000-0000-00000000000c', 'Paola Report'),
  ('00000000-0000-0000-0000-00000000000d', 'Ex collaboratore');
insert into public.utenti_permessi (utente_id, email, rettifiche_inventario) values
  ('00000000-0000-0000-0000-00000000000b', 'magazzino@prova.test', true),
  ('00000000-0000-0000-0000-00000000000c', 'report@prova.test',    false),
  ('00000000-0000-0000-0000-00000000000d', 'ex@prova.test',        false);
insert into public.utenti_ruoli (utente_id, ruolo) values
  ('00000000-0000-0000-0000-00000000000b', 'magazzino'),
  ('00000000-0000-0000-0000-00000000000c', 'report'),
  ('00000000-0000-0000-0000-00000000000c', 'live'),
  ('00000000-0000-0000-0000-00000000000d', 'vendite');

select test.verifica((select count(*) from public.utenti) = 4, 'L''Amministratore vede tutti e 4 gli utenti');
select test.verifica((select count(*) from public.utenti_permessi) = 4, 'L''Amministratore vede le email e i permessi di tutti');

select test.deve_fallire(
  $$insert into public.utenti_permessi (utente_id, email) values ('00000000-0000-0000-0000-00000000000e', 'GIOVANNI@prova.test')$$,
  'Email già usata (anche con maiuscole diverse) rifiutata');

-- Disattivazione di un utente: non si cancella
update public.utenti set attivo = false where id = '00000000-0000-0000-0000-00000000000d';

select test.deve_fallire(
  $$delete from public.utenti where id = '00000000-0000-0000-0000-00000000000d'$$,
  'Nemmeno l''Amministratore può cancellare un utente');
select test.deve_fallire(
  $$delete from public.utenti_ruoli where utente_id = '00000000-0000-0000-0000-00000000000c'$$,
  'Un ruolo non si cancella: si disattiva');
select test.deve_fallire(
  $$update public.utenti_ruoli set ruolo = 'amministratore' where utente_id = '00000000-0000-0000-0000-00000000000b'$$,
  'Il ruolo di una riga esistente non si cambia (si aggiunge una riga nuova)');

-- Non si può restare senza Amministratore
select test.deve_fallire(
  $$update public.utenti_ruoli set attivo = false where utente_id = '00000000-0000-0000-0000-00000000000a' and ruolo = 'amministratore'$$,
  'Non si può togliere il ruolo all''ultimo Amministratore');
select test.deve_fallire(
  $$update public.utenti set attivo = false where id = '00000000-0000-0000-0000-00000000000a'$$,
  'Non si può disattivare l''ultimo Amministratore');

-- ---------------------------------------------------------------------
-- 2. Un utente del Magazzino
-- ---------------------------------------------------------------------
select test.entra_come('00000000-0000-0000-0000-00000000000b');

select test.verifica(not public.e_amministratore(), 'Marco non è Amministratore');
select test.verifica(public.ha_ruolo('magazzino'), 'Marco ha il ruolo Magazzino');
select test.verifica(not public.ha_ruolo('report'), 'Marco non ha il ruolo Report');
select test.verifica(public.puo_rettificare_inventario(), 'Marco ha l''interruttore Rettifiche inventario');
select test.verifica(not public.puo_modificare_prezzi(), 'Marco non può modificare i prezzi');

select test.verifica((select count(*) from public.utenti) = 4, 'Marco vede i nomi dei colleghi');
select test.verifica((select count(*) from public.utenti_permessi) = 1, 'Marco vede solo la propria email e i propri permessi');
select test.verifica((select count(*) from public.utenti_ruoli) = 1, 'Marco vede solo i propri ruoli');
select test.verifica((select count(*) from public.registro_modifiche) = 0, 'Marco non vede il registro delle modifiche');

select test.verifica(
  test.righe_toccate($$update public.utenti_permessi set modifica_prezzi = true where utente_id = '00000000-0000-0000-0000-00000000000b'$$) = 0,
  'Marco non può darsi da solo il permesso Modifica prezzi');
select test.deve_fallire(
  $$insert into public.utenti_ruoli (utente_id, ruolo) values ('00000000-0000-0000-0000-00000000000b', 'amministratore')$$,
  'Marco non può darsi il ruolo Amministratore');
select test.deve_fallire(
  $$insert into public.registro_modifiche (tabella, id_riga, operazione) values ('x', 'y', 'modifica')$$,
  'Nessuno può scrivere a mano nel registro');

-- ---------------------------------------------------------------------
-- 3. Utente disattivato: non vede più nulla, anche se ha ancora il login
-- ---------------------------------------------------------------------
select test.entra_come('00000000-0000-0000-0000-00000000000d');

select test.verifica(not public.ha_ruolo('vendite'), 'L''utente disattivato perde subito il ruolo Vendite');
select test.verifica((select count(*) from public.utenti) = 0, 'L''utente disattivato non vede gli utenti');
select test.verifica((select count(*) from public.utenti_permessi) = 0, 'L''utente disattivato non vede i propri permessi');

-- ---------------------------------------------------------------------
-- 4. Visitatore senza login (anon): nessun accesso
-- ---------------------------------------------------------------------
select test.entra_come(null);

select test.deve_fallire($$select * from public.utenti$$,             'Senza login non si leggono gli utenti');
select test.deve_fallire($$select * from public.utenti_permessi$$,    'Senza login non si leggono i permessi');
select test.deve_fallire($$select * from public.registro_modifiche$$, 'Senza login non si legge il registro');
select test.deve_fallire($$select public.e_amministratore()$$,        'Senza login non si usano le funzioni di controllo');

-- ---------------------------------------------------------------------
-- 5. Registro delle modifiche
-- ---------------------------------------------------------------------
select test.entra_come('00000000-0000-0000-0000-00000000000a');

update public.utenti_permessi set modifica_prezzi = true
  where utente_id = '00000000-0000-0000-0000-00000000000c';
update public.utenti_permessi set modifica_prezzi = true          -- stesso valore: nessuna riga nuova
  where utente_id = '00000000-0000-0000-0000-00000000000c';

select test.verifica(
  (select count(*) from public.registro_modifiche
    where tabella = 'utenti_permessi'
      and id_riga = '00000000-0000-0000-0000-00000000000c'
      and operazione = 'modifica') = 1,
  'Una modifica reale ai permessi crea una sola riga nel registro');

select test.verifica(
  (select (prima ->> 'modifica_prezzi')::boolean = false
      and (dopo  ->> 'modifica_prezzi')::boolean = true
      and chi = '00000000-0000-0000-0000-00000000000a'
   from public.registro_modifiche
   where tabella = 'utenti_permessi' and operazione = 'modifica'
     and id_riga = '00000000-0000-0000-0000-00000000000c'),
  'Il registro conserva chi, valore prima e valore dopo');

select test.verifica(
  (select count(*) from public.registro_modifiche
    where tabella = 'utenti_ruoli' and id_riga = '00000000-0000-0000-0000-00000000000c|live') = 1,
  'Anche l''assegnazione di un ruolo è nel registro');

select test.verifica(
  (select count(*) from public.registro_modifiche
    where tabella = 'utenti' and id_riga = '00000000-0000-0000-0000-00000000000d' and operazione = 'modifica'
      and dopo ->> 'attivo' = 'false') = 1,
  'La disattivazione di un utente è nel registro');

select test.esci();
rollback;
