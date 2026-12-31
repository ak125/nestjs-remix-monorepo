-- =============================================================================
-- Migration : Joint d'injecteur, page conseils R3, gestes près d'organes chauds, mobiles ou sous pression
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 3894, 2 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : gestes dangereux dans le texte en ligne : main ou visage près d'organes chauds, mobiles ou sous pression, contrôle sous la voiture, circuit ouvert sans contrôle de la pression.
-- RETOUR : 20261231_seo_r3_joint_d_injecteur_gestes.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_joint_d_injecteur_gestes$
DECLARE
  v_total constant integer := 2;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_joint_d_injecteur_gestes (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_joint_d_injecteur_gestes (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-3894-S4_DEPOSE', 'S4_DEPOSE', 'f2d2751d6a0a65df8e5668a98cd9efdd', 'edd0b80e8dd659643eb34ef392c7abb5', 1,
     $sec_txt$<b>3.</b> Déconnecter les connecteurs électriques et raccords.<br>$sec_txt$,
     $sec_txt$<b>3.</b> Déconnecter les connecteurs électriques. N'ouvrez aucun raccord de carburant avant d'avoir fait vérifier que la pression est retombée, selon la procédure du constructeur. Un jet sous pression peut traverser la peau : si vous êtes touché, consultez immédiatement les urgences, même si la plaie paraît petite. Déconnecter ensuite les raccords.<br>$sec_txt$),
    ('686', 'S4_REPOSE', '541321630d0016bfc9091307eb48e125', '73878986297f5bec670f2c80321bbdec', 1,
     $sec_txt$<li><b>Vérification de la compatibilité du joint neuf</b> — Comparer matériau, diamètre intérieur, diamètre extérieur et épaisseur. Sur moteur diesel, le joint est généralement en <b>cuivre recuit</b> (recuit avant montage en le faisant rougir à la flamme, puis refroidissement à l'air). Sur certains moteurs essence, le joint est en <b>caoutchouc ou en téflon</b> — ne jamais chauffer ces matériaux.</li>$sec_txt$,
     $sec_txt$<li><b>Vérification de la compatibilité du joint neuf</b> — Comparer matériau, diamètre intérieur, diamètre extérieur et épaisseur. Posez un joint neuf conforme à la référence, selon la notice. Ne chauffez pas le joint à la flamme.</li>$sec_txt$),
    ('686', 'S4_REPOSE', '541321630d0016bfc9091307eb48e125', '73878986297f5bec670f2c80321bbdec', 2,
     $sec_txt$<li><b>Lubrification du joint</b> — Enduire légèrement le joint d'une fine couche de <b>graisse haute température</b> (cuivre ou anti-seize) pour faciliter la mise en place et éviter le collage lors du montage. Ne jamais utiliser de graisse ordinaire, qui brûlerait dans la chambre de combustion.</li>$sec_txt$,
     $sec_txt$<li><b>Aucun produit ajouté</b> — N'ajoutez aucun produit non prescrit sur le joint.</li>$sec_txt$),
    ('686', 'S4_REPOSE', '541321630d0016bfc9091307eb48e125', '73878986297f5bec670f2c80321bbdec', 3,
     $sec_txt$<li><b>Rebanchement et test moteur</b> — Rebrancher la batterie. Démarrer le moteur et le laisser tourner au ralenti pendant 2 à 3 minutes. Inspecter visuellement tous les joints pour détecter une odeur de carburant ou une trace de fuite. Un léger filet de fumée blanche à froid est normal (évaporation d'humidité résiduelle).</li>$sec_txt$,
     $sec_txt$<li><b>Rebanchement et test moteur</b> — Rebrancher la batterie. Démarrer le moteur et le laisser tourner au ralenti pendant 2 à 3 minutes. Regarder les joints à distance, avec une lampe, sans approcher le visage ni les mains. En cas de fuite suspectée, arrêtez le moteur, éloignez-vous et ne redémarrez pas. N'approchez ni main ni chiffon d'un raccord sous pression, et ne resserrez rien. Faites contrôler le circuit en atelier. Un léger filet de fumée blanche à froid est normal (évaporation d'humidité résiduelle).</li>$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_joint_d_injecteur_gestes) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '3894' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_joint_d_injecteur_gestes : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_joint_d_injecteur_gestes : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_joint_d_injecteur_gestes LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '3894' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_joint_d_injecteur_gestes WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_joint_d_injecteur_gestes : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '3894';
  END LOOP;
END
$sec_joint_d_injecteur_gestes$;
