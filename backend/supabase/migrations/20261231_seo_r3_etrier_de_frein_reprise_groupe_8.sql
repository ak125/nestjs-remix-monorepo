-- =============================================================================
-- Migration : Étrier de frein, page conseils R3, consignes dangereuses relevées par Codex dans le groupe 8
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 78, 1 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : gaz d'échappement, fuite sous pression, chute au levage, poussière de frein, remise en marche, essai de freins sur route.
-- RETOUR : 20261231_seo_r3_etrier_de_frein_reprise_groupe_8.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_etrier_de_frein_reprise_groupe_8$
DECLARE
  v_total constant integer := 1;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_etrier_de_frein_reprise_groupe_8 (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_etrier_de_frein_reprise_groupe_8 (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('1ba190f8-f197-424f-bbc1-cb9197c17a4f', 'S6', 'b64b6913afef98144a19071870c6356e', '43c3715eee66729f604a267aea7c7ca3', 1,
     $sec_txt$<p>Faites les premiers contrôles à l'arrêt.$sec_txt$,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><p>Faites les premiers contrôles à l'arrêt.$sec_txt$),
    ('1ba190f8-f197-424f-bbc1-cb9197c17a4f', 'S6', 'b64b6913afef98144a19071870c6356e', '43c3715eee66729f604a267aea7c7ca3', 2,
     $sec_txt$<b>Fuites</b> : regardez l'étrier, la vis de purge et le raccord du flexible. Selon Brembo, regardez aussi moteur en marche. S'il y a une trace humide, ne roulez pas.$sec_txt$,
     $sec_txt$<b>Fuites</b> : avant de rouler, faites contrôler en atelier l'étanchéité sous pression et l'absence de perte de pression selon la procédure du constructeur. De votre côté, voiture immobilisée et frein à main serré, appuyez fort sur la pédale. Arrêtez ensuite le moteur, puis regardez depuis le côté l'étrier, la vis de purge et le raccord du flexible, sans vous glisser dessous. S'il y a une trace humide, ne roulez pas.$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_etrier_de_frein_reprise_groupe_8) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '78' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_etrier_de_frein_reprise_groupe_8 : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_etrier_de_frein_reprise_groupe_8 : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_etrier_de_frein_reprise_groupe_8 LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '78' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_etrier_de_frein_reprise_groupe_8 WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_etrier_de_frein_reprise_groupe_8 : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '78';
  END LOOP;
END
$sec_etrier_de_frein_reprise_groupe_8$;
