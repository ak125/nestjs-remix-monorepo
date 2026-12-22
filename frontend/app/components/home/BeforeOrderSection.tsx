import { HelpCircle, ShieldCheck, Truck } from "lucide-react";
import { Link } from "react-router";

import { Section, SectionHeader } from "~/components/layout";

// « Avant de commander » (direction V9/V10, mandat KO) : trois renvois vers les
// pages d'information existantes. Aucun chiffre, délai ou promesse ici : les
// conditions se lisent sur la page liée (role-matrix § R0).
const LINKS = [
  {
    to: "/legal/warranty",
    title: "Garantie et retours",
    action: "Consulter les conditions",
    Icon: ShieldCheck,
  },
  {
    to: "/legal/faq",
    title: "Questions fréquentes",
    action: "Consulter les réponses",
    Icon: HelpCircle,
  },
  {
    to: "/legal/shipping",
    title: "Livraison",
    action: "Voir les modalités",
    Icon: Truck,
  },
];

export default function BeforeOrderSection() {
  return (
    <Section variant="slate" spacing="md" id="avant-de-commander">
      <SectionHeader title="Avant de commander" />
      <ul className="grid grid-cols-1 gap-3 sm:grid-cols-3 lg:gap-4">
        {LINKS.map(({ to, title, action, Icon }) => (
          <li key={to}>
            <Link
              to={to}
              className="flex h-full min-h-16 items-center gap-3 rounded-2xl border border-slate-200 bg-white p-4 shadow-sm hover:shadow-md motion-safe:transition-shadow focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-cta-dark"
            >
              <Icon aria-hidden="true" className="size-6 shrink-0 text-navy" />
              <span className="min-w-0">
                <span className="block font-heading text-base font-semibold text-slate-900">
                  {title}
                </span>
                <span className="block text-sm text-slate-600">{action}</span>
              </span>
            </Link>
          </li>
        ))}
      </ul>
    </Section>
  );
}
