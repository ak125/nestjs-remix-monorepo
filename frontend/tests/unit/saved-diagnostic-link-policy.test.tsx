/**
 * La politique de confidentialité annonce pendant combien de temps le lien
 * d'un résultat de diagnostic l'ouvre. Le serveur applique cette durée
 * (constante du module diagnostic). Ce test lie les deux : si la durée change
 * d'un côté seulement, la politique dirait autre chose que ce que fait le site.
 *
 * Il vérifie aussi que le paragraphe s'affiche sur la politique de
 * confidentialité, par ses deux adresses, et sur aucune autre page légale.
 */
import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { cleanup, render, screen } from "@testing-library/react";
import { createRoutesStub } from "react-router";
import { afterEach, describe, expect, it, vi } from "vitest";

import LegalPage from "~/routes/legal.$pageKey";
import PrivacyPolicyPage from "~/routes/politique-confidentialite";
import {
  SAVED_DIAGNOSTIC_LINK_POLICY_HTML,
  SAVED_DIAGNOSTIC_LINK_READ_DAYS,
} from "~/utils/saved-diagnostic-link-policy";

vi.mock("~/utils/logger", () => ({
  logger: { log: vi.fn(), error: vi.fn(), warn: vi.fn(), debug: vi.fn() },
}));

const SERVER_CONSTANT = readFileSync(
  resolve(
    __dirname,
    "../../../backend/src/modules/diagnostic-engine/constants/session-read.constants.ts",
  ),
  "utf8",
);

const HEADING = "Résultats du diagnostic en ligne";
const FROM_DATABASE = "<h3>Contact</h3><p>Texte venu de la base.</p>";

function renderLegalPage(
  path: string,
  Component: typeof LegalPage,
  key: string,
) {
  const Stub = createRoutesStub([
    {
      path,
      Component,
      HydrateFallback: () => null,
      loader: () => ({
        page: {
          key,
          title: "Page légale",
          content: FROM_DATABASE,
          description: "",
          keywords: "",
          breadcrumb: "Page légale",
          indexable: false,
        },
        fromDB: true,
      }),
    },
  ]);
  return render(<Stub initialEntries={[path.replace(":pageKey", key)]} />);
}

afterEach(cleanup);

describe("durée annoncée et durée appliquée", () => {
  it("la politique annonce la durée que le serveur applique", () => {
    const declared = SERVER_CONSTANT.match(
      /export const DIAGNOSTIC_SESSION_READ_MAX_AGE_DAYS = (\d+);/,
    );
    expect(declared).not.toBeNull();
    expect(SAVED_DIAGNOSTIC_LINK_READ_DAYS).toBe(Number(declared?.[1]));
  });

  it("le texte ne cite aucune autre durée", () => {
    const text = SAVED_DIAGNOSTIC_LINK_POLICY_HTML.replace(/<[^>]+>/g, " ");
    expect(text).toContain(`pendant ${SAVED_DIAGNOSTIC_LINK_READ_DAYS} jours`);
    expect(text.match(/\d+/g)).toEqual([
      String(SAVED_DIAGNOSTIC_LINK_READ_DAYS),
    ]);
  });

  it("le texte ne promet pas une suppression", () => {
    expect(SAVED_DIAGNOSTIC_LINK_POLICY_HTML).not.toMatch(
      /supprim|effac|détrui/i,
    );
  });
});

describe("affichage sur les pages légales", () => {
  it("s'affiche sur /politique-confidentialite, après le texte de la base", async () => {
    renderLegalPage(
      "/politique-confidentialite",
      PrivacyPolicyPage,
      "privacy",
    );
    const heading = await screen.findByRole("heading", { name: HEADING });
    const fromDatabase = screen.getByRole("heading", { name: "Contact" });
    expect(
      fromDatabase.compareDocumentPosition(heading) &
        Node.DOCUMENT_POSITION_FOLLOWING,
    ).toBeTruthy();
    expect(
      screen.getByText(
        new RegExp(`pendant ${SAVED_DIAGNOSTIC_LINK_READ_DAYS} jours`),
      ),
    ).toBeTruthy();
    expect(screen.getByText(/Ce lien sert de clé/)).toBeTruthy();
  });

  it("s'affiche sur /legal/privacy", async () => {
    renderLegalPage("/legal/:pageKey", LegalPage, "privacy");
    expect(await screen.findByRole("heading", { name: HEADING })).toBeTruthy();
  });

  it.each(["cgv", "cookies", "legal-notice", "terms"])(
    "ne s'affiche pas sur /legal/%s",
    async (key) => {
      renderLegalPage("/legal/:pageKey", LegalPage, key);
      await screen.findByRole("heading", { name: "Contact" });
      expect(screen.queryByRole("heading", { name: HEADING })).toBeNull();
    },
  );
});
