-- =============================================================================
-- Migration : Régulateur de pression carburant, page conseils R3, gaz d'échappement
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 168, 3 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : ces parties font tourner le moteur sans mise en garde sur les gaz d'échappement.
-- RETOUR : 20261231_seo_r3_regulateur_de_pression_carburant_gaz.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_regulateur_de_pression_carburant_gaz$
DECLARE
  v_total constant integer := 3;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_regulateur_de_pression_carburant_gaz (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_regulateur_de_pression_carburant_gaz (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-168-S4_DEPOSE', 'S4_DEPOSE', '5ffcf51c8290be382b71a4ad84c2442b', 'a883189a412a1bc136861758a7b591ba', 1,
     $sec_txt$<p>Le remplacement du régulateur de pression carburant est une intervention réalisable par un mécanicien amateur expérimenté, mais qui requiert des précautions strictes liées à la manipulation de carburant sous pression. Prévoir 30 à 60 minutes selon l'accessibilité de la rampe d'injection.</p>
$sec_txt$,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><p>Le remplacement du régulateur de pression carburant est une intervention réalisable par un mécanicien amateur expérimenté, mais qui requiert des précautions strictes liées à la manipulation de carburant sous pression. Prévoir 30 à 60 minutes selon l'accessibilité de la rampe d'injection.</p>
$sec_txt$),
    ('conseil-168-S4_REPOSE', 'S4_REPOSE', '9939568f96910d23f05f8b58f8c3077c', '49c8786b0cf6da1f9c391cbd107987f9', 1,
     $sec_txt$<h3>Repose du régulateur de pression carburant</h3>
$sec_txt$,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><h3>Repose du régulateur de pression carburant</h3>
$sec_txt$),
    ('conseil-168-S6', 'S6', '6da4a03db5028fb54460ea3c66969f0f', 'eab5c8f6f864796b33c2bd0abf08a572', 1,
     $sec_txt$<p>La validation d'un remplacement de régulateur de pression carburant passe par des contrôles de pression, d'étanchéité et de comportement moteur qui confirment que le circuit d'injection retrouve ses paramètres nominaux.</p>
$sec_txt$,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><p>La validation d'un remplacement de régulateur de pression carburant passe par des contrôles de pression, d'étanchéité et de comportement moteur qui confirment que le circuit d'injection retrouve ses paramètres nominaux.</p>
$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_regulateur_de_pression_carburant_gaz) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '168' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_regulateur_de_pression_carburant_gaz : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_regulateur_de_pression_carburant_gaz : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_regulateur_de_pression_carburant_gaz LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '168' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_regulateur_de_pression_carburant_gaz WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_regulateur_de_pression_carburant_gaz : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '168';
  END LOOP;
END
$sec_regulateur_de_pression_carburant_gaz$;
