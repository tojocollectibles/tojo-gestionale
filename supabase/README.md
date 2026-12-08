# Database (Supabase)

## Cartelle
- `migrations/` – le modifiche al database, una per file, da applicare in ordine di nome (il nome inizia con data e ora).
- `tests/` – i test automatici delle regole: `tests/esegui_test.sh` crea un database di prova temporaneo, applica tutte le migrazioni e controlla chi vede e chi può modificare cosa. `tests/supporto/finto_supabase.sql` serve solo ai test: **non va mai applicato al progetto Supabase vero**.

## Applicare le migrazioni a un progetto Supabase
1. Nel progetto Supabase apri **SQL Editor**.
2. Incolla il contenuto di ogni file di `migrations/`, nell'ordine dei nomi, ed esegui con **Run**.

## Creare il primo Amministratore (una volta sola)
L'app non permette a nessuno di darsi da solo il ruolo di Amministratore, quindi il primo si crea a mano:

1. In Supabase, **Authentication → Users → Add user**: inserisci la tua email e una password (oppure invia l'invito).
2. Copia l'**User UID** dell'utente appena creato.
3. Nello **SQL Editor** esegui, sostituendo i due valori tra `< >`:

```sql
insert into public.utenti (id, nome) values ('<User UID>', 'Giovanni');
insert into public.utenti_permessi (utente_id, email) values ('<User UID>', '<la tua email>');
insert into public.utenti_ruoli (utente_id, ruolo) values ('<User UID>', 'amministratore');
```

Da quel momento gli altri utenti li crei tu dall'app (scheda 1).
