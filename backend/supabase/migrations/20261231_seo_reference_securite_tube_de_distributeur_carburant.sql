-- Fiche de référence « Tube de distributeur carburant » : passage dangereux seulement.
-- Date   : 2026-12-31. PRÉPARÉE, NON LANCÉE.
-- Portée : public.__seo_reference, ligne 266 (gamme 3964), 1 colonnes. Aucun DDL, aucun DELETE.
-- Raison : passage jugé dangereux par Codex (VERDICT-CODEX-fiches-reference.md) ; seul ce passage change.
-- Après écriture : vider la copie de /reference-auto/tube-de-distributeur-carburant. La définition ne change pas.
-- Retour : 20261231_seo_reference_securite_tube_de_distributeur_carburant.down.sql, à la main.
-- Garde  : valeur exacte de chaque colonne avant et après, sinon erreur et rien n'est écrit. Relance sans effet.

SET lock_timeout = '5s';
SET statement_timeout = '60s';

DO $ref3964_securite$
DECLARE
  v_ok boolean;
BEGIN
  PERFORM 1 FROM public.__seo_reference WHERE id = 266 AND pg_id = 3964 AND slug = 'tube-de-distributeur-carburant' FOR UPDATE;
  IF EXISTS (
    SELECT 1 FROM public.__seo_reference
     WHERE id = 266 AND pg_id = 3964 AND slug = 'tube-de-distributeur-carburant'
       AND regles_metier IS NOT DISTINCT FROM ARRAY['Toujours vérifier la compatibilité moteur et l''année de production avant de commander un tube de distributeur carburant.', 'Toujours utiliser les couples de serrage constructeur pour les raccords haute pression — un sous-serrage provoque une fuite, un sur-serrage écrase l''étanchéité.', 'Ne jamais réutiliser un tube présentant des traces de déformation, de corrosion ou de fissure.', 'Ne jamais substituer un tube d''injection indirecte à un tube haute pression GDI ou common-rail.', 'Doit être accompagné d''une vérification de l''état des raccords banjo ou d''olive avant remontage.', 'Faire purger le circuit et contrôler l''étanchéité en atelier après remplacement. Ne jamais chercher une fuite avec la main ou un chiffon : un jet de carburant sous pression peut traverser la peau.', 'Ne jamais ignorer une odeur de carburant persistante après intervention — risque d''incendie.']::text[]
  ) THEN
    RAISE NOTICE 'ref3964_securite : déjà fait, rien à écrire';
    RETURN;
  END IF;

  UPDATE public.__seo_reference SET
    regles_metier = ARRAY['Toujours vérifier la compatibilité moteur et l''année de production avant de commander un tube de distributeur carburant.', 'Toujours utiliser les couples de serrage constructeur pour les raccords haute pression — un sous-serrage provoque une fuite, un sur-serrage écrase l''étanchéité.', 'Ne jamais réutiliser un tube présentant des traces de déformation, de corrosion ou de fissure.', 'Ne jamais substituer un tube d''injection indirecte à un tube haute pression GDI ou common-rail.', 'Doit être accompagné d''une vérification de l''état des raccords banjo ou d''olive avant remontage.', 'Faire purger le circuit et contrôler l''étanchéité en atelier après remplacement. Ne jamais chercher une fuite avec la main ou un chiffon : un jet de carburant sous pression peut traverser la peau.', 'Ne jamais ignorer une odeur de carburant persistante après intervention — risque d''incendie.']::text[]
   WHERE id = 266 AND pg_id = 3964 AND slug = 'tube-de-distributeur-carburant'
     AND regles_metier IS NOT DISTINCT FROM ARRAY['Toujours vérifier la compatibilité moteur et l''année de production avant de commander un tube de distributeur carburant.', 'Toujours utiliser les couples de serrage constructeur pour les raccords haute pression — un sous-serrage provoque une fuite, un sur-serrage écrase l''étanchéité.', 'Ne jamais réutiliser un tube présentant des traces de déformation, de corrosion ou de fissure.', 'Ne jamais substituer un tube d''injection indirecte à un tube haute pression GDI ou common-rail.', 'Doit être accompagné d''une vérification de l''état des raccords banjo ou d''olive avant remontage.', 'Toujours purger l''air du circuit après remplacement et vérifier l''absence de fuite sous pression avant démarrage.', 'Ne jamais ignorer une odeur de carburant persistante après intervention — risque d''incendie.']::text[]
  RETURNING (regles_metier IS NOT DISTINCT FROM ARRAY['Toujours vérifier la compatibilité moteur et l''année de production avant de commander un tube de distributeur carburant.', 'Toujours utiliser les couples de serrage constructeur pour les raccords haute pression — un sous-serrage provoque une fuite, un sur-serrage écrase l''étanchéité.', 'Ne jamais réutiliser un tube présentant des traces de déformation, de corrosion ou de fissure.', 'Ne jamais substituer un tube d''injection indirecte à un tube haute pression GDI ou common-rail.', 'Doit être accompagné d''une vérification de l''état des raccords banjo ou d''olive avant remontage.', 'Faire purger le circuit et contrôler l''étanchéité en atelier après remplacement. Ne jamais chercher une fuite avec la main ou un chiffon : un jet de carburant sous pression peut traverser la peau.', 'Ne jamais ignorer une odeur de carburant persistante après intervention — risque d''incendie.']::text[]) INTO v_ok;
  IF v_ok IS DISTINCT FROM true THEN
    RAISE EXCEPTION 'ref3964_securite : texte attendu absent ou texte relu différent ; rien n''est écrit';
  END IF;
END
$ref3964_securite$;
