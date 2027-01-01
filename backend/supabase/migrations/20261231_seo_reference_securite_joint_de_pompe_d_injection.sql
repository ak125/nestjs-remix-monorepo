-- Fiche de référence « Joint de pompe d'injection » : passage dangereux seulement.
-- Date   : 2026-12-31. PRÉPARÉE, NON LANCÉE.
-- Portée : public.__seo_reference, ligne 234 (gamme 3893), 1 colonnes. Aucun DDL, aucun DELETE.
-- Raison : passage jugé dangereux par Codex (VERDICT-CODEX-fiches-reference.md) ; seul ce passage change.
-- Après écriture : vider la copie de /reference-auto/joint-de-pompe-d-injection. La définition ne change pas.
-- Retour : 20261231_seo_reference_securite_joint_de_pompe_d_injection.down.sql, à la main.
-- Garde  : valeur exacte de chaque colonne avant et après, sinon erreur et rien n'est écrit. Relance sans effet.

SET lock_timeout = '5s';
SET statement_timeout = '60s';

DO $ref3893_securite$
DECLARE
  v_ok boolean;
BEGIN
  PERFORM 1 FROM public.__seo_reference WHERE id = 234 AND pg_id = 3893 AND slug = 'joint-de-pompe-d-injection' FOR UPDATE;
  IF EXISTS (
    SELECT 1 FROM public.__seo_reference
     WHERE id = 234 AND pg_id = 3893 AND slug = 'joint-de-pompe-d-injection'
       AND regles_metier IS NOT DISTINCT FROM ARRAY['Toujours identifier la reference exacte de la pompe d''injection avant de commander un joint : une piece de meme gabarit physique ne garantit pas l''etancheite si la reference ne correspond pas.', 'Ne jamais reutiliser un joint de pompe demonte : le materiau elastomere est deforme par le premier serrage, l''etancheite n''est plus garantie au remontage.', 'Toujours respecter le couple de serrage constructeur lors du montage : un sous-serrage provoque une fuite immediate, un sur-serrage ecrase et deteriore le joint.', 'Doit etre remplace systematiquement lors d''une revision complete de la pompe d''injection pour eviter une seconde intervention rapprochee.', 'Une fuite de gazole à la base de la pompe présente un risque d''incendie. En cas d''odeur de carburant, de fuite suspectée ou de fumée sous le capot, arrêtez-vous dès que possible en sécurité si vous roulez. Une fois à l''arrêt, ou si la voiture est déjà immobilisée, coupez le moteur. Ne redémarrez pas. Faites sortir tout le monde en sécurité et éloignez-vous de la voiture et de la circulation. Ne touchez pas la fuite. En cas de fumée ou de feu, n''ouvrez pas le capot et appelez immédiatement le 18 ou le 112 en France depuis un lieu sûr. Faites appel à l''assistance.', 'Verifier la compatibilite du materiau du joint avec le carburant utilise (biocarburant B7/B10) selon les preconisations constructeur.']::text[]
  ) THEN
    RAISE NOTICE 'ref3893_securite : déjà fait, rien à écrire';
    RETURN;
  END IF;

  UPDATE public.__seo_reference SET
    regles_metier = ARRAY['Toujours identifier la reference exacte de la pompe d''injection avant de commander un joint : une piece de meme gabarit physique ne garantit pas l''etancheite si la reference ne correspond pas.', 'Ne jamais reutiliser un joint de pompe demonte : le materiau elastomere est deforme par le premier serrage, l''etancheite n''est plus garantie au remontage.', 'Toujours respecter le couple de serrage constructeur lors du montage : un sous-serrage provoque une fuite immediate, un sur-serrage ecrase et deteriore le joint.', 'Doit etre remplace systematiquement lors d''une revision complete de la pompe d''injection pour eviter une seconde intervention rapprochee.', 'Une fuite de gazole à la base de la pompe présente un risque d''incendie. En cas d''odeur de carburant, de fuite suspectée ou de fumée sous le capot, arrêtez-vous dès que possible en sécurité si vous roulez. Une fois à l''arrêt, ou si la voiture est déjà immobilisée, coupez le moteur. Ne redémarrez pas. Faites sortir tout le monde en sécurité et éloignez-vous de la voiture et de la circulation. Ne touchez pas la fuite. En cas de fumée ou de feu, n''ouvrez pas le capot et appelez immédiatement le 18 ou le 112 en France depuis un lieu sûr. Faites appel à l''assistance.', 'Verifier la compatibilite du materiau du joint avec le carburant utilise (biocarburant B7/B10) selon les preconisations constructeur.']::text[]
   WHERE id = 234 AND pg_id = 3893 AND slug = 'joint-de-pompe-d-injection'
     AND regles_metier IS NOT DISTINCT FROM ARRAY['Toujours identifier la reference exacte de la pompe d''injection avant de commander un joint : une piece de meme gabarit physique ne garantit pas l''etancheite si la reference ne correspond pas.', 'Ne jamais reutiliser un joint de pompe demonte : le materiau elastomere est deforme par le premier serrage, l''etancheite n''est plus garantie au remontage.', 'Toujours respecter le couple de serrage constructeur lors du montage : un sous-serrage provoque une fuite immediate, un sur-serrage ecrase et deteriore le joint.', 'Doit etre remplace systematiquement lors d''une revision complete de la pompe d''injection pour eviter une seconde intervention rapprochee.', 'Ne jamais ignorer une fuite de gasoil a la base de la pompe : une fuite progressive peut contaminer des composants adjacents et aggraver le cout de reparation.', 'Verifier la compatibilite du materiau du joint avec le carburant utilise (biocarburant B7/B10) selon les preconisations constructeur.']::text[]
  RETURNING (regles_metier IS NOT DISTINCT FROM ARRAY['Toujours identifier la reference exacte de la pompe d''injection avant de commander un joint : une piece de meme gabarit physique ne garantit pas l''etancheite si la reference ne correspond pas.', 'Ne jamais reutiliser un joint de pompe demonte : le materiau elastomere est deforme par le premier serrage, l''etancheite n''est plus garantie au remontage.', 'Toujours respecter le couple de serrage constructeur lors du montage : un sous-serrage provoque une fuite immediate, un sur-serrage ecrase et deteriore le joint.', 'Doit etre remplace systematiquement lors d''une revision complete de la pompe d''injection pour eviter une seconde intervention rapprochee.', 'Une fuite de gazole à la base de la pompe présente un risque d''incendie. En cas d''odeur de carburant, de fuite suspectée ou de fumée sous le capot, arrêtez-vous dès que possible en sécurité si vous roulez. Une fois à l''arrêt, ou si la voiture est déjà immobilisée, coupez le moteur. Ne redémarrez pas. Faites sortir tout le monde en sécurité et éloignez-vous de la voiture et de la circulation. Ne touchez pas la fuite. En cas de fumée ou de feu, n''ouvrez pas le capot et appelez immédiatement le 18 ou le 112 en France depuis un lieu sûr. Faites appel à l''assistance.', 'Verifier la compatibilite du materiau du joint avec le carburant utilise (biocarburant B7/B10) selon les preconisations constructeur.']::text[]) INTO v_ok;
  IF v_ok IS DISTINCT FROM true THEN
    RAISE EXCEPTION 'ref3893_securite : texte attendu absent ou texte relu différent ; rien n''est écrit';
  END IF;
END
$ref3893_securite$;
