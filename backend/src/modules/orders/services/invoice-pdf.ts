/**
 * Mandats BM et NB — PDF de facture et d'avoir, écrit à la main (PDF 1.4,
 * polices standard Helvetica, encodage WinAnsi). Aucune dépendance ajoutée : le
 * dépôt n'a pas de bibliothèque PDF et `package.json` est un fichier réservé.
 *
 * Mise en page du modèle version 2 (24 déc. 2026). Le contenu vient tout entier
 * de `BillingDocumentView`, la même vue que la page du compte : ce fichier
 * place du texte, il ne calcule et ne formule rien.
 */
import type { BillingDocumentView } from './billing-document';
import { INVOICE_LOGO } from './invoice-logo';

/** Caractères Unicode hors Latin-1 présents en français → code WinAnsi. */
const WIN_ANSI: Record<string, number> = {
  '€': 0x80,
  '‚': 0x82,
  '„': 0x84,
  '…': 0x85,
  '‘': 0x91,
  '’': 0x92,
  '“': 0x93,
  '”': 0x94,
  '–': 0x96,
  '—': 0x97,
  œ: 0x9c,
  Œ: 0x8c,
  Ÿ: 0x9f,
};

/** Texte → octets WinAnsi échappés pour une chaîne PDF `( … )`. */
export function pdfString(text: string): string {
  let out = '';
  for (const ch of text.normalize('NFC')) {
    const code = ch.codePointAt(0) ?? 63;
    // « ř », « ș »… absents de WinAnsi : la lettre nue plutôt que « ? ».
    const bare = ch.normalize('NFD').codePointAt(0) ?? 63;
    let byte: number;
    if (WIN_ANSI[ch] !== undefined) byte = WIN_ANSI[ch];
    else if (code === 0x09) byte = 0x20;
    else if (code >= 0x20 && code <= 0x7e) byte = code;
    else if (code >= 0xa0 && code <= 0xff) byte = code;
    else if (bare >= 0x20 && bare <= 0x7e) byte = bare;
    else byte = 0x3f; // « ? » : caractère non représentable
    const c = String.fromCharCode(byte);
    out += c === '\\' || c === '(' || c === ')' ? `\\${c}` : c;
  }
  return out;
}

// ── Largeurs des polices standard (AFM Adobe, millièmes du corps) ───────────

const widths = (list: string) => list.split(' ').map(Number);
/** Codes 0x20 à 0x7e, dans l'ordre. */
const HELVETICA = widths(
  '278 278 355 556 556 889 667 191 333 333 389 584 278 333 278 278 556 556 556 556 556 556 556 556 556 556 278 278 584 584 584 556 1015 667 667 722 722 667 611 778 722 278 500 667 556 833 722 778 667 778 722 667 611 722 667 944 667 667 611 278 278 278 469 556 333 556 556 500 556 556 278 556 556 222 222 500 222 833 556 556 556 556 333 500 278 556 500 722 500 500 500 334 260 334 584',
);
const HELVETICA_BOLD = widths(
  '278 333 474 556 556 889 722 238 333 333 389 584 278 333 278 278 556 556 556 556 556 556 556 556 556 556 333 333 584 584 584 611 975 722 722 722 722 667 611 778 722 278 556 722 611 833 722 778 667 778 722 667 611 722 667 944 667 667 611 333 278 333 584 556 333 556 611 556 611 556 333 611 611 278 278 556 278 889 611 611 611 611 389 556 333 611 556 778 556 556 500 389 280 389 584',
);
const OTHER_WIDTHS: Record<string, [number, number]> = {
  '’': [222, 278],
  '‘': [222, 278],
  '“': [333, 500],
  '”': [333, 500],
  '…': [1000, 1000],
  '—': [1000, 1000],
  œ: [944, 944],
  Œ: [1000, 1000],
  '°': [400, 400],
};

/** Largeur en points d'un texte dans la police standard. */
export function textWidth(text: string, size: number, bold = false): number {
  const table = bold ? HELVETICA_BOLD : HELVETICA;
  let total = 0;
  for (const ch of text.normalize('NFC')) {
    // Une lettre accentuée a la largeur de sa lettre nue.
    const base = ch === '\xa0' ? ' ' : ch.normalize('NFD')[0];
    total +=
      OTHER_WIDTHS[ch]?.[bold ? 1 : 0] ??
      table[(base.codePointAt(0) ?? 0) - 0x20] ??
      556;
  }
  return (total * size) / 1000;
}

