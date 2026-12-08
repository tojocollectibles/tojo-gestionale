# Gestionale ToJo – Documento di progetto

Dec 3, 2026 · @Giovanni

## Scopo e principi

Il gestionale serve a Giovanni (Tojo) per controllare ogni giorno l'andamento di magazzino e margini, e a dare a soci e collaboratori solo le informazioni che servono loro. La contabilità ufficiale resta al commercialista: qui si gestisce il controllo di gestione.

Tre obiettivi:

1. **Scorte di magazzino**: giacenze per entità, magazzino e accordo di ripartizione, con il costo pieno di ogni pezzo.
2. **Conto economico**: margine giornaliero per entità, canale e live, quote dei soci e previsione di cassa.
3. **Accesso dei collaboratori**: circa 10 utenti, ognuno vede solo la propria parte.

Principi di costruzione:

- **Si parte da zero**: nessuna importazione dai fogli attuali. Il primo caricamento è l'occasione per rivedere l'inventario.
- **Nessun dato si perde**: per ogni acquisto si conservano sia i valori previsti sia quelli reali, e i report possono leggerli tutti.
- **Regole come dati, non come codice**: percentuali dei soci, compensi degli streamer, commissioni dei canali e ricarichi si cambiano da un'impostazione, con una data di validità, senza riscrivere il programma. I mesi passati restano calcolati con le regole del loro periodo.
- **I permessi li fa rispettare il database**, non solo le schermate.
- **Utilizzabile da telefono**, soprattutto per streamer, magazzino e spedizioni.

Struttura tecnica:

| Componente | Strumento | Ruolo |
| --- | --- | --- |
| Codice | GitHub | Repository, cronologia delle modifiche |
| Database, login, permessi | Supabase (Postgres) | Dati e regole di visibilità per riga |
| Pubblicazione | Railway (o Vercel) | App online, aggiornata a ogni modifica su GitHub |
| Sviluppo | Claude Code | Scrive e modifica il codice partendo da questo documento |

## Entità, accordi, magazzini e canali

Ogni pezzo appartiene a un'entità e a un accordo di ripartizione, decisi al momento dell'acquisto. Unica eccezione: l'accordo Tojo-Vittorio è un accordo di vendita, che si applica alle vendite dei canali Agenti invece che ai pezzi. Il magazzino è solo il luogo fisico dove si trova.

**Entità**: due gestioni separate, ognuna con i suoi costi.

- **Tojo** (Giovanni)
- **PokeAlb** (socio)

**Accordi di ripartizione**: dicono come si divide il margine e chi può vedere i dati. Ogni quota ha una data di inizio e una di fine.

| Accordo | Entità | Quote attuali | Note |
| --- | --- | --- | --- |
| PokeAlb | PokeAlb | Tojo 25%, PokeAlb 75% | Può cambiare da gennaio 2027 |
| Tojo-Vittorio | Tojo | Giovanni 50%, Vittorio 50% | Accordo di vendita: niente merce propria. Si applica alle vendite dei canali Agenti, fatte con merce Tojo 100% |
| Tojo-Francesco | Tojo | Giovanni 50%, Francesco 50% | Deciso all'acquisto del lotto |
| Tojo 100% | Tojo | Giovanni 100% |  |

**Magazzini fisici**: l'elenco è aperto, se ne aggiungono altri dall'app.

| Magazzino | Può contenere |
| --- | --- |
| PokeAlb | Merce dell'accordo PokeAlb |
| UfficioTojo | Merce degli accordi Tojo 100% e Tojo-Francesco |
| TojoMilano | Merce degli accordi Tojo 100% e Tojo-Francesco |
| VetrinaLuigi | Merce dell'accordo Tojo 100%, in conto vendita presso la vetrina di Luigi |

La merce in conto deposito di terzi non ha un magazzino suo: sta fisicamente in questi magazzini, in quelli che ammettono l'accordo del depositante, ed è riconoscibile dall'indicazione del depositante.

**Canali di vendita**: uguali per le due entità, ognuno con le sue commissioni. Un canale nuovo o riattivato si aggiunge come riga dell'elenco, senza modificare il codice.

| Canale | Stato | Ricarico strategico (r) | Commissione (c) | Costo fisso per vendita (S) |
| --- | --- | --- | --- | --- |
| TikTok | Attivo | 35% | 9% | 5,86 €, solo sopra 20 € |
| B2B | Attivo | 15% | 0% | 0 € |
| Community | Attivo | 35% | 0% | 0 € |
| Fiera | Attivo | 65% | 0% | 0 € |
| Conto vendita | Attivo | 15% | 0% | 0 € |
| Sito web | Attivo | 35% | 0% | 0 € |
| Agenti Ingrosso | Attivo | 50% | 7% | 0 € |
| Agenti Dettaglio | Attivo | 80% | 7% | 0 € |
| Agenti Speciali | Attivo | 25% | 0% | 0 € |
| Vetrina | Attivo | 100% | 25% | 0 € |
| eBay | Non attivo | da definire | da definire | da definire |
| Vinted | Non attivo | da definire | da definire | da definire |
| Cardmarket | Non attivo | da definire | da definire | da definire |

I valori di ricarico, commissione e costo fisso sono quelli di partenza: si cambiano dalle impostazioni, con data di validità.

