import { renderToString } from "react-dom/server";
import { MemoryRouter } from "react-router";
import { describe, expect, it, vi } from "vitest";
import { Navbar } from "~/components/Navbar";
import {
  type ReturnPolicyResult,
  type ShippingPolicyResult,
} from "~/utils/remix-application-port";

/**
 * Mandat BJ, délai de la décision du 24/12/2026 — le bandeau « Retours 14j » lit la
 * politique de retour servie par le backend (`useReturnPolicy()`), la même que
 * le JSON-LD. Sans règle lue, aucun délai n'est affiché.
 */
const returns = vi.hoisted(() => ({
  current: null as ReturnPolicyResult | null,
  shipping: null as ShippingPolicyResult | null,
}));

vi.mock("~/hooks/useRootData", () => ({
  useOptionalUser: () => null,
  useRootCart: () => null,
  useShippingPolicy: () => returns.shipping,
  useReturnPolicy: () => returns.current,
}));
vi.mock("~/components/navbar/CartSidebarSimple", () => ({
  CartSidebarSimple: () => null,
}));
vi.mock("~/components/navbar/UserDropdownMenu", () => ({
  UserDropdownMenu: () => null,
}));

const servie = (returnWindowDays: number): ReturnPolicyResult => ({
  country: "FR",
  returnWindowDays,
  returnShipmentDays: 14,
  refundDays: 14,
  returnMethod: "by_mail",
  returnFeesPaidBy: "customer",
  returnFeesWaivedFor: ["item_defect", "seller_error"],
  refundMethod: "original_payment_method",
});

const bandeau = () =>
  renderToString(
    <MemoryRouter initialEntries={["/"]}>
      <Navbar />
    </MemoryRouter>,
  );

describe("Navbar — bandeau des retours", () => {
  it("affiche le délai servi : « Retours 14j »", () => {
    returns.current = servie(14);
    expect(bandeau()).toMatch(/Retours (<!-- -->)?14(<!-- -->)?j/);
  });

  it("suit la règle reçue, pas une valeur du frontend", () => {
    returns.current = servie(45);
    const html = bandeau();
    expect(html).toMatch(/Retours (<!-- -->)?45(<!-- -->)?j/);
    expect(html).not.toMatch(/Retours (<!-- -->)?14/);
  });

  it("règle indisponible : aucun délai de retour affiché", () => {
    returns.current = null;
    expect(bandeau()).not.toMatch(/Retours/);
  });
});

/**
 * Mandat KP (amendement du 22 décembre 2026) — le bandeau du port écrit le
 * périmètre servi avec le seuil : le port n'est offert qu'en France
 * métropolitaine hors Corse.
 */
describe("Navbar — bandeau du port", () => {
  const texte = () =>
    bandeau()
      .replace(/<!-- -->/g, "")
      .replace(/<[^>]+>/g, " ")
      .replace(/\s+/g, " ");

  it("écrit le seuil servi et son périmètre, Corse exclue", () => {
    returns.current = null;
    returns.shipping = {
      flatFeeTTC: 9.9,
      freeShippingThresholdTTC: 150,
      freeShippingScope: "en France métropolitaine, hors Corse",
      freeShippingRegions: ["IDF"],
    };
    expect(texte()).toMatch(
      /Livraison gratuite dès 150€ en France métropolitaine, hors Corse/,
    );
    returns.shipping = null;
  });

  it("règle indisponible : aucune promesse de port", () => {
    returns.current = null;
    returns.shipping = null;
    expect(texte()).not.toMatch(/Livraison gratuite/);
  });
});