/** Coupe un texte à la largeur donnée ; un mot trop long est coupé aussi. */
export function wrapText(
  text: string,
  max: number,
  size: number,
  bold = false,
): string[] {
  const out: string[] = [];
  let cur = '';
  // Coupe sur les espaces ordinaires : l'espace insécable reste collé.
  for (let word of text.split(/[ \t\r\n]+/).filter(Boolean)) {
    const joined = cur ? `${cur} ${word}` : word;
    if (textWidth(joined, size, bold) <= max) {
      cur = joined;
      continue;
    }
    if (cur) out.push(cur);
    while (textWidth(word, size, bold) > max) {
      let n = word.length - 1;
      while (n > 1 && textWidth(word.slice(0, n), size, bold) > max) n--;
      out.push(word.slice(0, n));
      word = word.slice(n);
    }
    cur = word;
  }
  if (cur) out.push(cur);
  return out;
}

// ── Mise en page ────────────────────────────────────────────────────────────

const PAGE_W = 595;
const PAGE_H = 842;
const LEFT = 54;
const RIGHT = PAGE_W - 54;
const TOP = PAGE_H - 48;
const BOTTOM = 62;
const MID = 345; // colonne de droite (titre, informations, totaux)
const PARTY = 307;
const COL_QTY = 339;
const COL_UNIT = 466;
const ARTICLE_W = 245;

const INK = '0.055 0.118 0.219';
const MUTED = '0.278 0.333 0.412';
const RULE = '0.745 0.808 0.890';
const SOFT_RULE = '0.886 0.910 0.941';
const PANEL = '0.910 0.925 0.957';

interface TextStyle {
  size: number;
  bold?: boolean;
  color?: string;
  align?: 'left' | 'right';
}

class Pages {
  readonly pages: string[][] = [[]];
  y = TOP;

  private push(op: string): void {
    this.pages[this.pages.length - 1].push(op);
  }

  /** Nouvelle page si la hauteur demandée ne tient plus. */
  ensure(height: number, onBreak?: () => void): void {
    if (this.y - height >= BOTTOM) return;
    this.pages.push([]);
    this.y = TOP;
    onBreak?.();
  }

  text(x: number, y: number, value: string, style: TextStyle): void {
    const { size, bold = false, color = INK, align = 'left' } = style;
    const at = align === 'right' ? x - textWidth(value, size, bold) : x;
    this.push(
      `BT ${color} rg /${bold ? 'F2' : 'F1'} ${size} Tf ${at.toFixed(2)} ${y.toFixed(2)} Td (${pdfString(value)}) Tj ET`,
    );
  }

  rule(x1: number, x2: number, y: number, width: number, color: string): void {
    this.push(
      `${color} RG ${width} w ${x1} ${y.toFixed(2)} m ${x2} ${y.toFixed(2)} l S`,
    );
  }

  panel(x: number, bottom: number, w: number, h: number): void {
    const y = Math.round(bottom);
    const r = 4;
    const k = r * 0.45;
    const [x2, y2] = [x + w, y + h];
    this.push(
      `${PANEL} rg ${x + r} ${y} m ${x2 - r} ${y} l ${x2 - k} ${y} ${x2} ${y + k} ${x2} ${y + r} c ` +
        `${x2} ${y2 - r} l ${x2} ${y2 - k} ${x2 - k} ${y2} ${x2 - r} ${y2} c ` +
        `${x + r} ${y2} l ${x + k} ${y2} ${x} ${y2 - k} ${x} ${y2 - r} c ` +
        `${x} ${y + r} l ${x} ${y + k} ${x + k} ${y} ${x + r} ${y} c f`,
    );
  }

  logo(x: number, top: number, width: number): number {
    const height = (width * INVOICE_LOGO.height) / INVOICE_LOGO.width;
    this.push(
      `q ${width} 0 0 ${height.toFixed(2)} ${x} ${(top - height).toFixed(2)} cm /Logo Do Q`,
    );
    return height;
  }
}

function drawHeader(p: Pages, doc: BillingDocumentView): void {
  let left = TOP - p.logo(LEFT, TOP, 136) - 20;
  p.text(LEFT, left, doc.seller.name, { size: 8.5, bold: true });
  for (const l of doc.seller.lines) {
    left -= 12.5;
    p.text(LEFT, left, l, { size: 8.5 });
  }

  let right = TOP - 17;
  p.text(MID, right, doc.title, { size: 20, bold: true });
  right -= 26;
  for (const { label, value } of doc.meta) {
    p.text(MID, right, label, { size: 9, color: MUTED });
    const room = RIGHT - MID - textWidth(label, 9) - 10;
    for (const part of wrapText(value, room, 9, true)) {
      p.text(RIGHT, right, part, { size: 9, bold: true, align: 'right' });
      right -= 15.5;
    }
  }
  p.y = Math.min(left - 22, right - 6);
  p.rule(LEFT, RIGHT, p.y, 0.7, RULE);
}

