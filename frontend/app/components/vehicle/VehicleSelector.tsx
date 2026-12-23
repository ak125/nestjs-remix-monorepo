// 📁 frontend/app/components/vehicle/VehicleSelector.tsx
// 🚗 VehicleSelector unifié - Un seul composant pour tous les besoins

import {
  type VehicleBrand,
  type VehicleModel,
  type VehicleType,
} from "@repo/database-types";
import {
  Search,
  Car,
  Calendar,
  Settings,
  RotateCcw,
  FileText,
} from "lucide-react";
import { memo, useState, useEffect, useCallback, useRef } from "react";
import { useNavigate } from "react-router";
import { logger } from "~/utils/logger";
import { enhancedVehicleApi } from "../../services/api/enhanced-vehicle.api";
import { normalizeAlias } from "../../utils/url-builder.utils";
import {
  clearVehicleClient,
  getVehicleClient,
  storeVehicleClient,
  type VehicleCookie,
} from "../../utils/vehicle-cookie";
import { formatVehicleTypeLabel } from "../../utils/vehicle-type-label";
import { Button } from "../ui/button";
import { Card, CardContent, CardHeader, CardTitle } from "../ui/card";

interface VehicleSelectorProps {
  initialBrands?: VehicleBrand[];
  // 🎨 Mode d'affichage
  mode?: "compact" | "full" | "mobile-premium";

  // 🔧 Fonctionnalités
  enableTypeMineSearch?: boolean;

  // 📞 Callbacks
  onVehicleSelect?: (vehicle: {
    brand: VehicleBrand;
    year?: number;
    model: VehicleModel;
    type: VehicleType;
  }) => void;

  // 🧭 Navigation
  redirectOnSelect?: boolean;
  redirectTo?: "vehicle-page" | "search" | "custom";
  customRedirectUrl?: (vehicle: any) => string;

  // 🎯 Présélection
  currentVehicle?: {
    brand?: { id: number; name: string };
    year?: number;
    model?: { id: number; name: string };
    type?: { id: number; name: string };
  };

  // 🎨 Style
  className?: string;
  variant?: "default" | "minimal" | "card";

  // 🏷️ Contexte
  context?: "homepage" | "detail" | "pieces" | "search";
}

// Les variantes mobile et bureau montent ensemble. Ne partager que la requête en cours.
function shareRequest<T>() {
  const pending = new Map<string, Promise<T>>();
  return (key: string, load: () => Promise<T>) => {
    const current = pending.get(key);
    if (current) return current;
    const request = load().finally(() => pending.delete(key));
    pending.set(key, request);
    return request;
  };
}
const requestBrands = shareRequest<VehicleBrand[]>();
const requestYears = shareRequest<number[]>();
const requestModels = shareRequest<VehicleModel[]>();
const requestTypes = shareRequest<{
  data: VehicleType[];
  incomplete: boolean;
}>();
const RESET_VEHICLE = "automecanik:reset-vehicle";

function validOption(id: number, name: string) {
  return (
    Number.isSafeInteger(id) &&
    id > 0 &&
    typeof name === "string" &&
    !/^(?:undefined|null)?$/i.test(name.trim())
  );
}