**Vetrina (conto vendita presso Luigi)**: non è un accordo di ripartizione, perché Luigi non partecipa a margini e perdite. Si gestisce così:

- il 25% sul prezzo di vendita è la commissione del canale Vetrina;
- l'affitto fisso della vetrina è un costo ricorrente di Tojo, assegnato al canale Vetrina;
- la merce esposta sta nel magazzino VetrinaLuigi e resta di Tojo 100% finché non è venduta;
- il report del canale mostra il margine della vetrina dopo commissioni e affitto.

## Prodotti e acquisti

Il costo di ogni pezzo è il costo pieno: prima quello previsto all'ordine, poi quello reale quando arriva la fattura dello spedizioniere. Il gestionale conserva entrambi. Imponibile e IVA si registrano sempre separati; il costo pieno mostrato nell'app è IVA inclusa.

**Tipi di prodotto**:

| Tipo | Contiene bustine | Gestione |
| --- | --- | --- |
| Bustina | – | A quantità |
| Box | Sì | A quantità |
| Display | Sì | A quantità |
| Case | Sì (tramite i display o box contenuti) | A quantità |
| Bundle | Sì | A quantità |
| Tin | Sì | A quantità |
| Collezione | Sì | A quantità |
| Kit prerelease | Sì | A quantità |
| Mystery | Eventualmente | A quantità |
| Rivista | No | A quantità |
| Rivista con carta | No | A quantità |
| Carta singola | No | A quantità o a pezzo unico |
| Carta gradata | No | A pezzo unico |
| Blind box | No | A quantità |
| Figure | No | A quantità |
| Plush | No | A quantità |
| Folder | No | A quantità |
| Accessori | No | A quantità |
| Articolo collezionabile | No | A quantità |

**Scheda prodotto**: nessuna variante. Ogni confezione diversa è un prodotto a sé con la sua SKU: il box OP18 e la bustina OP18 sono due prodotti.

| Campo | Contenuto |
| --- | --- |
| SKU | TJ + 6 cifre progressive, senza simboli (es. TJ000123), assegnata dall'app |
| Descrizione | Es. "One Piece OP18 – Box 24 bustine JAP" |
| Tipo | Uno dei tipi qui sopra |
| Fandom | Pokémon, One Piece, Naruto, ... |
| Lingua | JAP, ITA, ENG, ... |
| Bustine contenute | Solo per i tipi che contengono bustine: numero totale di bustine (es. 24 per un box). Serve ai valori per bustina |
| Prodotto contenuto | Facoltativo: SKU e quantità del prodotto contenuto (es. display → 24 bustine, case → 6 display), per poterlo aprire con una trasformazione |
| Gestione | A quantità o a pezzo unico |

**Gestione a quantità o a pezzo unico** (riguarda il pezzo fisico, non il prezzo):

- **A quantità**: il gestionale sa solo quanti pezzi uguali ci sono, ad esempio 12 box OP18 in UfficioTojo. Si vende "1 box" e la giacenza scende a 11. Il costo è il costo medio ponderato, ricalcolato a ogni carico per ogni SKU e accordo: (valore delle giacenze + valore del nuovo carico) ÷ (pezzi in giacenza + pezzi caricati). Esempio: 2 box OP18 a 105 € + 2 box a 60 € = costo medio 82,50 €.
- **A pezzo unico**: ogni pezzo è una riga a sé, con il suo costo, il suo prezzo manuale e, per le gradate, il numero di certificato. Si vende proprio quel pezzo.

**Acquisto (ordine fornitore)**: fornitore (Giappone, Gametrade, Asmodee, privati, ...), data ordine, entità, accordo di ripartizione, magazzino di destinazione, valuta. Per ogni riga: prodotto, quantità, prezzo unitario imponibile, regime IVA, IVA.

**Dall'ordine all'entrata merce**: l'ordine fornitore non carica il magazzino. La merce entra solo quando chi la riceve registra l'entrata merce.

| Stato dell'ordine | Quando |
| --- | --- |
| Ordinato | Creato l'ordine fornitore |
| In arrivo | Il fornitore ha spedito (facoltativo, con tracking) |
| Ricevuto in parte | Un'entrata merce ha caricato solo una parte delle quantità |
| Ricevuto | Tutte le quantità sono entrate |
| Chiuso | Arrivata e registrata anche la fattura reale dello spedizioniere |

Nell'entrata merce chi riceve indica, per ogni riga, la quantità arrivata e il magazzino. Se manca qualcosa o arriva un prodotto danneggiato, lo segnala: la differenza resta visibile nell'ordine finché qualcuno non la chiude (arriva dopo, rimborso dal fornitore, perdita).

Per gli acquisti in yen ogni voce ha imponibile e IVA separati, previsti e reali:

| Voce | Previsto (data ordine) | Reale (fattura spedizioniere) |
| --- | --- | --- |
| Cambio JPY/EUR | Cambio del giorno dell'ordine | Stesso cambio |
| Merce, imponibile | Prezzo in yen × cambio | Stesso valore |
| Commissione Wise | 0,457914561960805% del valore della merce in euro | Importo reale |
| Spedizione | Imponibile e IVA stimati | Imponibile e IVA in fattura |
| Dazio | 0 | Importo in fattura |
| IVA all'importazione | 22% | Importo in fattura |

La percentuale Wise prevista è un parametro modificabile nelle impostazioni.

