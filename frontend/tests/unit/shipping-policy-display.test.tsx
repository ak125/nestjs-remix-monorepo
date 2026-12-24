import { cleanup, render } from "@testing-library/react";
import { type ReactElement } from "react";
import { renderToString } from "react-dom/server";
import { MemoryRouter } from "react-router";
import { afterEach, describe, expect, it, vi } from "vitest";

import {
  applicableFreeShippingThreshold,
  formatShippingAmount,
  freeShippingPercent,
} from "~/components/cart/cart-utils";
import { CartSummaryBlock } from "~/components/cart/CartSummaryBlock";
import { FreeShippingProgress } from "~/components/cart/FreeShippingProgress";
import { CheckoutOrderSummary } from "~/components/checkout/CheckoutOrderSummary";
import { FreeShippingBar } from "~/components/checkout/FreeShippingBar";
import { buildFaqFallback } from "~/components/home/constants";
import { CartSidebarSimple } from "~/components/navbar/CartSidebarSimple";
import { type CartSummary } from "~/schemas/cart.schemas";
import { type ShippingPolicyResult } from "~/utils/remix-application-port";

/**
 * Mandat BJ — le frontend ne porte aucun seuil ni forfait de port : il affiche
 * la règle servie par le backend (`useShippingPolicy()`), et n'affiche aucune
 * promesse de seuil quand cette règle n'a pas pu être lue.
 *
 * Mandat KP (amendement du 22 décembre 2026) — le port n'est offert qu'en France
 * métropolitaine hors Corse : toute promesse écrit le périmètre servi, et un
 * panier livré en Corse ou en DOM-TOM (seuil de zone `null`) n'en affiche aucune.
 */
const policy = vi.hoisted(() => ({
  current: null as {
    flatFeeTTC: number;
    freeShippingThresholdTTC: number;
    freeShippingScope: string;
    freeShippingRegions: readonly string[];
  } | null,
  cart: null as unknown,
}));

vi.mock("~/hooks/useRootData", () => ({
  useShippingPolicy: () => policy.current,
  useReturnPolicy: () => null,
  useRootCart: () => policy.cart,
}));

afterEach(() => {
  cleanup();
  policy.current = null;
  policy.cart = null;
});

const SCOPE = "en France métropolitaine, hors Corse";

const SERVED: ShippingPolicyResult = {
  flatFeeTTC: 9.9,
  freeShippingThresholdTTC: 150,
  freeShippingScope: SCOPE,
  freeShippingRegions: [
    "ARA",
    "BFC",
    "BRE",
    "CVL",
    "GES",
    "HDF",
    "IDF",
    "NAQ",
    "NOR",
    "OCC",
    "PAC",
    "PDL",
  ],
};

/** Texte lu par le client, sans balises ni séparateurs de rendu serveur. */
const texte = (ui: ReactElement): string =>
  renderToString(<MemoryRouter>{ui}</MemoryRouter>)
    .replace(/<!-- -->/g, "")
    .replace(/<[^>]+>/g, " ")
    .replace(/\s+/g, " ");

const PROMESSE = /gratuit|offert/i;

const summary = (
  subtotal: number,
  shipping_cost: number,
  delivery?: CartSummary["delivery"],
): CartSummary => ({
  total_items: 1,
  subtotal,
  tax_amount: 0,
  consigne_total: 0,
  shipping_cost,
  total_price: subtotal + shipping_cost,
  currency: "EUR",
  delivery,
});

// zone, seuil servi pour la zone, port de la grille pour 3 kg
const HORS_METROPOLE: Array<[string, number]> = [
  ["corse", 17.39],
  ["domtom1", 38.9],
  ["domtom2", 55.96],
];

describe("formatShippingAmount", () => {
  it("écrit un montant entier sans décimales et un forfait à deux décimales", () => {
    expect(formatShippingAmount(150)).toBe("150€");
    expect(formatShippingAmount(9.9)).toBe("9,90€");
  });
});

describe("buildFaqFallback", () => {
  it("écrit le seuil servi dans la réponse sur la livraison", () => {
    const delivery = buildFaqFallback(SERVED, null).find((f) =>
      f.q.includes("délais de livraison"),
    );
    expect(delivery?.a).toContain(
      "Livraison gratuite dès 150€ d'achat en France métropolitaine, hors Corse.",
    );
  });

  it("n'écrit aucune promesse de seuil quand la règle est inconnue", () => {
    const text = buildFaqFallback(null, null)
      .map((f) => f.a)
      .join(" ");
    expect(text).not.toMatch(/gratuite/i);
  });
});

