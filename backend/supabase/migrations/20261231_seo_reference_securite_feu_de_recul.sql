-- Fiche de référence « Feu de recul : Définition, rôle et composition » : passage dangereux seulement.
-- Date   : 2026-12-31. PRÉPARÉE, NON LANCÉE.
-- Portée : public.__seo_reference, ligne 280 (gamme 292), 1 colonnes. Aucun DDL, aucun DELETE.
-- Raison : passage jugé dangereux par Codex (VERDICT-CODEX-fiches-reference.md) ; seul ce passage change.
-- Après écriture : vider la copie de /reference-auto/feu-de-recul. La définition ne change pas.
-- Retour : 20261231_seo_reference_securite_feu_de_recul.down.sql, à la main.
-- Garde  : valeur exacte de chaque colonne avant et après, sinon erreur et rien n'est écrit. Relance sans effet.

SET lock_timeout = '5s';
SET statement_timeout = '60s';

DO $ref292_securite$
DECLARE
  v_ok boolean;
BEGIN
  PERFORM 1 FROM public.__seo_reference WHERE id = 280 AND pg_id = 292 AND slug = 'feu-de-recul' FOR UPDATE;
  IF EXISTS (
    SELECT 1 FROM public.__seo_reference
     WHERE id = 280 AND pg_id = 292 AND slug = 'feu-de-recul'
       AND regles_metier IS NOT DISTINCT FROM ARRAY['Toujours remplacer le feu de recul par une pièce homologuée ECE R23 émettant une lumière blanche — valider le marquage E.', 'Ne jamais monter une ampoule non conforme : la couleur blanche est réglementairement obligatoire, une teinte jaune ou rouge expose à l''immobilisation du véhicule.', 'Doit vérifier le contacteur de marche arrière avant de remplacer le feu : un contacteur défaillant provoque une extinction totale.', 'Faites contrôler le feu de recul en atelier si le véhicule doit être en état de rouler ou si la notice ne décrit pas de contrôle à l''arrêt, propulsion désactivée. Sinon, suivez la notice sur sol plat, frein de stationnement serré et pied sur le frein. Gardez la zone libre devant et derrière la voiture. Ne quittez jamais le poste de conduite avec la marche arrière engagée.', 'Ne jamais laisser le feu de recul allumé en permanence (contacteur bloqué) : infraction et risque de confusion pour les autres usagers.']::text[]
  ) THEN
    RAISE NOTICE 'ref292_securite : déjà fait, rien à écrire';
    RETURN;
  END IF;

  UPDATE public.__seo_reference SET
    regles_metier = ARRAY['Toujours remplacer le feu de recul par une pièce homologuée ECE R23 émettant une lumière blanche — valider le marquage E.', 'Ne jamais monter une ampoule non conforme : la couleur blanche est réglementairement obligatoire, une teinte jaune ou rouge expose à l''immobilisation du véhicule.', 'Doit vérifier le contacteur de marche arrière avant de remplacer le feu : un contacteur défaillant provoque une extinction totale.', 'Faites contrôler le feu de recul en atelier si le véhicule doit être en état de rouler ou si la notice ne décrit pas de contrôle à l''arrêt, propulsion désactivée. Sinon, suivez la notice sur sol plat, frein de stationnement serré et pied sur le frein. Gardez la zone libre devant et derrière la voiture. Ne quittez jamais le poste de conduite avec la marche arrière engagée.', 'Ne jamais laisser le feu de recul allumé en permanence (contacteur bloqué) : infraction et risque de confusion pour les autres usagers.']::text[]
   WHERE id = 280 AND pg_id = 292 AND slug = 'feu-de-recul'
     AND regles_metier IS NOT DISTINCT FROM ARRAY['Toujours remplacer le feu de recul par une pièce homologuée ECE R23 émettant une lumière blanche — valider le marquage E.', 'Ne jamais monter une ampoule non conforme : la couleur blanche est réglementairement obligatoire, une teinte jaune ou rouge expose à l''immobilisation du véhicule.', 'Doit vérifier le contacteur de marche arrière avant de remplacer le feu : un contacteur défaillant provoque une extinction totale.', 'Toujours tester le feu de recul après remplacement en engageant la marche arrière, moteur tournant.', 'Ne jamais laisser le feu de recul allumé en permanence (contacteur bloqué) : infraction et risque de confusion pour les autres usagers.']::text[]
  RETURNING (regles_metier IS NOT DISTINCT FROM ARRAY['Toujours remplacer le feu de recul par une pièce homologuée ECE R23 émettant une lumière blanche — valider le marquage E.', 'Ne jamais monter une ampoule non conforme : la couleur blanche est réglementairement obligatoire, une teinte jaune ou rouge expose à l''immobilisation du véhicule.', 'Doit vérifier le contacteur de marche arrière avant de remplacer le feu : un contacteur défaillant provoque une extinction totale.', 'Faites contrôler le feu de recul en atelier si le véhicule doit être en état de rouler ou si la notice ne décrit pas de contrôle à l''arrêt, propulsion désactivée. Sinon, suivez la notice sur sol plat, frein de stationnement serré et pied sur le frein. Gardez la zone libre devant et derrière la voiture. Ne quittez jamais le poste de conduite avec la marche arrière engagée.', 'Ne jamais laisser le feu de recul allumé en permanence (contacteur bloqué) : infraction et risque de confusion pour les autres usagers.']::text[]) INTO v_ok;
  IF v_ok IS DISTINCT FROM true THEN
    RAISE EXCEPTION 'ref292_securite : texte attendu absent ou texte relu différent ; rien n''est écrit';
  END IF;
END
$ref292_securite$;