**Costo pieno** = merce + commissione Wise + spedizione + dazio + IVA, cioè il costo completo di IVA: è il numero che vedono i collaboratori. Dietro, il gestionale tiene sempre separati:

- **costo imponibile**: lo stesso costo senza IVA, usato per il margine e per i conti con il commercialista;
- **IVA a credito**: la parte di IVA del costo.

Il costo previsto vale fino all'arrivo della fattura; da quel momento i calcoli usano il costo reale, anche all'indietro: il sistema ricalcola il costo medio della SKU e il margine delle vendite già fatte con quei pezzi, delle live e delle quote dei soci. Ogni ricalcolo resta registrato (data, ordine, margine prima e dopo), e i report segnano i giorni il cui margine è cambiato. Spedizione, dazio e IVA reali vanno divisi tra le righe dell'ordine in proporzione al valore imponibile delle singole righe. Il commercialista poi fa i conti ufficiali.

**Regime IVA**: fissato sulla riga di acquisto e portato dal pezzo fino alla vendita.

- **IVA 22%**: IVA a credito sull'acquisto e IVA a debito sul prezzo di vendita.
- **Regime del margine**: l'IVA si calcola sulla differenza tra vendita e acquisto con il metodo analitico, cioè pezzo per pezzo.
- **No IVA**: acquisti senza IVA, ad esempio da privati.

## Movimenti di magazzino

La giacenza non si scrive mai a mano: è la somma dei movimenti. Ogni movimento ha data, utente, magazzino, prodotto, quantità e costo.

| Movimento | Cosa succede | Effetto sul margine |
| --- | --- | --- |
| Carico da acquisto | Entrata merce: chi riceve conferma le quantità arrivate di un ordine fornitore | Nessuno |
| Trasferimento | Da un magazzino all'altro, stesso accordo | Nessuno |
| Passaggio tra entità | Cambia entità o accordo, a prezzo di costo | Nessuno per chi cede |
| Invio a grading | Il pezzo va in conto lavorazione, stato "in grading" | Nessuno |
| Rientro da grading | Nuovo pezzo unico sotto la SKU della carta gradata, costo = costo carta + costo grading | Nessuno |
| Vendita | Scarico al costo medio quando l'ordine è spedito o consegnato, ricavo per canale | Margine |
| Scarico live | Prodotti usati in una live, a fine serata | Margine della live |
| Annullamento | Prima della spedizione libera la merce impegnata; dopo la spedizione diventa un reso | Storno della vendita |
| Reso | Gestito per grado (sotto) | Storno, totale o parziale |
| Trasformazione | Escono uno o più prodotti, ne entrano altri (sotto) | Nessuno |
| Rettifica inventariale | Correzione della giacenza dopo un conteggio fisico, con motivo obbligatorio | Differenza inventariale |
| Carico in conto deposito | Entra merce di un depositante, che resta sua | Nessuno |
| Restituzione al depositante | Esce merce invenduta di un depositante | Nessuno |
| Carico di apertura | Entra la merce già presente all'avvio del gestionale, con costo unitario, accordo e magazzino, senza ordine fornitore | Nessuno |

**Rettifiche inventariali**: le può fare solo chi ha il permesso speciale "rettifiche inventario", attivabile solo da Giovanni. Ogni rettifica registra utente, data, giacenza prima e dopo, valore a costo e motivo (conteggio, smarrimento, errore di carico, ...). Le differenze hanno un loro report.

**Resi**: registrati sempre a mano da un utente con ruolo Amministratore, Report, Live o Magazzino, che assegna un grado in base allo stato del pezzo.

| Grado | Stato del pezzo | Cosa succede in magazzino |
| --- | --- | --- |
| A | Rientra intatto, come è uscito | Torna a stock vendibile, stessa SKU e stesso costo |
| B | Aperto in live, rientra diverso (es. sealed → carte singole) | Trasformazione: entrano i prodotti diversi, con il costo originale diviso |
| C | Danneggiato | Trasformazione in prodotto usato, stesso costo |
| D | Non più vendibile | Nessun rientro. Se c'è un rimborso al venditore (es. TikTok quando la colpa è del corriere), si registra chi rimborsa e quanto: copre il costo in tutto o in parte. Solo la parte non rimborsata va tra le perdite del periodo |

Il rimborso può arrivare settimane dopo il reso: il reso D resta "in attesa di rimborso" finché non si registra l'importo, oppure si chiude senza rimborso. Un elenco mostra i resi D ancora aperti.

**Trasformazioni**: un movimento che scarica uno o più prodotti e ne carica uno o più diversi, nello stesso accordo. Il costo totale che esce è uguale a quello che entra.

| Caso | Esce | Entra |
| --- | --- | --- |
| Apertura box | 1 box OP18 | 24 bustine OP18 |
| Mystery | 1 box OP18 + 1 box OP17 (o le loro bustine) | N mystery |
| Reso aperto in live | 1 sealed venduto | Carte singole |
| Reso danneggiato | 1 sealed venduto | 1 sealed usato |

Regole:

- chi registra sceglie i prodotti in uscita e in entrata e le quantità;
- il costo dei prodotti in entrata si calcola dividendo il costo uscito: in parti uguali per pezzo, oppure con valori inseriti a mano che devono tornare al totale;
- un prodotto nuovo come la mystery si crea con la sua SKU, come qualsiasi altro prodotto;
- possono registrare trasformazioni gli utenti con ruolo Amministratore, Report, Live o Magazzino.

