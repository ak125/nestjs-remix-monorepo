/**
 * /admin/leads — coordonnées du demandeur (liste et détail).
 *
 * Une demande déposée sans compte n'a pas de fiche client : la liste et le
 * détail affichent alors le nom, l'adresse et le téléphone saisis dans le
 * formulaire (`contact`, rendu par l'API des leads).
 *
 * Identités fictives.
 */
import { cleanup, render, screen } from "@testing-library/react";
import { createRoutesStub } from "react-router";
import { afterEach, describe, expect, it, vi } from "vitest";

import AdminLeadDetail from "~/routes/admin.leads.$id";
import AdminLeadsIndex from "~/routes/admin.leads._index";

vi.mock("~/utils/logger", () => ({
  logger: { error: vi.fn(), warn: vi.fn(), info: vi.fn() },
}));

const CONTACT = {
  name: "Camille Exemple",
  email: "camille@example.test",
  phone: "01 00 00 00 00",
};

const CUSTOMER = {
  cst_name: "Exemple",
  cst_fname: "Dominique",
  cst_mail: "dominique@example.test",
  cst_phone: "02 00 00 00 00",
};

function lead(overrides: Record<string, unknown> = {}) {
  return {
    msg_id: "msg_1",
    msg_date: "2026-12-10T10:00:00.000Z",
    msg_subject: "Disponibilité d'une référence",
    msg_content: "Bonjour, pouvez-vous me rappeler ?",
    msg_open: "1",
    msg_close: "0",
    msg_cnfa_id: null,
    msg_crm_status: "new",
    msg_crm_source_page: null,
    msg_crm_vehicle_info: null,
    msg_crm_part_requested: null,
    msg_crm_next_follow_up_at: null,
    msg_crm_internal_note: null,
    msg_crm_updated_at: null,
    customer: null,
    contact: CONTACT,
    ...overrides,
  };
}

function renderIndex(rows: unknown[]) {
  const Stub = createRoutesStub([
    {
      path: "/admin/leads",
      Component: AdminLeadsIndex,
      loader: () => ({
        rows,
        total: rows.length,
        page: 1,
        page_size: 50,
        filter_status: "",
        filter_follow_up: "any",
      }),
    },
  ]);
  render(<Stub initialEntries={["/admin/leads"]} />);
}

function renderDetail(row: unknown) {
  const Stub = createRoutesStub([
    {
      path: "/admin/leads/:id",
      Component: AdminLeadDetail,
      loader: () => ({ lead: row }),
    },
  ]);
  render(<Stub initialEntries={["/admin/leads/msg_1"]} />);
}

afterEach(() => {
  cleanup();
});

describe("/admin/leads — liste", () => {
  it("sans fiche client : nom, adresse et téléphone saisis", async () => {
    renderIndex([lead()]);

    expect(await screen.findByText(CONTACT.name)).toBeTruthy();
    expect(screen.getByText(new RegExp(CONTACT.email))).toBeTruthy();
    expect(screen.getByText(new RegExp(CONTACT.phone))).toBeTruthy();
  });

  it("demande antérieure avec fiche client : affichage inchangé", async () => {
    renderIndex([lead({ contact: null, customer: CUSTOMER })]);

    expect(await screen.findByText("Dominique Exemple")).toBeTruthy();
  });

  it("ni fiche ni coordonnées : tiret", async () => {
    renderIndex([lead({ contact: null })]);

    await screen.findByText("Disponibilité d'une référence");
    expect(screen.queryByText(CONTACT.name)).toBeNull();
  });
});

describe("/admin/leads/:id — détail", () => {
  it("sans fiche client : ligne Demandeur avec nom, adresse et téléphone", async () => {
    renderDetail(lead());

    const label = await screen.findByText("Demandeur :");
    const line = label.parentElement?.textContent ?? "";

    expect(line).toContain(CONTACT.name);
    expect(line).toContain(CONTACT.email);
    expect(line).toContain(CONTACT.phone);
  });

  it("fiche client et coordonnées saisies : les deux lignes", async () => {
    renderDetail(lead({ customer: CUSTOMER }));

    const requester = await screen.findByText("Demandeur :");
    const customer = screen.getByText("Client :");

    expect(requester.parentElement?.textContent).toContain(CONTACT.phone);
    expect(customer.parentElement?.textContent).toContain("Dominique Exemple");
    expect(customer.parentElement?.textContent).toContain(CUSTOMER.cst_phone);
  });

  it("demande antérieure sans coordonnées : pas de ligne Demandeur", async () => {
    renderDetail(lead({ contact: null, customer: CUSTOMER }));

    await screen.findByText("Client :");
    expect(screen.queryByText("Demandeur :")).toBeNull();
  });
});
