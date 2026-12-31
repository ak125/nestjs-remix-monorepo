-- =============================================================================
-- Migration : Faisceau d'allumage, page conseils R3, gaz d'échappement
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 685, 2 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : ces parties font tourner le moteur sans mise en garde sur les gaz d'échappement.
-- RETOUR : 20261231_seo_r3_faisceau_d_allumage_gaz.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_faisceau_d_allumage_gaz$
DECLARE
  v_total constant integer := 2;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_faisceau_d_allumage_gaz (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_faisceau_d_allumage_gaz (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('453', 'S2', '62858558392b0ad81d6469509e28f426', '1d6cf99ff1f2d6f6e5562b391ca9ccd6', 1,
     $sec_txt$<p>Le faisceau d'allumage (aussi appelé câbles de bougies ou fils haute tension) transmet l'impulsion haute tension de la bobine d'allumage jusqu'à chaque bougie, permettant l'étincelle dans le cylindre. L'isolation extérieure se dégrade avec le temps sous l'effet de la chaleur, des vibrations et de l'humidité. Un câble qui perd son isolation provoque des fuites de courant électrique, particulièrement visibles par temps humide. La durée de vie recommandée est généralement inférieure à 80 000 km, à vérifier selon le constructeur.</p>
$sec_txt$,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><p>Le faisceau d'allumage (aussi appelé câbles de bougies ou fils haute tension) transmet l'impulsion haute tension de la bobine d'allumage jusqu'à chaque bougie, permettant l'étincelle dans le cylindre. L'isolation extérieure se dégrade avec le temps sous l'effet de la chaleur, des vibrations et de l'humidité. Un câble qui perd son isolation provoque des fuites de courant électrique, particulièrement visibles par temps humide. La durée de vie recommandée est généralement inférieure à 80 000 km, à vérifier selon le constructeur.</p>
$sec_txt$),
    ('conseil-685-S6-20260301', 'S6', 'd7e0a20a6ed087ff5fd82a2062e1173c', '6dceb36860bd52a8bfb24a8e266a2506', 1,
     $sec_txt$<p>Après la pose du nouveau faisceau d'allumage, procédez à ces vérifications dans l'ordre pour confirmer que chaque câble délivre correctement la haute tension à son cylindre.</p><ul><li><b>Connexions bougies — déclic obligatoire</b> — Enfichez chaque embout de câble à fond sur la bougie correspondante jusqu'au déclic de verrouillage. Un connecteur mal serti est la première cause de raté moteur après ce remplacement.</li>$sec_txt$,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><p>Après la pose du nouveau faisceau d'allumage, procédez à ces vérifications dans l'ordre pour confirmer que chaque câble délivre correctement la haute tension à son cylindre.</p><ul><li><b>Connexions bougies — déclic obligatoire</b> — Enfichez chaque embout de câble à fond sur la bougie correspondante jusqu'au déclic de verrouillage. Un connecteur mal serti est la première cause de raté moteur après ce remplacement.</li>$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_faisceau_d_allumage_gaz) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '685' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_faisceau_d_allumage_gaz : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_faisceau_d_allumage_gaz : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_faisceau_d_allumage_gaz LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '685' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_faisceau_d_allumage_gaz WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_faisceau_d_allumage_gaz : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '685';
  END LOOP;
END
$sec_faisceau_d_allumage_gaz$;