## Ordini di vendita e spedizioni

Ogni vendita passa da un ordine di vendita: per TikTok arriva dall'import dell'export, per gli altri canali lo crea a mano chi vende. Da lì in poi il flusso è lo stesso.

1. **Ordine di vendita**: cliente, canale, accordo; righe con prodotto, quantità, prezzo (proposto il prezzo manuale o, se manca, il minimo) e IVA per riga; modalità di consegna (spedizione, ritiro, consegna a mano); data di pagamento se il cliente ha già pagato.
2. **Merce impegnata**: appena l'ordine è salvato i pezzi restano in magazzino ma non si possono vendere ad altri. La giacenza mostra due numeri: fisica e disponibile (fisica meno impegnata).
3. **Preparazione**: gli ordini con modalità spedizione entrano nel report Spedizioni da fare. Chi spedisce preleva, imballa e inserisce corriere e tracking.
4. **Spedito o consegnato**: quando l'ordine è segnato spedito, ritirato o consegnato, il magazzino scarica i pezzi al costo medio. Il margine conta dalla data dell'ordine di vendita.
5. **Incasso**: se il pagamento non era registrato, si aggiunge la data quando arriva; fino ad allora l'ordine resta tra gli incassi attesi o "da definire".

| Canale | Differenza dal flusso standard |
| --- | --- |
| TikTok | L'ordine e il suo stato arrivano dall'import; gli annullati rientrano da soli |
| Fiera, Vetrina | Vendita sul posto: l'ordine nasce già consegnato, scarico immediato, nessuna spedizione |
| Conto vendita | La merce va prima con un trasferimento nel magazzino del conto vendita; l'ordine si crea quando comunicano cosa hanno venduto |
| Sito web | Inserimento a mano; in futuro import dell'export ordini come per TikTok |

## Conto deposito di terzi

Alcuni clienti (es. Flavio) ci lasciano merce loro da vendere. La merce resta loro, noi tratteniamo una quota e il resto diventa un credito del cliente.

**Depositante**: un cliente con scheda propria, legato a un nostro accordo (es. Tojo 100%). Il suo credito vale solo in quell'accordo.

**Carico in conto deposito**: la merce entra in un nostro magazzino con l'indicazione del depositante e del regime IVA. Non entra nel valore del nostro magazzino né nei nostri costi. Ogni pezzo è un prodotto del gestionale con la sua SKU, come gli altri.

