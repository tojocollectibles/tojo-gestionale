# Gestionale ToJo – istruzioni per Claude Code

## Il progetto
Web app gestionale per ToJo Collectibles (carte collezionabili, vendite TikTok Shop e altri canali).
Tutte le regole di business sono in:

- `docs/PROGETTO.md` – documento di progetto (entità, accordi, magazzini, costi, prezzi, live, cassa, ruoli, fasi)
- `docs/SCHEDE_FASE_1.md` – schede delle funzioni della fase 1 (campi, controlli, cosa succede al salvataggio)
- `docs/esempi/export_tiktok_esempio.csv` – export reale "Tutti ordine" di TikTok Shop, con i dati personali oscurati

Questi documenti sono la fonte di verità. Se una regola manca o è ambigua, chiedi: non inventarla.

## Chi è l'utente
Giovanni, founder. Conosce bene Excel (pivot, un po' di Power Query) ma non programma.

- Parla e scrivi sempre in italiano semplice, senza gergo tecnico non spiegato.
- Prima di una modifica grande (nuove tabelle, cambi di struttura) proponi un piano breve e aspetta l'ok.
- Alla fine di ogni lavoro spiega cosa è cambiato e come provarlo, in pochi punti.

## Stack
- Database, login e permessi: Supabase (Postgres, Auth, Row Level Security)
- App web: Next.js con TypeScript, utilizzabile da telefono (mobile first)
- Pubblicazione: Railway, collegato a questo repository GitHub
- Interfaccia in italiano; importi in euro con virgola decimale

## Regole tecniche da rispettare sempre
1. **Permessi nel database**: ogni tabella ha la Row Level Security attiva. La visibilità per accordo e ruolo descritta nel documento si applica con policy RLS, non solo nelle schermate.
2. **Regole come dati**: quote dei soci, compensi streamer, parametri dei canali, percentuale Wise e simili stanno in tabelle con data di inizio validità. Mai valori fissi nel codice. I calcoli passati usano i valori validi alla loro data.
3. **Giacenza = somma dei movimenti**: nessuna giacenza scritta a mano. Ogni movimento ha utente, data, magazzino, accordo, prodotto, quantità, costo.
4. **Importi**: tipo `numeric` in Postgres (mai float). Imponibile e IVA sempre separati.
5. **Storico**: nessuna cancellazione fisica di utenti, prodotti, ordini o movimenti. Si disattiva o si storna. Le modifiche a prezzi, permessi e parametri finiscono in un registro (chi, quando, prima, dopo).
6. **Import TikTok idempotente**: la riga è identificata da Order ID + SKU ID; i movimenti nascono solo dai cambi di stato (scheda 9). Ricaricare lo stesso file non deve mai cambiare la giacenza.
7. **Migrazioni**: ogni modifica al database è un file SQL in `supabase/migrations/`, versionato. Nel progetto Supabase la RLS si attiva da sola sulle nuove tabelle, ma l'accesso automatico delle nuove tabelle alla Data API è disattivato: ogni migrazione che crea una tabella deve concedere esplicitamente i permessi (GRANT ai ruoli `authenticated` e, dove serve, `anon`) e creare le policy RLS. Una tabella senza GRANT o senza policy non è leggibile dall'app.
8. **Segreti**: nessuna chiave o password nel repository. Usa `.env.local` (in `.gitignore`) e le variabili d'ambiente di Railway. La chiave `service_role` di Supabase non va mai nel codice del browser.
9. **Test**: test automatici per i calcoli che contano – costo medio ponderato, ripartizione dei costi reali, prezzo minimo (22% e regime del margine), commissione streamer metodo A e B, ricavo riga per riga dell'export, idempotenza dell'import – usando gli esempi numerici del documento e il CSV di esempio.

## Modo di lavorare
- Si lavora solo sulla **fase 1** finché Giovanni non dice di passare alla fase 2.
- Ogni lavoro su un branch, con una pull request da far rivedere a Giovanni.
- Passi piccoli e verificabili: prima lo schema del database, poi una funzione alla volta seguendo l'ordine delle schede.
- Se trovi una contraddizione tra i documenti, segnalala invece di scegliere da solo.
