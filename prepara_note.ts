// prepara_note.ts — eseguito da Quarto prima di ogni compilazione (pre-render).
//
// Nell'ePub Quarto fonde tutti i capitoli in un solo testo: le etichette delle
// note, che in ogni capitolo ricominciano da [^1], si sovrapporrebbero.
// Lo script dà a ogni etichetta il nome del capitolo: [^3] in 1_M5.md diventa [^M5-3].
// Il testo stampato non cambia (le note restano numerate 1, 2, 3 …), ed è innocuo
// ripeterlo: le etichette già rinominate non si toccano.
// È scritto in TypeScript perché Quarto lo esegue da sé, senza programmi aggiuntivi.

const cartella = Deno.env.get("QUARTO_PROJECT_DIR") ?? Deno.cwd();

for (const voce of Deno.readDirSync(cartella)) {
  // solo i testi del volume (1_*.md); LEGGIMI.md e la relazione restano come sono
  if (!voce.isFile || !voce.name.startsWith("1_") || !voce.name.endsWith(".md")) continue;
  const nome = voce.name.slice(0, -3);
  const prefisso = nome.startsWith("1_") ? nome.slice(2) : nome;
  const percorso = `${cartella}/${voce.name}`;
  const testo = Deno.readTextFileSync(percorso);
  const nuovo = testo.replace(/\[\^(\d+)\]/g, (_m, n) => `[^${prefisso}-${n}]`);
  if (nuovo !== testo) Deno.writeTextFileSync(percorso, nuovo);
}