describe("applicableFreeShippingThreshold", () => {
  it("aucune adresse connue → seuil de la métropole servi", () => {
    expect(applicableFreeShippingThreshold(undefined, SERVED)).toBe(150);
  });

  it("zone avec seuil → ce seuil", () => {
    expect(applicableFreeShippingThreshold(150, SERVED)).toBe(150);
  });

  it("Corse ou DOM-TOM (null) → aucun seuil, même si la règle est servie", () => {
    expect(applicableFreeShippingThreshold(null, SERVED)).toBeNull();
  });

  it("règle inconnue → aucun seuil", () => {
    expect(applicableFreeShippingThreshold(undefined, null)).toBeNull();
  });
});

describe("FreeShippingProgress", () => {
  it("annonce le reste à ajouter jusqu'au seuil servi", () => {
    policy.current = SERVED;
    const { container } = render(<FreeShippingProgress subtotal={54.38} />);
    expect(container.textContent).toMatch(/95,62/);
    expect(container.textContent).toMatch(
      /Livraison offerte dès 150,00\s€ en France métropolitaine, hors Corse/,
    );
  });

  it("sous le seuil à 149,99 €, débloquée à 150,00 €, périmètre écrit", () => {
    policy.current = SERVED;
    const sous = render(<FreeShippingProgress subtotal={149.99} />);
    expect(sous.container.textContent).not.toContain("débloquée");
    expect(sous.container.textContent).toMatch(/0,01/);
    cleanup();

    const { container } = render(<FreeShippingProgress subtotal={150} />);
    expect(container.textContent).toContain(
      "Livraison offerte débloquée en France métropolitaine, hors Corse",
    );
  });

  it.each([54.38, 149.99, 150, 200, 1500])(
    "Corse et DOM-TOM (seuil de zone null), panier de %s € → rien",
    (subtotal) => {
      policy.current = SERVED;
      const { container } = render(
        <FreeShippingProgress subtotal={subtotal} zoneThreshold={null} />,
      );
      expect(container.firstChild).toBeNull();
    },
  );

  it("suit le seuil de la zone livrée quand il est connu", () => {
    policy.current = SERVED;
    const { container } = render(
      <FreeShippingProgress subtotal={120} zoneThreshold={150} />,
    );
    expect(container.textContent).not.toContain("débloquée");
    expect(container.textContent).toMatch(/30,00/);
  });

  it("ne rend rien quand la règle est inconnue", () => {
    policy.current = null;
    const { container } = render(<FreeShippingProgress subtotal={54.38} />);
    expect(container.firstChild).toBeNull();
  });
});

describe("adresse connue, seuil de 150 € → aucune mention de la métropole", () => {
  it.each([54.38, 150, 200])("panier de %s €", (subtotal) => {
    policy.current = SERVED;
    policy.cart = {
      items: [],
      summary: {
        ...summary(subtotal, 0, {
          zone: "france",
          destination: "à Monaco",
          free_from_subtotal: 150,
        }),
        total_items: 1,
      },
    };
    for (const ecran of [
      <FreeShippingBar key="tunnel" subtotal={subtotal} zoneThreshold={150} />,
      <FreeShippingProgress
        key="panier"
        subtotal={subtotal}
        zoneThreshold={150}
      />,
      <CartSidebarSimple key="tiroir" isOpen={false} onClose={() => {}} />,
    ]) {
      const html = texte(ecran);
      expect(html).toMatch(/livraison (offerte|gratuite)/i);
      expect(html).not.toContain("métropolitaine");
    }
  });
});

describe("FreeShippingBar (commande)", () => {
  it("métropole sous le seuil : reste à ajouter, périmètre écrit", () => {
    policy.current = SERVED;
    const { container } = render(<FreeShippingBar subtotal={54.38} />);
    expect(container.textContent).toMatch(/95,62/);
    expect(container.textContent).toContain(
      "pour la livraison gratuite en France métropolitaine, hors Corse",
    );
  });

  it("métropole à 150,00 € : offerte, périmètre écrit", () => {
    policy.current = SERVED;
    const { container } = render(<FreeShippingBar subtotal={150} />);
    expect(container.textContent).toContain(
      "Livraison OFFERTE en France métropolitaine, hors Corse",
    );
  });

  it.each([54.38, 150, 200])(
    "Corse et DOM-TOM (seuil de zone null), panier de %s € → rien",
    (subtotal) => {
      policy.current = SERVED;
      const { container } = render(
        <FreeShippingBar subtotal={subtotal} zoneThreshold={null} />,
      );
      expect(container.firstChild).toBeNull();
    },
  );

  it("ne rend rien quand la règle est inconnue", () => {
    const { container } = render(<FreeShippingBar subtotal={200} />);
    expect(container.firstChild).toBeNull();
  });
});

