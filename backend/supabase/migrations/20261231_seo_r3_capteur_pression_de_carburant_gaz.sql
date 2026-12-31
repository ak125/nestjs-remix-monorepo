-- =============================================================================
-- Migration : Capteur pression de carburant, page conseils R3, gaz d'échappement
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 817, 3 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : ces parties font tourner le moteur sans mise en garde sur les gaz d'échappement.
-- RETOUR : 20261231_seo_r3_capteur_pression_de_carburant_gaz.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_capteur_pression_de_carburant_gaz$
DECLARE
  v_total constant integer := 3;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_capteur_pression_de_carburant_gaz (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_capteur_pression_de_carburant_gaz (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-817-S4_DEPOSE', 'S4_DEPOSE', '5809286cd46907d4f47e95a2e889697f', 'e036e8add24fd849c07a26236768c8cc', 1,
     $sec_txt$<p>Le remplacement du capteur de pression de carburant requiert une précaution majeure : le circuit d'injection est sous <strong>très haute pression (jusqu'à 2 000 bars sur les Common Rail diesel)</strong>. Une dépressurisation impérative du système avant toute intervention est nécessaire. Cette opération est accessible à un mécanicien expérimenté mais déconseillée aux novices sur les moteurs haute pression diesel.</p>
$sec_txt$,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><p>Le remplacement du capteur de pression de carburant requiert une précaution majeure : le circuit d'injection est sous <strong>très haute pression (jusqu'à 2 000 bars sur les Common Rail diesel)</strong>. Une dépressurisation impérative du système avant toute intervention est nécessaire. Cette opération est accessible à un mécanicien expérimenté mais déconseillée aux novices sur les moteurs haute pression diesel.</p>
$sec_txt$),
    ('conseil-817-S4_REPOSE', 'S4_REPOSE', '158913dec5131d0be7bfb341241018a1', 'd475934931a0f8fc6dbfa90a58d1fe44', 1,
     $sec_txt$<p>Le remontage du capteur de pression de carburant est aussi exigeant que sa dépose. Le respect du couple de serrage et l'étanchéité du joint neuf sont les deux points critiques qui conditionnent la fiabilité du montage sur une rampe Common Rail pouvant atteindre 2 000 bars.</p>
$sec_txt$,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><p>Le remontage du capteur de pression de carburant est aussi exigeant que sa dépose. Le respect du couple de serrage et l'étanchéité du joint neuf sont les deux points critiques qui conditionnent la fiabilité du montage sur une rampe Common Rail pouvant atteindre 2 000 bars.</p>
$sec_txt$),
    ('conseil-817-S6', 'S6', 'ad913c37c04d272127fe0b1bc870d9fc', '442b223183639ec2b475eb0cecbeefb0', 1,
     $sec_txt$<p>Après le montage du nouveau capteur de pression de carburant, les vérifications sont critiques en raison des pressions en jeu. Une fuite de carburant non détectée immédiatement représente un risque sérieux.</p>
$sec_txt$,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><p>Après le montage du nouveau capteur de pression de carburant, les vérifications sont critiques en raison des pressions en jeu. Une fuite de carburant non détectée immédiatement représente un risque sérieux.</p>
$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_capteur_pression_de_carburant_gaz) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '817' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_capteur_pression_de_carburant_gaz : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_capteur_pression_de_carburant_gaz : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_capteur_pression_de_carburant_gaz LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '817' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_capteur_pression_de_carburant_gaz WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_capteur_pression_de_carburant_gaz : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '817';
  END LOOP;
END
$sec_capteur_pression_de_carburant_gaz$;
