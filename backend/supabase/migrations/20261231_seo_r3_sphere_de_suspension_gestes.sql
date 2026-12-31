-- =============================================================================
-- Migration : Sphère de suspension, page conseils R3, gestes près d'organes chauds, mobiles ou sous pression
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 1718, 2 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : gestes dangereux dans le texte en ligne : main ou visage près d'organes chauds, mobiles ou sous pression, contrôle sous la voiture, circuit ouvert sans contrôle de la pression.
-- RETOUR : 20261231_seo_r3_sphere_de_suspension_gestes.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_sphere_de_suspension_gestes$
DECLARE
  v_total constant integer := 2;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_sphere_de_suspension_gestes (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_sphere_de_suspension_gestes (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-1718-S4_DEPOSE', 'S4_DEPOSE', 'f2d2751d6a0a65df8e5668a98cd9efdd', 'd4b28e595f95e7ab0e46d2a4dca3878e', 1,
     $sec_txt$<b>2.</b> Localiser la pièce selon la documentation constructeur.<br>$sec_txt$,
     $sec_txt$<b>2.</b> Localiser la pièce selon la documentation constructeur. Faites sécuriser la voiture sur des appuis indépendants de la suspension avant dépressurisation.<br>$sec_txt$),
    ('conseil-1718-S4_DEPOSE', 'S4_DEPOSE', 'f2d2751d6a0a65df8e5668a98cd9efdd', 'd4b28e595f95e7ab0e46d2a4dca3878e', 2,
     $sec_txt$<b>3.</b> Déconnecter les connecteurs électriques et raccords.<br>$sec_txt$,
     $sec_txt$<b>3.</b> Déconnecter les connecteurs électriques. Le circuit de suspension est sous forte pression : faites vérifier que la pression est retombée, selon la procédure du constructeur, avant d'ouvrir un raccord : un temps d'attente seul ne le prouve pas. Un jet sous pression peut traverser la peau : si vous êtes touché, consultez immédiatement les urgences, même si la plaie paraît petite. Déconnecter ensuite les raccords.<br>$sec_txt$),
    ('630', 'S4_REPOSE', '493d962ddd30e27570bac559ded0f7f1', 'de1d1153024027a9b0ed0ed6c8c94cb1', 1,
     $sec_txt$  <li>Lubrifiez légèrement le filetage de la sphère avec du fluide LHM propre — n'utilisez jamais de graisse grasse classique qui contaminerait le circuit hydraulique.</li>$sec_txt$,
     $sec_txt$  <li>N'utilisez que le fluide prescrit pour ce montage. Ne graissez pas le filetage avec un autre produit.</li>$sec_txt$),
    ('630', 'S4_REPOSE', '493d962ddd30e27570bac559ded0f7f1', 'de1d1153024027a9b0ed0ed6c8c94cb1', 2,
     $sec_txt$  <li>Resserrez la vis de détente du conjoncteur/disjoncteur pour remettre le circuit en pression progressive : n'ouvrez jamais brutalement cette vis car le circuit monte à 130-150 bars.</li>$sec_txt$,
     $sec_txt$  <li>Faites rétablir la pression en atelier selon la notice, zone de débattement libre.</li>$sec_txt$),
    ('630', 'S4_REPOSE', '493d962ddd30e27570bac559ded0f7f1', 'de1d1153024027a9b0ed0ed6c8c94cb1', 3,
     $sec_txt$  <li>Démarrez le moteur et laissez le système hydraulique monter en pression pendant 2 à 3 minutes : le véhicule doit progressivement remonter à la hauteur normale sans à-coups.</li>$sec_txt$,
     $sec_txt$  <li>Une fois la pression rétablie en atelier, le véhicule doit remonter progressivement à la hauteur normale, sans à-coups.</li>$sec_txt$),
    ('630', 'S4_REPOSE', '493d962ddd30e27570bac559ded0f7f1', 'de1d1153024027a9b0ed0ed6c8c94cb1', 4,
     $sec_txt$  <li>Vérifiez le niveau du fluide hydraulique (<b>LHM ou LDS</b> selon le millésime du véhicule) dans le réservoir et complétez si nécessaire — ne jamais mélanger les deux fluides.</li>$sec_txt$,
     $sec_txt$  <li>Faites contrôler le niveau du fluide hydraulique. N'utilisez que le fluide prescrit pour le véhicule, et ne mélangez jamais LHM et LDS.</li>$sec_txt$),
    ('630', 'S4_REPOSE', '493d962ddd30e27570bac559ded0f7f1', 'de1d1153024027a9b0ed0ed6c8c94cb1', 5,
     $sec_txt$  <li>Vérifiez l'absence de fuite au raccord de la sphère après le premier cycle de chauffe du circuit hydraulique, en inspectant visuellement autour du joint d'étanchéité.</li>$sec_txt$,
     $sec_txt$  <li>Regardez à distance, avec une lampe, sans approcher le visage ni les mains, s'il y a une fuite au raccord de la sphère, sans jamais vous glisser sous la voiture. En cas de fuite suspectée, arrêtez le moteur, éloignez-vous et ne redémarrez pas. N'approchez ni main ni chiffon d'un raccord sous pression, et ne resserrez rien. Faites contrôler le circuit en atelier. Un jet sous pression peut traverser la peau : si vous êtes touché, consultez immédiatement les urgences, même si la plaie paraît petite.</li>$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_sphere_de_suspension_gestes) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '1718' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_sphere_de_suspension_gestes : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_sphere_de_suspension_gestes : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_sphere_de_suspension_gestes LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '1718' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_sphere_de_suspension_gestes WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_sphere_de_suspension_gestes : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '1718';
  END LOOP;
END
$sec_sphere_de_suspension_gestes$;
