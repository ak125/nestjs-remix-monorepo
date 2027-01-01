-- Fiche de référence « Étrier de frein » : passage dangereux seulement.
-- Date   : 2026-12-31. PRÉPARÉE, NON LANCÉE.
-- Portée : public.__seo_reference, ligne 109 (gamme 78), 1 colonnes. Aucun DDL, aucun DELETE.
-- Raison : passage jugé dangereux par Codex (VERDICT-CODEX-groupe-27b.md) ; seul ce passage change.
-- Après écriture : vider la copie de /reference-auto/etrier-de-frein. La définition ne change pas.
-- Retour : 20261231_seo_reference_securite_etrier_de_frein.down.sql, à la main.
-- Garde  : valeur exacte de chaque colonne avant et après, sinon erreur et rien n'est écrit. Relance sans effet.

SET lock_timeout = '5s';
SET statement_timeout = '60s';

DO $ref78_securite$
DECLARE
  v_ok boolean;
BEGIN
  PERFORM 1 FROM public.__seo_reference WHERE id = 109 AND pg_id = 78 AND slug = 'etrier-de-frein' FOR UPDATE;
  IF EXISTS (
    SELECT 1 FROM public.__seo_reference
     WHERE id = 109 AND pg_id = 78 AND slug = 'etrier-de-frein'
       AND symptomes_associes IS NOT DISTINCT FROM ARRAY['Usure asymetrique plaquettes plus usee', 'Vehicule qui tire d un cote au freinage', 'Roue anormalement chaude apres roulage', 'Fuite de liquide de frein au niveau de l''étrier. Ne prenez pas la route si du liquide de frein fuit ou si la pédale réagit anormalement. Arrêtez le véhicule dès que possible en sécurité si vous roulez déjà. Ne repartez pas et faites remorquer la voiture.', 'Pedale de frein dure ou spongieuse', 'Bruit de frottement permanent piston grippe', '', '', '', '', '', '', '', '', '', '', '', '', 'Demarrage difficile a froid', 'Perte de puissance progressive', 'Voyant moteur avec code pression rail']::text[]
  ) THEN
    RAISE NOTICE 'ref78_securite : déjà fait, rien à écrire';
    RETURN;
  END IF;

  UPDATE public.__seo_reference SET
    symptomes_associes = ARRAY['Usure asymetrique plaquettes plus usee', 'Vehicule qui tire d un cote au freinage', 'Roue anormalement chaude apres roulage', 'Fuite de liquide de frein au niveau de l''étrier. Ne prenez pas la route si du liquide de frein fuit ou si la pédale réagit anormalement. Arrêtez le véhicule dès que possible en sécurité si vous roulez déjà. Ne repartez pas et faites remorquer la voiture.', 'Pedale de frein dure ou spongieuse', 'Bruit de frottement permanent piston grippe', '', '', '', '', '', '', '', '', '', '', '', '', 'Demarrage difficile a froid', 'Perte de puissance progressive', 'Voyant moteur avec code pression rail']::text[]
   WHERE id = 109 AND pg_id = 78 AND slug = 'etrier-de-frein'
     AND symptomes_associes IS NOT DISTINCT FROM ARRAY['Usure asymetrique plaquettes plus usee', 'Vehicule qui tire d un cote au freinage', 'Roue anormalement chaude apres roulage', 'Fuite de liquide de frein au niveau de l etrier', 'Pedale de frein dure ou spongieuse', 'Bruit de frottement permanent piston grippe', '', '', '', '', '', '', '', '', '', '', '', '', 'Demarrage difficile a froid', 'Perte de puissance progressive', 'Voyant moteur avec code pression rail']::text[]
  RETURNING (symptomes_associes IS NOT DISTINCT FROM ARRAY['Usure asymetrique plaquettes plus usee', 'Vehicule qui tire d un cote au freinage', 'Roue anormalement chaude apres roulage', 'Fuite de liquide de frein au niveau de l''étrier. Ne prenez pas la route si du liquide de frein fuit ou si la pédale réagit anormalement. Arrêtez le véhicule dès que possible en sécurité si vous roulez déjà. Ne repartez pas et faites remorquer la voiture.', 'Pedale de frein dure ou spongieuse', 'Bruit de frottement permanent piston grippe', '', '', '', '', '', '', '', '', '', '', '', '', 'Demarrage difficile a froid', 'Perte de puissance progressive', 'Voyant moteur avec code pression rail']::text[]) INTO v_ok;
  IF v_ok IS DISTINCT FROM true THEN
    RAISE EXCEPTION 'ref78_securite : texte attendu absent ou texte relu différent ; rien n''est écrit';
  END IF;
END
$ref78_securite$;
