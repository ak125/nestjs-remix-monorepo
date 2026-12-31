-- =============================================================================
-- Migration : Bouchon de radiateur, page conseils R3, gaz d'échappement
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 548, 3 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : ces parties font tourner le moteur sans mise en garde sur les gaz d'échappement.
-- RETOUR : 20261231_seo_r3_bouchon_de_radiateur_gaz.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_bouchon_de_radiateur_gaz$
DECLARE
  v_total constant integer := 3;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_bouchon_de_radiateur_gaz (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_bouchon_de_radiateur_gaz (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-548-S4_DEPOSE', 'S4_DEPOSE', 'f84565c0a8c8b5a38cfe5482169bf7de', '09fb70a2261645a3e1fd44db894b13b6', 1,
     $sec_txt$<p>Le remplacement du bouchon de radiateur est l'une des opérations les plus simples de l'entretien automobile, mais elle comporte un risque de brûlure grave si elle est effectuée sur un moteur chaud. Respectez impérativement les consignes de sécurité thermique.</p>
$sec_txt$,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><p>Le remplacement du bouchon de radiateur est l'une des opérations les plus simples de l'entretien automobile, mais elle comporte un risque de brûlure grave si elle est effectuée sur un moteur chaud. Respectez impérativement les consignes de sécurité thermique.</p>
$sec_txt$),
    ('conseil-548-S4_REPOSE', 'S4_REPOSE', '3eec176aac9b3d3ef9c5821511c811bf', '3328892646b9e0296d1fc7ec37fe058a', 1,
     $sec_txt$<p>Après vidange ou remplacement du circuit de refroidissement, la repose du bouchon de radiateur est l'étape finale qui conditionne l'étanchéité et la régulation de pression de l'ensemble du circuit. Une repose mal effectuée peut provoquer des fuites ou une surchauffe moteur à la première mise en chauffe.</p>
$sec_txt$,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><p>Après vidange ou remplacement du circuit de refroidissement, la repose du bouchon de radiateur est l'étape finale qui conditionne l'étanchéité et la régulation de pression de l'ensemble du circuit. Une repose mal effectuée peut provoquer des fuites ou une surchauffe moteur à la première mise en chauffe.</p>
$sec_txt$),
    ('conseil-548-S6', 'S6', '79dfcec2c6c84db5776fda8a6fc52d4d', '436a822a913681bd7b3c4a6946009fbd', 1,
     $sec_txt$<p>Après la pose du bouchon de radiateur neuf, les contrôles suivants permettent de confirmer l'étanchéité et la bonne régulation de pression du circuit de refroidissement.</p>
$sec_txt$,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><p>Après la pose du bouchon de radiateur neuf, les contrôles suivants permettent de confirmer l'étanchéité et la bonne régulation de pression du circuit de refroidissement.</p>
$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_bouchon_de_radiateur_gaz) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '548' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_bouchon_de_radiateur_gaz : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_bouchon_de_radiateur_gaz : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_bouchon_de_radiateur_gaz LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '548' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_bouchon_de_radiateur_gaz WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_bouchon_de_radiateur_gaz : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '548';
  END LOOP;
END
$sec_bouchon_de_radiateur_gaz$;
