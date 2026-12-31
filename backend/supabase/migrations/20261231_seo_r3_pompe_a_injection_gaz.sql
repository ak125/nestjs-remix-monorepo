-- =============================================================================
-- Migration : Pompe à injection, page conseils R3, gaz d'échappement
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 3904, 3 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : ces parties font tourner le moteur sans mise en garde sur les gaz d'échappement.
-- RETOUR : 20261231_seo_r3_pompe_a_injection_gaz.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_pompe_a_injection_gaz$
DECLARE
  v_total constant integer := 3;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_pompe_a_injection_gaz (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_pompe_a_injection_gaz (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-3904-S4_DEPOSE', 'S4_DEPOSE', '74d378c95097e23ce056a817e56e3f4f', '2da8888e3fcfccf45afeeaa72ae84e53', 1,
     $sec_txt$<p>Le remplacement d'une pompe à injection est une opération délicate sur circuit carburant haute pression. Elle nécessite rigueur et propreté absolue. Prévoir 2 à 4 heures selon le moteur. Outils nécessaires : clés plates et douilles, bac de récupération de carburant, outil de diagnostic OBD, pompe d'amorçage manuelle si disponible.</p>
$sec_txt$,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><p>Le remplacement d'une pompe à injection est une opération délicate sur circuit carburant haute pression. Elle nécessite rigueur et propreté absolue. Prévoir 2 à 4 heures selon le moteur. Outils nécessaires : clés plates et douilles, bac de récupération de carburant, outil de diagnostic OBD, pompe d'amorçage manuelle si disponible.</p>
$sec_txt$),
    ('705', 'S4_REPOSE', '6b2c5b26c38abfe58835f18f704ab001', '23c4b44042cde1991ff673a2781f3335', 1,
     $sec_txt$<p>Le remontage d'une pompe à injection est une opération de précision qui requiert un calage rigoureux de la roue dentée sur l'arbre de pompe, puis un contrôle de la courroie de distribution. Un défaut de calage de quelques dents suffit à provoquer un démarrage difficile, une fumée noire et une consommation excessive. Respecter les couples de serrage constructeur sans exception.</p>
$sec_txt$,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><p>Le remontage d'une pompe à injection est une opération de précision qui requiert un calage rigoureux de la roue dentée sur l'arbre de pompe, puis un contrôle de la courroie de distribution. Un défaut de calage de quelques dents suffit à provoquer un démarrage difficile, une fumée noire et une consommation excessive. Respecter les couples de serrage constructeur sans exception.</p>
$sec_txt$),
    ('conseil-3904-S6', 'S6', '85cd089a23af2b408e07faab2f6e2c0f', 'bb5ef9886c1fd23c295881e8b2f346c0', 1,
     $sec_txt$<h4>Contrôles statiques</h4>
$sec_txt$,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><h4>Contrôles statiques</h4>
$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_pompe_a_injection_gaz) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '3904' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_pompe_a_injection_gaz : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_pompe_a_injection_gaz : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_pompe_a_injection_gaz LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '3904' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_pompe_a_injection_gaz WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_pompe_a_injection_gaz : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '3904';
  END LOOP;
END
$sec_pompe_a_injection_gaz$;
