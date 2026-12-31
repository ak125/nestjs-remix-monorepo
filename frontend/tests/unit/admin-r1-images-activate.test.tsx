// @vitest-environment jsdom
import {
  cleanup,
  fireEvent,
  render,
  screen,
  waitFor,
} from "@testing-library/react";
import { createRoutesStub } from "react-router";
import { afterEach, expect, it, vi } from "vitest";
import AdminR1Images from "~/routes/admin.r1-images";

const URL_SEEN = "https://exemple.test/photo.webp";
const row = (rip_id: number, rip_selected: boolean) => ({
  rip_id,
  rip_slot_id: "HERO",
  rip_status: "approved",
  rip_selected,
  rip_image_url: URL_SEEN,
  rip_alt_text: "Photo",
  rip_prompt_text: "",
  rip_rag_fields_used: [],
});

afterEach(() => {
  cleanup();
  vi.unstubAllGlobals();
});

/** L'écran lit `db` ; `fetch` tient lieu de serveur. */
async function open(
  db: ReturnType<typeof row>[],
  server: () => Promise<Response>,
) {
  const fetch = vi.fn((..._args: [string, RequestInit]) => server());
  vi.stubGlobal("fetch", fetch);
  const loader = vi.fn(() => ({ pgAlias: "cardan", prompts: [...db] }));
  const Stub = createRoutesStub([
    {
      path: "/",
      Component: AdminR1Images,
      loader,
      HydrateFallback: () => null,
    },
  ]);
  render(<Stub />);
  await screen.findByText("Activer");
  return { fetch, loader };
}

it("refus du serveur : motif affiché, sélection relue et inchangée", async () => {
  const { fetch, loader } = await open(
    [row(1, true), row(2, false)],
    async () => Response.json({ message: "Photo changée" }, { status: 409 }),
  );
  fireEvent.click(screen.getByText("Activer"));
  expect((await screen.findByRole("alert")).textContent).toBe("Photo changée");
  await waitFor(() => expect(loader).toHaveBeenCalledTimes(2));
  expect(screen.getAllByText("Active")).toHaveLength(1);
  expect(screen.getByText("Activer")).toBeTruthy();
  const [path, init] = fetch.mock.calls[0];
  expect(path).toBe("/api/admin/r1-image-prompts/2/select");
  expect(JSON.parse(String(init.body))).toEqual({ expectedImageUrl: URL_SEEN });
});

it("succès : l'écran montre ce que la base contient", async () => {
  const db = [row(2, false)];
  await open(db, async () => {
    db[0] = row(2, true);
    return Response.json({ success: true });
  });
  fireEvent.click(screen.getByText("Activer"));
  expect(await screen.findByText("Active")).toBeTruthy();
  expect(screen.queryByRole("alert")).toBeNull();
});

it("envoi refusé : motif affiché, bouton rendu", async () => {
  await open([row(2, false)], async () =>
    Response.json({ message: "Auteur à fournir" }, { status: 400 }),
  );
  fireEvent.change(document.querySelector("input[type=file]")!, {
    target: { files: [new File(["x"], "x.webp", { type: "image/webp" })] },
  });
  expect((await screen.findByRole("alert")).textContent).toBe(
    "Auteur à fournir",
  );
  await waitFor(() =>
    expect(screen.getByText("Remplacer").closest("button")!.disabled).toBe(
      false,
    ),
  );
});