const VehicleSelector = memo(function VehicleSelector({
  initialBrands,
  mode = "full",
  enableTypeMineSearch = false,
  onVehicleSelect,
  redirectOnSelect = true,
  redirectTo = "vehicle-page",
  customRedirectUrl,
  currentVehicle,
  className = "",
  variant = "default",
  context = "homepage",
}: VehicleSelectorProps) {
  // 📊 État unifié
  const brandSelect = useRef<HTMLSelectElement>(null);
  const [brands, setBrands] = useState<VehicleBrand[]>(initialBrands ?? []);
  const [years, setYears] = useState<number[]>([]);
  const [models, setModels] = useState<VehicleModel[]>([]);
  const [types, setTypes] = useState<VehicleType[]>([]);

  const [selectedBrand, setSelectedBrand] = useState<VehicleBrand | null>(null);
  const [selectedYear, setSelectedYear] = useState<number | null>(null);
  const [selectedModel, setSelectedModel] = useState<VehicleModel | null>(null);
  const [selectedType, setSelectedType] = useState<VehicleType | null>(null);

  const [loadingBrands, setLoadingBrands] = useState(!initialBrands?.length);
  const [loadingYears, setLoadingYears] = useState(false);
  const [loadingModels, setLoadingModels] = useState(false);
  const [loadingTypes, setLoadingTypes] = useState(false);

  const [listMode, setListMode] = useState<"year" | "all" | null>(null);
  const retryAll = useRef(false);
  const typeRef = useRef<HTMLSelectElement>(null);
  const expandRef = useRef<HTMLButtonElement>(null);
  const focusList = useRef(false);
  useEffect(() => {
    if (
      listMode === "all" &&
      focusList.current &&
      document.activeElement === document.body
    )
      typeRef.current?.focus();
    focusList.current = false;
  }, [listMode]);

  const [loadError, setLoadError] = useState<string | null>(null);
  const [searchMode, setSearchMode] = useState<"vehicle" | "mine">("vehicle");
  const [mineCode, setMineCode] = useState("");

  const navigate = useNavigate();

  const [brandAttempt, setBrandAttempt] = useState(0);
  const initialBrandId = currentVehicle?.brand?.id;

  // Le focus doit ouvrir le menu natif, sans le désactiver en cours de clic.
  useEffect(() => {
    if (brands.length) return;
    let cancelled = false;

    async function loadBrands() {
      setLoadingBrands(true);
      setLoadError(null);
      try {
        const data = await requestBrands("brands", () =>
          enhancedVehicleApi.getBrands(),
        );
        if (cancelled) return;
        if (!data.every((b) => validOption(b.marque_id, b.marque_name)))
          throw new Error("Données invalides pour les marques");
        setBrands(data);
        if (!data.length) {
          setLoadError("Aucune marque disponible. Réessayez.");
          return;
        }
      } catch (error) {
        if (cancelled) return;
        logger.error("❌ Erreur chargement marques:", error);
        setBrands([]);
        setLoadError("Erreur de chargement. Cliquez pour réessayer.");
      } finally {
        if (!cancelled) setLoadingBrands(false);
      }
    }

    void loadBrands();
    return () => {
      cancelled = true;
    };
  }, [brandAttempt, brands.length]);

  const brandVersion = useRef(0);
  const [yearAttempt, setYearAttempt] = useState(0);
  const [yearError, setYearError] = useState<string | null>(null);
  useEffect(() => {
    setYears([]);
    setYearError(null);
    setLoadingYears(Boolean(selectedBrand));
    if (!selectedBrand) return;
    const version = brandVersion.current;
    let cancelled = false;
    async function loadYears(brandId: number) {
      try {
        const data = await requestYears(String(brandId), () =>
          enhancedVehicleApi.getYearsByBrand(brandId),
        );
        if (cancelled || version !== brandVersion.current) return;
        if (!data.every((y) => Number.isSafeInteger(y) && y > 0))
          throw new Error("Données invalides pour les années");
        setYears([...data].sort((a, b) => b - a));
        if (!data.length) setYearError("Aucune année disponible. Réessayez.");
      } catch (error) {
        if (cancelled || version !== brandVersion.current) return;
        logger.warn("❌ Erreur chargement années:", error);
        setYearError("Années indisponibles. Cliquez pour réessayer.");
      } finally {
        if (!cancelled && version === brandVersion.current)
          setLoadingYears(false);
      }
    }
    void loadYears(selectedBrand.marque_id);
    return () => {
      cancelled = true;
    };
  }, [selectedBrand, yearAttempt]);

  // Chaque choix invalide les requêtes de modèles ou de types du choix précédent.
  const selectionVersion = useRef(0);
  const restoring = useRef<VehicleCookie | null>(null);

  // 🏷️ Gestion sélection marque
  const handleBrandChange = useCallback(
    (brandId: number) => {
      restoring.current = null;
      const next = brands.find((b) => b.marque_id === brandId) ?? null;
      if (next !== selectedBrand) {
        brandVersion.current++;
        setYears([]);
        setYearError(null);
        setLoadingYears(Boolean(next));
      }
      selectionVersion.current++;
      setLoadingModels(false);
      setLoadingTypes(false);
      setSelectedBrand(next);
      setSelectedYear(null);
      setSelectedModel(null);
      setListMode(null);
      setSelectedType(null);
      setModels([]);
      setTypes([]);
      setLoadError(null);
    },
    [brands, selectedBrand],
  );

  // Une marque imposée par la page reste prioritaire. Ne pas réappliquer le
  // cookie après une saisie manuelle ni pendant le rendu serveur.
  const lastPreset = useRef<number | null | undefined>(null);
  useEffect(() => {
    if (!brands.length || lastPreset.current === initialBrandId) return;
    // La sélection native peut déjà avoir changé avant le premier effet React.
    const earlyChoice =
      lastPreset.current === null && brandSelect.current?.value;
    if (earlyChoice && !initialBrandId) {
      lastPreset.current = initialBrandId;
      handleBrandChange(Number(earlyChoice));
      return;
    }
    const saved = lastPreset.current === null ? getVehicleClient() : null;
    lastPreset.current = initialBrandId;
    const brandId = initialBrandId ?? saved?.marque_id;
    if (selectedBrand?.marque_id !== brandId) handleBrandChange(brandId ?? 0);
    if (saved && saved.marque_id === brandId && saved.year)
      restoring.current = saved;
  }, [brands.length, initialBrandId, selectedBrand, handleBrandChange]);

  // 📅 Gestion sélection année
  const handleYearChange = useCallback(
    async (year: number, saved: VehicleCookie | null = null) => {
      restoring.current = saved;
      const version = ++selectionVersion.current;
      setLoadingModels(false);
      setLoadingTypes(false);
      setModels([]);
      setLoadError(null);
      setSelectedYear(year);
      setSelectedModel(null);
      setListMode(null);
      setSelectedType(null);
      setTypes([]);

      if (selectedBrand && year && years.includes(year)) {
        setLoadingModels(true);
        try {
          const brandId = selectedBrand.marque_id;
          const modelsData = await requestModels(`${brandId}:${year}`, () =>
            enhancedVehicleApi.getModels(brandId, { year }),
          );
          if (version !== selectionVersion.current) return;
          if (
            !modelsData.every(
              (m) =>
                validOption(m.modele_id, m.modele_name) &&
                m.modele_marque_id === selectedBrand.marque_id,
            )
          )
            throw new Error("Données invalides pour les modèles");
          setModels(modelsData);
          if (!modelsData.length)
            setLoadError("Aucun modèle pour cette année. Réessayez.");
        } catch (error) {
          if (version !== selectionVersion.current) return;
          logger.warn("❌ Erreur chargement modèles:", error);
          setModels([]);
          setLoadError("Erreur chargement des modèles. Réessayez.");
        } finally {
          if (version === selectionVersion.current) setLoadingModels(false);
        }
      }
    },
    [selectedBrand, years],
  );

  // 🚗 Gestion sélection modèle
  const handleModelChange = useCallback(
    async (
      modelId: number,
      saved: VehicleCookie | null = null,
      allYears = false,
    ) => {
      restoring.current = saved;
      const model = models.find((m) => m.modele_id === modelId) || null;
      const version = ++selectionVersion.current;
      retryAll.current = allYears;
      if (!allYears || saved) {
        setTypes([]);
        setListMode(null);
        setSelectedType(null);
      }
      setLoadingTypes(false);
      setLoadError(null);
      setSelectedModel(model);

      if (model && selectedYear) {
        setLoadingTypes(true);
        try {
          const { data: typesData, incomplete } = await requestTypes(
            `${model.modele_id}:${allYears ? "all" : selectedYear}`,
            async () => {
              let partial = false;
              const data = await enhancedVehicleApi.getTypes(
                model.modele_id,
                allYears ? {} : { year: selectedYear },
                () => {
                  partial = true;
                },
              );
              return { data, incomplete: partial };
            },
          );
          if (version !== selectionVersion.current) return;
          if (
            !typesData.every(
              (t) =>
                validOption(t.type_id, t.type_name) &&
                t.modele_id === model.modele_id,
            )
          )
            throw new Error("Données invalides pour les motorisations");
          if (allYears && !saved && types.length && !typesData.length)
            throw new Error("Liste complète incohérente");
          focusList.current =
            allYears && !saved && document.activeElement === expandRef.current;
          setTypes(typesData);
          setSelectedType(null);
          setListMode(allYears ? "all" : "year");
          if (incomplete)
            setLoadError(
              "Liste incomplète. Certaines dates de production sont invalides. Réessayer.",
            );
        } catch (error) {
          if (version !== selectionVersion.current) return;
          logger.warn("❌ Erreur chargement types:", error);
          setLoadError("Erreur chargement des motorisations. Réessayez.");
        } finally {
          if (version === selectionVersion.current) setLoadingTypes(false);
        }
      }
    },
    [models, selectedYear, types.length],
  );

  // Valider la chaîne avec les listes du catalogue. Ne jamais déclencher
  // handleTypeSelect (écriture et navigation) pendant la restauration.
  useEffect(() => {
    const saved = restoring.current;
    if (!saved?.year || saved.marque_id !== selectedBrand?.marque_id) return;
    if (!selectedYear && years.includes(saved.year)) {
      void handleYearChange(saved.year, saved);
    } else if (
      selectedYear === saved.year &&
      !selectedModel &&
      models.some((m) => m.modele_id === saved.modele_id)
    ) {
      void handleModelChange(saved.modele_id, saved);
    } else if (
      selectedYear === saved.year &&
      selectedModel?.modele_id === saved.modele_id &&
      types.length
    ) {
      restoring.current = null;
      setSelectedType(types.find((t) => t.type_id === saved.type_id) ?? null);
    }
  }, [
    selectedBrand,
    years,
    selectedYear,
    models,
    selectedModel,
    types,
    handleYearChange,
    handleModelChange,
  ]);

  const errorMessage = yearError ? (
    <button type="button" onClick={() => setYearAttempt((n) => n + 1)}>
      {yearError}
    </button>
  ) : loadError && !brands.length ? (
    <button type="button" onClick={() => setBrandAttempt((n) => n + 1)}>
      {loadError}
    </button>
  ) : loadError && selectedModel ? (
    <button
      type="button"
      onClick={() =>
        void handleModelChange(selectedModel.modele_id, null, retryAll.current)
      }
    >
      {loadError}
    </button>
  ) : loadError && selectedYear ? (
    <button type="button" onClick={() => void handleYearChange(selectedYear)}>
      {loadError}
    </button>
  ) : (
    loadError
  );

  // ⚙️ Gestion sélection type avec navigation configurée
  const handleTypeSelect = useCallback(
    (type: VehicleType) => {
      if (!selectedBrand || !selectedModel || !type) {
        return;
      }

      restoring.current = null;
      setSelectedType(type);
      if (selectedYear) {
        try {
          storeVehicleClient({
            ...(listMode === "year" ? { year: selectedYear } : {}),
            marque_id: selectedBrand.marque_id,
            marque_name: selectedBrand.marque_name,
            marque_alias:
              selectedBrand.marque_alias ||
              normalizeAlias(selectedBrand.marque_name),
            modele_id: selectedModel.modele_id,
            modele_name: selectedModel.modele_name,
            modele_alias:
              selectedModel.modele_alias ||
              normalizeAlias(selectedModel.modele_name),
            type_id: type.type_id,
            type_name: type.type_name,
            type_power_ps: type.type_power_ps,
            type_alias: type.type_alias || normalizeAlias(type.type_name),
          });
        } catch {
          logger.warn("Enregistrement du véhicule indisponible");
        }
      }

      // 📞 Callback si fourni - toujours appeler même si redirectOnSelect est false
      if (selectedYear && onVehicleSelect) {
        onVehicleSelect({
          brand: selectedBrand,
          ...(listMode === "year" ? { year: selectedYear } : {}),
          model: selectedModel,
          type,
        });
      }

      // 🧭 Navigation selon configuration avec format alias-id
      if (redirectOnSelect) {
        let url = "";
        let brandSlug = "";
        let modelSlug = "";
        let typeSlug = "";

        switch (redirectTo) {
          case "vehicle-page":
            // 🔧 Fonction helper pour créer un slug propre
            const createSlug = (name: string): string => {
              return name
                .toLowerCase()
                .normalize("NFD") // Normaliser les caractères accentués
                .replace(/[\u0300-\u036f]/g, "") // Retirer les accents
                .replace(/[^\w\s-]/g, "") // Garder uniquement lettres, chiffres, espaces et tirets
                .trim()
                .replace(/[\s_]+/g, "-") // Remplacer espaces et underscores par tirets
                .replace(/-+/g, "-") // Éviter plusieurs tirets consécutifs
                .replace(/^-+|-+$/g, ""); // Retirer tirets début/fin
            };

            // 🔧 Construire les slugs avec format alias-id requis par le loader
            // Gérer les cas où les alias sont vides ou manquants
            const brandAlias =
              selectedBrand.marque_alias &&
              selectedBrand.marque_alias.trim() !== ""
                ? selectedBrand.marque_alias
                : createSlug(selectedBrand.marque_name);

            const modelAlias =
              selectedModel.modele_alias &&
              selectedModel.modele_alias.trim() !== ""
                ? selectedModel.modele_alias
                : createSlug(selectedModel.modele_name);

            const typeAlias =
              type.type_alias && type.type_alias.trim() !== ""
                ? type.type_alias
                : createSlug(type.type_name);

            brandSlug = `${brandAlias}-${selectedBrand.marque_id}`;
            modelSlug = `${modelAlias}-${selectedModel.modele_id}`;
            typeSlug = `${typeAlias}-${type.type_id}`;

            url = `/constructeurs/${brandSlug}/${modelSlug}/${typeSlug}.html`;
            break;

          case "search":
            url = `/recherche?brand=${selectedBrand.marque_id}&model=${selectedModel.modele_id}&type=${type.type_id}`;
            break;

          case "custom":
            url = customRedirectUrl
              ? customRedirectUrl({
                  brand: selectedBrand,
                  model: selectedModel,
                  type,
                })
              : "";
            break;
        }

        // Fiche véhicule : un alias peut finir par un tiret (« z-e- »), l'adresse
        // canonique servie contient alors « -- ». Seul un alias vide ou réduit à
        // un tiret (segment qui commence par « - ») rend l'adresse invalide.
        const malformed =
          redirectTo === "vehicle-page"
            ? url.includes("/-")
            : url.includes("--");
        if (url && !url.includes("undefined") && !malformed) {
          // 🚀 Navigation client-side rapide via Remix (pas de rechargement complet)
          navigate(url);
        }
      }
    },
    [
      selectedBrand,
      selectedModel,
      selectedYear,
      listMode,
      onVehicleSelect,
      redirectOnSelect,
      redirectTo,
      customRedirectUrl,
      navigate,
    ],
  );

  // La page monte à la fois les variantes bureau et mobile.
  useEffect(() => {
    const reset = () => {
      if (brands.length) handleBrandChange(0);
    };
    window.addEventListener(RESET_VEHICLE, reset);
    return () => window.removeEventListener(RESET_VEHICLE, reset);
  }, [brands.length, handleBrandChange]);

  const handleReset = () => {
    try {
      clearVehicleClient();
    } catch {
      logger.warn("Suppression du véhicule indisponible");
    }
    window.dispatchEvent(new Event(RESET_VEHICLE));
  };

  const searchSelected = selectedType && (
    <Button
      type="button"
      onClick={() => handleTypeSelect(selectedType)}
      className="col-span-2 bg-cta text-black"
      aria-label="Voir les pièces du véhicule sélectionné"
      title="Voir les pièces du véhicule sélectionné"
    >
      <Search className="h-4 w-4" aria-hidden="true" />
      <span>Voir les pièces</span>
    </Button>
  );

  // 🔍 Handler recherche par Type Mine
  const handleMineSearch = useCallback(() => {
    if (!mineCode || mineCode.length < 5) {
      return;
    }
    navigate(`/search/mine?code=${mineCode.toUpperCase()}`);
  }, [mineCode, navigate]);

  // 🎨 Styles adaptatifs selon variant
  const containerClass = `
    ${variant === "card" ? "bg-white rounded-xl shadow-lg p-6" : ""}
    ${variant === "minimal" ? "border rounded-lg p-4" : ""}
    ${className}
  `.trim();

  // Réserver la hauteur avant le chargement pour stabiliser le bouton de recherche.
  const allTypesHelp = (
    <div className="flex min-h-11 flex-wrap items-center gap-x-3">
      <p className="text-xs text-slate-600" role="status">
        {listMode === "all"
          ? types.length
            ? "Filtre d’année retiré pour ce modèle."
            : "Aucune motorisation disponible. Choisissez un autre modèle."
          : listMode === "year" && !types.length
            ? `Aucune version pour ${selectedYear}.`
            : null}
      </p>
      {selectedModel && listMode === "year" && (
        <button
          type="button"
          ref={expandRef}
          aria-disabled={loadingTypes}
          onClick={() => {
            if (!loadingTypes)
              void handleModelChange(selectedModel.modele_id, null, true);
          }}
          className="min-h-11 text-left text-sm text-slate-600 underline underline-offset-4 hover:text-slate-900"
        >
          Ma version n&apos;apparaît pas
        </button>
      )}
    </div>
  );

  // 🎨 Mode compact (horizontal)
  if (mode === "compact") {
    return (
      <div
        className={`vehicle-selector-compact ${containerClass}`}
        data-nosnippet
        data-noindex
      >
        <div className="grid grid-cols-2 gap-2.5 sm:flex sm:gap-3 sm:items-center">
          <Car className="hidden sm:block w-5 h-5 text-cta shrink-0" />

          {/* Marque */}
          <select
            id="brand-v2"
            ref={brandSelect}
            value={selectedBrand?.marque_id || ""}
            onChange={(e) => handleBrandChange(Number(e.target.value))}
            disabled={loadingBrands || !brands.length}
            className="sm:flex-1 py-3 px-4 bg-slate-50 border border-slate-200 rounded-xl text-sm text-slate-900 focus:ring-2 focus:ring-cta/20 focus:border-cta transition-all disabled:bg-slate-100 disabled:text-slate-400"
            aria-label="Sélectionner la marque"
          >
            <option value="">
              {loadingBrands ? "Chargement..." : "Marque"}
            </option>
            {brands.map((brand) => (
              <option key={brand.marque_id} value={brand.marque_id}>
                {brand.marque_name}
              </option>
            ))}
          </select>

          {/* Année */}
          <select
            value={listMode === "all" ? "all" : selectedYear || ""}
            onChange={(e) => handleYearChange(Number(e.target.value))}
            disabled={!selectedBrand || loadingYears}
            className="sm:flex-1 py-3 px-4 bg-slate-50 border border-slate-200 rounded-xl text-sm text-slate-900 focus:ring-2 focus:ring-cta/20 focus:border-cta transition-all disabled:bg-slate-100 disabled:text-slate-400"
            aria-label="Sélectionner l'année"
          >
            <option value="">Année</option>
            {listMode === "all" && <option value="all">Toutes années</option>}
            {years.map((year) => (
              <option key={year} value={year}>
                {year}
              </option>
            ))}
          </select>

          {/* Modèle */}
          <select
            value={selectedModel?.modele_id || ""}
            onChange={(e) => handleModelChange(Number(e.target.value))}
            disabled={!selectedYear || loadingModels}
            title={selectedModel?.modele_name}
            className="sm:flex-1 sm:w-0 sm:min-w-40 py-3 px-4 bg-slate-50 border border-slate-200 rounded-xl text-sm text-slate-900 focus:ring-2 focus:ring-cta/20 focus:border-cta transition-all disabled:bg-slate-100 disabled:text-slate-400"
            aria-label="Sélectionner le modèle"
          >
            <option value="">Modèle</option>
            {models.map((model) => (
              <option key={model.modele_id} value={model.modele_id}>
                {model.modele_name}
              </option>
            ))}
          </select>

          {/* Type */}
          <select
            value={selectedType?.type_id || ""}
            onChange={(e) => {
              const selectedType = types.find(
                (t) => t.type_id.toString() === e.target.value,
              );
              if (selectedType) handleTypeSelect(selectedType);
            }}
            ref={typeRef}
            disabled={!selectedModel || loadingTypes || !types.length}
            className="sm:flex-1 sm:w-0 sm:min-w-40 py-3 px-4 bg-slate-50 border border-slate-200 rounded-xl text-sm text-slate-900 focus:ring-2 focus:ring-cta/20 focus:border-cta transition-all disabled:bg-slate-100 disabled:text-slate-400"
            aria-label="Sélectionner la motorisation"
          >
            <option value="">Motorisation</option>
            {types.map((type) => (
              <option key={type.type_id} value={type.type_id}>
                {formatVehicleTypeLabel(type)}
              </option>
            ))}
          </select>

          {searchSelected}
          <Button
            onClick={handleReset}
            variant="outline"
            size="sm"
            className="col-span-2 sm:col-span-1 rounded-xl"
            aria-label="Réinitialiser la sélection de véhicule"
          >
            <RotateCcw className="w-4 h-4" />
          </Button>
        </div>
        {allTypesHelp}
        {errorMessage && (
          <p
            className="col-span-2 sm:col-span-full text-xs text-red-600 bg-red-50 rounded-lg px-3 py-1.5 cursor-pointer hover:bg-red-100 transition-colors"
            role="alert"
          >
            {errorMessage}
          </p>
        )}
      </div>
    );
  }

  // Mode mobile-premium (grille 2x2, labels, CTA orange, reset discret)
  if (mode === "mobile-premium") {
    // Calcul du champ actif (prochain a remplir)
    const activeField = !selectedBrand
      ? 0
      : !selectedYear
        ? 1
        : !selectedModel
          ? 2
          : !selectedType
            ? 3
            : -1;

    const fieldBase =
      "w-full h-12 rounded-2xl border px-3 text-[15px] shadow-sm transition-all appearance-none";
    const fieldActive =
      "bg-blue-50 border-blue-400 text-slate-800 ring-1 ring-blue-200";
    const fieldNeutral = "border-slate-200 bg-white text-slate-800";
    const fieldDisabled =
      "border-slate-200 bg-slate-50 text-slate-400 cursor-not-allowed";

    const getFieldClass = (index: number, isDisabled: boolean) => {
      if (isDisabled) return `${fieldBase} ${fieldDisabled}`;
      if (activeField === index) return `${fieldBase} ${fieldActive}`;
      return `${fieldBase} ${fieldNeutral}`;
    };

    const canSearch = !!selectedType;

    const labelClass = (disabled: boolean) =>
      `mb-1.5 block text-[13px] font-semibold ${disabled ? "text-slate-400" : "text-slate-800"}`;

    return (
      <div className="space-y-3" data-nosnippet data-noindex>
        <div className="grid grid-cols-2 gap-2.5">
          {/* Marque */}
          <label className="block">
            <span className={labelClass(false)}>Marque</span>
            <div className="relative">
              <Car
                size={14}
                className="absolute left-3 top-1/2 -translate-y-1/2 text-blue-400 pointer-events-none"
              />
              <select
                ref={brandSelect}
                value={selectedBrand?.marque_id || ""}
                onChange={(e) => handleBrandChange(Number(e.target.value))}
                disabled={loadingBrands || !brands.length}
                className={`${getFieldClass(0, false)} pl-8`}
                aria-label="Marque"
              >
                <option value="">
                  {loadingBrands ? "Chargement..." : "Sélectionner"}
                </option>
                {brands.map((brand) => (
                  <option key={brand.marque_id} value={brand.marque_id}>
                    {brand.marque_name}
                  </option>
                ))}
              </select>
            </div>
          </label>

          {/* Annee */}
          <label className="block">
            <span className={labelClass(!selectedBrand && !loadingYears)}>
              Année
            </span>
            <select
              value={listMode === "all" ? "all" : selectedYear || ""}
              onChange={(e) => handleYearChange(Number(e.target.value))}
              disabled={!selectedBrand || loadingYears}
              className={getFieldClass(1, !selectedBrand && !loadingYears)}
              aria-label="Année"
            >
              <option value="">
                {loadingYears ? "Chargement..." : "Sélectionner"}
              </option>
              {listMode === "all" && <option value="all">Toutes années</option>}
              {years.map((year) => (
                <option key={year} value={year}>
                  {year}
                </option>
              ))}
            </select>
          </label>

          {/* Modele */}
          <label className="block">
            <span
              className={labelClass(
                (!selectedBrand || !selectedYear) && !loadingModels,
              )}
            >
              Modèle
            </span>
            <select
              value={selectedModel?.modele_id || ""}
              onChange={(e) => handleModelChange(Number(e.target.value))}
              disabled={!selectedYear || loadingModels}
              className={getFieldClass(
                2,
                (!selectedBrand || !selectedYear) && !loadingModels,
              )}
              aria-label="Modèle"
            >
              <option value="">
                {loadingModels ? "Chargement..." : "Sélectionner"}
              </option>
              {models.map((model) => (
                <option key={model.modele_id} value={model.modele_id}>
                  {model.modele_name}
                </option>
              ))}
            </select>
          </label>

          {/* Motorisation */}
          <label className="block">
            <span className={labelClass(!selectedModel && !loadingTypes)}>
              Motorisation
            </span>
            <select
              value={selectedType?.type_id || ""}
              onChange={(e) => {
                const t = types.find(
                  (t) => t.type_id.toString() === e.target.value,
                );
                if (t) handleTypeSelect(t);
              }}
              ref={typeRef}
              disabled={!selectedModel || loadingTypes || !types.length}
              className={getFieldClass(3, !selectedModel && !loadingTypes)}
              aria-label="Motorisation"
            >
              <option value="">
                {loadingTypes ? "Chargement..." : "Sélectionner"}
              </option>
              {types.map((type) => (
                <option key={type.type_id} value={type.type_id}>
                  {formatVehicleTypeLabel(type)}
                </option>
              ))}
            </select>
          </label>
        </div>

        {allTypesHelp}
        {/* CTA */}
        <Button
          onClick={() => {
            if (selectedType) handleTypeSelect(selectedType);
          }}
          disabled={!canSearch}
          className="w-full h-12 bg-cta rounded-2xl text-black text-[16px] font-semibold shadow-[0_12px_24px_rgba(249,115,22,0.28)] hover:bg-cta-hover active:translate-y-0 disabled:opacity-40 disabled:shadow-none"
        >
          Rechercher des pièces
        </Button>

        {errorMessage && (
          <p
            className="text-xs text-red-600 bg-red-50 rounded-lg px-3 py-1.5 text-center cursor-pointer hover:bg-red-100 transition-colors"
            role="alert"
          >
            {errorMessage}
          </p>
        )}

        {/* Reset */}
        <button
          type="button"
          onClick={handleReset}
          className="mx-auto block text-[14px] font-medium text-slate-500 underline underline-offset-4 hover:text-slate-700 transition-colors py-2.5 min-h-[44px]"
        >
          Réinitialiser
        </button>
      </div>
    );
  }

  // 🎨 Mode full (vertical) - Design moderne avec Card + onglets
  return (
    <Card
      className={`bg-white/95 backdrop-blur-xs shadow-2xl border-0 ${className}`}
      data-nosnippet
      data-noindex
    >
      <CardHeader className="pb-3">
        <CardTitle className="text-gray-900 text-center flex items-center justify-center gap-2">
          <Car className="w-5 h-5 text-blue-600" />
          {context === "homepage" && "Sélectionnez votre véhicule"}
          {context === "pieces" && "Trouvez les pièces compatibles"}
          {context === "detail" && "Changer de véhicule"}
          {context === "search" && "Recherche par véhicule"}
          {!context && "Sélectionnez votre véhicule"}
        </CardTitle>

        {/* Onglets de sélection du mode */}
        {enableTypeMineSearch && (
          <div className="flex gap-2 mt-4 p-1 bg-gray-100 rounded-lg">
            <button
              onClick={() => setSearchMode("vehicle")}
              className={`flex-1 px-4 py-2.5 min-h-[44px] rounded-md text-sm font-medium transition-all duration-200 ${
                searchMode === "vehicle"
                  ? "bg-white text-blue-600 shadow-sm"
                  : "text-gray-600 hover:text-gray-900"
              }`}
            >
              <Car className="w-4 h-4 inline mr-2" />
              Par véhicule
            </button>
            <button
              onClick={() => setSearchMode("mine")}
              className={`flex-1 px-4 py-2.5 min-h-[44px] rounded-md text-sm font-medium transition-all duration-200 ${searchMode === "mine" ? "bg-white text-foreground shadow-sm" : "text-gray-600 hover:text-gray-900"}`}
            >
              <FileText className="w-4 h-4 inline mr-2" />
              Type Mine
              <span className="text-xs font-normal opacity-70 ml-1">
                (carte grise D.2)
              </span>
            </button>
          </div>
        )}
      </CardHeader>

      <CardContent>
        <div className="space-y-4">
          {/* Mode: Recherche par véhicule */}
          {searchMode === "vehicle" && (
            <>
              {/* Grid des sélecteurs - 4 colonnes responsive */}
              <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4">
                {/* Constructeur */}
                <div>
                  <label
                    htmlFor="brand-v2"
                    className="block text-sm font-medium text-gray-700 mb-2"
                  >
                    <Car className="w-4 h-4 inline mr-1" />
                    Marque
                  </label>
                  <select
                    id="brand-v2"
                    ref={brandSelect}
                    value={selectedBrand?.marque_id || ""}
                    onChange={(e) => handleBrandChange(Number(e.target.value))}
                    disabled={loadingBrands || !brands.length}
                    className="w-full px-4 py-3 border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500 focus:border-blue-500 text-base text-gray-900 bg-white disabled:bg-gray-100 disabled:text-gray-500"
                  >
                    <option value="">
                      {loadingBrands ? "Chargement..." : "Constructeur"}
                    </option>
                    {brands.map((brand) => (
                      <option key={brand.marque_id} value={brand.marque_id}>
                        {brand.marque_name} {brand.is_featured ? "⭐" : ""}
                      </option>
                    ))}
                  </select>
                </div>

                {/* Année */}
                <div>
                  <label
                    htmlFor="year-v2"
                    className="block text-sm font-medium text-gray-700 mb-2"
                  >
                    <Calendar className="w-4 h-4 inline mr-1" />
                    Année
                  </label>
                  <select
                    id="year-v2"
                    value={listMode === "all" ? "all" : selectedYear || ""}
                    onChange={(e) => handleYearChange(Number(e.target.value))}
                    disabled={!selectedBrand || loadingYears}
                    className="w-full px-4 py-3 border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500 focus:border-blue-500 text-base text-gray-900 bg-white disabled:bg-gray-100 disabled:text-gray-500"
                  >
                    <option value="">
                      {loadingYears ? "Chargement..." : "Année"}
                    </option>
                    {listMode === "all" && (
                      <option value="all">Toutes années</option>
                    )}
                    {years.map((year) => (
                      <option key={year} value={year}>
                        {year}
                      </option>
                    ))}
                  </select>
                </div>

                {/* Modèle */}
                <div>
                  <label
                    htmlFor="model-v2"
                    className="block text-sm font-medium text-gray-700 mb-2"
                  >
                    <Search className="w-4 h-4 inline mr-1" />
                    Modèle
                  </label>
                  <select
                    id="model-v2"
                    value={selectedModel?.modele_id || ""}
                    onChange={(e) => handleModelChange(Number(e.target.value))}
                    disabled={!selectedYear || loadingModels}
                    className="w-full px-4 py-3 border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500 focus:border-blue-500 text-base text-gray-900 bg-white disabled:bg-gray-100 disabled:text-gray-500"
                  >
                    <option value="">
                      {loadingModels ? "Chargement..." : "Modèle"}
                    </option>
                    {models.map((model) => (
                      <option key={model.modele_id} value={model.modele_id}>
                        {model.modele_name}
                      </option>
                    ))}
                  </select>
                  {selectedYear && !loadingModels && models.length === 0 && (
                    <p className="text-xs text-gray-400 mt-1">
                      Essayez une autre année ou vérifiez la marque
                    </p>
                  )}
                </div>

                {/* Motorisation */}
                <div>
                  <label
                    htmlFor="type-v2"
                    className="block text-sm font-medium text-gray-700 mb-2"
                  >
                    <Settings className="w-4 h-4 inline mr-1" />
                    Motorisation
                  </label>
                  <select
                    id="type-v2"
                    value={selectedType?.type_id || ""}
                    onChange={(e) => {
                      const selectedType = types.find(
                        (t) => t.type_id.toString() === e.target.value,
                      );
                      if (selectedType) handleTypeSelect(selectedType);
                    }}
                    ref={typeRef}
                    disabled={!selectedModel || loadingTypes || !types.length}
                    className="w-full px-4 py-3 border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500 focus:border-blue-500 text-base text-gray-900 bg-white disabled:bg-gray-100 disabled:text-gray-500"
                  >
                    <option value="">
                      {loadingTypes ? "Chargement..." : "Motorisation"}
                    </option>
                    {types.map((type) => (
                      <option key={type.type_id} value={type.type_id}>
                        {formatVehicleTypeLabel(type, { withFuel: true })}
                      </option>
                    ))}
                  </select>
                  {selectedModel && !loadingTypes && types.length > 1 && (
                    <p className="text-xs text-gray-400 mt-1">
                      Carte grise champ D.2 pour identifier la bonne
                      motorisation
                    </p>
                  )}
                </div>
              </div>

              {allTypesHelp}
              {searchSelected}
              {/* Indicateur de chargement */}
              {(loadingBrands ||
                loadingYears ||
                loadingModels ||
                loadingTypes) && (
                <div className="text-center py-2">
                  <div className="inline-flex items-center gap-2 text-sm text-blue-600">
                    <div className="w-4 h-4 border-2 border-blue-600 border-t-transparent rounded-full animate-spin"></div>
                    Chargement...
                  </div>
                </div>
              )}

              {/* Message d'erreur */}
              {errorMessage && (
                <p
                  className="text-xs text-red-600 bg-red-50 rounded-lg px-3 py-2 text-center cursor-pointer hover:bg-red-100 transition-colors"
                  role="alert"
                >
                  {errorMessage}
                </p>
              )}
            </>
          )}

          {/* Mode: Recherche par Type Mine */}
          {searchMode === "mine" && enableTypeMineSearch && (
            <div className="space-y-4">
              {/* Aide */}
              <div className="bg-muted border border-purple-200 rounded-lg p-4">
                <div className="flex items-start gap-3">
                  <FileText className="w-5 h-5 text-foreground mt-0.5 shrink-0" />
                  <div className="text-sm text-foreground">
                    <p className="font-medium mb-1">
                      Le Type Mine se trouve sur votre carte grise
                    </p>
                    <p className="text-foreground">
                      Champ D.2 • Format : 10 à 15 caractères alphanumériques
                    </p>
                    <p className="text-foreground mt-2 font-mono text-xs">
                      Exemple : M10RENAAG0D001
                    </p>
                  </div>
                </div>
              </div>

              {/* Input Type Mine */}
              <div>
                <label
                  htmlFor="mineCode"
                  className="block text-sm font-medium text-gray-700 mb-2"
                >
                  Code Type Mine
                </label>
                <input
                  id="mineCode"
                  type="text"
                  value={mineCode}
                  onChange={(e) => setMineCode(e.target.value.toUpperCase())}
                  placeholder="Ex: M10RENAAG0D001"
                  maxLength={20}
                  className="w-full px-4 py-3 border border-gray-300 rounded-lg focus:ring-2 focus:ring-purple-500 focus:border-purple-500 text-gray-900 bg-white font-mono uppercase"
                />
                {mineCode && mineCode.length < 5 && (
                  <p className="text-xs text-red-600 mt-1">
                    Minimum 5 caractères requis
                  </p>
                )}
              </div>

              {/* Bouton recherche */}
              <Button
                onClick={handleMineSearch}
                disabled={!mineCode || mineCode.length < 5}
                className="w-full bg-gradient-to-r hover: hover: text-white py-6 text-lg font-semibold disabled:from-gray-300 disabled:to-gray-300 disabled:cursor-not-allowed"
              >
                <Search className="w-5 h-5 mr-2" />
                Rechercher par Type Mine
              </Button>
            </div>
          )}
        </div>
      </CardContent>
    </Card>
  );
});

export default VehicleSelector;
