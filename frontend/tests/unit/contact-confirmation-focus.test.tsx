/**
 * Page Contact (/contact) — confirmation visible après un envoi réussi.
 *
 * La confirmation remplace le formulaire sans changer de page : sans retour en
 * haut, l'écran restait sous le message. Une erreur de saisie garde son
 * comportement : défilement vers le premier champ en erreur.
 *
 * Identifiants fictifs : aucune donnée client.
 */
import {
  cleanup,
  fireEvent,
  render,
  screen,
  waitFor,
} from "@testing-library/react";
import { createRoutesStub } from "react-router";
import { afterEach, beforeEach, expect, it, vi } from "vitest";

import ContactPage from "~/routes/contact";

vi.mock("~/server/session.server", () => ({
  getSession: vi.fn(async () => ({ get: () => undefined })),
}));

const scrollTo = vi.fn();
const scrollIntoView = vi.fn();

beforeEach(() => {
  vi.stubGlobal("scrollTo", scrollTo);
  Element.prototype.scrollIntoView = scrollIntoView;
});
afterEach(() => {
  cleanup();
  vi.unstubAllGlobals();
  vi.clearAllMocks();
});

async function submit(result: unknown) {
  const Stub = createRoutesStub([
    {
      path: "/contact",
      Component: ContactPage,
      loader: () => ({
        isAuthenticated: false,
        supportConfig: { phone: "", email: "", workingHours: "" },
      }),
      action: () => result,
    },
  ]);
  render(<Stub initialEntries={["/contact"]} />);
  await screen.findByLabelText(/Nom/);
  scrollTo.mockClear();
  fireEvent.submit(document.querySelector("form") as HTMLFormElement);
}

it("succès : retour en haut sans animation et focus sur le titre", async () => {
  await submit({ success: true, ticketNumber: "msg_fictif" });

  const title = await screen.findByRole("heading", {
    name: "Message envoyé avec succès !",
  });
  await waitFor(() => expect(document.activeElement).toBe(title));
  expect(title.getAttribute("tabindex")).toBe("-1");
  expect(scrollTo).toHaveBeenCalledWith({ top: 0, behavior: "instant" });
  expect(scrollIntoView).not.toHaveBeenCalled();
});

it("erreur de saisie : défilement vers le champ, pas de saut en haut", async () => {
  await submit({
    success: false,
    fieldErrors: { subject: "Objet trop court" },
  });

  await waitFor(() => expect(document.activeElement?.id).toBe("subject"));
  expect(scrollIntoView).toHaveBeenCalledTimes(1);
  expect(scrollTo).not.toHaveBeenCalled();
});

it("échec de l'envoi : pas de saut en haut", async () => {
  await submit({ success: false, error: "Envoi impossible" });

  await screen.findByText("Envoi impossible");
  expect(scrollTo).not.toHaveBeenCalled();
});
