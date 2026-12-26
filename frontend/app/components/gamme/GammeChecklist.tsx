import {
  Car,
  ChevronDown,
  CheckCircle,
  FileSearch,
  Filter,
  Search,
  Settings,
  Shield,
  Zap,
} from "lucide-react";
import { useId, useState } from "react";
import { Reveal } from "~/components/layout";

const MOBILE_LIMIT = 3;

interface CheckItem {
  label: string;
  desc: string;
  icon?: typeof Car;
}

interface GammeChecklistProps {
  items?: CheckItem[];
  gammeName?: string;
  h2Override?: string | null;
}

/** Assign an icon based on keywords in the label. */
function inferIcon(label: string): typeof Car {
  const l = label.toLowerCase();
  if (l.includes("véhicule") || l.includes("montage")) return Car;
  if (l.includes("moteur") || l.includes("motorisation")) return Filter;
  if (l.includes("référence") || l.includes("oe") || l.includes("réf"))
    return FileSearch;
  if (l.includes("diamètre") || l.includes("épaisseur") || l.includes("cote"))
    return Search;
  if (l.includes("paire") || l.includes("essieu")) return Settings;
  if (l.includes("ampérage") || l.includes("électr") || l.includes("connecti"))
    return Zap;
  if (l.includes("retour") || l.includes("garantie") || l.includes("échange"))
    return Shield;
  return Filter;
}

export default function GammeChecklist({
  items,
  gammeName: _gammeName,
  h2Override,
}: GammeChecklistProps) {
  const checks = items && items.length > 0 ? items : [];
  const [checked, setChecked] = useState<number[]>([]);

  const [expanded, setExpanded] = useState(false);
  const extraId = useId();
  if (checks.length === 0) return null;

  const toggle = (i: number) =>
    setChecked((p) => (p.includes(i) ? p.filter((x) => x !== i) : [...p, i]));

  const total = checks.length;
  // L’ordre relève du contenu de la gamme. Aucun classement calculé dans la vue.
  const renderCheck = (s: CheckItem, i: number) => {
    const ok = checked.includes(i);
    const Icon = s.icon || inferIcon(s.label);
    return (
      <Reveal key={s.label} delay={i * 60}>
        <button
          key={s.label}
          type="button"
          aria-pressed={ok}
          onClick={() => toggle(i)}
          className={`w-full h-full border rounded-[18px] p-4 text-left transition-all duration-200 relative shadow-[0_6px_18px_rgba(15,23,42,0.05)] ${
            ok
              ? "bg-emerald-50 border-emerald-300 shadow-md shadow-emerald-100 -translate-y-0.5 ring-2 ring-emerald-200"
              : "bg-slate-50/50 border-slate-200 hover:border-blue-200 hover:bg-white hover:shadow-sm hover:-translate-y-0.5"
          }`}
        >
          {ok ? (
            <span className="absolute -top-1.5 -right-1.5 w-5 h-5 bg-emerald-500 rounded-full flex items-center justify-center shadow-sm animate-subtle-fade-in">
              <CheckCircle size={11} className="text-white" />
            </span>
          ) : (
            <span className="absolute -top-1.5 -left-1.5 w-5 h-5 bg-blue-500 rounded-full flex items-center justify-center shadow-sm border-2 border-white text-[9px] font-bold text-white">
              {i + 1}
            </span>
          )}
          <span className="flex items-start gap-3">
            <span
              className={`w-8 h-8 rounded-lg flex items-center justify-center shrink-0 transition-all ${
                ok
                  ? "bg-emerald-500 shadow-md shadow-emerald-200"
                  : "bg-blue-50"
              }`}
            >
              <Icon size={15} className={ok ? "text-white" : "text-blue-600"} />
            </span>
            <span>
              <span
                className={`block text-[15px] font-semibold leading-tight break-words ${
                  ok ? "text-emerald-700" : "text-slate-800"
                }`}
              >
                {s.label}
              </span>
              <span className="block text-sm leading-relaxed text-slate-600 mt-1 break-words">
                {s.desc}
              </span>
            </span>
          </span>
        </button>
      </Reveal>
    );
  };

  return (
    <div data-section="reperes-achat" className="mb-8">
      <div className="flex items-center justify-between gap-3 mb-3">
        <h3 className="font-semibold text-base text-slate-800">
          {h2Override || "Avant l’achat"}
        </h3>
        <span aria-live="polite">
          <span
            className={`text-[11px] font-semibold px-2.5 py-1 rounded-lg ${
              checked.length === total
                ? "text-emerald-700 bg-emerald-50 border border-emerald-200"
                : "text-emerald-900 bg-slate-100"
            }`}
          >
            {checked.length}/{total}
          </span>
        </span>
      </div>

      {/* Progress bar */}
      <div className="h-1.5 bg-slate-100 rounded-full mb-5">
        <div
          className="h-full bg-gradient-to-r from-blue-500 to-emerald-500 rounded-full transition-all duration-500 ease-out"
          style={{ width: `${(checked.length / total) * 100}%` }}
        />
      </div>

      <div className="grid grid-cols-[repeat(auto-fit,minmax(min(100%,295px),1fr))] gap-3">
        {checks.slice(0, MOBILE_LIMIT).map(renderCheck)}
        {total > MOBILE_LIMIT && (
          <>
            <button
              type="button"
              aria-expanded={expanded}
              aria-controls={extraId}
              className="md:hidden [@media(scripting:none)]:[display:none] flex min-h-11 items-center justify-center gap-2 rounded-xl border border-blue-200 bg-blue-50 text-sm font-semibold text-blue-900 focus-visible:ring-2 focus-visible:ring-blue-600"
              onClick={() => setExpanded((value) => !value)}
            >
              {expanded
                ? "Masquer les critères supplémentaires"
                : total === MOBILE_LIMIT + 1
                  ? "Voir le dernier critère"
                  : "Voir les autres critères (" + (total - MOBILE_LIMIT) + ")"}
              <ChevronDown
                aria-hidden="true"
                size={18}
                className={expanded ? "rotate-180" : ""}
              />
            </button>
            <div
              id={extraId}
              className={
                expanded
                  ? "contents"
                  : "hidden md:contents [@media(scripting:none)]:contents"
              }
            >
              {checks
                .slice(MOBILE_LIMIT)
                .map((item, index) => renderCheck(item, index + MOBILE_LIMIT))}
            </div>
          </>
        )}
      </div>

      {checked.length === total && (
        <div className="mt-4 p-3.5 bg-emerald-50 border border-emerald-200 rounded-xl flex items-center gap-2.5 animate-subtle-fade-in">
          <CheckCircle size={16} className="text-emerald-500 shrink-0" />
          <span className="text-[12px] font-semibold text-emerald-700">
            Vous avez relu tous les points. Vérifiez les conditions de montage
            sur la page des pièces de votre véhicule.
          </span>
        </div>
      )}
    </div>
  );
}
