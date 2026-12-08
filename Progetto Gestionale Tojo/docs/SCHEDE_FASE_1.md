# Schede delle funzioni – Fase 1

Ogni scheda dice chi usa la funzione, quali campi si compilano, quali controlli fa l'app e cosa succede al salvataggio. Le regole di fondo sono nel documento di progetto; qui c'è solo come si traducono in schermate.

## 1. Utente e permessi

**Chi la usa**: solo l'Amministratore.

| Campo | Obbligatorio | Note |
| --- | --- | --- |
| Nome e cognome | Sì |  |
| Email | Sì | Serve per il login; l'utente riceve un invito |
| Ruoli | Sì, almeno uno | Report, Live, Magazzino, Spedizioni, Vendite, Vetrina (più di uno) |
| Accordi | Sì, almeno uno | Accordi su cui lavora; con il ruolo Report ne vede anche costi, margini e quote |
| Magazzini | Solo per il ruolo Vetrina (fase 2) | Magazzini visibili (VetrinaLuigi) |
| Streamer | No | Se fa live: collegamento alla sua tariffa |
| Modifica prezzi | No | Interruttore |
| Vede costi | No | Interruttore |
| Rettifiche inventario | No | Interruttore |
| Attivo | Sì | Disattivare blocca il login senza cancellare lo storico |

**Controlli**: email non già usata; un utente senza almeno un accordo non può essere salvato.

**Al salvataggio**: i permessi valgono subito; ogni modifica a ruoli, accordi e interruttori resta nel registro (chi, quando, prima e dopo). Un utente non si cancella mai: si disattiva.

## 2. Impostazioni

**Chi la usa**: solo l'Amministratore. Sono elenchi semplici; ogni valore che entra nei calcoli ha una data di inizio validità, e cambiarlo crea una nuova versione invece di sovrascrivere la vecchia.

| Elenco | Campi | Con data di validità |
| --- | --- | --- |
| Entità | Nome | No |
| Accordi | Nome, entità, tipo (di merce o di vendita), canali a cui si applica (solo accordi di vendita), partecipanti con quota % | Sì, le quote |
| Magazzini | Nome, accordi ammessi, esterno sì/no | No |
| Canali | Nome, stato, ricarico r, commissione c, costo fisso S, soglia di S, cassa proposta, regola di incasso | Sì, i parametri |
| Fornitori | Nome, paese, valuta abituale, note | No |
| Casse | Nome, attiva sì/no | No |
| Streamer | Utente, entità, compenso fisso a live, compenso orario, fasce di commissione, metodo A/B | Sì, il compenso |
| Parametri generali | Percentuale Wise prevista, IVA prevista all'importazione | Sì |
| Fandom | Nome | No |
| Priorità di scarico | Per ogni account TikTok, l'ordine in cui proporre accordi e magazzini per le vendite shop (es. Tojo 100% in UfficioTojo, poi TojoMilano, poi Tojo-Francesco) | No |

**Controlli**: le quote di un accordo sommano a 100%; un accordo di vendita deve avere almeno un canale; un magazzino deve ammettere almeno un accordo.

**Al salvataggio**: un parametro cambiato vale dalla sua data di inizio; le vendite e le live già registrate prima di quella data restano calcolate con il valore precedente.

## 3. Scheda prodotto

**Chi la usa**: Amministratore, Report, Magazzino per creare e modificare; tutti per consultare.

| Campo | Obbligatorio | Note |
| --- | --- | --- |
| SKU | Automatico | Assegnata dall'app: TJ + 6 cifre progressive, senza trattini o simboli (es. TJ000123). Non modificabile |
| Descrizione | Sì | Uguale a quella del TikTok Shop, per l'abbinamento |
| Tipo | Sì | Da elenco chiuso (vedi Tipi di prodotto nel documento di progetto): bustina, box, display, case, bundle, tin, collezione, kit prerelease, mystery, rivista, rivista con carta, carta singola, carta gradata, blind box, figure, plush, folder, accessori, articolo collezionabile |
| Fandom | Sì | Da elenco, con possibilità di aggiungerne |
| Lingua | Sì | Da elenco |
| Gestione | Sì | A quantità o a pezzo unico; proposta in base al tipo |
| Bustine contenute | Solo tipi che contengono bustine | Numero intero |
| Prodotto contenuto | No | SKU e quantità del prodotto contenuto (es. display → 24 bustine) |
| Voto e numero certificato | Solo gradate | Per i pezzi unici |
| SKU ID TikTok collegati | No | Elenco; si aggiungono dall'abbinamento o a mano |
| Attivo | Sì | Un prodotto non si cancella: si disattiva |