describe("CartSummaryBlock (panier)", () => {
  it("aucune adresse connue, 200 € : offerte, périmètre écrit", () => {
    policy.current = SERVED;
    const html = texte(
      <CartSummaryBlock summary={summary(200, 0)} isUpdating={false} />,
    );
    expect(html).toContain("OFFERTE");
    expect(html).toContain(SCOPE);
  });

  it("aucune adresse connue, sous le seuil, port pas encore calculé : promesse avec périmètre", () => {
    policy.current = SERVED;
    const html = texte(
      <CartSummaryBlock summary={summary(54.38, 0)} isUpdating={false} />,
    );
    expect(html).toMatch(
      /Offerte dès 150,00\s€ en France métropolitaine, hors Corse/,
    );
  });

  it.each(HORS_METROPOLE)(
    "%s, panier de 200 € : port de la grille, aucune promesse",
    (zone, port) => {
      policy.current = SERVED;
      const html = texte(
        <CartSummaryBlock
          summary={summary(200, port, {
            zone,
            destination: null,
            free_from_subtotal: null,
          })}
          isUpdating={false}
        />,
      );
      expect(html).toContain(port.toFixed(2).replace(".", ","));
      expect(html).not.toMatch(PROMESSE);
      expect(html).not.toContain(SCOPE);
    },
  );

  it.each(HORS_METROPOLE)(
    "%s, port pas encore calculé : « calculée avant le paiement », aucune promesse",
    (zone) => {
      policy.current = SERVED;
      const html = texte(
        <CartSummaryBlock
          summary={summary(200, 0, {
            zone,
            destination: null,
            free_from_subtotal: null,
          })}
          isUpdating={false}
        />,
      );
      expect(html).toContain("Calculée avant le paiement");
      expect(html).not.toMatch(PROMESSE);
    },
  );
});

describe("CartSidebarSimple (tiroir du panier)", () => {
  const tiroir = (subtotal: number, delivery?: CartSummary["delivery"]) => {
    policy.current = SERVED;
    policy.cart = {
      items: [],
      summary: { ...summary(subtotal, 0, delivery), total_items: 1 },
    };
    return texte(<CartSidebarSimple isOpen={false} onClose={() => {}} />);
  };

  it("aucune adresse connue, sous le seuil : promesse avec périmètre", () => {
    const html = tiroir(54.38);
    expect(html).toMatch(
      /Livraison gratuite dès 150€ en France métropolitaine, hors Corse/,
    );
  });

  it("aucune adresse connue, 150,00 € : offerte, périmètre écrit", () => {
    const html = tiroir(150);
    expect(html).toContain("Livraison OFFERTE !");
    expect(html).toContain(SCOPE);
  });

  it.each(HORS_METROPOLE)(
    "%s : aucune promesse, à 54,38 € comme à 200 €",
    (zone) => {
      for (const subtotal of [54.38, 150, 200]) {
        const html = tiroir(subtotal, {
          zone,
          destination: null,
          free_from_subtotal: null,
        });
        expect(html).not.toMatch(PROMESSE);
        expect(html).not.toContain(SCOPE);
      }
    },
  );
});

describe("freeShippingPercent", () => {
  it.each([
    [149.99, 99],
    [150, 100],
    [200, 100],
    [148.5, 99],
    [43.5, 29],
    [0, 0],
  ])("%s € sur 150 € → %s %", (subtotal, percent) => {
    expect(freeShippingPercent(subtotal, 150)).toBe(percent);
  });

  it("149,99 € : ni la barre du panier ni le tiroir n'écrivent 100%", () => {
    policy.current = SERVED;
    policy.cart = { items: [], summary: summary(149.99, 9.9) };
    for (const html of [
      texte(<FreeShippingProgress subtotal={149.99} />),
      texte(<CartSidebarSimple isOpen={false} onClose={() => {}} />),
    ]) {
      expect(html).toContain("99%");
      expect(html).not.toContain("100%");
    }
  });
});