function drawParties(p: Pages, doc: BillingDocumentView): void {
  const top = p.y - 21;
  const bottoms = doc.parties.map((party, i) => {
    const x = i === 0 ? LEFT : PARTY;
    let y = top;
    p.text(x, y, party.title, { size: 10, bold: true });
    for (const l of party.lines) {
      for (const part of wrapText(l, (i === 0 ? PARTY : RIGHT) - x - 12, 9)) {
        y -= 13.5;
        p.text(x, y, part, { size: 9 });
      }
    }
    return y;
  });
  p.y = Math.min(...bottoms) - 17;
  p.rule(LEFT, RIGHT, p.y, 0.7, RULE);
}

function drawTableHead(p: Pages): void {
  const style: TextStyle = { size: 8.5, bold: true };
  p.y -= 26;
  p.text(LEFT, p.y, 'Article', style);
  p.text(COL_QTY, p.y, 'Quantité', { ...style, align: 'right' });
  p.text(COL_UNIT, p.y, 'Prix unitaire TTC', { ...style, align: 'right' });
  p.text(RIGHT, p.y, 'Total TTC', { ...style, align: 'right' });
  p.y -= 9;
  p.rule(LEFT, RIGHT, p.y, 1.2, INK);
}

function drawLines(p: Pages, doc: BillingDocumentView): void {
  drawTableHead(p);
  for (const l of doc.lines) {
    const label = wrapText(l.label, ARTICLE_W, 9, true);
    const detail = l.detail ? wrapText(l.detail, ARTICLE_W, 8) : [];
    p.ensure(16 + label.length * 12 + detail.length * 11 + 20, () =>
      drawTableHead(p),
    );
    p.y -= 16;
    p.text(COL_QTY, p.y, l.quantity, { size: 9, align: 'right' });
    p.text(COL_UNIT, p.y, l.unitTtc, { size: 9, align: 'right' });
    p.text(RIGHT, p.y, l.totalTtc, { size: 9, bold: true, align: 'right' });
    label.forEach((part, i) => {
      if (i > 0) p.y -= 12;
      p.text(LEFT, p.y, part, { size: 9, bold: true });
    });
    for (const part of detail) {
      p.y -= 12.5;
      p.text(LEFT, p.y, part, { size: 8, color: MUTED });
    }
    p.y -= 12;
    p.text(LEFT, p.y, l.tax, { size: 7.5, color: MUTED });
    p.y -= 11;
    p.rule(LEFT, RIGHT, p.y, 0.5, SOFT_RULE);
  }
}

function drawTotals(p: Pages, doc: BillingDocumentView): void {
  p.ensure(95);
  p.y -= 30;
  const big: TextStyle = { size: 16, bold: true };
  p.text(MID, p.y, 'Total TTC', big);
  p.text(RIGHT, p.y, doc.totals.ttc, { ...big, align: 'right' });
  p.y -= 11;
  p.rule(MID, RIGHT, p.y, 1.2, INK);
  const small: TextStyle = { size: 8.5, color: MUTED };
  for (const [label, value] of [
    [doc.totals.tvaLabel, doc.totals.tva],
    ['Total HT', doc.totals.ht],
  ]) {
    p.y -= 15;
    p.text(MID, p.y, label, small);
    p.text(RIGHT, p.y, value, { ...small, align: 'right' });
  }
}

function drawSettlement(p: Pages, doc: BillingDocumentView): void {
  const { strong, text } = doc.settlement;
  const width = RIGHT - LEFT - 22;
  const parts = wrapText(strong, width, 9, true);
  const last = textWidth(parts[parts.length - 1] ?? '', 9, true) + 4;
  const inline = text !== null && last + textWidth(text, 9) <= width;
  const rows = parts.length + (text !== null && !inline ? 1 : 0);
  const height = rows * 13 + 17;
  p.ensure(height + 22);
  p.y -= 22 + height;
  p.panel(LEFT, p.y, RIGHT - LEFT, height);
  let y = p.y + height - 18;
  parts.forEach((part, i) => {
    if (i > 0) y -= 13;
    p.text(LEFT + 11, y, part, { size: 9, bold: true });
  });
  if (text !== null) {
    if (!inline) y -= 13;
    p.text(LEFT + 11 + (inline ? last : 0), y, text, { size: 9 });
  }
}

