-- =============================================================================
-- Migration : Filtre à carburant, page conseils R3, gestes près d'organes chauds, mobiles ou sous pression
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 9, 1 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : gestes dangereux dans le texte en ligne : main ou visage près d'organes chauds, mobiles ou sous pression, contrôle sous la voiture, circuit ouvert sans contrôle de la pression.
-- RETOUR : 20261231_seo_r3_filtre_a_carburant_gestes.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_filtre_a_carburant_gestes$
DECLARE
  v_total constant integer := 1;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_filtre_a_carburant_gestes (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_filtre_a_carburant_gestes (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-9-S6-20260301', 'S6', '9612ff9ca46161209551b9d3a3cac59b', 'e0f075e4f8b162472af33dcfd30bc5a9', 1,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><p>Après le remplacement du filtre à carburant, vérifiez d'abord qu'il n'y a aucune fuite : une fuite de carburant peut provoquer un incendie.</p><ul><li><b>Contrôle d'étanchéité, moteur tournant</b> : démarrez le moteur et inspectez aussitôt les deux raccords du filtre. Aucune goutte ne doit apparaître. En cas de fuite, arrêtez immédiatement le moteur.</li>$sec_txt$,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><p>Après le remplacement du filtre à carburant, vérifiez d'abord qu'il n'y a aucune fuite : une fuite de carburant peut provoquer un incendie.</p><ul><li><b>Raccords rapides, avant de mettre le contact</b> : circuit sécurisé selon la notice, vérifiez que chaque conduite est bien verrouillée. Un raccord mal enclenché peut fuir sous pression.</li><li><b>Contrôle d'étanchéité, moteur tournant</b> : démarrez le moteur et regardez à distance, sans toucher, les deux raccords du filtre. Aucune goutte ne doit apparaître. En cas de fuite, arrêtez immédiatement le moteur.</li>$sec_txt$),
    ('conseil-9-S6-20260301', 'S6', '9612ff9ca46161209551b9d3a3cac59b', 'e0f075e4f8b162472af33dcfd30bc5a9', 2,
     $sec_txt$<li><b>Odeur de carburant</b> : aucune odeur ne doit rester autour du véhicule ni dans l'habitacle. Si une odeur persiste, coupez le moteur et faites inspecter les raccords et les durites.</li><li><b>Raccords rapides</b> : tirez légèrement sur chaque conduite pour vérifier qu'elle est bien verrouillée. Un raccord mal enclenché peut fuir sous pression.</li>$sec_txt$,
     $sec_txt$<li><b>Odeur de carburant</b> : aucune odeur ne doit rester autour du véhicule ni dans l'habitacle. Si une odeur persiste, coupez le moteur et faites inspecter les raccords et les durites.</li>$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_filtre_a_carburant_gestes) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '9' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_filtre_a_carburant_gestes : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_filtre_a_carburant_gestes : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_filtre_a_carburant_gestes LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '9' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_filtre_a_carburant_gestes WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_filtre_a_carburant_gestes : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '9';
  END LOOP;
END
$sec_filtre_a_carburant_gestes$;
