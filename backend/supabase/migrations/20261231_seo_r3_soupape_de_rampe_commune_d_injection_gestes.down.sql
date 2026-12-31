-- =============================================================================
-- Retour de 20261231_seo_r3_soupape_de_rampe_commune_d_injection_gestes.sql
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 5656, 2 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- Remet l'ancien texte, consigne dangereuse comprise. À lancer à la main seulement.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_soupape_de_rampe_commune_d_injection_gestes_r$
DECLARE
  v_total constant integer := 2;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_soupape_de_rampe_commune_d_injection_gestes_r (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_soupape_de_rampe_commune_d_injection_gestes_r (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-5656-S4_DEPOSE', 'S4_DEPOSE', 'edd0b80e8dd659643eb34ef392c7abb5', 'f2d2751d6a0a65df8e5668a98cd9efdd', 1,
     $sec_txt$<b>3.</b> Déconnecter les connecteurs électriques. N'ouvrez aucun raccord de carburant avant d'avoir fait vérifier que la pression est retombée, selon la procédure du constructeur. Un jet sous pression peut traverser la peau : si vous êtes touché, consultez immédiatement les urgences, même si la plaie paraît petite. Déconnecter ensuite les raccords.<br>$sec_txt$,
     $sec_txt$<b>3.</b> Déconnecter les connecteurs électriques et raccords.<br>$sec_txt$),
    ('conseil-5656-S4_REPOSE-20260302', 'S4_REPOSE', '8788fb5190a94263d98f133e8cf861df', 'e54cb92772539a014bcbd060d649533a', 1,
     $sec_txt$<li><strong>Vérifier la pression rail</strong> avec la valise OBD : la pression de rampe doit atteindre et maintenir la valeur constructeur (typiquement 250 à 1 600 bar selon régime). Si la pression est instable ou insuffisante, coupez le moteur en sécurité. Ne touchez pas aux raccords, ne redémarrez pas et ne roulez pas. Faites contrôler le circuit en atelier après mise en sécurité et vérification de l'absence de pression. Confiez au professionnel les essais prescrits après résolution du défaut.</li>$sec_txt$,
     $sec_txt$<li><strong>Vérifier la pression rail</strong> avec la valise OBD : la pression de rampe doit atteindre et maintenir la valeur constructeur (typiquement 250 à 1 600 bar selon régime). Si la pression est instable ou insuffisante, stopper le moteur et vérifier le serrage.</li>
<li><strong>Effacer les codes défaut</strong> mémorisés pendant la dépose et réaliser un essai routier : accélérations franches, pleine charge, pour confirmer la stabilité de pression et l'absence de retour des symptômes (pression de rail instable, perte de puissance, démarrage difficile).</li>$sec_txt$),
    ('conseil-5656-S4_REPOSE-20260302', 'S4_REPOSE', '8788fb5190a94263d98f133e8cf861df', 'e54cb92772539a014bcbd060d649533a', 2,
     $sec_txt$<li><strong>Démarrer le moteur</strong> et maintenir le ralenti 2 minutes. Regarder la soupape à distance, avec une lampe, sans approcher le visage ni les mains : aucune trace d'humidité, de buée ou de projection ne doit apparaître. En cas de fuite suspectée, arrêtez le moteur, éloignez-vous et ne redémarrez pas. N'approchez ni main ni chiffon d'un raccord sous pression, et ne resserrez rien. Faites contrôler le circuit en atelier. Un jet sous pression peut traverser la peau : si vous êtes touché, consultez immédiatement les urgences, même si la plaie paraît petite.</li>$sec_txt$,
     $sec_txt$<li><strong>Démarrer le moteur</strong> et maintenir le ralenti 2 minutes. Inspecter le pourtour de la soupape avec une torche puissante : aucune trace d'humidité, de buée carburant ou de projection ne doit être visible.</li>$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_soupape_de_rampe_commune_d_injection_gestes_r) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '5656' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_soupape_de_rampe_commune_d_injection_gestes_r : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_soupape_de_rampe_commune_d_injection_gestes_r : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_soupape_de_rampe_commune_d_injection_gestes_r LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '5656' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_soupape_de_rampe_commune_d_injection_gestes_r WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_soupape_de_rampe_commune_d_injection_gestes_r : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '5656';
  END LOOP;
END
$sec_soupape_de_rampe_commune_d_injection_gestes_r$;
