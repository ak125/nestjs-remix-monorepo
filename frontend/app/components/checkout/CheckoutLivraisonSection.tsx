import { useEffect, useImperativeHandle, useRef, useState } from "react";
import { Link } from "react-router";

import {
  DEFAULT_COUNTRY,
  DELIVERY_COUNTRIES,
  OTHER_COUNTRY,
  hasFiveDigitZipCode,
  isUsableZipCode,
  toCountryChoice,
  validateShippingAddress,
  type CheckoutFieldErrors,
} from "~/schemas/checkout.schemas";
import { scrollBehavior } from "~/utils/scroll-behavior";
import { DeliveryRefusal } from "./DeliveryRefusal";

export interface ShippingAddress {
  civility: string;
  firstName: string;
  lastName: string;
  address: string;
  phone: string;
  zipCode: string;
  city: string;
  country: string;
}

/** Étape de livraison, avancée depuis la barre du bas (téléphone). */
export interface CheckoutLivraisonHandle {
  /** Même effet que le bouton visible de l'étape : email, mot de passe ou adresse. */
  advance: () => void;
}

interface Props {
  ref?: React.Ref<CheckoutLivraisonHandle>;
  user: {
    id: string;
    email: string;
    firstName?: string;
    lastName?: string;
  } | null;
  userProfile: {
    firstName: string;
    lastName: string;
    address: string;
    zipCode: string;
    city: string;
    country: string;
    phone: string;
  } | null;
  shippingAddress: ShippingAddress;
  onShippingAddressChange: (addr: ShippingAddress) => void;
  /** Code postal proposé par le site (zéro remis), pas encore accepté par le client. */
  isZipCodeUnconfirmed?: boolean;
  guestEmail: string;
  onGuestEmailChange: (email: string) => void;
  onValidated: () => void;
  fieldErrors?: Partial<Record<string, string[]>>;
  emailConflict?: boolean;
  /** Motif du serveur quand l'adresse saisie n'est pas livrée. */
  deliveryRefusal?: string | null;
}

