import { describe, expect, it } from "vitest";

import {
  getDefaultCompatErrors,
  getDefaultSafeTableRows,
  inferFamilyKey,
} from "~/utils/r1-family-defaults";

const conseils = (nom: string, famille: string) =>
  getDefaultCompatErrors(nom, inferFamilyKey(nom, famille));

describe("« Erreurs à éviter » : conseils par défaut d'une page gamme", () => {
  it.each([
    ["filtre d'habitacle", "Filtres"],
    ["filtre de boîte auto", "Filtres"],
    ["mâchoires de frein", "Freinage"],
    ["cylindre de roue", "Freinage"],
    ["rotule de direction", ""],
    ["bougie d'allumage", "Préchauffage et allumage"],
    ["serrure de capot-moteur", ""],
    ["filtre à air", "Filtres"],
    ["pièce inconnue", "Moteur"],
  ])("%s : trois conseils, sans conseil de famille", (nom, famille) => {
    expect(conseils(nom, famille)).toEqual([
      "Confondre deux motorisations proches (vérifiez la motorisation exacte)",
      `Se fier uniquement au modèle sans vérifier le type exact de ${nom}`,
      "Commander sans comparer la référence OE du constructeur",
    ]);
  });

  it.each([
    ["Disque de frein", "Freinage", "épaisseur minimale"],
    ["Étrier de frein", "Freinage", "épaisseur minimale"],
    ["Plaquette de frein", "Freinage", "épaisseur minimale"],
    ["Kit d'embrayage", "Embrayage", "volant moteur"],
    ["Compresseur de climatisation", "Climatisation", "réfrigérant"],
    ["Démarreur", "Système électrique", "ampérage"],
    ["Amortisseur", "Amortisseur et suspension", "sport et confort"],
    ["Turbo", "", "code moteur"],
    ["Témoin d'usure", "Freinage", "épaisseur minimale"],
    ["Guide d'embrayage", "", "volant moteur"],
  ])("%s : garde son conseil en deuxième position", (nom, famille, extrait) => {
    const liste = conseils(nom, famille);
    expect(liste).toHaveLength(4);
    expect(liste[1]).toContain(extrait);
  });

  it.each([
    ["Attelage", "d'attelage"],
    ["Amortisseur de direction", "d'amortisseur de direction"],
    ["Étrier de frein", "d'étrier de frein"],
    ["Capteur ABS", "de capteur ABS"],
    ["vanne egr", "de vanne EGR"],
  ])("%s : « type exact %s »", (nom, attendu) => {
    expect(conseils(nom, "")).toContain(
      `Se fier uniquement au modèle sans vérifier le type exact ${attendu}`,
    );
  });
});

describe("« Points à vérifier » : tableau de repli", () => {
  it.each([
    "Kit de réparation compresseur de clim",
    "Turbo",
    "Disque de frein",
    "Pièce inconnue",
  ])("%s : n'attribue aucune adaptation à un filtre", (nom) => {
    const rows = getDefaultSafeTableRows(inferFamilyKey(nom), nom);
    expect(JSON.stringify(rows)).not.toMatch(/adapte automatiquement/);
    expect(rows[0]).toEqual({
      element: "Montage / version véhicule",
      howToCheck: "Sélectionner son véhicule",
    });
  });

  const lignes = (nom: string) =>
    getDefaultSafeTableRows(inferFamilyKey(nom), nom).map((l) => l.element);
  const communes = ["Montage / version véhicule", "Référence OE constructeur"];

  it.each([
    ["Serrure de capot-moteur", "Version Euro / norme antipollution"],
    ["Câble de boîte vitesse", "Kit complet ou pièce seule"],
    ["Rotule de direction", "Hauteur et course d'amortissement"],
    ["Palier d'arbre de transmission", "Kit complet ou pièce seule"],
    ["Rotule de suspension", "Hauteur et course d'amortissement"],
    ["Mécatronique boîte automatique", "Kit complet ou pièce seule"],
  ])("%s : sans sa ligne hors sujet", (nom, gardee) => {
    expect(lignes(nom)).toEqual([...communes, gardee]);
  });

  it.each([
    ["Sphère de suspension", "Version sport ou confort"],
    ["Guide d'embrayage", "Type de volant moteur"],
    ["Joint de turbo", "Code moteur exact"],
  ])("%s : garde ses quatre lignes", (nom, gardee) => {
    expect(lignes(nom)).toHaveLength(4);
    expect(lignes(nom)).toContain(gardee);
  });
});
