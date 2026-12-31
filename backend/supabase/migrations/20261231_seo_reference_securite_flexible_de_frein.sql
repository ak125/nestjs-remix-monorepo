-- Fiche de référence « Flexible de frein » : passage dangereux seulement.
-- Date   : 2026-12-31. PRÉPARÉE, NON LANCÉE.
-- Portée : public.__seo_reference, ligne 121 (gamme 83), 1 colonnes. Aucun DDL, aucun DELETE.
-- Raison : passage jugé dangereux par Codex (VERDICT-CODEX-groupe-27b.md) ; seul ce passage change.
-- Après écriture : vider la copie de /reference-auto/flexible-de-frein. La définition ne change pas.
-- Retour : 20261231_seo_reference_securite_flexible_de_frein.down.sql, à la main.
-- Garde  : valeur exacte de chaque colonne avant et après, sinon erreur et rien n'est écrit. Relance sans effet.

SET lock_timeout = '5s';
SET statement_timeout = '60s';

DO $ref83_securite$
DECLARE
  v_ok boolean;
BEGIN
  PERFORM 1 FROM public.__seo_reference WHERE id = 121 AND pg_id = 83 AND slug = 'flexible-de-frein' FOR UPDATE;
  IF EXISTS (
    SELECT 1 FROM public.__seo_reference
     WHERE id = 121 AND pg_id = 83 AND slug = 'flexible-de-frein'
       AND symptomes_associes IS NOT DISTINCT FROM ARRAY['Craquelures ou fissures visibles sur le flexible', 'Gonflement flexible lors appui pedale', 'Fuite de liquide de frein au niveau du flexible', 'Pédale de frein spongieuse ou molle. Ne prenez pas la route si du liquide de frein fuit ou si la pédale réagit anormalement. Arrêtez le véhicule dès que possible en sécurité si vous roulez déjà. Ne repartez pas et faites remorquer la voiture.', 'Freinage qui tire d un cote flexible bouche', 'Sifflement bruit niveau flexible sous', 'Odeur de liquide de frein fuite', 'Plus depuis dernier changement flexibles', '', 'Ralenti instable ou irregulier', 'Perte de puissance a l acceleration', 'Sifflement au niveau du collecteur d admission', 'Voyant moteur avec codes p0105-p0109', 'Odeur de carburant melange mal dose', 'Plus de 150 000 km sans nettoyage']::text[]
  ) THEN
    RAISE NOTICE 'ref83_securite : déjà fait, rien à écrire';
    RETURN;
  END IF;

  UPDATE public.__seo_reference SET
    symptomes_associes = ARRAY['Craquelures ou fissures visibles sur le flexible', 'Gonflement flexible lors appui pedale', 'Fuite de liquide de frein au niveau du flexible', 'Pédale de frein spongieuse ou molle. Ne prenez pas la route si du liquide de frein fuit ou si la pédale réagit anormalement. Arrêtez le véhicule dès que possible en sécurité si vous roulez déjà. Ne repartez pas et faites remorquer la voiture.', 'Freinage qui tire d un cote flexible bouche', 'Sifflement bruit niveau flexible sous', 'Odeur de liquide de frein fuite', 'Plus depuis dernier changement flexibles', '', 'Ralenti instable ou irregulier', 'Perte de puissance a l acceleration', 'Sifflement au niveau du collecteur d admission', 'Voyant moteur avec codes p0105-p0109', 'Odeur de carburant melange mal dose', 'Plus de 150 000 km sans nettoyage']::text[]
   WHERE id = 121 AND pg_id = 83 AND slug = 'flexible-de-frein'
     AND symptomes_associes IS NOT DISTINCT FROM ARRAY['Craquelures ou fissures visibles sur le flexible', 'Gonflement flexible lors appui pedale', 'Fuite de liquide de frein au niveau du flexible', 'Pedale de frein spongieuse ou molle', 'Freinage qui tire d un cote flexible bouche', 'Sifflement bruit niveau flexible sous', 'Odeur de liquide de frein fuite', 'Plus depuis dernier changement flexibles', '', 'Ralenti instable ou irregulier', 'Perte de puissance a l acceleration', 'Sifflement au niveau du collecteur d admission', 'Voyant moteur avec codes p0105-p0109', 'Odeur de carburant melange mal dose', 'Plus de 150 000 km sans nettoyage']::text[]
  RETURNING (symptomes_associes IS NOT DISTINCT FROM ARRAY['Craquelures ou fissures visibles sur le flexible', 'Gonflement flexible lors appui pedale', 'Fuite de liquide de frein au niveau du flexible', 'Pédale de frein spongieuse ou molle. Ne prenez pas la route si du liquide de frein fuit ou si la pédale réagit anormalement. Arrêtez le véhicule dès que possible en sécurité si vous roulez déjà. Ne repartez pas et faites remorquer la voiture.', 'Freinage qui tire d un cote flexible bouche', 'Sifflement bruit niveau flexible sous', 'Odeur de liquide de frein fuite', 'Plus depuis dernier changement flexibles', '', 'Ralenti instable ou irregulier', 'Perte de puissance a l acceleration', 'Sifflement au niveau du collecteur d admission', 'Voyant moteur avec codes p0105-p0109', 'Odeur de carburant melange mal dose', 'Plus de 150 000 km sans nettoyage']::text[]) INTO v_ok;
  IF v_ok IS DISTINCT FROM true THEN
    RAISE EXCEPTION 'ref83_securite : texte attendu absent ou texte relu différent ; rien n''est écrit';
  END IF;
END
$ref83_securite$;