**Prezzo dei pezzi in conto deposito**: non avendo un costo, non hanno prezzo minimo calcolato. Il prezzo manuale è obbligatorio e si decide con il depositante; è ammesso 0 (es. pezzi destinati alle aste, dove il prezzo lo fa l'asta).

**Quando un pezzo è venduto**:

| Voce | Esempio TikTok, pezzo senza IVA, venduto a 100 € |
| --- | --- |
| Incasso totale | 100,00 € |
| − commissione del canale (9%) | 9,00 € |
| − IVA, se prevista dal regime del pezzo | 0,00 € |
| − spedizione a nostro carico | 5,86 € |
| − nostra quota: 20% dell'incasso totale | 20,00 € |
| **= Credito del depositante** | **65,14 €** |

La nostra quota (20%, modificabile per depositante con data di validità) è il margine dell'accordo; commissioni, IVA e spedizione passano al depositante.

**Credito del depositante**: un saldo che cresce a ogni vendita e non scade. Scende in due modi:

- **acquisto in negozio**: nell'ordine di vendita si paga con "credito conto deposito", solo su merce dello stesso accordo; non è un incasso e non entra in nessuna cassa;
- **pagamento in denaro**: un'uscita da una cassa, registrata come liquidazione del credito.

**Restituzione**: la merce invenduta può tornare al depositante con un movimento apposito.

**Estratto per il depositante**: un report esportabile (PDF o Excel) da mandare al cliente, con pezzi consegnati, venduti (data, canale, prezzo, trattenute, credito), restituiti, ancora in negozio, e il credito maturato, speso, pagato e residuo. Il depositante non ha accesso all'app.

**Conto deposito nelle live TikTok**: le aste usano la descrizione generica, come sempre. Nello scarico di fine live lo streamer segna i pezzi venduti dal conto deposito e li collega all'ordine d'asta: sceglie da un elenco degli ordini d'asta della live (acquirente, importo, ora) se l'export è già stato importato, altrimenti indica acquirente e importo e l'app abbina l'ordine al primo import utile. Così il credito si calcola sul prezzo reale di quel pezzo, non sulla media della live. Nel margine della live, per i pezzi in conto deposito conta solo la nostra quota. Le vendite da shop di pezzi in conto deposito si abbinano come gli altri prodotti.

**Chi fa cosa**: carico in conto deposito e restituzione: Magazzino, Report, Amministratore; pagamento del credito in denaro: Amministratore; estratto per il depositante: Report, Amministratore; collegamento dei pezzi alle aste: lo streamer nello scarico di fine live.

## Prezzi

Ogni prodotto ha due prezzi per canale: un prezzo minimo calcolato dal sistema e un prezzo di vendita inserito a mano, perché il valore dei collezionabili segue il mercato.

**Prezzo minimo consigliato**, calcolato per ogni canale. Il ricarico si applica solo all'imponibile della merce; i costi accessori (spedizione, commissione Wise, dazio) si aggiungono senza ricarico. La commissione del canale si calcola sul prezzo finale IVA inclusa, quindi la formula parte da quello:

```latex
F_{min} = \frac{(1 + v) \cdot (M \cdot (1 + r) + A + S)}{1 - c \cdot (1 + v)}
```

- F = prezzo finale di vendita, IVA inclusa (quello che paga il cliente)
- M = imponibile della merce (costo medio della SKU), uguale per tutti i canali
- A = costi accessori imponibili: spedizione + commissione Wise + dazio, uguali per tutti i canali
- r = ricarico strategico del canale (parametro del canale)
- c = commissione percentuale del canale, sul prezzo finale (parametro del canale)
- S = costo fisso per vendita a carico del venditore, con la sua soglia di prezzo (parametro del canale)
- v = aliquota IVA di vendita, decisa per ogni riga dell'ordine di vendita: dipende dal regime del pezzo (22%, margine, senza IVA) e dal cliente (es. un cliente B2B estero). Nell'elenco prezzi il prezzo minimo usa il caso standard: cliente italiano, regime del pezzo

Così, dopo aver pagato commissione e costo fisso, all'imponibile di vendita resta esattamente M × (1 + r) + A.

Esempio TikTok, pezzo al 22%: M = 50 €, r = 30%, A = 10 €, S = 5,86 €, c = 9%. F = 1,22 × 80,86 ÷ 0,8902 = 110,82 €. Verifica: imponibile 90,83 € − commissione 9,97 € (9% di 110,82) − 5,86 € = 75,00 € = 50 × 1,30 + 10.

S = 5,86 € si applica solo quando F supera 20 €: il sistema calcola prima senza S e, se il risultato supera 20 €, ricalcola con S.

Per i pezzi in regime del margine (metodo analitico, pezzo per pezzo) l'IVA è lo scorporo del 22% dalla differenza tra prezzo finale e costo d'acquisto C = M + A. La formula diventa F = (M × (1 + r) + A + S − C × 0,22 ÷ 1,22) ÷ (1 ÷ 1,22 − c). Esempio TikTok con gli stessi numeri: F = 95,99 € (IVA 6,49 €, commissione 8,64 €, restano 75,00 €). Vale quando il prezzo supera il costo; da far verificare al commercialista.

I parametri di ogni canale (r, c, S, soglia) stanno in una tabella di impostazioni con data di validità. Il calcolo parte dall'imponibile e poi aggiunge l'IVA secondo il regime del pezzo: il prezzo minimo mostrato all'utente è IVA inclusa.

**Prezzo di vendita manuale**: un campo per canale che si può compilare o lasciare vuoto.

- Lo possono scrivere solo gli utenti a cui Giovanni dà il permesso "modifica prezzi".
- Ogni modifica registra chi l'ha fatta, quando, il valore prima e quello dopo.
- Se il prezzo manuale è sotto il minimo, l'app lo segnala ma lo accetta.

## Live

Ogni live è un evento con i suoi ricavi, i suoi costi e il suo margine. I prodotti si scaricano in blocco per la serata, non lotto per lotto.

**Sessione live**: data, ora di inizio e fine, entità, account TikTok (creator), streamer, accordo della merce (uno solo per live), magazzino da cui escono i prodotti.

**Ricavi**: dall'export ordini TikTok si prendono gli ordini dell'account della live, nell'intervallo di orario della sessione. Si sommano venduto, commissioni e spedizioni a carico.

**Scarico prodotti**: in live si vende in due modi, e lo scarico è diverso.

| Tipo di vendita in live | Come appare nell'export TikTok | Come si scarica il magazzino |
| --- | --- | --- |
| Asta | Riga generica d'asta (es. "Asta vista in live"); il numero del lotto c'è solo nelle aste PokeAlb | Lo streamer, a fine live, compila da telefono il modulo con i prodotti venduti all'asta in tutta la serata |
| Shop | Riga con il prodotto venduto | In automatico dall'import dell'export: ogni riga viene abbinata al prodotto del gestionale |

**Abbinamento delle righe shop**: la SKU resta quella progressiva del gestionale e non si copia nessun codice da TikTok. Ogni riga dell'export si abbina in due passaggi:

1. **Per descrizione**: se la descrizione del prodotto TikTok è uguale a quella del gestionale, la riga si abbina da sola.
2. **Abbinamento memorizzato**: se la descrizione non trova nulla, il sistema cerca lo SKU ID TikTok tra quelli già collegati. Se non lo trova, la riga va nell'elenco "da abbinare" e non scarica niente; quando qualcuno la collega a mano, il collegamento SKU ID TikTok → SKU del gestionale resta salvato e vale per tutti gli import successivi.

A una SKU del gestionale si possono collegare più SKU ID TikTok, ad esempio quando un prodotto viene cancellato e ricreato su TikTok dopo una revisione. Uno SKU ID TikTok, invece, punta sempre a una sola SKU del gestionale. I collegamenti si possono vedere e correggere dalla scheda prodotto.

Il margine della live comprende entrambe le vendite, con il dettaglio asta e shop separato. Le vendite shop fatte durante una live scaricano dall'accordo e dal magazzino della sessione.

**Costo dello streamer**, da una tabella con data di validità:

| Streamer | Entità | Compenso |
| --- | --- | --- |
| Streamer PokeAlb | PokeAlb | 20 € fissi a live |
| Francesco | Tojo | Nessuno |
| Alessio | Tojo | 8 € l'ora + commissione sul margine netto a fasce |

Fasce della commissione di Alessio, sul venduto della live IVA inclusa (quello che pagano i clienti). Il margine netto su cui si calcola la percentuale è dopo il compenso orario: con 100 € di margine e 2 ore di live, la base è 100 − 16 = 84 €.

| Venduto della live | Commissione sul margine netto |
| --- | --- |
| 0–150 € | 0% |
| 150–250 € | 2% |
| 250–500 € | 3% |
| oltre 500 € | 4% |

**Come si applicano le fasce**: la percentuale della fascia in cui cade il venduto totale si applica a tutto il margine netto (accordo attuale). Esempio: 300 € di venduto, 84 € di margine netto → 3% × 84 = 2,52 €.

Il metodo è un parametro del compenso dello streamer, con data di validità, così dal prossimo accordo si può passare al calcolo a scaglioni (ogni percentuale solo sulla parte di venduto nella sua fascia, con il margine diviso in proporzione: nello stesso esempio 0,98 €) senza modificare il codice.

**Margine della live** = venduto − commissioni e spedizioni TikTok − costo dei prodotti scaricati − costo dello streamer. Il margine viene poi diviso tra i soci secondo l'accordo della merce.

## Conto economico e cassa

Il margine si vede giorno per giorno, per entità, accordo, canale e live, e ogni socio vede la sua quota.

**Margine giornaliero** per ogni vendita:

- ricavo netto IVA (secondo il regime del pezzo)
- − commissioni del canale e spedizioni a carico
- − costo imponibile del pezzo (reale se c'è la fattura, altrimenti previsto)
- = margine di vendita, poi diviso secondo le quote dell'accordo valide in quella data: l'accordo della merce, oppure Tojo-Vittorio per le vendite dei canali Agenti

**Costi dell'entità**: ognuna registra i suoi (affitto, materiali, fiere, abbonamenti, fatture TikTok di commissioni e logistica, ...) con categoria, data e, se ricorrenti, frequenza. Un costo può essere assegnato a un canale (es. l'affitto della vetrina al canale Vetrina), così il margine del canale lo comprende.

**Report**: elencati nella sezione Report.

**Previsione di cassa**, per entità e per le settimane successive:

- **Entrate attese**: vendite non ancora incassate, con una data di incasso prevista: TikTok il lunedì successivo alla data di consegna (colonna "Delivered Time" dell'export); Sito web il giorno stesso della vendita; tutti gli altri canali con la data di pagamento inserita nell'ordine di vendita, se il cliente ha già pagato, oppure aggiornata in seguito. Un ordine senza data di pagamento compare tra gli incassi "da definire".
- **Uscite attese**: ordini fornitore da pagare, fatture dello spedizioniere attese, costi ricorrenti, compensi streamer.

**Casse**: oggi sono due, **Tojo** e **Community**, e sono comuni a tutte le entità: ci entrano anche gli incassi di PokeAlb. L'elenco è aperto: una cassa si aggiunge dalle impostazioni. Ogni movimento di cassa porta sempre con sé entità e accordo, così dentro la stessa cassa si sa di chi sono i soldi.

- **Incasso**: quando si registra il pagamento di un ordine di vendita, si indica la cassa in cui è entrato. Ogni canale ha una cassa proposta (es. Community → cassa Community, TikTok → cassa Tojo), modificabile ordine per ordine.
- **Pagamento**: ogni uscita (fornitori, spedizionieri, costi dell'entità, compensi streamer) indica la cassa da cui esce.
- **Giroconto**: spostamento di denaro da una cassa all'altra, con data, importo, entità, causale e utente. Non è né un ricavo né un costo: cambia solo il saldo delle due casse.
- **Saldo di cassa**: per ogni cassa, entrate meno uscite più o meno giroconti, a qualsiasi data, totale e diviso per entità. La previsione di cassa si vede per entità e per singola cassa.
- **Visibilità**: il saldo totale delle casse lo vede solo l'Amministratore. Chi ha il ruolo Report vede solo la parte di saldo e i movimenti della propria entità.
- I giroconti li registrano Amministratore e Report; chi ha il ruolo Report sposta solo denaro della propria entità.

**Liquidazione delle quote**: quando si gira a un socio (PokeAlb, Francesco, Vittorio) la sua parte, si registra una liquidazione: data, socio, accordo, importo e cassa da cui esce il denaro. Non è un costo: riduce il saldo di quella cassa e il credito del socio. Il report Quote soci mostra per ogni socio la quota maturata, quella già liquidata e quella ancora da liquidare. Le liquidazioni le registra solo l'Amministratore.

## Report

I report vanno definiti ora: un report può mostrare solo ciò che il database registra, quindi il livello di dettaglio va deciso prima di costruire le tabelle.

Regole valide per tutti i report:

- ogni importo in tre colonne: imponibile, IVA, totale IVA inclusa;
- ogni costo nella versione prevista e reale, indicando quale si sta usando;
- per i prodotti con bustine, ogni valore anche per bustina (valore diviso per le bustine contenute);
- filtri comuni: periodo (giorno, settimana, mese), entità, accordo, magazzino, canale, live, tipo, fandom, lingua;
- ognuno vede solo i propri accordi;
- il margine delle vendite TikTok è diviso in definitivo (ordine Completati) ed esposto a resi (ordine spedito o consegnato ma non ancora Completati).

| Report | Cosa mostra | Anche per bustina |
| --- | --- | --- |
| Magazzino | Giacenze, costo unitario, valore a costo, prezzo minimo e manuale per canale | Sì |
| Acquisti | Ordini fornitore, costo previsto e reale, cambio, dazio, IVA | Sì |
| Vendite e margine | Ricavo, commissioni, costo del venduto, margine giornaliero | Sì |
| Live | Venduto, costi, compenso streamer, margine per live | No, cumulato |
| Quote soci | Margine per accordo e quota di ogni socio: maturata, liquidata, da liquidare | No |
| Cassa | Entrate e uscite previste per settimana | No |
| Spedizioni da fare | Ordini venduti e non ancora spediti, di tutti i canali (TikTok e ordini manuali), con filtro per canale: per cliente (cosa mettere nel pacco) e per prodotto (cosa prelevare e da quale magazzino), con stato (da imballare, etichetta pronta, spedito), corriere, tracking e data limite del prossimo ritiro | No |
| Materiale in arrivo | Ordini fornitore non ancora ricevuti del tutto: fornitore, data ordine, prodotti e quantità attese, quantità già ricevute, magazzino di destinazione, stato, costo previsto | Sì |
| Conto deposito | Per depositante: pezzi consegnati, venduti, restituiti, in negozio; credito maturato, speso, pagato e residuo. Totale dei crediti verso i depositanti per accordo. Esportabile come estratto per il cliente | No |

Elenco da completare: aggiungi qui ogni report o colonna che ti serve.

## Ruoli e visibilità

Le giacenze sono visibili a tutti; costi, margini e quote solo a chi fa parte dell'accordo. La regola sta nel database (permessi per riga di Supabase), così vale anche se una schermata ha un errore.

**Giacenze aperte a tutti**: ogni utente vede cosa c'è in ogni magazzino, per qualsiasi accordo: prodotto, quantità, magazzino, accordo, prezzi di vendita. Non vede costi, margini e quote degli accordi di cui non fa parte. Se gli serve un prodotto di un altro accordo, chiede un passaggio tra entità dall'app (sotto).

**Richiesta di passaggio tra entità**: chi la fa indica prodotto, quantità e accordo di destinazione. Il passaggio avviene solo quando lo approva un utente Report dell'accordo che cede o l'Amministratore; fino ad allora la merce non si muove.

**Accordi visibili per costi, margini e quote**:

- Giovanni (amministratore): tutti gli accordi.
- PokeAlb: solo l'accordo PokeAlb.
- Francesco: solo l'accordo Tojo-Francesco. Vittorio: costi e margini solo delle vendite dei canali Agenti (accordo Tojo-Vittorio), non del resto della merce Tojo 100%. Luigi (utente esterno, se gli si dà accesso): solo la giacenza del magazzino VetrinaLuigi, senza vedere gli altri magazzini.
- Collaboratori: gli accordi su cui lavorano, assegnati da Giovanni.

**Cosa può fare ogni ruolo** (circa 10 utenti; un utente può avere più ruoli):

| Ruolo | Vede | Può fare |
| --- | --- | --- |
| Amministratore | Tutto, compresi costi, margini e quote | Tutto. È l'unico che crea utenti e assegna ruoli, accordi e permessi speciali |
| Report | Giacenze, costi, margini e quote dei suoi accordi | Consultare i report; creare ordini fornitore; inserire le fatture reali dello spedizioniere; creare e modificare prodotti e SKU; caricare l'export TikTok; abbinare le righe "da abbinare"; registrare i costi dell'entità; trasformazioni e resi |
| Live | Giacenze e prezzi, calendario live | Compilare lo scarico di fine live, trasformazioni e resi |
| Magazzino | Giacenze e movimenti | Entrata merce, trasferimenti, grading, creare e modificare prodotti e SKU, abbinare le righe "da abbinare", trasformazioni e resi |
| Spedizioni | Ordini da spedire, lista di prelievo | Caricare l'export TikTok, segnare i pacchi preparati e spediti |
| Vendite | Giacenze e prezzi | Creare ordini di vendita per i canali diversi da TikTok |
| Vetrina | Solo la giacenza del magazzino VetrinaLuigi | Consultare (ruolo per Luigi) |

Chi ha il ruolo Report agisce solo sugli accordi a cui è assegnato: ad esempio PokeAlb crea ordini fornitore e registra costi solo per l'accordo PokeAlb.

Permessi speciali, a livello di singolo utente e indipendenti dal ruolo. Sono interruttori nella scheda dell'utente: solo l'Amministratore li attiva e disattiva, con effetto immediato, e ogni modifica resta registrata (chi, quando, prima e dopo):

- **modifica prezzi**: scrivere il prezzo di vendita manuale;
- **vede costi**: vedere costo e margine anche senza il ruolo Report;
- **rettifiche inventario**: correggere le giacenze.

## Fasi di sviluppo e punti aperti

Si costruisce in tre fasi. Ogni fase si usa davvero prima di passare alla successiva, e prima di ogni fase si scrivono le schede delle sue funzioni (chi la usa, campi, controlli, cosa succede al salvataggio).

1. **Fase 1 – Magazzino, acquisti e vendite** (il lavoro di tutti i giorni)
   - Utenti, ruoli, permessi speciali, visibilità per accordo nel database
   - Impostazioni: entità, accordi con quote e date, magazzini, canali con parametri, fornitori, casse, fandom, streamer, priorità di scarico
   - Prodotti e SKU: tipi, bustine contenute, prodotto contenuto, gestione a quantità o a pezzo unico
   - Carico di apertura: la merce già presente sugli scaffali entra con il suo costo, senza ordine fornitore
   - Ordini fornitore con stati, entrata merce, costo previsto e reale (yen, Wise, spedizione, dazio, IVA), ripartizione per valore, ricalcolo all'indietro
   - Movimenti: trasferimenti, passaggi tra entità con richiesta e approvazione, grading, trasformazioni (box, mystery), rettifiche inventariali
   - Import dell'export TikTok: ordini, abbinamento per descrizione e SKU ID memorizzati, annullati, resi di grado A–D con rimborsi
   - Ordini di vendita manuali in versione base per B2B, Community, Fiera, Sito web, Agenti (accordo Tojo-Vittorio) e Vetrina: ordine, merce impegnata, spedizione, scarico; senza casse e incassi
   - Live: sessioni, scarico delle aste a fine live, costo streamer (fisso, orario, fasce con metodo A/B)
   - Prezzi: prezzo minimo per canale (anche regime del margine) e prezzo manuale con permesso
   - Margine giornaliero per entità, accordo, canale e live
   - Report: Magazzino, Acquisti, Materiale in arrivo, Spedizioni da fare, Vendite e margine, Live
2. **Fase 2 – Casse, soci e conti vendita**
   - Incassi degli ordini di vendita, con data e cassa
   - Costi dell'entità, anche assegnati a un canale (affitto vetrina), e fatture TikTok
   - Casse: incassi, pagamenti, giroconti, saldi per cassa ed entità
   - Liquidazione delle quote e report Quote soci
   - Conto vendita (merce nostra presso altri) e conto deposito di terzi (carico, crediti, estratto per il depositante, collegamento alle live)
   - Ruolo Vetrina per Luigi; esportazione in Excel dei report; codice a barre (EAN) sui prodotti, per cercarli inquadrandoli con il telefono; sessione di inventario per contare un intero magazzino e registrare le differenze in una volta
3. **Fase 3 – Previsione e cruscotti**
   - Previsione di cassa per entità e per cassa, con incassi "da definire"
   - Cruscotto per chi ha il ruolo Report
   - Canali rimandati (eBay, Vinted, Cardmarket) e import degli ordini del sito web

Schede delle funzioni della fase 1: Schede fase 1

**Decisioni della revisione dello schema (8 dicembre 2026)**, in risposta ai punti sollevati da Claude Code:

| # | Tema | Decisione |
| --- | --- | --- |
| 1 | Costo fisso TikTok | Nel margine reale si usa la spedizione reale dell'export (Shipping Fee Seller Discount, una volta per ordine). S serve solo nella formula del prezzo minimo |
| 2 | Riconoscimento aste | Lo SKU ID TikTok si segna come "asta" una volta sola, non si usa la descrizione |
| 3 | Entità delle vendite | Aste: entità dall'account. Shop: il margine segue l'accordo della merce scaricata, qualunque account abbia venduto |
| 4 | Luigi | Accordo Tojo 100%, ruolo Vetrina senza costi e con il solo magazzino VetrinaLuigi; ruolo Vetrina in fase 2 |
| 5 | Accordo dell'ordine di vendita | Su ogni riga, non in testata |
| 6 | Passaggio tra entità | Servono magazzino di partenza e di arrivo |
| 7 | Margine della live | Netto IVA come il resto. Le fasce di Alessio si calcolano sul venduto IVA inclusa |
| 8 | Carte gradate | Una SKU per carta, con sotto i pezzi unici (voto, certificato, prezzo propri) |
| 9 | Fornitori | Si aggiunge il regime IVA abituale |
| 10 | Priorità di scarico | Anche per canale, per gli ordini manuali |
| 11 | Canali Agenti | Solo merce Tojo 100%, bloccato |
| 12 | Resi su righe d'asta | Chi registra il reso indica il prodotto, tra quelli scaricati in quella live |
| 13 | Danneggiati all'entrata merce | Chi riceve sceglie "entra come usato" o "differenza da chiudere"; la scheda prodotto ha un campo facoltativo "versione usata" |
| 14 | Permesso "vede costi" | Solo sugli accordi assegnati all'utente |
| 15 | Ruolo Spedizioni | Vede gli ordini da spedire di tutti gli accordi |
| 16 | Spedizioni da fare | Raggruppate per pacco (Package ID), con gli ordini dentro |
| 17 | Fattura prima dell'arrivo completo | L'ordine resta "Ricevuto in parte"; i pezzi che entrano dopo prendono il costo reale |
| 18 | Posizione dei file | Documenti e codice nella radice del repository, come in CLAUDE.md |
| 19 | Pubblicazione | Railway |

**Punti da decidere**: nessuno al momento. Da far verificare al commercialista: la formula del prezzo minimo per i pezzi in regime del margine.
