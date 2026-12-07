# Montaggio del volume in Quarto (punto B) — relazione e verifica

*Mazzamorello. Storia di un nome, o di un viaggio fantastico (1279-2026)*. Montaggio del 7 dicembre 2026, su Quarto 1.11.9. Formati: sito HTML ed ePub (il PDF è rinviato, per decisione dell'autore).

## 1. Che cosa è stato fatto

- **`_quarto.yml`.** È la fusione dei sei frammenti di deposito, nell'ordine chiesto:
  - frontespizio e colophon;
  - Premessa;
  - Accenni Z, M, C;
  - Commenti Z, Commenti M, Commenti C (con 1 [Sag. 1] dopo 1 [C 6]);
  - Appendici, nell'ordine per tipo di `_quarto_apparati.yml` (N2 a), che sostituisce le voci «Appendici» dei frammenti di sezione;
  - Apparati.
- **Foglio di stile.** `deposito.css`, invariato, per entrambi i formati.
- **Filtro Lua `rinvii.lua` (Q7 a, F4).** Alla conversione fa dei rinvii dei collegamenti e mette gli spazi indivisibili nelle sigle e dopo §. I testi non cambiano.
- **Testi.** I 48 file Markdown sono quelli dei depositi, byte per byte. L'unico file nuovo è `index.md` (v. sotto, decisione 1).

## 2. Scelte di montaggio da confermare

1. **`index` = colophon + Premessa.** Quarto mette sempre per primo il file `index`, e nell'ePub la Premessa sarebbe venuta prima del colophon. Perciò `index.md` include, nell'ordine, `1_colophon.md` e `1_premessa.md`: è la seconda via prevista dal frammento della Premessa («oppure index.md la include»). L'ordine «frontespizio, colophon, Premessa» vale così in entrambi i formati.
   - Nel sito la prima pagina mostra frontespizio, colophon e Premessa di seguito; nella barra laterale la voce si chiama «Colophon e Premessa».
   - Le ancore `colophon` e `premessa` restano.
2. **Il titolo senza asterischi.** Nel frammento il titolo è «\*Mazzamorello\*». Con `deposito.css` il titolo del frontespizio è già in corsivo (`h1.title`), e un corsivo dentro un titolo in corsivo va in tondo (`h1 em`). Inoltre gli asterischi comparivano letterali nel titolo della scheda del browser e nel nome del file ePub. Il titolo è ora «Mazzamorello»: esce in corsivo grassetto nel frontespizio.
3. **Data.** Nel sito si legge «dicembre 2026». L'ePub richiede una data in cifre e mostra «2026-12-07» sulla pagina del titolo. È la data del deposito: va aggiornata a ogni versione, come la versione nel colophon.
4. **Note nell'ePub.** Ogni capitolo numera le note da `[^1]`, e nell'ePub, dove Quarto fonde i capitoli, si sarebbero sovrapposte: alla prima prova Quarto le segnalava come duplicate. Lo script `prepara_note.ts` rinomina le etichette prima di ogni compilazione (`[^3]` → `[^M5-3]`).
   - Il testo stampato non cambia: le note restano numerate 1, 2, 3.
   - Lo script tocca le copie di montaggio, non i depositi.
5. **Pagine di parte nell'ePub.** Quarto non mette nell'ePub il contenuto dei file di parte. Si sarebbero persi «Commenti Z», «Commenti M» e «Commenti C», con le tre *Note ai criteri della sezione*, e la pagina «Apparati». Il filtro li reinserisce, ciascuno prima del primo capitolo della sua parte. Nel sito sono pagine a sé.
6. **Dove porta una sigla.**
   - La sigla nuda porta al commento: 1 [M 5].
   - 1 [Z 1] b porta al commento di Olmeto.
   - La sigla con lettera porta alla voce degli *Accenni*: 1 [C 6] c, 1 [M 1]\* l.
   - Le schede di 1 [M 1]\*\*, che non hanno voce negli *Accenni*, portano al paragrafo del commento.
   - 1 [M 1]\*, 1 [M 1]\*\*, 1 [M 1] g\*, 1 [C 2]\*, 1 [C 6]\*, 1 [C 13]\* portano alla sottonota o all'excursus.
   - Gli intervalli (a-i, b-d) portano al commento.
   - Una sigla nuda dentro il suo stesso commento non è collegata.
   - Accanto a ogni sigla, il «§ N» che la segue porta al paragrafo.
7. **Rinvii senza sigla.** Un «§ N» senza sigla rinvia al commento in cui si trova, o al suo excursus quando sta nell'excursus. Nell'excursus, un § che l'excursus non ha rinvia al commento: per esempio, in 1 [M 1] g\*, «la nota *Sulla presenza romana* (§ 27)». Nell'*Appendice ai commenti*, il rinvio va al commento della voce. Fanno eccezione i casi delle tabelle C-E qui sotto.
8. **Non collegati.**
   - Cinque «§ 17.22» di Buck 1949: sono il paragrafo di un'opera esterna.
   - L'esempio «Excursus, § 8» del *Sistema delle sigle*, che illustra una forma e non rinvia a nulla.

## 3. Esiti della verifica (in cifre)

**Compilazione.** `quarto render` produce i due formati senza errori né avvisi: 47 pagine HTML; 48 capitoli nell'ePub, più la pagina del titolo. Prova ripetuta da zero, sulla cartella consegnata: stesso risultato.

**Validazione ePub.** EPUBCheck 5.1.0 (regole EPUB 3.3): 0 errori, 0 avvertimenti.

**Ultima verifica di omissioni.** Per ciascuno dei 48 file, il testo del Markdown depositato è confrontato con quello del capitolo compilato, separatamente nel sito e nell'ePub:

| | Depositi | Sito HTML | ePub |
|---|---:|---:|---:|
| Parole (sequenze alfanumeriche, note comprese) | 270.866 | 270.866 | 270.866 |
| Parole mancanti / in più | — | 0 / 0 | 0 / 0 |
| Note | 171 | 171 | 171 |
| Citazioni in blocco | 266 | 266 | 266 |
| Riquadri | 170 | 170 | 170 |
| Tabelle | 12 | 12 | 12 |
| File con differenze | — | 0 su 48 | 0 su 48 |

- Il confronto è fatto file per file: un capoverso spostato da un capitolo all'altro risulterebbe.
- I caratteri, punteggiatura compresa (1.409.901 senza gli spazi), coincidono. Le sole differenze sono i bordi delle tabelle nella conversione di controllo e un apice ‘ ’, artefatto della stessa conversione. Ho ricontato quegli apici sul testo: 194 ‘ e 931 ’ in 1 [C 6], 92 e 610 in 1 [C 13], identici nei depositi e nell'ePub.
- La tabella per file è in fondo (Appendice).

**Collegamenti.** Contati nel libro compilato, nei due formati:

| | Sito HTML | ePub |
|---|---:|---:|
| Sigle | 869 | 869 |
| Rinvii a paragrafi (ogni numero è un collegamento: «§§ 29-30» ne fa due) | 1.654 | 1.654 |
| «Livello N» dell'*Appendice ai commenti* | 8 | 8 |
| Collegamenti rotti (ancora inesistente) | 0 | 0 |

Come sono stati attribuiti i 1.654 rinvii a paragrafi:
- 652 dopo una sigla («1 [M 5], § 22»; «1 [C 13] (Premessa; §§ 5 e 9)»);
- 845 senza sigla, al commento in cui stanno;
- 78 senza sigla, nell'excursus in cui stanno;
- 49 «Excursus, § N»;
- 15 alla sigla della proposizione (tabella C);
- 12 per eccezione (tabella D);
- 3 «§ 43 di 1 [Z 1]» e «1 [C 6], Excursus, § 5» (tabella E).

Prova nel browser: dal sito, un clic su «§ 36» in 1 [C 13] apre 1 [Z 1] sul paragrafo «36. *Morellus* nel latino medievale friulano».

## 4. Per il punto C (pubblicazione)

- **«[indirizzo del sito]»** nel colophon (*Come citare questo volume*): da sostituire con l'indirizzo vero.
- **Versione e data**: nel colophon («Versione 1.0, dicembre 2026») e in `_quarto.yml` (`date`).
- **Caratteri.** `deposito.css` chiama Merriweather e i Noto, ma i caratteri non sono incorporati. Il browser e il lettore ePub li usano solo se sono installati; altrimenti ripiegano su Georgia o sul carattere del lettore. Incorporarli (sono tutti sotto licenza OFL) è una scelta da fare alla pubblicazione.

## 5. Rinvii attribuiti dal contesto, da rileggere

Le tabelle seguenti elencano i rinvii senza sigla che il filtro non attribuisce al commento in cui stanno (C-E). Elencano anche quelli che vi attribuisce pur stando in capoversi che citano altri testi (F). Li ho controllati tutti sul testo; se uno va altrove, basta una riga nella tabella `ECCEZIONI` di `rinvii.lua`.

### C. La sigla della proposizione: «a 1 [M 1], che raccoglie … (§ 5)»

Il § fra parentesi appartiene alla sigla nominata poco prima nella stessa proposizione, se quella sigla non ha già i suoi §. Quindici collegamenti.

| Dove | Rinvio | Collegato a |
|---|---|---|
| 1 [Z 1], «Rimandi interni» | § 5 | 1 [M 1], 5. 1 [M 1] e — Olmeto, 1666 |
| 1 [Z 1] b, «Nota ai criteri di citazione e ai rinvii» | § 5 | 1 [M 1], 5. 1 [M 1] e — Olmeto, 1666 |
| 1 [M 1], «8. L’altra sponda» | §§ 3.8 | 1 [C 6], 3.8. Il vento: *marzamareddu* |
| 1 [M 1], «8. L’altra sponda» | 3.10 | 1 [C 6], 3.10. Scoppa e i *Fatui* del Piceno |
| 1 [M 1], «8. L’altra sponda» | 12 | 1 [C 6], 12. Nota al repertorio: il *mazzemarèlle* abruzzese di Finamore (1890) |
| 1 [M 5], «Nota ai criteri di citazione e ai rinvii» | § 5 | 1 [M 1], 5. 1 [M 1] e — Olmeto, 1666 |
| 1 [C 6], «Nota ai criteri di citazione e ai rinvii» | § 10 | 1 [C 13], 10. Su Schweickard, e sui tre repertori |
| 1 [C 6], «12.2. Che cosa aggiunge al repertorio» | § 9 | 1 [M 5], 9. Il nome oggi, e il folletto di Cesi |
| 1 [C 6], «12.2. Che cosa aggiunge al repertorio» | § 29 | 1 [M 5], 29. Il *mazzamurello* e le etimologie correnti |
| 1 [C 16], «Nota ai criteri di citazione e ai rinvii» | § 3.10 | 1 [C 6], 3.10. Scoppa e i *Fatui* del Piceno |
| 1 [C 19], «Nota ai criteri di citazione e ai rinvii» | §§ 1 | 1 [C 13], 1. 1 [C 13] a — Livorno, 1950 |
| 1 [C 19], «Nota ai criteri di citazione e ai rinvii» | 2 | 1 [C 13], 2. 1 [C 13] b — Livorno, 1956 |
| 1 [C 19], «Nota ai criteri di citazione e ai rinvii» | 9 | 1 [C 13], 9. Sulla convergenza |
| 1 [C 19], «Nota ai criteri di citazione e ai rinvii» | § 3 | 1 [C 13], 3. Sul gergo, e sullo statuto della glossa |
| 1 [C 19], «Nota ai criteri di citazione e ai rinvii» | § 5 | 1 [C 13], 5. Su *mazzamurro* |

### D. Eccezioni scritte nel filtro

Sei casi che nessuna regola generale riconosce, letti sul testo e scritti nella tabella `ECCEZIONI` di `rinvii.lua`. Dodici collegamenti.

| Dove | Rinvio | Collegato a |
|---|---|---|
| 1 [Z 1] b, «17. La convergenza delle scale, e ciò che essa non discrimina» | § 43 | 1 [Z 1], 43. Il dato geomorfologico: un guado, un confine, una soglia |
| 1 [Z 1] b, «20. Il nome non è un cognome: una verifica» | § 42 | 1 [Z 1], 42. Ipotesi alternative e loro valutazione |
| 1 [M 5], «36. Questioni lasciate aperte» | § 5 | 1 [C 13], 5. Su *mazzamurro* |
| 1 [Sag. 1], «Nota ai criteri di citazione e ai rinvii» | § 3 | 1 [C 6], 3. 1 [C 6] c — Piceno, 1965 |
| 1 [Sag. 1], «Nota ai criteri di citazione e ai rinvii» | § 1.2 | 1 [C 6], 1.2. «Folletto»: una parola con una storia |
| 1 [Sag. 1], «Nota ai criteri di citazione e ai rinvii» | §§ 3.7 | 1 [C 6], 3.7. Il siciliano del Cinquecento: Nebrija-Escobar |
| 1 [Sag. 1], «Nota ai criteri di citazione e ai rinvii» | 3.8 | 1 [C 6], 3.8. Il vento: *marzamareddu* |
| 1 [Sag. 1], «Nota ai criteri di citazione e ai rinvii» | § 3.10 | 1 [C 6], 3.10. Scoppa e i *Fatui* del Piceno |
| 1 [Sag. 1], «Nota ai criteri di citazione e ai rinvii» | §§ 7.1 | 1 [C 6], 7.1. Le voci |
| 1 [Sag. 1], «Nota ai criteri di citazione e ai rinvii» | 7.4 | 1 [C 6], 7.4. Il folletto nel vento |
| *Il sistema delle sigle* | § 3 | 1 [C 6], 3. 1 [C 6] c — Piceno, 1965 |
| *Fonti e bibliografia*, «Opere citate solo in modo discorsivo o attraverso altre fonti» | § 8.2 | 1 [M 1], 8.2. Lozica |

### E. «il § 43 di 1 [Z 1]» e «1 [C 6], Excursus, § 5»

| Dove | Rinvio | Collegato a |
|---|---|---|
| 1 [Z 1], «29.2. Il quadro storico-religioso: Pettazzoni 1925» | § 5 | 1 [C 6], 5. Centro Italia: l’Abruzzo, terra di pietre sacre |
| 1 [Z 1], «30. Il punto di sutura fra la pietra e lo spirito» | § 5 | 1 [C 6], 5. Centro Italia: l’Abruzzo, terra di pietre sacre |
| 1 [Z 1] b, «18. Un riscontro esterno per l’ipotesi etimologica: portata esatta» | § 43 | 1 [Z 1], 43. Il dato geomorfologico: un guado, un confine, una soglia |

### F. Rinvii senza sigla lasciati al commento in cui stanno

Sono in capoversi che citano anche altri testi: li ho riletti uno per uno, e rinviano al commento stesso (per esempio «tornerò al § 29», «più avanti (§ 10)», «nella nota *Su matia* (§ 7)»).

| Dove | Rinvio | Collegato a |
|---|---|---|
| 1 [Z 1], «Un enigma con poche tessere» | § 44 | 1 [Z 1], 44. Il vuoto documentario fra il 1279 e il Novecento |
| 1 [Z 1], «Un enigma con poche tessere» | § 27 | 1 [Z 1], 27. Un secondo toponimo umbro: il *Mazza morello* di Cesi (1490) |
| 1 [Z 1], «Rimandi interni» | § 25 | 1 [Z 1], 25. La *macìa*: dal muro a secco al cumulo funerario |
| 1 [Z 1], «9. La distanza, e lo statuto dell’identificazione» | § 2 | 1 [Z 1], 2. Le glosse dell’edizione critica |
| 1 [Z 1], «11. L’AIS e le attestazioni dialettali umbre» | § 27 | 1 [Z 1], 27. Un secondo toponimo umbro: il *Mazza morello* di Cesi (1490) |
| 1 [Z 1], «36. *Morellus* nel latino medievale friulano, e la questione cromatica» | § 36 | 1 [Z 1], 36. *Morellus* nel latino medievale friulano, e la questione cromatica |
| 1 [Z 1], «42. Ipotesi alternative e loro valutazione» | § 44 | 1 [Z 1], 44. Il vuoto documentario fra il 1279 e il Novecento |
| 1 [Z 1], «42. Ipotesi alternative e loro valutazione» | § 41 | 1 [Z 1], 41. Un’appendice toponomastica: Monte Morello |
| 1 [Z 1], «42. Ipotesi alternative e loro valutazione» | § 26.4 | 1 [Z 1], 26.4. Che cosa questa lettura dimostra, e che cosa no |
| 1 [Z 1], «44. Il vuoto documentario fra il 1279 e il Novecento» | § 42 | 1 [Z 1], 42. Ipotesi alternative e loro valutazione |
| 1 [Z 1], «44. Il vuoto documentario fra il 1279 e il Novecento» | § 42 | 1 [Z 1], 42. Ipotesi alternative e loro valutazione |
| 1 [Z 1], «44. Il vuoto documentario fra il 1279 e il Novecento» | § 11 | 1 [Z 1], 11. L’AIS e le attestazioni dialettali umbre |
| 1 [Z 1], «44. Il vuoto documentario fra il 1279 e il Novecento» | § 21 | 1 [Z 1], 21. «I Murelli»: il caso perugino e quello marscianese |
| 1 [Z 1], «44. Il vuoto documentario fra il 1279 e il Novecento» | § 22 | 1 [Z 1], 22. Il muretto a secco: *murello*, *morella*, *muriella* |
| 1 [Z 1], «44. Il vuoto documentario fra il 1279 e il Novecento» | § 18 | 1 [Z 1], 18. La base *mor-*: acqua stagnante |
| 1 [Z 1], «44. Il vuoto documentario fra il 1279 e il Novecento» | § 1 | 1 [Z 1], 1. Lo *Statuto del Comune di Perugia del 1279*: il capitolo sul *ponticellus* |
| 1 [Z 1], «44. Il vuoto documentario fra il 1279 e il Novecento» | § 48 | 1 [Z 1], 48. Che cosa deciderebbe la questione |
| 1 [Z 1], «48. Che cosa deciderebbe la questione» | § 12 | 1 [Z 1], 12. La densità umbra: che cosa ho verificato, e che cosa il dato vale |
| 1 [Z 1] b, «6. La persistenza del tracciato, e che cosa essa vale» | § 10-bis | 1 [Z 1] b, 10-bis. La carta del 1729: il mulino e il vocabolo Mazzamorello |
| 1 [Z 1] b, «10. Il mulino di Molinaccio: da toponimo a documento» | § 36 | 1 [Z 1] b, 36. Un punto da cui ricominciare: strutture isolate lungo le acque |
| 1 [Z 1] b, «10-bis. La carta del 1729: il mulino e il vocabolo Mazzamorello» | § 20 | 1 [Z 1] b, 20. Il nome non è un cognome: una verifica |
| 1 [Z 1] b, «17. La convergenza delle scale, e ciò che essa non discrimina» | §§ 13 | 1 [Z 1] b, 13. Il substrato: cinque milioni di anni di deposizione lacustre |
| 1 [Z 1] b, «17. La convergenza delle scale, e ciò che essa non discrimina» | 16 | 1 [Z 1] b, 16. Il catalogo delle inondazioni: 1775-1961 |
| 1 [Z 1] b, «20. Il nome non è un cognome: una verifica» | § 10-bis | 1 [Z 1] b, 10-bis. La carta del 1729: il mulino e il vocabolo Mazzamorello |
| 1 [Z 1] b, «35. Ciò che non è stato possibile trovare» | § 36 | 1 [Z 1] b, 36. Un punto da cui ricominciare: strutture isolate lungo le acque |
| 1 [M 1], «25. Sulla trasparenza semantica» | § 23.1 | 1 [M 1], 23.1. Sul primo elemento |
| 1 [M 1], «3. Il nome era già lì» | § 27 | 1 [M 1], 27. Sulla presenza romana |
| 1 [M 1], «3. Il nome era già lì» | § 4 | 1 [M 1], 4. Come si nominavano gli esposti |
| 1 [M 1], «5.1. Il munaciello di Matilde Serao» | § 7 | 1 [M 1], 7. Il battesimo negato |
| 1 [M 1], «7. Il battesimo negato» | § 8 | 1 [M 1], 8. L’altra sponda |
| 1 [M 5], «7. Che cosa era il Torracchione» | § 28 | 1 [M 5], 28. Bilancio della Parte III: una famiglia lessicale, due usi |
| 1 [M 5], «9. Il nome oggi, e il folletto di Cesi» | § 29 | 1 [M 5], 29. Il *mazzamurello* e le etimologie correnti |
| 1 [M 5], «24. Due letture concorrenti: il colore e il nome di persona» | § 25 | 1 [M 5], 25. *Mora* e *macìa*: il cumulo che copre il morto |
| 1 [M 5], «24. Due letture concorrenti: il colore e il nome di persona» | § 29 | 1 [M 5], 29. Il *mazzamurello* e le etimologie correnti |
| 1 [M 5], «25. *Mora* e *macìa*: il cumulo che copre il morto» | § 23 | 1 [M 5], 23. Il *murello* umbro: la spalletta del ponte |
| 1 [M 5], «25. *Mora* e *macìa*: il cumulo che copre il morto» | § 23 | 1 [M 5], 23. Il *murello* umbro: la spalletta del ponte |
| 1 [M 5], «25. *Mora* e *macìa*: il cumulo che copre il morto» | § 23 | 1 [M 5], 23. Il *murello* umbro: la spalletta del ponte |
| 1 [M 5], «29. Il *mazzamurello* e le etimologie correnti» | § 28 | 1 [M 5], 28. Bilancio della Parte III: una famiglia lessicale, due usi |
| 1 [M 5], «29-bis.1. La serie» | § 29-bis.2 | 1 [M 5], 29-bis.2. Le etimologie proposte |
| 1 [M 5], «35. Una verifica possibile: la carta dei toponimi e la carta del folletto» | § 29-bis.1 | 1 [M 5], 29-bis.1. La serie |
| 1 [C 6], «Nota ai criteri di citazione e ai rinvii» | § 3 | 1 [C 6], 3. 1 [C 6] c — Piceno, 1965 |
| 1 [C 6], «2.6. La mediazione scritta: «fantasma» e «folletto»» | § 3.10 | 1 [C 6], 3.10. Scoppa e i *Fatui* del Piceno |
| 1 [C 6], «11.3. Due cautele» | §§ 5 | 1 [C 6], 5. 1 [C 6] e — Foligno, 1980 |
| 1 [C 6], «11.3. Due cautele» | 6 | 1 [C 6], 6. 1 [C 6] f — Todi, 1985 |
| 1 [C 6], «11.3. Due cautele» | § 3.4 | 1 [C 6], 3.4. Il grillo e le anime nel mondo germanico |
| 1 [C 13], «5. Su *mazzamurro*» | § 10 | 1 [C 13], 10. Su Schweickard, e sui tre repertori |
| 1 [C 13], «5. Su *mazzamurro*» | § 7 | 1 [C 13], 7. Su *matia* |
| 1 [C 13], «7. Su *matia*» | § 9 | 1 [C 13], 9. Sulla convergenza |
| 1 [C 16], «8. Sulle Marche, e sul mazzamurello custode» | § 6.1 | 1 [C 16], 6.1. La Calabria |
| 1 [C 16], «8. Sulle Marche, e sul mazzamurello custode» | § 6.2 | 1 [C 16], 6.2. La Sicilia |
| 1 [C 16], «8. Sulle Marche, e sul mazzamurello custode» | § 6.1 | 1 [C 16], 6.1. La Calabria |
| 1 [C 19], «Nota d’impianto» | § 10 | 1 [C 19], 10. Su *amazzato* |
| 1 [C 19], «4. Sulla distinzione» | § 10 | 1 [C 19], 10. Su *amazzato* |
| 1 [C 19], «8. Sul berretto e le monete» | § 3 | 1 [C 19], 3. Sulla fonte |
| 1 [C 19], «10. Su *amazzato*» | § 4 | 1 [C 19], 4. Sulla distinzione |
| *Appendice ai commenti*, «Livello 2 — Inferito con alta probabilità» | § 18 | 1 [Z 1] b, 18. Un riscontro esterno per l’ipotesi etimologica: portata esatta |
| *Appendice ai commenti*, «Livello 3 — Ipotesi di lavoro» | § 36-bis | 1 [Z 1] b, 36-bis. Che cosa credo che fosse |
| *Appendice ai commenti*, «Livello 3 — Ipotesi di lavoro» | § 7 | 1 [M 1], 7. Il battesimo negato |
| *Appendice ai commenti*, «1 [M 5] — Quattro livelli di solidità» | § 24 | 1 [M 5], 24. Due letture concorrenti: il colore e il nome di persona |

## Appendice — Verifica di omissioni per file

Parole: sequenze alfanumeriche del testo convertito, note comprese. «Capoversi»: capoversi del Markdown, comprese le celle e le note. Nelle due colonne dei formati: parole mancanti rispetto al deposito, poi note, citazioni in blocco e riquadri contati nel compilato.

| File | Parole | Capoversi | Note | Citazioni | Riquadri | Tabelle | HTML: parole mancanti / note / citaz. / riq. | ePub: parole mancanti / note / citaz. / riq. |
|---|---:|---:|---:|---:|---:|---:|---|---|
| `1_colophon.md` | 209 | 5 | 0 | 0 | 0 | 0 | 0 / 0 / 0 / 0 | 0 / 0 / 0 / 0 |
| `1_premessa.md` | 1.644 | 18 | 0 | 0 | 0 | 0 | 0 / 0 / 0 / 0 | 0 / 0 / 0 / 0 |
| `1_Z_accenni.md` | 80 | 6 | 0 | 0 | 0 | 0 | 0 / 0 / 0 / 0 | 0 / 0 / 0 / 0 |
| `1_M_accenni.md` | 719 | 44 | 0 | 0 | 0 | 0 | 0 / 0 / 0 / 0 | 0 / 0 / 0 / 0 |
| `1_C_accenni.md` | 1.429 | 84 | 0 | 0 | 0 | 0 | 0 / 0 / 0 / 0 | 0 / 0 / 0 / 0 |
| `1_Z_commenti.md` | 276 | 6 | 0 | 0 | 0 | 0 | 0 / 0 / 0 / 0 | 0 / 0 / 0 / 0 |
| `1_Z1.md` | 39.422 | 643 | 19 | 65 | 0 | 2 | 0 / 19 / 65 / 0 | 0 / 19 / 65 / 0 |
| `1_Z1b.md` | 25.346 | 366 | 15 | 9 | 16 | 1 | 0 / 15 / 9 / 16 | 0 / 15 / 9 / 16 |
| `1_M_commenti.md` | 293 | 6 | 0 | 0 | 0 | 0 | 0 / 0 / 0 / 0 | 0 / 0 / 0 / 0 |
| `1_M1.md` | 27.765 | 356 | 9 | 2 | 47 | 0 | 0 / 9 / 2 / 47 | 0 / 9 / 2 / 47 |
| `1_M2.md` | 658 | 7 | 0 | 0 | 0 | 0 | 0 / 0 / 0 / 0 | 0 / 0 / 0 / 0 |
| `1_M3.md` | 522 | 7 | 0 | 0 | 0 | 0 | 0 / 0 / 0 / 0 | 0 / 0 / 0 / 0 |
| `1_M4.md` | 679 | 10 | 2 | 0 | 0 | 0 | 0 / 2 / 0 / 0 | 0 / 2 / 0 / 0 |
| `1_M5.md` | 25.464 | 428 | 10 | 33 | 10 | 1 | 0 / 10 / 33 / 10 | 0 / 10 / 33 / 10 |
| `1_M6.md` | 405 | 5 | 0 | 0 | 0 | 0 | 0 / 0 / 0 / 0 | 0 / 0 / 0 / 0 |
| `1_C_commenti.md` | 298 | 6 | 0 | 0 | 0 | 0 | 0 / 0 / 0 / 0 | 0 / 0 / 0 / 0 |
| `1_C1.md` | 1.896 | 34 | 1 | 0 | 0 | 0 | 0 / 1 / 0 / 0 | 0 / 1 / 0 / 0 |
| `1_C2.md` | 8.318 | 209 | 21 | 2 | 1 | 0 | 0 / 21 / 2 / 1 | 0 / 21 / 2 / 1 |
| `1_C3.md` | 1.615 | 27 | 2 | 0 | 0 | 0 | 0 / 2 / 0 / 0 | 0 / 2 / 0 / 0 |
| `1_C4.md` | 445 | 9 | 1 | 0 | 0 | 0 | 0 / 1 / 0 / 0 | 0 / 1 / 0 / 0 |
| `1_C5.md` | 841 | 9 | 1 | 0 | 0 | 0 | 0 / 1 / 0 / 0 | 0 / 1 / 0 / 0 |
| `1_C6.md` | 30.485 | 707 | 57 | 78 | 14 | 2 | 0 / 57 / 78 / 14 | 0 / 57 / 78 / 14 |
| `1_Sag1.md` | 14.259 | 329 | 7 | 21 | 7 | 3 | 0 / 7 / 21 / 7 | 0 / 7 / 21 / 7 |
| `1_C7.md` | 623 | 7 | 1 | 0 | 0 | 0 | 0 / 1 / 0 / 0 | 0 / 1 / 0 / 0 |
| `1_C8.md` | 411 | 7 | 2 | 0 | 0 | 0 | 0 / 2 / 0 / 0 | 0 / 2 / 0 / 0 |
| `1_C9.md` | 679 | 13 | 2 | 0 | 0 | 0 | 0 / 2 / 0 / 0 | 0 / 2 / 0 / 0 |
| `1_C10.md` | 297 | 7 | 2 | 0 | 0 | 0 | 0 / 2 / 0 / 0 | 0 / 2 / 0 / 0 |
| `1_C11.md` | 687 | 13 | 0 | 0 | 0 | 0 | 0 / 0 / 0 / 0 | 0 / 0 / 0 / 0 |
| `1_C12.md` | 748 | 18 | 3 | 0 | 0 | 0 | 0 / 3 / 0 / 0 | 0 / 3 / 0 / 0 |
| `1_C13.md` | 21.984 | 336 | 2 | 23 | 55 | 0 | 0 / 2 / 23 / 55 | 0 / 2 / 23 / 55 |
| `1_C14.md` | 399 | 6 | 1 | 0 | 0 | 0 | 0 / 1 / 0 / 0 | 0 / 1 / 0 / 0 |
| `1_C15.md` | 483 | 9 | 1 | 0 | 0 | 0 | 0 / 1 / 0 / 0 | 0 / 1 / 0 / 0 |
| `1_C16.md` | 10.427 | 139 | 8 | 17 | 6 | 0 | 0 / 8 / 17 / 6 | 0 / 8 / 17 / 6 |
| `1_C17.md` | 500 | 7 | 2 | 0 | 0 | 0 | 0 / 2 / 0 / 0 | 0 / 2 / 0 / 0 |
| `1_C18.md` | 396 | 5 | 0 | 0 | 0 | 0 | 0 / 0 / 0 / 0 | 0 / 0 / 0 / 0 |
| `1_C19.md` | 10.083 | 188 | 2 | 16 | 13 | 1 | 0 / 2 / 16 / 13 | 0 / 2 / 16 / 13 |
| `1_Z_appendice_commenti.md` | 3.733 | 71 | 0 | 0 | 0 | 0 | 0 / 0 / 0 / 0 | 0 / 0 / 0 / 0 |
| `1_M_appendice_commenti.md` | 1.986 | 38 | 0 | 0 | 0 | 0 | 0 / 0 / 0 / 0 | 0 / 0 / 0 / 0 |
| `1_C_appendice_commenti.md` | 2.641 | 86 | 0 | 0 | 0 | 1 | 0 / 0 / 0 / 0 | 0 / 0 / 0 / 0 |
| `1_Z_appendice_documentaria.md` | 324 | 8 | 0 | 0 | 0 | 0 | 0 / 0 / 0 / 0 | 0 / 0 / 0 / 0 |
| `1_M_appendice_documentaria.md` | 3.844 | 91 | 0 | 0 | 0 | 0 | 0 / 0 / 0 / 0 | 0 / 0 / 0 / 0 |
| `1_C_appendice_documentaria.md` | 7.130 | 278 | 0 | 0 | 0 | 0 | 0 / 0 / 0 / 0 | 0 / 0 / 0 / 0 |
| `1_apparati.md` | 1 | 0 | 0 | 0 | 0 | 0 | 0 / 0 / 0 / 0 | 0 / 0 / 0 / 0 |
| `1_apparati_nota_criteri.md` | 465 | 9 | 0 | 0 | 0 | 0 | 0 / 0 / 0 / 0 | 0 / 0 / 0 / 0 |
| `1_apparati_sigle.md` | 1.574 | 131 | 0 | 0 | 1 | 1 | 0 / 0 / 0 / 1 | 0 / 0 / 0 / 1 |
| `1_apparati_copie_digitali.md` | 217 | 4 | 0 | 0 | 0 | 0 | 0 / 0 / 0 / 0 | 0 / 0 / 0 / 0 |
| `1_apparati_tavola_abbreviazioni.md` | 628 | 37 | 0 | 0 | 0 | 0 | 0 / 0 / 0 / 0 | 0 / 0 / 0 / 0 |
| `1_apparati_bibliografia.md` | 17.538 | 670 | 0 | 0 | 0 | 0 | 0 / 0 / 0 / 0 | 0 / 0 / 0 / 0 |
---

## Aggiornamento — Punto C, preparazione della pubblicazione (7 dicembre 2026, sera)

Decisioni dell'autore:
- **Servizio:** GitHub Pages, dal progetto `mazzamorello-storia-di-un-nome` dell'account `alessandroperinicom-hash`.
- **Indirizzo:** <https://alessandroperinicom-hash.github.io/mazzamorello-storia-di-un-nome/>.
- **Download:** il sito ha nella barra laterale un pulsante che scarica l'ePub.
- **Caratteri:** incorporati nel sito; nell'ePub solo i segni rari.

Modifiche al progetto:
- **`1_colophon.md`.** «[indirizzo del sito]» → `<https://alessandroperinicom-hash.github.io/mazzamorello-storia-di-un-nome/>`. È l'unica modifica a un testo depositato. Il deposito del colophon (docx e Markdown) ha ancora il segnaposto: va allineato. Nella verifica di omissioni è l'unica differenza, nel sito e nell'ePub: mancano «indirizzo del sito» e c'è l'indirizzo.
- **`_quarto.yml`:**
  - `output-dir: docs`, perché GitHub Pages pubblica dalla cartella `/docs` del ramo `main`;
  - `site-url`;
  - `downloads: [epub]`;
  - le risorse `fonts/` e `.nojekyll`;
  - per il sito il foglio `fonts.css`, per l'ePub `epub-segni.css` con i caratteri di `fonts-epub/`.
- **Caratteri del sito (`fonts/`, 780 KB).** Merriweather 2.100, ridotto ai caratteri del volume e ai pesi 300-900, è rinominato «Mazzamorello Testo» come chiede la licenza OFL (Reserved Font Name). I Noto sono ridotti ai segni che Merriweather non ha. Il browser li carica tutti (prova con Chrome); `deposito.css` è invariato.
- **Segni rari nell'ePub (`fonts-epub/`, 77 KB; l'ePub passa da 1.089 a 1.135 KB).** Sono estratti dei Noto per il greco, l'ebraico, l'arabo, le abbreviazioni medievali, ✔ ✘ └ ✠ → ⟨ ⟩. Stanno in fondo alla sequenza dei caratteri: il lettore li usa solo per i segni che i suoi caratteri non hanno, e il carattere del testo resta quello del lettore.

Verifica dopo le modifiche:
- **EPUBCheck 5.1.0:** 0 errori, 0 avvertimenti.
- **Collegamenti:** 869 sigle, 1.654 rinvii a paragrafi, 8 «Livello» nei due formati, nessuno rotto.
- **Omissioni:** parole, note, citazioni, riquadri e tabelle coincidono con i depositi in 48 file su 48, salvo la sostituzione dell'indirizzo nel colophon.