export function CheckoutLivraisonSection({
  ref,
  user,
  userProfile,
  shippingAddress,
  onShippingAddressChange,
  isZipCodeUnconfirmed = false,
  guestEmail,
  onGuestEmailChange,
  onValidated,
  fieldErrors,
  emailConflict,
  deliveryRefusal,
}: Props) {
  const fiveDigitZipCode = hasFiveDigitZipCode(shippingAddress.country);
  const [emailChecked, setEmailChecked] = useState(false);
  const [emailExists, setEmailExists] = useState(false);
  const [isCheckingEmail, setIsCheckingEmail] = useState(false);
  const [loginPassword, setLoginPassword] = useState("");
  const passwordRef = useRef<HTMLInputElement>(null);
  // Change avec l'adresse email : une réponse demandée pour une autre est ignorée.
  const identityRef = useRef(0);
  // Champ que la reconnaissance de l'email fait apparaître : il reçoit le curseur.
  const focusRevealedField = useRef(false);
  const [loginError, setLoginError] = useState("");

  // When server returns EMAIL_CONFLICT after form submit, activate inline login
  useEffect(() => {
    if (emailConflict) {
      focusRevealedField.current = true;
      setEmailChecked(true);
      setEmailExists(true);
    }
  }, [emailConflict]);

  const hasCompleteAddress = !!(
    userProfile &&
    userProfile.firstName?.trim() &&
    userProfile.lastName?.trim() &&
    userProfile.address?.trim() &&
    userProfile.zipCode?.trim() &&
    userProfile.city?.trim() &&
    userProfile.country?.trim() &&
    isUsableZipCode(userProfile.zipCode, userProfile.country)
  );
  const [isEditingAddress, setIsEditingAddress] = useState(!hasCompleteAddress);
  // Adresse refusée : les champs s'ouvrent avec le motif, et le restent quand la
  // saisie d'une autre adresse lève le refus.
  const isFormOpen = isEditingAddress || !!deliveryRefusal;
  useEffect(() => {
    if (deliveryRefusal) setIsEditingAddress(true);
  }, [deliveryRefusal]);
  // Refus de l'adresse enregistrée : motif en tête, visible dès l'arrivée.
  // Refus d'une adresse saisie : motif sous les champs, près du bouton.
  const isSavedAddressRefused =
    !!deliveryRefusal &&
    shippingAddress.zipCode === userProfile?.zipCode &&
    shippingAddress.country === toCountryChoice(userProfile?.country);

  /** Autre adresse email : rien de ce qui valait pour la précédente n'est gardé. */
  const changeGuestEmail = (email: string) => {
    identityRef.current += 1;
    setIsCheckingEmail(false);
    setEmailChecked(false);
    setEmailExists(false);
    setLoginPassword("");
    setLoginError("");
    onGuestEmailChange(email);
  };

  const handleEmailCheck = async () => {
    if (isCheckingEmail || !guestEmail.includes("@")) return;
    const identity = identityRef.current;
    setIsCheckingEmail(true);
    let exists = false;
    try {
      const res = await fetch("/auth/check-email", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ email: guestEmail }),
      });
      exists = (await res.json()).exists;
    } catch {
      /* vérification indisponible : le client continue en invité */
    }
    if (identity !== identityRef.current) return;
    focusRevealedField.current = true;
    setEmailExists(exists);
    setEmailChecked(true);
    setIsCheckingEmail(false);
  };

  const [isLoggingIn, setIsLoggingIn] = useState(false);

  const handleInlineLogin = async (e?: React.SyntheticEvent) => {
    e?.preventDefault();
    if (isLoggingIn) return;
    if (!loginPassword) {
      focusField(passwordRef.current);
      return;
    }
    const identity = identityRef.current;
    const showError = (message: string) => {
      if (identity === identityRef.current) setLoginError(message);
    };
    setIsLoggingIn(true);
    setLoginError("");
    try {
      const res = await fetch("/auth/login", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ email: guestEmail, password: loginPassword }),
      });
      if (res.ok) {
        const data = await res.json().catch(() => ({ success: true }));
        if (data.success !== false) {
          window.location.href = "/checkout";
          return; // Keep isLoggingIn=true during redirect
        } else {
          showError(data.error || "Email ou mot de passe incorrect");
        }
      } else {
        const data = await res.json().catch(() => ({}));
        showError(
          data.message || data.error || "Email ou mot de passe incorrect",
        );
      }
    } catch {
      showError("Erreur de connexion. Veuillez réessayer.");
    }
    setIsLoggingIn(false);
  };

  // Zip code → city autocomplete (API Adresse gouv.fr)
  const [citySuggestions, setCitySuggestions] = useState<string[]>([]);
  useEffect(() => {
    const zip = shippingAddress.zipCode?.trim();
    // Code proposé par le site : sa commune n'est peut-être pas celle du client.
    if (
      isZipCodeUnconfirmed ||
      !fiveDigitZipCode ||
      !zip ||
      !/^\d{5}$/.test(zip)
    ) {
      setCitySuggestions([]);
      return;
    }
    const controller = new AbortController();
    fetch(
      `https://api-adresse.data.gouv.fr/search/?q=${zip}&type=municipality&postcode=${zip}&limit=5`,
      { signal: controller.signal },
    )
      .then((r) => r.json())
      .then((data) => {
        const cities: string[] = (data.features || [])
          .map(
            (f: { properties: { city?: string; label?: string } }) =>
              f.properties.city || f.properties.label || "",
          )
          .filter(Boolean);
        setCitySuggestions(cities);
        // Auto-fill city if only one result and city is empty
        if (cities.length === 1 && !shippingAddress.city) {
          handleFieldChange({ ...shippingAddress, city: cities[0] });
        }
      })
      .catch(() => setCitySuggestions([]));
    return () => controller.abort();
  }, [shippingAddress.zipCode, fiveDigitZipCode, isZipCodeUnconfirmed]); // eslint-disable-line react-hooks/exhaustive-deps

  const showAddressForm = user || (emailChecked && !emailExists);

  const focusField = (field: HTMLElement | null) => {
    field?.scrollIntoView({ behavior: scrollBehavior(), block: "center" });
    field?.focus({ preventScroll: true });
  };
  useEffect(() => {
    if (!emailChecked || !focusRevealedField.current) return;
    focusRevealedField.current = false;
    focusField(
      emailExists
        ? passwordRef.current
        : document.querySelector<HTMLElement>('[name="firstName"]'),
    );
  }, [emailChecked, emailExists]);
  // Connexion refusée : retour au mot de passe, l'erreur lui est associée.
  useEffect(() => {
    if (loginError) focusField(passwordRef.current);
  }, [loginError]);

  const [localErrors, setLocalErrors] = useState<CheckoutFieldErrors | null>(
    null,
  );

  // Wrap parent onChange to clear local errors on edit
  // Use empty object (not null) so mergedErrors doesn't fallback to stale fieldErrors
  const handleFieldChange = (updated: ShippingAddress) => {
    if (localErrors) setLocalErrors({});
    onShippingAddressChange(updated);
  };

  const handleContinue = () => {
    const errors = validateShippingAddress({
      ...shippingAddress,
      phone: shippingAddress.phone || "",
    });
    if (errors) {
      setIsEditingAddress(true); // ouvre le formulaire pour afficher les erreurs (mode récap sans champs)
      setLocalErrors(errors);
      // Scroll to first error field
      const firstField = [
        "firstName",
        "lastName",
        "address",
        "zipCode",
        "city",
        "phone",
      ].find((f) => errors[f as keyof CheckoutFieldErrors]);
      if (firstField) {
        setTimeout(() => {
          const el = document.querySelector(`[name="${firstField}"]`);
          el?.scrollIntoView({ behavior: scrollBehavior(), block: "center" });
          (el as HTMLInputElement)?.focus();
        }, 350);
      }
      return;
    }
    setLocalErrors(null);
    onValidated();
  };

  useImperativeHandle(ref, () => ({
    advance: () => {
      if (showAddressForm) handleContinue();
      else if (!emailExists) handleEmailCheck();
      else handleInlineLogin();
    },
  }));

  // Un pays enregistré absent de la liste reste visible, et modifiable.
  const countryChoices = [
    ...new Set<string>([
      ...DELIVERY_COUNTRIES,
      OTHER_COUNTRY,
      shippingAddress.country,
    ]),
  ];

  // Merge: parent fieldErrors (from server) + localErrors (from client)
  const mergedErrors = localErrors ?? fieldErrors ?? undefined;

  return (
    <div className="space-y-6 pt-2">
      {isSavedAddressRefused && <DeliveryRefusal message={deliveryRefusal} />}
      {/* Utilisateur connecte */}
      {user && (
        <div className="bg-emerald-50 rounded-xl p-4 border border-emerald-200">
          <div className="flex items-center gap-3">
            <svg
              className="w-5 h-5 text-emerald-600"
              fill="none"
              stroke="currentColor"
              viewBox="0 0 24 24"
            >
              <path
                strokeLinecap="round"
                strokeLinejoin="round"
                strokeWidth={2}
                d="M5 13l4 4L19 7"
              />
            </svg>
            <div>
              <p className="text-sm font-medium text-emerald-900">
                Connecté en tant que{" "}
                <strong>
                  {user.firstName} {user.lastName}
                </strong>
              </p>
              <p className="text-xs text-emerald-700">{user.email}</p>
            </div>
          </div>
        </div>
      )}

      {/* Email guest */}
      {!user && (
        <div className="space-y-4">
          <div>
            <label
              htmlFor="guestEmail"
              className="block text-sm font-medium text-slate-700 mb-2"
            >
              Adresse email *
            </label>
            <div className="flex gap-2">
              <input
                type="email"
                id="guestEmail"
                name="guestEmail"
                required
                value={guestEmail}
                onChange={(e) => changeGuestEmail(e.target.value)}
                onKeyDown={(e) => {
                  if (e.key === "Enter" && !emailChecked) {
                    e.preventDefault();
                    handleEmailCheck();
                  }
                }}
                autoComplete="email"
                className={`min-w-0 flex-1 px-4 py-3 rounded-xl border focus:ring-2 focus:ring-blue-500 focus:border-transparent transition-all ${mergedErrors?.guestEmail ? "border-red-400" : "border-slate-300"}`}
                placeholder="votre.email@exemple.com"
              />
              {mergedErrors?.guestEmail && (
                <p className="text-xs text-red-600 mt-1">
                  {mergedErrors.guestEmail[0]}
                </p>
              )}
              {!emailChecked && (
                <button
                  type="button"
                  onClick={handleEmailCheck}
                  disabled={isCheckingEmail || !guestEmail.includes("@")}
                  className="px-6 py-3 bg-cta text-black rounded-xl font-medium hover:bg-cta-hover transition-colors disabled:opacity-50 disabled:cursor-not-allowed whitespace-nowrap"
                >
                  {isCheckingEmail ? "..." : "Continuer"}
                </button>
              )}
            </div>
          </div>

          {/* Email existe → login inline */}
          {emailChecked && emailExists && (
            <div className="bg-orange-50 rounded-xl p-5 border border-orange-200">
              <h3 className="font-semibold text-orange-900 mb-1">
                Un compte existe avec cet email
              </h3>
              <p className="text-sm text-orange-700 mb-4">
                Connectez-vous pour passer commande directement.
              </p>
              <div className="space-y-3">
                <label
                  htmlFor="loginPassword"
                  className="block text-sm font-medium text-orange-900"
                >
                  Mot de passe
                </label>
                <input
                  ref={passwordRef}
                  id="loginPassword"
                  type="password"
                  autoComplete="current-password"
                  aria-invalid={!!loginError}
                  aria-describedby={
                    loginError ? "loginPassword-error" : undefined
                  }
                  value={loginPassword}
                  onChange={(e) => setLoginPassword(e.target.value)}
                  onKeyDown={(e) => {
                    if (e.key === "Enter" && !isLoggingIn) {
                      e.preventDefault();
                      handleInlineLogin();
                    }
                  }}
                  disabled={isLoggingIn}
                  className="w-full px-4 py-3 rounded-xl border border-orange-300 focus:ring-2 focus:ring-orange-500 focus:border-transparent disabled:opacity-50"
                />
                {loginError && (
                  <p
                    id="loginPassword-error"
                    role="alert"
                    className="text-sm text-red-600"
                  >
                    {loginError}
                  </p>
                )}
                <div className="flex items-center gap-3">
                  <button
                    type="button"
                    onClick={handleInlineLogin}
                    disabled={isLoggingIn}
                    className="px-6 py-3 bg-cta text-black rounded-xl font-medium hover:bg-cta-hover transition-colors disabled:opacity-50 disabled:cursor-not-allowed"
                  >
                    {isLoggingIn ? "Connexion..." : "Se connecter"}
                  </button>
                  <Link
                    to={`/login?redirectTo=/checkout&email=${encodeURIComponent(guestEmail)}`}
                    className="text-sm text-orange-700 hover:underline"
                  >
                    Mot de passe oublié ?
                  </Link>
                </div>
              </div>
              <button
                type="button"
                onClick={() => changeGuestEmail("")}
                className="mt-3 text-sm text-slate-500 hover:underline"
              >
                Utiliser un autre email
              </button>
            </div>
          )}

          {/* Email nouveau → confirme */}
          {emailChecked && !emailExists && (
            <div className="bg-emerald-50 rounded-xl p-4 border border-emerald-200">
              <div className="flex items-center gap-2">
                <svg
                  className="w-5 h-5 text-emerald-600"
                  fill="none"
                  stroke="currentColor"
                  viewBox="0 0 24 24"
                >
                  <path
                    strokeLinecap="round"
                    strokeLinejoin="round"
                    strokeWidth={2}
                    d="M5 13l4 4L19 7"
                  />
                </svg>
                <p className="text-sm font-medium text-emerald-900">
                  {guestEmail}
                </p>
                <button
                  type="button"
                  onClick={() => changeGuestEmail("")}
                  className="ml-auto text-sm text-emerald-700 hover:underline"
                >
                  Modifier
                </button>
              </div>
            </div>
          )}
        </div>
      )}

      {/* Formulaire adresse */}
      {showAddressForm && (
        <div className="space-y-4">
          <h3 className="font-semibold text-slate-900 flex items-center justify-between">
            Adresse de livraison
            {user && hasCompleteAddress && !isFormOpen && (
              <button
                type="button"
                onClick={() => setIsEditingAddress(true)}
                className="text-sm text-blue-600 hover:underline font-medium"
              >
                Modifier
              </button>
            )}
          </h3>

          {/* Mode recap */}
          {user && hasCompleteAddress && !isFormOpen ? (
            <div className="bg-slate-50 rounded-xl p-4 border border-slate-200">
              <p className="font-medium text-slate-900">
                {shippingAddress.firstName} {shippingAddress.lastName}
              </p>
              <p className="text-sm text-slate-600 mt-1">
                {shippingAddress.address}
              </p>
              <p className="text-sm text-slate-600">
                {shippingAddress.zipCode} {shippingAddress.city},{" "}
                {shippingAddress.country}
              </p>
              <p className="text-sm text-slate-500 mt-1">
                Tél : {shippingAddress.phone || "—"}
              </p>
            </div>
          ) : (
            <div className="space-y-4">
              <div className="grid grid-cols-1 sm:grid-cols-2 gap-4">
                <div>
                  <label
                    htmlFor="firstName"
                    className="block text-sm font-medium text-slate-700 mb-1"
                  >
                    Prénom *
                  </label>
                  <input
                    type="text"
                    id="firstName"
                    name="firstName"
                    required
                    autoComplete="given-name"
                    value={shippingAddress.firstName}
                    onChange={(e) =>
                      handleFieldChange({
                        ...shippingAddress,
                        firstName: e.target.value,
                      })
                    }
                    className={`w-full px-4 py-3 rounded-xl border focus:ring-2 focus:ring-blue-500 focus:border-transparent transition-all ${mergedErrors?.firstName ? "border-red-400" : "border-slate-300"}`}
                    placeholder="Prénom"
                  />
                  {mergedErrors?.firstName && (
                    <p className="text-xs text-red-600 mt-1">
                      {mergedErrors.firstName[0]}
                    </p>
                  )}
                </div>
                <div>
                  <label
                    htmlFor="lastName"
                    className="block text-sm font-medium text-slate-700 mb-1"
                  >
                    Nom *
                  </label>
                  <input
                    type="text"
                    id="lastName"
                    name="lastName"
                    required
                    autoComplete="family-name"
                    value={shippingAddress.lastName}
                    onChange={(e) =>
                      handleFieldChange({
                        ...shippingAddress,
                        lastName: e.target.value,
                      })
                    }
                    className={`w-full px-4 py-3 rounded-xl border focus:ring-2 focus:ring-blue-500 focus:border-transparent transition-all ${mergedErrors?.lastName ? "border-red-400" : "border-slate-300"}`}
                    placeholder="Nom"
                  />
                  {mergedErrors?.lastName && (
                    <p className="text-xs text-red-600 mt-1">
                      {mergedErrors.lastName[0]}
                    </p>
                  )}
                </div>
              </div>
              <div>
                <label
                  htmlFor="address"
                  className="block text-sm font-medium text-slate-700 mb-1"
                >
                  Adresse *
                </label>
                <input
                  type="text"
                  id="address"
                  name="address"
                  required
                  autoComplete="street-address"
                  value={shippingAddress.address}
                  onChange={(e) =>
                    handleFieldChange({
                      ...shippingAddress,
                      address: e.target.value,
                    })
                  }
                  className={`w-full px-4 py-3 rounded-xl border focus:ring-2 focus:ring-blue-500 focus:border-transparent transition-all ${mergedErrors?.address ? "border-red-400" : "border-slate-300"}`}
                  placeholder="Numéro et nom de rue"
                />
                {mergedErrors?.address && (
                  <p className="text-xs text-red-600 mt-1">
                    {mergedErrors.address[0]}
                  </p>
                )}
              </div>
              <div>
                <label
                  htmlFor="phone"
                  className="block text-sm font-medium text-slate-700 mb-1"
                >
                  Téléphone <span className="text-red-400">*</span>
                </label>
                <input
                  type="tel"
                  id="phone"
                  name="phone"
                  required
                  autoComplete="tel"
                  value={shippingAddress.phone}
                  onChange={(e) =>
                    handleFieldChange({
                      ...shippingAddress,
                      phone: e.target.value,
                    })
                  }
                  className={`w-full px-4 py-3 rounded-xl border focus:ring-2 focus:ring-blue-500 focus:border-transparent transition-all ${mergedErrors?.phone ? "border-red-400" : "border-slate-300"}`}
                  placeholder="06 12 34 56 78"
                  maxLength={20}
                />
                {mergedErrors?.phone && (
                  <p className="text-xs text-red-600 mt-1">
                    {mergedErrors.phone[0]}
                  </p>
                )}
              </div>

              <div>
                <label
                  htmlFor="country"
                  className="block text-sm font-medium text-slate-700 mb-1"
                >
                  Pays ou territoire *
                </label>
                <select
                  id="country"
                  name="country"
                  required
                  autoComplete="country-name"
                  value={shippingAddress.country}
                  onChange={(e) =>
                    handleFieldChange({
                      ...shippingAddress,
                      country: e.target.value,
                    })
                  }
                  className={`w-full min-h-11 px-4 py-3 rounded-xl border bg-white focus:ring-2 focus:ring-blue-500 focus:border-transparent transition-all ${mergedErrors?.country ? "border-red-400" : "border-slate-300"}`}
                >
                  {countryChoices.map((country) => (
                    <option key={country} value={country}>
                      {country === DEFAULT_COUNTRY
                        ? "France métropolitaine"
                        : country}
                    </option>
                  ))}
                </select>
                {mergedErrors?.country && (
                  <p className="text-xs text-red-600 mt-1">
                    {mergedErrors.country[0]}
                  </p>
                )}
              </div>

              <div className="grid grid-cols-1 sm:grid-cols-2 gap-4">
                <div>
                  <label
                    htmlFor="zipCode"
                    className="block text-sm font-medium text-slate-700 mb-1"
                  >
                    Code postal *
                  </label>
                  <input
                    type="text"
                    id="zipCode"
                    name="zipCode"
                    required
                    autoComplete="postal-code"
                    pattern={fiveDigitZipCode ? "[0-9]{5}" : undefined}
                    maxLength={fiveDigitZipCode ? 5 : 10}
                    value={shippingAddress.zipCode}
                    onChange={(e) =>
                      handleFieldChange({
                        ...shippingAddress,
                        zipCode: e.target.value,
                      })
                    }
                    className={`w-full px-4 py-3 rounded-xl border focus:ring-2 focus:ring-blue-500 focus:border-transparent transition-all ${mergedErrors?.zipCode ? "border-red-400" : "border-slate-300"}`}
                    placeholder={fiveDigitZipCode ? "75000" : ""}
                    aria-describedby={
                      isZipCodeUnconfirmed ? "zipCode-hint" : undefined
                    }
                  />
                  {isZipCodeUnconfirmed && !mergedErrors?.zipCode && (
                    <p
                      id="zipCode-hint"
                      className="text-xs text-slate-600 mt-1"
                    >
                      Zéro ajouté au code enregistré ({userProfile?.zipCode}).
                      Vérifiez votre code postal.
                    </p>
                  )}
                  {mergedErrors?.zipCode && (
                    <p className="text-xs text-red-600 mt-1">
                      {mergedErrors.zipCode[0]}
                    </p>
                  )}
                </div>
                <div>
                  <label
                    htmlFor="city"
                    className="block text-sm font-medium text-slate-700 mb-1"
                  >
                    Ville *
                  </label>
                  <div className="relative">
                    <input
                      type="text"
                      id="city"
                      name="city"
                      required
                      autoComplete="address-level2"
                      value={shippingAddress.city}
                      onChange={(e) =>
                        handleFieldChange({
                          ...shippingAddress,
                          city: e.target.value,
                        })
                      }
                      className={`w-full px-4 py-3 rounded-xl border focus:ring-2 focus:ring-blue-500 focus:border-transparent transition-all ${mergedErrors?.city ? "border-red-400" : "border-slate-300"}`}
                      placeholder="Ville"
                    />
                    {citySuggestions.length > 1 && (
                      <ul className="absolute z-10 w-full mt-1 bg-white border border-slate-200 rounded-xl shadow-lg max-h-40 overflow-y-auto">
                        {citySuggestions.map((city) => (
                          <li key={city}>
                            <button
                              type="button"
                              className="w-full text-left px-4 py-2 text-sm hover:bg-blue-50 transition-colors"
                              onClick={() => {
                                handleFieldChange({
                                  ...shippingAddress,
                                  city,
                                });
                                setCitySuggestions([]);
                              }}
                            >
                              {city}
                            </button>
                          </li>
                        ))}
                      </ul>
                    )}
                  </div>
                  {mergedErrors?.city && (
                    <p className="text-xs text-red-600 mt-1">
                      {mergedErrors.city[0]}
                    </p>
                  )}
                </div>
              </div>
              {user &&
                hasCompleteAddress &&
                isFormOpen &&
                !isSavedAddressRefused && (
                  <button
                    type="button"
                    onClick={() => {
                      onShippingAddressChange({
                        civility: "M.",
                        firstName:
                          userProfile?.firstName || user?.firstName || "",
                        lastName: userProfile?.lastName || user?.lastName || "",
                        address: userProfile?.address || "",
                        phone: userProfile?.phone || "",
                        zipCode: userProfile?.zipCode || "",
                        city: userProfile?.city || "",
                        country: toCountryChoice(userProfile?.country),
                      });
                      setIsEditingAddress(false);
                    }}
                    className="text-sm text-slate-500 hover:underline"
                  >
                    Annuler et utiliser l&apos;adresse enregistrée
                  </button>
                )}
            </div>
          )}

          {deliveryRefusal && !isSavedAddressRefused && (
            <DeliveryRefusal message={deliveryRefusal} />
          )}

          {/* Bouton continuer vers paiement */}
          <button
            type="button"
            onClick={handleContinue}
            disabled={!!deliveryRefusal}
            className="w-full py-3 bg-cta hover:bg-cta-hover text-black rounded-xl font-semibold transition-all flex items-center justify-center gap-2 disabled:opacity-50 disabled:cursor-not-allowed"
          >
            <span>Continuer vers le paiement</span>
            <svg
              className="w-5 h-5"
              fill="none"
              stroke="currentColor"
              viewBox="0 0 24 24"
            >
              <path
                strokeLinecap="round"
                strokeLinejoin="round"
                strokeWidth={2}
                d="M13 7l5 5m0 0l-5 5m5-5H6"
              />
            </svg>
          </button>
        </div>
      )}
    </div>
  );
}