La scheda mostra anche, in sola lettura: giacenza fisica e disponibile per magazzino e accordo, costo medio (solo a chi vede i costi), prezzo minimo e manuale per canale.

**Controlli**: descrizione non già usata da un altro prodotto attivo; uno SKU ID TikTok può essere collegato a un solo prodotto.

**Al salvataggio**: se cambia la descrizione, l'app avvisa che l'abbinamento per descrizione con TikTok smetterà di funzionare finché non si aggiorna anche lo shop (restano validi gli SKU ID già collegati).

## 4. Ordine fornitore

**Chi la usa**: Amministratore e Report (solo per i propri accordi).

**Testata**

| Campo | Obbligatorio | Note |
| --- | --- | --- |
| Numero ordine | Automatico | Progressivo |
| Fornitore | Sì | Da elenco |
| Data ordine | Sì | Proposta: oggi |
| Entità e accordo | Sì | Solo accordi di merce |
| Magazzino di destinazione | Sì | Solo magazzini che ammettono l'accordo |
| Valuta | Sì | EUR o JPY |
| Cambio JPY/EUR | Se JPY | Cambio del giorno dell'ordine, inserito a mano |
| Spedizione prevista | No | Imponibile; IVA calcolata al 22% |
| Cassa di pagamento e data | No | Da fase 2; in fase 1 solo annotazione |
| Riferimento fornitore, tracking | No |  |

**Righe**

| Campo | Obbligatorio | Note |
| --- | --- | --- |
| Prodotto | Sì | Ricerca per descrizione o SKU; si può creare un prodotto nuovo al volo |
| Quantità | Sì |  |
| Prezzo unitario imponibile | Sì | Nella valuta dell'ordine |
| Regime IVA | Sì | 22%, margine, senza IVA; proposto in base al fornitore |

**Calcolati e mostrati**: per ogni riga e per l'ordine, imponibile merce in euro, commissione Wise prevista (solo JPY), spedizione, dazio previsto 0, IVA prevista, costo pieno IVA inclusa, costo per pezzo e per bustina.

**Controlli**: almeno una riga; quantità e prezzi maggiori di zero; cambio obbligatorio se la valuta è JPY.

**Al salvataggio**: stato Ordinato; l'ordine compare nel report Materiale in arrivo. Il magazzino non cambia. L'ordine si può modificare finché non c'è la prima entrata merce.

## 5. Entrata merce

**Chi la usa**: Magazzino (e Amministratore). Pensata per il telefono.

**Come si apre**: dal report Materiale in arrivo si sceglie l'ordine; l'app mostra le righe con la quantità ancora da ricevere.

| Campo | Obbligatorio | Note |
| --- | --- | --- |
| Data di arrivo | Sì | Proposta: oggi |
| Magazzino | Sì | Proposto quello dell'ordine, modificabile |
| Quantità arrivata, per riga | Sì | Proposta: quantità ancora da ricevere |
| Di cui danneggiati, per riga | No |  |
| Pezzi unici | Per le righe a pezzo unico | Un rigo per pezzo (es. numero certificato) |
| Note e foto | No | Utili per danni e reclami |

**Controlli**: la quantità arrivata non può superare quella ancora da ricevere senza conferma esplicita ("arrivato più del previsto").

**Al salvataggio**:

- carico in magazzino dei pezzi integri al costo previsto, con ricalcolo del costo medio della SKU;
- i danneggiati entrano come prodotto usato (o restano come differenza da chiudere);
- lo stato dell'ordine passa a Ricevuto in parte o Ricevuto;
- le differenze (mancanti, danneggiati) restano aperte nell'ordine finché qualcuno non le chiude come: arriva dopo, rimborso fornitore, perdita.

