import { copyFileSync, mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { checkFonts } from '../src/lib/font-check';

test('one font file per weight, with the widths used by the layout', () => {
  const installed = checkFonts();
  const dir = mkdtempSync(join(tmpdir(), 'fonts-'));
  const fonts = join(dir, 'fonts');
  const before = process.env.FONTCONFIG_FILE;
  const reset = () => {
    rmSync(fonts, { recursive: true, force: true });
    mkdirSync(fonts);
    copyFileSync(installed.regular, join(fonts, 'regular.ttf'));
    copyFileSync(installed.bold, join(fonts, 'bold.ttf'));
  };
  try {
    writeFileSync(
      join(dir, 'fonts.conf'),
      `<?xml version="1.0"?><!DOCTYPE fontconfig SYSTEM "fonts.dtd"><fontconfig><dir>${fonts}</dir><cachedir>${join(dir, 'cache')}</cachedir></fontconfig>`,
    );
    process.env.FONTCONFIG_FILE = join(dir, 'fonts.conf');
    reset();
    assert.deepEqual(checkFonts(), {
      regular: join(fonts, 'regular.ttf'),
      bold: join(fonts, 'bold.ttf'),
    });

    // Deux versions installées ensemble.
    copyFileSync(installed.bold, join(fonts, 'other-bold.ttf'));
    assert.throws(checkFonts, /Bold: one file expected/);

    // Même famille, une seule largeur différente dans la graisse normale.
    reset();
    const font = readFileSync(installed.regular);
    for (let i = 0; i < font.readUInt16BE(4); i++) {
      const at = 12 + i * 16;
      if (font.toString('latin1', at, at + 4) !== 'hmtx') continue;
      const glyph = font.readUInt32BE(at + 8) + 4 * 36; // « A »
      font.writeUInt16BE(font.readUInt16BE(glyph) + 1, glyph);
    }
    writeFileSync(join(fonts, 'regular.ttf'), font);
    assert.throws(checkFonts, /regular\.ttf: 1 widths differ .*U\+0041/);

    // Graisse absente : Fontconfig rendrait l'autre fichier sans le dire.
    reset();
    rmSync(join(fonts, 'bold.ttf'));
    assert.throws(checkFonts, /Bold: one file expected/);
  } finally {
    if (before === undefined) delete process.env.FONTCONFIG_FILE;
    else process.env.FONTCONFIG_FILE = before;
    rmSync(dir, { recursive: true, force: true });
  }
});