function drawNotes(p: Pages, doc: BillingDocumentView): void {
  p.y -= 8;
  for (const note of doc.notes) {
    for (const part of wrapText(note, RIGHT - LEFT, 8.5)) {
      p.ensure(14);
      p.y -= 13;
      p.text(LEFT, p.y, part, { size: 8.5, color: MUTED });
    }
  }
}

function layout(doc: BillingDocumentView): string[] {
  const p = new Pages();
  drawHeader(p, doc);
  drawParties(p, doc);
  drawLines(p, doc);
  drawTotals(p, doc);
  drawSettlement(p, doc);
  drawNotes(p, doc);

  // Bas de page : capital s'il est configuré, numéro de page s'il y en a deux.
  const count = p.pages.length;
  return p.pages.map((ops, i) => {
    const foot = new Pages();
    const style: TextStyle = { size: 7, color: MUTED };
    if (doc.seller.capital) foot.text(LEFT, 34, doc.seller.capital, style);
    if (count > 1) {
      const label = `${doc.title} ${doc.number}, page ${i + 1} sur ${count}`;
      foot.text(RIGHT, 34, label, { ...style, align: 'right' });
    }
    return [...ops, ...foot.pages[0]].join('\n');
  });
}

/** Rend le document en PDF (Buffer). */
export function renderBillingPdf(doc: BillingDocumentView): Buffer {
  const streams = layout(doc);
  const objects: string[] = [];
  // 1 catalogue, 2 pages, 3 et 4 polices, 5 logo, 6 informations, puis les pages
  const pageIds = streams.map((_, i) => 7 + i * 2);
  objects[1] = '<< /Type /Catalog /Pages 2 0 R /Lang (fr-FR) >>';
  objects[2] = `<< /Type /Pages /Kids [${pageIds.map((id) => `${id} 0 R`).join(' ')}] /Count ${streams.length} >>`;
  objects[3] =
    '<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica /Encoding /WinAnsiEncoding >>';
  objects[4] =
    '<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica-Bold /Encoding /WinAnsiEncoding >>';
  const pixels = Buffer.from(INVOICE_LOGO.pixelsBase64, 'base64');
  const { paletteHex } = INVOICE_LOGO;
  objects[5] =
    `<< /Type /XObject /Subtype /Image /Width ${INVOICE_LOGO.width} /Height ${INVOICE_LOGO.height} ` +
    `/ColorSpace [/Indexed /DeviceRGB ${paletteHex.length - 1} <${paletteHex.join('')}>] ` +
    `/BitsPerComponent 8 /Filter /FlateDecode /Length ${pixels.length} >>\n` +
    `stream\n${pixels.toString('latin1')}\nendstream`;
  objects[6] = `<< /Title (${pdfString(`${doc.title} ${doc.number}`)}) >>`;
  streams.forEach((stream, i) => {
    const pageId = pageIds[i];
    const contentId = pageId + 1;
    objects[pageId] =
      `<< /Type /Page /Parent 2 0 R /MediaBox [0 0 ${PAGE_W} ${PAGE_H}] ` +
      `/Resources << /Font << /F1 3 0 R /F2 4 0 R >> /XObject << /Logo 5 0 R >> >> /Contents ${contentId} 0 R >>`;
    objects[contentId] =
      `<< /Length ${Buffer.byteLength(stream, 'latin1')} >>\nstream\n${stream}\nendstream`;
  });

  let body = '%PDF-1.4\n%\xe2\xe3\xcf\xd3\n';
  const offsets: number[] = [];
  for (let id = 1; id < objects.length; id++) {
    offsets[id] = Buffer.byteLength(body, 'latin1');
    body += `${id} 0 obj\n${objects[id]}\nendobj\n`;
  }
  const xrefOffset = Buffer.byteLength(body, 'latin1');
  body += `xref\n0 ${objects.length}\n0000000000 65535 f \n`;
  for (let id = 1; id < objects.length; id++) {
    body += `${String(offsets[id]).padStart(10, '0')} 00000 n \n`;
  }
  body += `trailer\n<< /Size ${objects.length} /Root 1 0 R /Info 6 0 R >>\nstartxref\n${xrefOffset}\n%%EOF\n`;
  return Buffer.from(body, 'latin1');
}
