# Come si compila e si pubblica il libro (istruzioni per l'autore)

Questa cartella è il progetto Quarto del volume, pronto per GitHub Pages. Contiene:

- **i 48 testi del volume** (`1_*.md`);
- **`index.md`**: la pagina d'apertura, che include colophon e Premessa;
- **`_quarto.yml`**: l'ordine del libro, i formati e l'indirizzo del sito;
- **i fogli di stile**:
  - `deposito.css`, quello comune;
  - `fonts.css`, i caratteri del sito;
  - `epub-segni.css`, i segni rari dell'ePub;
- **le cartelle dei caratteri** `fonts/` (sito) e `fonts-epub/` (ePub), con le licenze;
- **`rinvii.lua`**: il filtro che fa dei rinvii dei collegamenti;
- **`prepara_note.ts`**: lo script che prepara le note per l'ePub;
- **`docs/`**: il libro compilato (sito ed ePub), cioè quello che GitHub Pages pubblica.

Indirizzo del libro: <https://alessandroperinicom-hash.github.io/mazzamorello-storia-di-un-nome/>

## Compilare

1. Aprite la cartella in Esplora file.
2. Fate clic nello spazio vuoto della barra dell'indirizzo, scrivete `cmd` e premete Invio.
3. Nella finestra nera scrivete `quarto render` e premete Invio. Ci vogliono circa tre minuti.
4. La compilazione è finita quando compare `Output created: docs\index.html`.
5. In `docs` trovate il sito (`index.html`) e l'ePub (`Mazzamorello.epub`).

Per vedere il sito mentre lavorate, scrivete `quarto preview` invece di `quarto render`. Si chiude con Ctrl+C.

## Pubblicare (con GitHub Desktop)

**La prima volta:**
1. In GitHub Desktop: **File → Add local repository…**, poi **Choose…**, scegliete questa cartella e premete **Add repository**.
2. Compare l'avviso «This directory does not appear to be a Git repository». Fate clic sul collegamento **create a repository**, poi su **Create repository**. Lasciate il nome com'è: deve essere `mazzamorello-storia-di-un-nome`.
3. Premete **Publish repository** in alto.
4. Nella finestra che si apre, **togliete la spunta a «Keep this code private»**: GitHub Pages gratuito pubblica solo da progetti pubblici. Premete **Publish repository**.
5. Sul sito github.com aprite il progetto `mazzamorello-storia-di-un-nome` e andate in **Settings → Pages**.
6. In «Build and deployment» lasciate «Source: Deploy from a branch» e scegliete:
   - nel primo menu, **main**;
   - nel secondo, **/docs**.
7. Premete **Save**. Dopo uno o due minuti il libro è online all'indirizzo qui sopra.

**Le volte successive** (dopo aver cambiato un testo e ricompilato):
1. Aprite GitHub Desktop: a sinistra compaiono i file cambiati.
2. In basso a sinistra, nel campo **Summary**, scrivete due parole (per esempio «Correzione 1 [M 5]») e premete **Commit to main**.
3. Premete **Push origin** in alto. Il sito si aggiorna da solo in un paio di minuti.

## Da sapere

- **Le note.** Alla prima compilazione lo script ha dato alle note nomi unici (`[^3]` → `[^M5-3]` in `1_M5.md`). Nel libro non si vede nulla: le note restano numerate 1, 2, 3. Serve perché l'ePub riunisce tutti i capitoli in un solo testo. Se sostituite un file con quello di un nuovo deposito, ci pensa lo script.
- **Il registro dei rinvii.** In `_rinvii` il filtro scrive, a ogni compilazione, l'elenco dei collegamenti fatti; i file `.tsv` si aprono con un foglio di calcolo. Cercate `SENZA-ANCORA`: è un rinvio a un paragrafo inesistente, rimasto testo semplice. Oggi ce n'è uno solo, il «§ 17.22» di Buck, che è il paragrafo di un'opera esterna.
- **Un rinvio che porta nel posto sbagliato.** In `rinvii.lua` c'è la tabella `ECCEZIONI`: basta aggiungere una riga sul modello delle altre.
- **Versione e data.** A ogni nuova versione vanno aggiornate nel colophon («Versione 1.0, dicembre 2026») e in `_quarto.yml` (`date`).
- **OneDrive.** Tenete questa cartella **fuori da OneDrive**, per esempio in `C:\Users\Alessandro\Libri`: OneDrive e GitHub Desktop sincronizzano gli stessi file in due modi diversi, e possono intralciarsi.
