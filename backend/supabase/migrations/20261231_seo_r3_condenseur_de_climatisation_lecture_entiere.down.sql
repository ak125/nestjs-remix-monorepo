-- =============================================================================
-- Retour de 20261231_seo_r3_condenseur_de_climatisation_lecture_entiere.sql
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 448, 3 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- Remet l'ancien texte, consigne dangereuse comprise. À lancer à la main seulement.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_condenseur_de_climatisation_lecture_entiere_r$
DECLARE
  v_total constant integer := 3;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_condenseur_de_climatisation_lecture_entiere_r (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_condenseur_de_climatisation_lecture_entiere_r (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('339', 'S4_REPOSE', 'b4456ef72e83ae81d6e74bbd8faa22d0', '7823c4fc7a7917addb448119d96203bf', 1,
     $sec_txt$- Remontez le pare-choc avant.<br>$sec_txt$,
     $sec_txt$- Remontez le pare-choc avant.<br>- Vérifiez s'il n'y a pas de fuite du gaz réfrigérant.<br>$sec_txt$),
    ('339', 'S4_REPOSE', 'b4456ef72e83ae81d6e74bbd8faa22d0', '7823c4fc7a7917addb448119d96203bf', 2,
     $sec_txt$- Serrez les vis$sec_txt$,
     $sec_txt$- Remontez les canalisations du <b>condenseur de climatisation</b>.<br>- Serrez les vis$sec_txt$),
    ('339', 'S4_REPOSE', 'b4456ef72e83ae81d6e74bbd8faa22d0', '7823c4fc7a7917addb448119d96203bf', 3,
     $sec_txt$- Confiez toute intervention sur le circuit de fluide, y compris les joints, les raccordements et le contrôle final d'étanchéité, à un professionnel habilité et équipé.<br>$sec_txt$,
     $sec_txt$- Remplacez et graissez les joints toriques.<br>$sec_txt$),
    ('339', 'S4_REPOSE', 'b4456ef72e83ae81d6e74bbd8faa22d0', '7823c4fc7a7917addb448119d96203bf', 4,
     $sec_txt$- Faites mettre le circuit sous vide, le remplir et contrôler les fuites par un professionnel habilité et équipé. Ne le remplissez pas vous-même.<br>$sec_txt$,
     $sec_txt$- Remplissez le <b>circuit de climatisation</b>.<br>$sec_txt$),
    ('338', 'S4_DEPOSE', '103934fa55be1dc168c9d969d161857d', 'c4588aaa63ff01fb361228b274e51891', 1,
     $sec_txt$<b>5.</b> Faire retirer par ce professionnel la bouteille$sec_txt$,
     $sec_txt$<b>5.</b> Retirer la bouteille$sec_txt$),
    ('338', 'S4_DEPOSE', '103934fa55be1dc168c9d969d161857d', 'c4588aaa63ff01fb361228b274e51891', 2,
     $sec_txt$<b>3.</b> Faire débrancher par ce professionnel les raccords du condenseur, puis faire obturer aussitôt les canalisations pour éviter l'entrée d'humidité.$sec_txt$,
     $sec_txt$<b>3.</b> Débrancher les raccords du circuit de réfrigérant sur le condenseur — obturer immédiatement les canalisations pour éviter l'entrée d'humidité.$sec_txt$),
    ('338', 'S4_DEPOSE', '103934fa55be1dc168c9d969d161857d', 'c4588aaa63ff01fb361228b274e51891', 3,
     $sec_txt$<b>1.</b> Faire récupérer le réfrigérant par un professionnel habilité et équipé, avec une station homologuée. N'ouvrez pas le circuit vous-même : le fluide est sous pression et peut geler la peau et les yeux. Ne jamais le relâcher dans l'air.$sec_txt$,
     $sec_txt$<b>1.</b> Récupérer le réfrigérant du circuit de climatisation avec une station de recharge homologuée — ne jamais ventiler dans l'atmosphère.$sec_txt$),
    ('conseil-448-S6-20260301', 'S6', '8b0e5f3949792c6d4e0c39f9b67cfa9c', 'ec0f96e75c8bad3619414f1783483002', 1,
     $sec_txt$vérifier que le moto-ventilateur démarre automatiquement. Gardez les mains, les cheveux et les vêtements loin du ventilateur et des courroies.$sec_txt$,
     $sec_txt$vérifier que le moto-ventilateur démarre automatiquement.$sec_txt$),
    ('conseil-448-S6-20260301', 'S6', '8b0e5f3949792c6d4e0c39f9b67cfa9c', 'ec0f96e75c8bad3619414f1783483002', 2,
     $sec_txt$<li><strong>Tester le ventilateur$sec_txt$,
     $sec_txt$<li><strong>Contrôler la pression haute après 10 minutes de fonctionnement</strong> : à 20-25 °C ambiants, la pression côté haute pression doit se stabiliser entre 14 et 20 bar. Une pression dépassant 22 bar en continu signale un condenseur sous-dimensionné, mal positionné ou un flux d'air insuffisant.</li>
<li><strong>Tester le ventilateur$sec_txt$),
    ('conseil-448-S6-20260301', 'S6', '8b0e5f3949792c6d4e0c39f9b67cfa9c', 'ec0f96e75c8bad3619414f1783483002', 3,
     $sec_txt$<li><strong>Étanchéité et pressions</strong> : confiez le contrôle de l'étanchéité et des pressions à un professionnel habilité. Ne raccordez pas de manomètre et n'ouvrez pas le circuit vous-même.</li>$sec_txt$,
     $sec_txt$<li><strong>Vérifier l'étanchéité de tous les raccords</strong> : après recharge du circuit, utiliser un détecteur de fuite électronique ou un traceur fluorescent UV. Inspecter les deux raccords du condenseur (entrée gaz chaud côté compresseur, sortie liquide côté détendeur) ainsi que les zones de soudure du condenseur neuf.</li>$sec_txt$),
    ('conseil-448-S6-20260301', 'S6', '8b0e5f3949792c6d4e0c39f9b67cfa9c', 'ec0f96e75c8bad3619414f1783483002', 4,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><p>Le condenseur de climatisation dissipe$sec_txt$,
     $sec_txt$<p>Le condenseur de climatisation dissipe$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_condenseur_de_climatisation_lecture_entiere_r) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '448' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_condenseur_de_climatisation_lecture_entiere_r : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_condenseur_de_climatisation_lecture_entiere_r : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_condenseur_de_climatisation_lecture_entiere_r LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '448' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_condenseur_de_climatisation_lecture_entiere_r WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_condenseur_de_climatisation_lecture_entiere_r : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '448';
  END LOOP;
END
$sec_condenseur_de_climatisation_lecture_entiere_r$;