## 6. Fattura reale dello spedizioniere

**Chi la usa**: Amministratore e Report (solo per i propri accordi).

**Come si apre**: dall'ordine fornitore, pulsante "Inserisci costi reali".

| Campo | Obbligatorio | Note |
| --- | --- | --- |
| Spedizioniere e numero fattura | Sì |  |
| Data fattura | Sì |  |
| Spedizione imponibile | Sì | Anche 0 |
| IVA sulla spedizione | Sì | Anche 0 |
| Dazio | Sì | Anche 0 |
| IVA all'importazione | Sì | Anche 0 |
| Commissione Wise reale | Se JPY | Importo in euro |
| Allegato | No | PDF della fattura |

**Calcolati e mostrati prima di salvare**: ripartizione di ogni voce tra le righe in proporzione all'imponibile, nuovo costo per pezzo e per bustina, confronto previsto/reale riga per riga, e l'elenco delle vendite già fatte il cui margine cambierà.

**Controlli**: si può inserire una sola fattura reale per ordine (correggibile solo dall'Amministratore).

**Al salvataggio**:

- i costi previsti restano conservati, quelli reali diventano quelli usati nei calcoli;
- ricalcolo del costo medio delle SKU coinvolte;
- ricalcolo all'indietro del margine delle vendite, delle live e delle quote già registrate con quei pezzi, con registro del ricalcolo;
- se tutta la merce è arrivata, lo stato dell'ordine passa a Chiuso.

## 7. Movimenti semplici

Cinque funzioni con la stessa struttura: prodotto, quantità, da dove a dove, note. Ognuna registra utente e data.

| Funzione | Chi la usa | Campi specifici | Al salvataggio |
| --- | --- | --- | --- |
| Trasferimento | Magazzino, Amministratore | Magazzino di partenza e di arrivo, prodotto, quantità | La merce cambia magazzino, stesso accordo e stesso costo |
| Richiesta di passaggio tra entità | Tutti | Prodotto, quantità, accordo e magazzino di partenza, accordo e magazzino di arrivo (deve ammettere l'accordo di arrivo), motivo | Stato "in attesa"; notifica a chi può approvare. Con l'approvazione la merce cambia accordo al costo medio; se rifiutata, resta dov'è |
| Invio a grading | Magazzino, Amministratore | Carte (pezzi unici o quantità), società di grading, data, costo previsto del grading | Le carte passano allo stato "in grading" e non sono vendibili |
| Rientro da grading | Magazzino, Amministratore | Carte rientrate, voto e numero certificato, costo reale del grading | Per ogni carta nasce un pezzo unico sotto la SKU della carta gradata (una SKU per carta, es. "Pikachu 151 JAP gradata"; i pezzi hanno voto, certificato e prezzo propri), con costo = costo carta + quota del costo di grading |
| Rettifica inventariale | Solo con il permesso "rettifiche inventario" | Magazzino, prodotto, quantità contata, motivo (conteggio, smarrimento, errore di carico, altro) | L'app calcola la differenza con la giacenza; la differenza entra a costo medio nel report delle differenze inventariali |

**Controlli comuni**: non si può spostare o scaricare più della giacenza disponibile; la richiesta di passaggio la approva l'Amministratore o un utente Report dell'accordo che cede.

## 8. Trasformazione

**Chi la usa**: Amministratore, Report, Live, Magazzino (sulla merce dei propri accordi).

| Campo | Obbligatorio | Note |
| --- | --- | --- |
| Tipo | Sì | Apertura box, composizione (mystery), altro |
| Magazzino e accordo | Sì | Entrata e uscita nello stesso accordo |
| Prodotti in uscita | Sì | Prodotto e quantità, una o più righe |
| Prodotti in entrata | Sì | Prodotto e quantità, una o più righe; si può creare il prodotto al volo (es. una nuova mystery) |
| Ripartizione del costo | Sì | In parti uguali per pezzo (proposta) o importi a mano |
| Note | No |  |

**Scorciatoia per l'apertura box**: scelto un box che ha il campo "prodotto contenuto", l'app propone da sola le righe in entrata (es. 1 box OP18 → 24 bustine OP18).

**Controlli**: il costo totale in entrata deve essere uguale a quello in uscita; non si può far uscire più della giacenza disponibile.

**Al salvataggio**: scarico dei prodotti in uscita al costo medio, carico di quelli in entrata con il costo ripartito, ricalcolo del costo medio delle SKU in entrata. Nessun effetto sul margine.

## 9. Import export TikTok e abbinamento

**Chi la usa**: Amministratore, Report, Spedizioni.

**Cosa si fa**: si carica il file CSV esportato dal Seller Centre ("Tutti ordine"). Lo stesso file si può caricare più volte, o file che si sovrappongono: ogni riga è riconosciuta da ID ordine e SKU ID, quindi gli ordini già presenti si aggiornano invece di duplicarsi.

**Colonne del file e uso** (nomi esatti come nell'export "Tutti ordine" del 3 dicembre 2026):

| Colonna del CSV | Uso nel gestionale |
| --- | --- |
| Order ID | Numero ordine TikTok; con SKU ID identifica la riga |
| Order Status | Stato: Da spedire, Spediti, Completati, Annullati |
| Order Substatus | Dettaglio: In attesa di spedizione, In attesa di ritiro, In transito, Consegnato, Completati, Annullati |
| Cancelation/Return Type | Cancel = annullamento; Return/Refund = reso |
| SKU ID | Abbinamento memorizzato al prodotto |
| Seller SKU | Nelle aste: numero del lotto |
| Product Name | Abbinamento per descrizione; riconoscimento delle aste |
| Variation | Nelle aste: numero del lotto |
| Quantity | Quantità venduta |
| Sku Quantity of return | Quantità resa |
| SKU Unit Original Price, SKU Subtotal Before Discount | Prezzo di listino della riga |
| SKU Platform Discount | Sconto pagato da TikTok: non riduce il nostro ricavo |
| SKU Seller Discount | Sconto pagato da noi: riduce il ricavo |
| SKU Subtotal After Discount | Prezzo pagato dal cliente per la riga |
| Original Shipping Fee, Shipping Fee After Discount, Shipping Fee Seller Discount, Shipping Fee Platform Discount | Spedizione pagata dal cliente e parte a nostro carico |
| Taxes, Product Tax Amount, Product Tax Rate, Shipping Tax Amount, Shipping Tax Rate | Solo controllo; l'IVA si calcola dal regime del pezzo |
| Order Amount | Totale dell'ordine, ripetuto su ogni riga: si legge una volta per ordine, non si somma |
| Order Refund Amount | Importo rimborsato al cliente |
| Created Time, Paid Time, RTS Time, Shipped Time, Delivered Time, Cancelled Time | Date dell'ordine; Delivered Time decide l'incasso previsto |
| Cancel By, Cancel Reason | Motivo dell'annullamento |
| Tracking ID, Shipping Provider Name, Delivery Option, Package ID | Spedizione |
| Buyer Username, Country, Province | Cliente |
| Order Channel | LIVE, Product cards, Videos |
| Creator Handle | Account che ha venduto: entità e sessione live |

**Calcolo del ricavo, riga per riga**:

- ricavo della riga = SKU Unit Original Price × Quantity − SKU Seller Discount (lo sconto della piattaforma lo paga TikTok);
- spedizione a nostro carico = Shipping Fee Seller Discount, che però è un valore dell'ordine ripetuto su ogni riga: si prende una volta per Order ID e si divide tra le righe in proporzione al ricavo;
- Order Amount e le altre colonne di totale servono solo come controllo.

**Colonne non importate**, per non conservare dati personali che non servono: Recipient, Phone #, Email, City, Zipcode, Street Name, House Name or Number, Buyer Message, Payment Method, Weight(kg), Product Category, Seller Note, Region, Fulfillment Type, Warehouse Name, Normal or Pre-order.

**Formati da gestire**: date come 12/03/2026 1:21:47 AM (mese/giorno/anno, ora a 12 ore); importi come "20,81 EUR" (virgola decimale e valuta nel testo); spazi in coda a ID e codici; righe di un pacco con più prodotti nello stesso Package ID.

Per lo sviluppo si usa come esempio un export reale, con i dati personali già oscurati da TikTok.

**Come si classifica ogni riga**:

| Caso | Riconosciuto da | Cosa succede |
| --- | --- | --- |
| Asta in live | SKU ID TikTok segnato come "asta" (si segna una volta, come l'abbinamento memorizzato; la prima volta la riga va in "da abbinare" e lo si indica lì) | Ricavo attribuito alla sessione live dello stesso account e orario; nessuno scarico (lo fa lo streamer) |
| Shop | SKU ID non segnato come asta | Abbinamento al prodotto: prima per descrizione, poi per SKU ID memorizzato; se non trova, va in "da abbinare" |

**Entità e accordo**: per le righe d'asta l'entità la decide l'account (Creator Handle), perché la merce la scarica lo streamer della live di quell'account (pokealbepep → PokeAlb, tojocollectibles → Tojo). Per le righe shop il margine segue la merce scaricata: accordo e magazzino della riga, qualunque account abbia fatto la vendita (live, video o scheda prodotto); l'account resta come informazione. Le righe shop senza Creator Handle che non trovano un accordo proponibile restano nello stato "accordo da assegnare" finché l'Amministratore non lo indica; un elenco le mostra.

**Al salvataggio dell'import**, per ogni ordine:

- **Da spedire**: ordine creato, merce impegnata, compare in Spedizioni da fare;
- **Spedito o Completato**: scarico della merce al costo medio, margine calcolato con la commissione del canale e la spedizione reale a carico dall'export (il costo fisso S serve solo al prezzo minimo);
- **Delivered Time presente**: incasso previsto il lunedì successivo;
- **Annullato prima della spedizione**: impegno liberato; annullato dopo: diventa un reso da classificare.

**Import ripetuti, nessun doppio scarico**: i movimenti di magazzino nascono solo dai cambi di stato, non dalla presenza della riga nel file. Ogni riga (Order ID + SKU ID) ricorda il suo stato e se ha già scaricato la merce: può scaricare una sola volta. Esempio: l'ordine è Spediti nell'import del 2 dicembre (scarico) e ancora Spediti in quello del 3 dicembre (nessun movimento). Se in un import successivo passa a Completati o Consegnato, si aggiornano solo stato e date; se diventa annullato o reso, nasce il movimento inverso.

**Vendita definitiva**: quando un ordine passa a Completati la vendita è segnata come definitiva, senza movimenti di magazzino. Fino ad allora (Spediti, anche Consegnato) è "esposta a resi". I report distinguono il margine definitivo da quello ancora esposto a resi.

**Cambi di stato e azioni** (stato = Order Status / Order Substatus):

| Da | A | Significato | Azione nel gestionale |
| --- | --- | --- | --- |
| Riga nuova | Da spedire / In attesa di spedizione | Ordine pagato, da preparare | Crea l'ordine, impegna la merce, compare in Spedizioni da fare |
| Da spedire / In attesa di spedizione | Da spedire / In attesa di ritiro | Etichetta creata, il pacco aspetta il corriere | Aggiorna lo stato, nessun movimento |
| Da spedire (qualsiasi) | Spediti / In transito | Il corriere ha preso il pacco | Scarico della merce; margine calcolato, esposto a resi |
| Riga nuova | Spediti o Completati | Ordine mai visto prima, già partito (es. primo import) | Crea l'ordine e scarica subito |
| Spediti / In transito | Spediti / Consegnato | Il cliente ha ricevuto il pacco | Registra Delivered Time e l'incasso previsto il lunedì successivo; nessun movimento |
| Spediti / Consegnato | Completati / Completati | Ordine chiuso da TikTok | Vendita definitiva; nessun movimento |
| Da spedire (qualsiasi) | Annullati | Annullato prima della spedizione | Libera la merce impegnata; nessuno scarico |
| Spediti (qualsiasi) | Annullati, o tipo Return/Refund | Annullato dopo la spedizione o reso | Storno della vendita; nasce un reso da classificare (grado A–D) |
| Completati | Tipo Return/Refund | Reso dopo la chiusura (raro) | Come sopra; la vendita perde lo stato definitivo |
| Qualsiasi | Uno stato precedente (es. Spediti → Da spedire) | Non previsto | Nessun movimento; la riga va in un elenco di anomalie da controllare |

Per gli ordini nello stato "accordo da assegnare" le azioni restano in sospeso e partono, nell'ordine giusto, quando l'Amministratore indica l'accordo.

Alla fine l'app mostra un riepilogo: ordini nuovi, aggiornati, annullati, righe da abbinare.

**Abbinamento manuale**: dall'elenco "da abbinare" si sceglie il prodotto del gestionale (o se ne crea uno). Il collegamento SKU ID → SKU resta salvato e la riga viene elaborata subito.

**Da quale accordo e magazzino si scarica una vendita shop**: quando l'ordine è da spedire, l'app propone accordo e magazzino seguendo la priorità di scarico dell'account (impostazioni), scegliendo il primo che ha il prodotto disponibile. Chi spedisce vede la proposta e la cambia solo se ha preso il pezzo altrove. Lo scarico avviene quando l'import riporta l'ordine come Spediti, dall'accordo e dal magazzino confermati da chi spedisce (o, se nessuno li ha cambiati, da quelli proposti). Le vendite shop con Creator Handle che cadono nell'orario di una sessione live scaricano invece dall'accordo e dal magazzino della sessione.

## 10. Reso

**Chi la usa**: Amministratore, Report, Live, Magazzino.

**Come si apre**: dall'ordine di vendita (o dall'elenco dei resi nati da un annullamento dopo la spedizione).

| Campo | Obbligatorio | Note |
| --- | --- | --- |
| Ordine e righe rese | Sì | Quantità resa per riga |
| Data di rientro | Sì |  |
| Grado | Sì | A, B, C, D |
| Magazzino di rientro | Per A, B, C |  |
| Prodotti in entrata | Per B e C | Come nella trasformazione: prodotti diversi (B) o versione usata (C), con costo ripartito |
| Rimborso al cliente | Sì | Importo; per TikTok arriva dall'export |
| Rimborso al venditore | Per D | Da chi (es. TikTok), importo, oppure "in attesa" o "nessuno" |
| Note e foto | No |  |

**Al salvataggio**:

- il ricavo della riga resa viene stornato e il margine ricalcolato;
- **A**: la merce torna disponibile, stessa SKU e stesso costo;
- **B, C**: entrano i prodotti indicati, con il costo originale ripartito;
- **D**: nessun rientro; la parte di costo non coperta dal rimborso va tra le perdite; se il rimborso è "in attesa", il reso resta nell'elenco dei resi D aperti.

## 11. Live

**Sessione live**: la creano Amministratore, Report o lo streamer stesso, anche in anticipo come calendario.

| Campo | Obbligatorio | Note |
| --- | --- | --- |
| Data, ora di inizio e di fine | Sì | L'ora di fine si conferma a fine live; serve per il compenso orario e per attribuire gli ordini |
| Account TikTok | Sì | pokealbepep, tojocollectibles, ... |
| Streamer | Sì | Da elenco streamer |
| Accordo della merce | Sì | Proposto in base all'account |
| Magazzino | Sì | Da dove escono i prodotti |

**Scarico di fine live** (lo streamer, da telefono): elenco dei prodotti venduti all'asta in tutta la serata, con quantità. Ricerca per descrizione o SKU; mostra la giacenza disponibile; si può aprire un box dalla stessa schermata (trasformazione rapida).

**Stati della sessione**:

| Stato | Quando |
| --- | --- |
| Programmata | Creata, live non ancora fatta |
| Scarico fatto | Lo streamer ha compilato lo scarico e l'ora di fine |
| Chiusa | Importato l'export TikTok che contiene gli ordini della live: ricavi, costi e margine sono completi |

**Calcolati**: venduto d'asta e da shop, commissioni e costo fisso TikTok, costo dei prodotti scaricati, compenso streamer (fisso, orario, fasce con il metodo valido alla data), margine netto della live e quote.

**Controlli**: lo scarico non può superare la giacenza disponibile; una sessione si chiude solo con lo scarico fatto.

**Regola**: una live usa merce di un solo accordo, quello indicato nella sessione.

## 12. Prezzi

**Elenco prezzi**: lo vedono tutti tranne il ruolo Vetrina. Una riga per prodotto, filtri per tipo, fandom, lingua, magazzino, accordo.

| Colonna | Note |
| --- | --- |
| SKU, descrizione, giacenza disponibile |  |
| Costo pieno IVA inclusa, costo per bustina | Solo per chi vede i costi |
| Per ogni canale attivo: prezzo minimo IVA inclusa | Calcolato con la formula del canale e il regime del pezzo |
| Per ogni canale attivo: prezzo manuale IVA inclusa | Vuoto se non inserito |
| Avviso | Segnala quando il prezzo manuale è sotto il minimo |

**Modifica del prezzo manuale**: solo con il permesso "modifica prezzi". Si modifica direttamente nella cella; per i pezzi unici si modifica il singolo pezzo.

**Controlli**: il prezzo manuale sotto il minimo è accettato ma chiede conferma.

**Al salvataggio**: il nuovo prezzo vale da subito e resta nel registro (chi, quando, prima e dopo). Il prezzo minimo non si modifica a mano: cambia da solo quando cambiano costo medio o parametri del canale.

## 13. Carico di apertura

**Chi la usa**: Amministratore e Report (solo per i propri accordi). Serve all'avvio e quando entra merce di cui non c'è un ordine fornitore.

| Campo | Obbligatorio | Note |
| --- | --- | --- |
| Data | Sì | Proposta: oggi |
| Magazzino e accordo | Sì | Solo accordi ammessi nel magazzino |
| Prodotto | Sì | Ricerca per descrizione o SKU; si può creare al volo |
| Quantità (o pezzi unici) | Sì | Per i pezzi unici, un rigo per pezzo |
| Costo unitario imponibile | Sì | Anche 0, con conferma |
| IVA del costo | Sì | Anche 0 |
| Regime IVA | Sì | 22%, margine, senza IVA |
| Note | No | Es. "inventario di apertura dicembre 2026" |

Si possono inserire più righe nello stesso carico, come in un inventario.

**Controlli**: costo a 0 chiede conferma; il magazzino deve ammettere l'accordo.

**Al salvataggio**: carico in magazzino e ricalcolo del costo medio. Nessun ordine fornitore, nessun costo previsto o reale da riconciliare. Il movimento è distinto dagli altri carichi nei report.

## 14. Ordine di vendita manuale (versione base)

**Chi la usa**: Vendite, Report, Amministratore (Agenti: Vittorio).

**Canali**: B2B, Community, Fiera, Sito web, Agenti Ingrosso, Agenti Dettaglio, Agenti Speciali, Vetrina. TikTok resta all'import.

**Testata**

| Campo | Obbligatorio | Note |
| --- | --- | --- |
| Numero ordine | Automatico | Progressivo |
| Data | Sì | Proposta: oggi |
| Canale | Sì | Da elenco canali attivi |
| Cliente | Sì | Nome o ragione sociale; per Fiera e Vetrina può essere "cliente al banco" |
| Accordo | Automatico per Agenti | Tojo-Vittorio per i canali Agenti; per gli altri canali si ricava dalla merce |
| Modalità di consegna | Sì | Spedizione, ritiro, consegna a mano |
| Note | No |  |

**Righe**

| Campo | Obbligatorio | Note |
| --- | --- | --- |
| Prodotto | Sì | Ricerca per descrizione o SKU, con giacenza disponibile per magazzino e accordo |
| Magazzino e accordo della merce | Sì | Proposti secondo la priorità, modificabili |
| Quantità | Sì |  |
| Prezzo unitario IVA inclusa | Sì | Proposto il prezzo manuale del canale o, se manca, il minimo |
| IVA | Automatica | Dal regime del pezzo; modificabile per clienti esteri |

**Controlli**: non si può vendere più della giacenza disponibile; prezzo sotto il minimo accettato con conferma.

**Al salvataggio**:

- **Spedizione**: merce impegnata, l'ordine entra in Spedizioni da fare; lo scarico avviene quando chi spedisce lo segna spedito (con corriere e tracking);
- **Ritiro o consegna a mano**: lo scarico avviene quando l'ordine è segnato consegnato;
- **Fiera e Vetrina**: l'ordine nasce già consegnato e scarica subito;
- margine calcolato dalla data dell'ordine, con commissione e costo fisso del canale.

Incassi e casse arrivano con la fase 2: fino ad allora l'ordine non registra il pagamento.

## Riepilogo delle funzioni

Tutte le funzioni della fase 1, con chi le usa e da dove si aprono. I nomi delle voci di menu sono una proposta.

| Funzione | Scheda | Chi la usa | Come si apre |
| --- | --- | --- | --- |
| Utente e permessi | 1 | Amministratore | Impostazioni → Utenti |
| Impostazioni (entità, accordi, magazzini, canali, fornitori, casse, fandom, streamer, priorità di scarico, parametri) | 2 | Amministratore | Menu Impostazioni |
| Scheda prodotto | 3 | Crea e modifica: Amministratore, Report, Magazzino. Consulta: tutti | Menu Prodotti; creazione al volo da ordine fornitore, trasformazione, abbinamento |
| Ordine fornitore | 4 | Amministratore, Report | Menu Acquisti → Nuovo ordine |
| Entrata merce | 5 | Magazzino, Amministratore | Report Materiale in arrivo → scelta dell'ordine |
| Fattura reale dello spedizioniere | 6 | Amministratore, Report | Ordine fornitore → Inserisci costi reali |
| Trasferimento | 7 | Magazzino, Amministratore | Menu Magazzino → Trasferimento |
| Richiesta di passaggio tra entità | 7 | Tutti | Menu Magazzino o scheda prodotto → Richiedi passaggio |
| Approvazione del passaggio | 7 | Amministratore, Report dell'accordo che cede | Notifica → elenco Richieste in attesa |
| Invio e rientro da grading | 7 | Magazzino, Amministratore | Menu Magazzino → Grading |
| Rettifica inventariale | 7 | Solo con il permesso "rettifiche inventario" | Menu Magazzino → Rettifica |
| Trasformazione | 8 | Amministratore, Report, Live, Magazzino | Menu Magazzino → Trasformazione; scorciatoia dallo scarico di fine live |
| Import export TikTok | 9 | Amministratore, Report, Spedizioni | Menu Vendite → Importa export TikTok |
| Abbinamento righe | 9 | Amministratore, Report, Magazzino | Elenco Da abbinare |
| Assegnazione dell'accordo | 9 | Amministratore | Elenco Ordini da assegnare |
| Controllo anomalie di stato | 9 | Amministratore | Elenco Anomalie |
| Spedizione (preparato, spedito, conferma magazzino di scarico) | 9 | Spedizioni, Amministratore | Report Spedizioni da fare, con filtro per canale (TikTok e ordini manuali) → ordine |
| Reso | 10 | Amministratore, Report, Live, Magazzino | Ordine di vendita → Registra reso; elenco Resi da classificare |
| Rimborso di un reso D | 10 | Amministratore, Report | Elenco Resi D aperti |
| Sessione live | 11 | Amministratore, Report, streamer | Menu Live → calendario |
| Scarico di fine live | 11 | Streamer (ruolo Live) | Sessione live → Scarico di fine live |
| Elenco prezzi | 12 | Tutti | Menu Prezzi |
| Modifica del prezzo manuale | 12 | Solo con il permesso "modifica prezzi" | Menu Prezzi → cella del prezzo |
| Report (Magazzino, Acquisti, Materiale in arrivo, Spedizioni da fare, Vendite e margine, Live) | – | Secondo ruolo e accordi | Menu Report |
| Carico di apertura | 13 | Amministratore, Report | Menu Magazzino → Carico di apertura |
| Ordine di vendita manuale | 14 | Vendite, Report, Amministratore | Menu Vendite → Nuovo ordine |
