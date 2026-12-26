/**
 * Un seul téléphone et un seul horaire pour AutoMecanik : SITE_CONFIG.contact.
 *
 * Le code de frontend/app ne les écrit nulle part ailleurs ; les pages HTML
 * statiques et le pied de page du backend, qui ne peuvent pas l'importer,
 * doivent afficher les mêmes valeurs.
 */
import { readdirSync, readFileSync } from "node:fs";
import { join, relative } from "node:path";
import { describe, expect, it } from "vitest";
import { SITE_CONFIG } from "~/config/site";

const FRONTEND = join(__dirname, "../..");
const { phone } = SITE_CONFIG.contact;

const PHONE = /(?<![\w.+-])(?:\+33[\s.-]?|0)[1-9](?:[\s.-]?\d{2}){4}(?!\d)/g;
const HOURS =
  /\b(?:lun(?:di)?|mar(?:di)?|mer(?:credi)?|jeu(?:di)?|ven(?:dredi)?|sam(?:edi)?|dim(?:anche)?)\b[\s:,-]*(?:de\s)?\d{1,2}\s?h|\b7\s?j(?:ours)?\s?(?:\/|sur)\s?7\b/gi;

/** Numéros d'exemple des champs de saisie, jamais ceux d'AutoMecanik. */
const EXAMPLE_NUMBERS = ["612345678"];
/** Fiche utilisateur de démonstration, réservée à l'administration. */
const DEMO_FILES = ["app/routes/admin.users.$id.edit.tsx"];
const SOURCE = "app/config/site.ts";

const national = (value: string) => value.replace(/\D/g, "").slice(-9);

/** Texte sans tracés SVG ni balises, espaces réduits. */
const flatten = (source: string) =>
  source
    .replace(/\bd="[^"]*"/g, "")
    .replace(
      /<\/?[a-z][^<>]*>/gi,
      (tag) => ` ${tag.replace(/^<\/?\w+|>$/g, "")} `,
    )
    .replace(/\s+/g, " ");

const phonesIn = (source: string) =>
  (flatten(source).match(PHONE) ?? []).filter(
    (value) => !EXAMPLE_NUMBERS.includes(national(value)),
  );
const hoursIn = (source: string) => flatten(source).match(HOURS) ?? [];

const files = (dir: string, extension: RegExp) =>
  readdirSync(join(FRONTEND, dir), { recursive: true, withFileTypes: true })
    .filter((entry) => entry.isFile() && extension.test(entry.name))
    .map((entry) => relative(FRONTEND, join(entry.parentPath, entry.name)))
    .filter((file) => !/\.(test|spec)\./.test(file));

const read = (file: string) => readFileSync(join(FRONTEND, file), "utf8");

describe("coordonnées d'AutoMecanik : une seule source", () => {
  it("reconnaît les anciens textes fautifs", () => {
    for (const text of [
      "01 77 69 58 92",
      "TEL 0177695892 SASU",
      'href="tel:+33148497869"',
      "+33-1-48-47-96-27",
      "+33 1 23 45 67 89",
    ]) {
      expect(phonesIn(text), text).toHaveLength(1);
    }
    for (const text of [
      "Lun-Ven : 8h-18h",
      "<strong>Samedi:</strong> 8h00 - 12h00",
      "Support 7j/7",
    ]) {
      expect(hoursIn(text), text).toHaveLength(1);
    }
  });

  it("frontend/app n'écrit ni téléphone ni horaires hors de config/site.ts", () => {
    const found = files("app", /\.tsx?$/)
      .filter((file) => file !== SOURCE && !DEMO_FILES.includes(file))
      .flatMap((file) => {
        const source = read(file);
        return [...phonesIn(source), ...hoursIn(source)].map(
          (value) => `${file} : ${value}`,
        );
      });

    expect(found).toEqual([]);
  });

  it("les pages HTML statiques affichent le même téléphone et les mêmes horaires", () => {
    const found = files("public", /\.html$/).flatMap((file) => {
      const source = read(file).split(phone.hours).join("");
      return [
        ...phonesIn(source).filter(
          (value) => national(value) !== national(phone.raw),
        ),
        ...hoursIn(source),
      ].map((value) => `${file} : ${value}`);
    });

    expect(found).toEqual([]);
  });

  it("le pied de page du backend affiche le même téléphone", () => {
    const service = readFileSync(
      join(
        FRONTEND,
        "../backend/src/modules/layout/services/footer.service.ts",
      ),
      "utf8",
    );
    const phones = [...service.matchAll(/\bphone: '([^']+)'/g)].map(
      (m) => m[1],
    );

    expect(phones.length).toBeGreaterThan(0);
    expect(new Set(phones)).toEqual(new Set([phone.display]));
  });

  it("la configuration du support a le même téléphone et la même fin de journée", () => {
    const service = readFileSync(
      join(
        FRONTEND,
        "../backend/src/modules/support/services/support-config.service.ts",
      ),
      "utf8",
    );

    expect(service.match(PHONE)).toEqual([phone.display]);
    expect(service).toContain("'BUSINESS_HOURS_START', '09:00'");
    expect(service).toContain("'BUSINESS_HOURS_END', '18:00'");
  });

  it("le numéro affiché et le numéro composé sont les mêmes", () => {
    expect(national(phone.display)).toBe(national(phone.raw));
  });
});
