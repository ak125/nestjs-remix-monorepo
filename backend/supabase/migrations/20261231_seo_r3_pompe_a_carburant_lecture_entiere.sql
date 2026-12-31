-- =============================================================================
-- Migration : Pompe à carburant, page conseils R3, gestes dangereux trouvés à la lecture entière des pages
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 458, 2 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : voiture non calée, essai sur route avant le contrôle de la pédale, roulement usé, poussière de frein, gaz d'échappement.
-- RETOUR : 20261231_seo_r3_pompe_a_carburant_lecture_entiere.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_pompe_a_carburant_lecture_entiere$
DECLARE
  v_total constant integer := 2;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_pompe_a_carburant_lecture_entiere (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_pompe_a_carburant_lecture_entiere (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-458-S6', 'S6', 'd0129e67d2fe1757c6c4800a028dc16f', '1bee89e15a6d762caf4be05e5e745541', 1,
     $sec_txt$brancher un manomètre sur la rampe d'injection (valeur attendue$sec_txt$,
     $sec_txt$faire mesurer la pression en atelier, avec le matériel et aux points prévus par la notice (valeur attendue$sec_txt$),
    ('conseil-458-S6', 'S6', 'd0129e67d2fe1757c6c4800a028dc16f', '1bee89e15a6d762caf4be05e5e745541', 2,
     $sec_txt$<li><strong>Absence de fuite au niveau du bouchon et des raccords :</strong> après démarrage, inspecter soigneusement le pourtour du bouchon de jauge (bride de fermeture du réservoir), les raccords de durites d'entrée et de sortie ainsi que la durite de retour. L'odeur de carburant à l'intérieur de l'habitacle ou sous le véhicule impose un arrêt immédiat.</li>$sec_txt$,
     $sec_txt$<li><strong>Absence de fuite au niveau du bouchon et des raccords :</strong> avant de démarrer, faites vérifier l'étanchéité et la pression selon la procédure du constructeur. En cas de fuite, d'odeur de carburant ou de doute, ne démarrez pas. Si le moteur tourne, coupez-le en sécurité. Éloignez-vous, ne redémarrez pas et ne roulez pas. Faites contrôler le circuit en atelier avant tout essai.</li>$sec_txt$),
    ('conseil-458-S6', 'S6', 'd0129e67d2fe1757c6c4800a028dc16f', '1bee89e15a6d762caf4be05e5e745541', 3,
     $sec_txt$effectuer plusieurs accélérations franches de 0 à 80 km/h.$sec_txt$,
     $sec_txt$seulement après ce contrôle, sans fuite ni odeur, faire un essai sur route en respectant les limitations de vitesse. Démarrer à l'extérieur, loin des portes et des fenêtres, jamais dans un garage, même porte ouverte : les gaz d'échappement peuvent tuer.$sec_txt$),
    ('conseil-458-S8-1771509154236', 'S8', 'aebb92a7683061edf1651d3c4076d197', '4fd6a60d5132f52f9766d86fd8b70be7', 1,
     $sec_txt$déprimer la rampe d'injection avant toute ouverture (clé contact coupée, actionner le démarreur quelques secondes moteur vide pour purger la pression résiduelle).$sec_txt$,
     $sec_txt$faites mettre le circuit en sécurité et vérifier l'absence de pression selon la procédure du constructeur avant d'ouvrir un raccord.$sec_txt$),
    ('conseil-458-S8-1771509154236', 'S8', 'aebb92a7683061edf1651d3c4076d197', '4fd6a60d5132f52f9766d86fd8b70be7', 2,
     $sec_txt$Ne pas dépressuriser le circuit avant intervention : le carburant$sec_txt$,
     $sec_txt$L'erreur serait d'ouvrir un raccord sans avoir fait vérifier l'absence de pression. Le carburant$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_pompe_a_carburant_lecture_entiere) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '458' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_pompe_a_carburant_lecture_entiere : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_pompe_a_carburant_lecture_entiere : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_pompe_a_carburant_lecture_entiere LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '458' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_pompe_a_carburant_lecture_entiere WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_pompe_a_carburant_lecture_entiere : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '458';
  END LOOP;
END
$sec_pompe_a_carburant_lecture_entiere$;
