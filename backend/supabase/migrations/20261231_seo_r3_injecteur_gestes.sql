-- =============================================================================
-- Migration : Injecteur, page conseils R3, gestes près d'organes chauds, mobiles ou sous pression
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 3902, 3 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : gestes dangereux dans le texte en ligne : main ou visage près d'organes chauds, mobiles ou sous pression, contrôle sous la voiture, circuit ouvert sans contrôle de la pression.
-- RETOUR : 20261231_seo_r3_injecteur_gestes.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_injecteur_gestes$
DECLARE
  v_total constant integer := 3;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_injecteur_gestes (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_injecteur_gestes (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-3902-S4_DEPOSE', 'S4_DEPOSE', '811be8a51f0994d4e435b1cfa5eff3d6', '10d64c44d11949ac5fdc82830b0509c7', 1,
     $sec_txt$<b>1.</b> Débrancher la batterie et dépressuriser le circuit de carburant (essence : actionner la pompe fusible retiré, diesel : attendre 10 min).<br>$sec_txt$,
     $sec_txt$<b>1.</b> Débrancher la batterie et dépressuriser le circuit de carburant selon la procédure du constructeur. Faites vérifier que la pression est retombée, selon la procédure du constructeur, avant d'ouvrir un raccord : un temps d'attente seul ne le prouve pas. Un jet sous pression peut traverser la peau : si vous êtes touché, consultez immédiatement les urgences, même si la plaie paraît petite.<br>$sec_txt$),
    ('698', 'S4_REPOSE', 'a064623c21c584a047b78983fb52a119', '9f53a4e462037feea56439d85656ad51', 1,
     $sec_txt$<li>Contrôlez l'absence de fuite de carburant autour du rail et du corps de l'<b>injecteur</b> avec le moteur chaud. Vérifiez également l'absence de fumée noire ou blanche à l'échappement et l'absence de code défaut dans l'ECU via un outil de diagnostic OBD2.</li>$sec_txt$,
     $sec_txt$<li>Regardez à distance, avec une lampe, sans approcher le visage ni les mains, s'il y a une fuite de carburant autour du rail et du corps de l'<b>injecteur</b>. En cas de fuite suspectée, arrêtez le moteur, éloignez-vous et ne redémarrez pas. N'approchez ni main ni chiffon d'un raccord sous pression, et ne resserrez rien. Faites contrôler le circuit en atelier. Un jet sous pression peut traverser la peau : si vous êtes touché, consultez immédiatement les urgences, même si la plaie paraît petite. Vérifiez également l'absence de fumée noire ou blanche à l'échappement et l'absence de code défaut dans l'ECU via un outil de diagnostic OBD2.</li>$sec_txt$),
    ('conseil-3902-S6', 'S6', 'faa815b6e77df8fa783858b69e73f0d2', 'db93abb26c73996e943fffc380a82254', 1,
     $sec_txt$<li><b>Étanchéité :</b> vérifier l'absence de fuite de carburant autour des joints cuivre et des raccords haute pression après 5 minutes de fonctionnement</li>$sec_txt$,
     $sec_txt$<li><b>Étanchéité :</b> après 5 minutes de fonctionnement, regarder à distance, avec une lampe, sans approcher le visage ni les mains, les joints cuivre et les raccords haute pression. En cas de fuite suspectée, arrêtez le moteur, éloignez-vous et ne redémarrez pas. N'approchez ni main ni chiffon d'un raccord sous pression, et ne resserrez rien. Faites contrôler le circuit en atelier.</li>$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_injecteur_gestes) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '3902' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_injecteur_gestes : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_injecteur_gestes : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_injecteur_gestes LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '3902' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_injecteur_gestes WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_injecteur_gestes : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '3902';
  END LOOP;
END
$sec_injecteur_gestes$;
