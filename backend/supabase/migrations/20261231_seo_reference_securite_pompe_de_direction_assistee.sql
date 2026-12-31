-- Fiche de référence « Pompe de direction assistée » : passage dangereux seulement.
-- Date   : 2026-12-31. PRÉPARÉE, NON LANCÉE.
-- Portée : public.__seo_reference, ligne 150 (gamme 12), 1 colonnes. Aucun DDL, aucun DELETE.
-- Raison : passage jugé dangereux par Codex (VERDICT-CODEX-fiches-reference.md) ; seul ce passage change.
-- Après écriture : vider la copie de /reference-auto/pompe-de-direction-assistee. La définition ne change pas.
-- Retour : 20261231_seo_reference_securite_pompe_de_direction_assistee.down.sql, à la main.
-- Garde  : valeur exacte de chaque colonne avant et après, sinon erreur et rien n'est écrit. Relance sans effet.

SET lock_timeout = '5s';
SET statement_timeout = '60s';

DO $ref12_securite$
DECLARE
  v_ok boolean;
BEGIN
  PERFORM 1 FROM public.__seo_reference WHERE id = 150 AND pg_id = 12 AND slug = 'pompe-de-direction-assistee' FOR UPDATE;
  IF EXISTS (
    SELECT 1 FROM public.__seo_reference
     WHERE id = 150 AND pg_id = 12 AND slug = 'pompe-de-direction-assistee'
       AND regles_metier IS NOT DISTINCT FROM ARRAY['Ne jamais démarrer le moteur si le bocal de liquide de direction est en dessous du repère MIN — la pompe aspire de l''air et endommage les palettes en quelques minutes.', 'Faire purger le circuit de direction en atelier, selon la procédure du constructeur et avec les appuis prévus.', 'Ne jamais mélanger les types de liquide de direction (ATF, CHF, LHM) — utiliser uniquement le grade préconisé par le constructeur du véhicule.', 'Toujours vérifier l''état de la courroie d''accessoire avant de conclure à une pompe défaillante — une courroie détendue réduit la pression hydraulique sans défaut interne.', 'Ne jamais utiliser de pince pour déconnecter les durites haute pression — risque de déformation des raccords et de fuite persistante après repose.', 'Doit comparer la pompe de remplacement avec l''originale : nombre de gorges de poulie, diamètre et type de raccords hydrauliques (banjo ou union droite).']::text[]
  ) THEN
    RAISE NOTICE 'ref12_securite : déjà fait, rien à écrire';
    RETURN;
  END IF;

  UPDATE public.__seo_reference SET
    regles_metier = ARRAY['Ne jamais démarrer le moteur si le bocal de liquide de direction est en dessous du repère MIN — la pompe aspire de l''air et endommage les palettes en quelques minutes.', 'Faire purger le circuit de direction en atelier, selon la procédure du constructeur et avec les appuis prévus.', 'Ne jamais mélanger les types de liquide de direction (ATF, CHF, LHM) — utiliser uniquement le grade préconisé par le constructeur du véhicule.', 'Toujours vérifier l''état de la courroie d''accessoire avant de conclure à une pompe défaillante — une courroie détendue réduit la pression hydraulique sans défaut interne.', 'Ne jamais utiliser de pince pour déconnecter les durites haute pression — risque de déformation des raccords et de fuite persistante après repose.', 'Doit comparer la pompe de remplacement avec l''originale : nombre de gorges de poulie, diamètre et type de raccords hydrauliques (banjo ou union droite).']::text[]
   WHERE id = 150 AND pg_id = 12 AND slug = 'pompe-de-direction-assistee'
     AND regles_metier IS NOT DISTINCT FROM ARRAY['Ne jamais démarrer le moteur si le bocal de liquide de direction est en dessous du repère MIN — la pompe aspire de l''air et endommage les palettes en quelques minutes.', 'Toujours purger le circuit hydraulique après remplacement de la pompe : braquer de butée à butée moteur tournant jusqu''à disparition de tout bruit de sifflement.', 'Ne jamais mélanger les types de liquide de direction (ATF, CHF, LHM) — utiliser uniquement le grade préconisé par le constructeur du véhicule.', 'Toujours vérifier l''état de la courroie d''accessoire avant de conclure à une pompe défaillante — une courroie détendue réduit la pression hydraulique sans défaut interne.', 'Ne jamais utiliser de pince pour déconnecter les durites haute pression — risque de déformation des raccords et de fuite persistante après repose.', 'Doit comparer la pompe de remplacement avec l''originale : nombre de gorges de poulie, diamètre et type de raccords hydrauliques (banjo ou union droite).']::text[]
  RETURNING (regles_metier IS NOT DISTINCT FROM ARRAY['Ne jamais démarrer le moteur si le bocal de liquide de direction est en dessous du repère MIN — la pompe aspire de l''air et endommage les palettes en quelques minutes.', 'Faire purger le circuit de direction en atelier, selon la procédure du constructeur et avec les appuis prévus.', 'Ne jamais mélanger les types de liquide de direction (ATF, CHF, LHM) — utiliser uniquement le grade préconisé par le constructeur du véhicule.', 'Toujours vérifier l''état de la courroie d''accessoire avant de conclure à une pompe défaillante — une courroie détendue réduit la pression hydraulique sans défaut interne.', 'Ne jamais utiliser de pince pour déconnecter les durites haute pression — risque de déformation des raccords et de fuite persistante après repose.', 'Doit comparer la pompe de remplacement avec l''originale : nombre de gorges de poulie, diamètre et type de raccords hydrauliques (banjo ou union droite).']::text[]) INTO v_ok;
  IF v_ok IS DISTINCT FROM true THEN
    RAISE EXCEPTION 'ref12_securite : texte attendu absent ou texte relu différent ; rien n''est écrit';
  END IF;
END
$ref12_securite$;