describe("Destination à côté du port (panier)", () => {
  const bloc = (delivery?: CartSummary["delivery"]) => {
    policy.current = SERVED;
    return texte(
      <CartSummaryBlock
        summary={summary(200, 25.29, delivery)}
        isUpdating={false}
      />,
    );
  };

  it.each([
    ["corse", "en Corse"],
    ["france", "à Monaco"],
  ])("%s → « Livraison %s », lien vers l'adresse", (zone, destination) => {
    const html = bloc({ zone, destination, free_from_subtotal: null });
    expect(html).toContain(`Livraison ${destination}`);
    expect(html).toContain("Changer d&#x27;adresse");
  });

  it.each([
    ["étranger", "france", null],
    ["La Réunion", "domtom1", "à La Réunion"],
    ["Nouvelle-Calédonie", "domtom2", "en Nouvelle-Calédonie"],
  ])(
    "%s, non servie → motif du serveur, ni port offert ni montant",
    (_cas, zone, destination) => {
      const refusal =
        "Nous livrons en France métropolitaine, en Corse et à Monaco. Nous ne livrons pas à cette adresse.";
      const html = bloc({
        zone,
        destination,
        free_from_subtotal: null,
        refusal,
      });
      expect(html).toContain(refusal);
      expect(html).toContain("Indisponible");
      expect(html).toContain("Formulaire de contact");
      expect(html).not.toMatch(/OFFERTE|Offerte d/);
    },
  );

  it("Monaco, port offert → jamais « en France métropolitaine »", () => {
    const html = bloc({
      zone: "france",
      destination: "à Monaco",
      free_from_subtotal: 150,
    });
    expect(html).toContain("Livraison à Monaco");
    expect(html).toContain("OFFERTE");
    expect(html).not.toContain("métropolitaine");
  });

  it("aucune adresse, ou destination inconnue → aucune destination", () => {
    for (const delivery of [
      undefined,
      { zone: "france", destination: null, free_from_subtotal: 150 },
    ]) {
      expect(bloc(delivery)).not.toMatch(/Livraison (en|à) |adresse/);
    }
  });
});

describe("Livraison refusée : le montant n'est qu'un sous-total", () => {
  const refus = {
    zone: "domtom1",
    destination: "à La Réunion",
    free_from_subtotal: null,
    refusal: "Nous ne livrons pas à cette adresse.",
  };
  const ecrans = (delivery?: CartSummary["delivery"]) => {
    const s = { ...summary(54.38, 0, delivery), total_items: 1 };
    policy.current = SERVED;
    policy.cart = { items: [], summary: s };
    return {
      panier: texte(<CartSummaryBlock summary={s} isUpdating={false} />),
      tunnel: texte(
        <CheckoutOrderSummary cart={{ items: [], summary: s }} total={54.38} />,
      ),
      tiroir: texte(<CartSidebarSimple isOpen={false} onClose={() => {}} />),
    };
  };

  it.each(["panier", "tunnel", "tiroir"] as const)(
    "%s : « Sous-total », jamais « Total »",
    (ecran) => {
      const html = ecrans(refus)[ecran];
      expect(html).toMatch(/Sous-total 54,38/);
      expect(html).not.toMatch(/\bTotal\b/);
    },
  );

  it.each([
    ["panier", /Total TTC 54,38/],
    ["tunnel", / Total 54,38/],
    ["tiroir", /Total TTC 54,38/],
  ] as const)("%s, adresse servie : « Total » inchangé", (ecran, total) => {
    expect(ecrans()[ecran]).toMatch(total);
    expect(ecrans({ ...refus, zone: "corse", refusal: null })[ecran]).toMatch(
      total,
    );
  });
});

describe("Délai annoncé (commande)", () => {
  type Estimate = { from: string; to: string } | null;
  const recapitulatif = (estimate?: Estimate, refusal: string | null = null) =>
    texte(
      <CheckoutOrderSummary
        cart={{
          items: [],
          summary: summary(54.38, 9.9, {
            zone: "france",
            destination: null,
            free_from_subtotal: null,
            refusal,
          }),
        }}
        total={64.28}
        deliveryEstimate={estimate}
      />,
    );

  it.each([null, undefined])("%s : aucune date, « Expédié sous 24-48h »", (e) => {
    const html = recapitulatif(e);
    expect(html).toContain("Expédié sous 24-48h");
    expect(html).not.toMatch(/Livraison estim|sous 24h/);
  });

  it("dates du serveur, écrites sans décalage de fuseau", () => {
    const html = recapitulatif({ from: "2026-12-29", to: "2027-01-04" });
    expect(html).toContain(
      "Livraison estimée du mardi 29 décembre au lundi 4 janvier",
    );
    expect(html).toContain("Expédié sous 24-48h");
    expect(recapitulatif({ from: "2027-02-01", to: "2027-02-03" })).toContain(
      "du lundi 1er février au mercredi 3 février",
    );
  });

  it("livraison refusée : aucune date, même si le serveur en envoyait une", () => {
    const html = recapitulatif(
      { from: "2026-12-29", to: "2027-01-04" },
      "Nous ne livrons pas à cette adresse.",
    );
    expect(html).not.toMatch(/Livraison estim/);
  });
});
