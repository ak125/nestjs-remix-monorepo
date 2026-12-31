-- =============================================================================
-- Migration : Maître-cylindre de frein, page conseils R3, circuit de freinage sous pression, pièces en mouvement
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 258, 1 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- M1, M2 et M3 de l'avis de Codex sur l'audit du freinage (31 décembre 2026).
-- RETOUR : 20261231_seo_r3_maitre_cylindre_de_frein_securite_pression_35.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_maitre_cylindre_de_frein_securite_pression_35$
DECLARE
  v_total constant integer := 1;
  v_avant integer;
  v_apres integer;
  v_texte text;
  v_ecrit text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_maitre_cylindre_de_frein_securite_pression_35 (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_maitre_cylindre_de_frein_securite_pression_35 (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('185', 'S4_DEPOSE', '6fa36f252e952807664241c5d6190719', '918f789ea1e5a04f78c26fddcb2e0408', 1,
     $sec_txt$<p><b>À réunir :</b>$sec_txt$,
     $sec_txt$<p><b>Circuit sous pression :</b> sur certaines voitures, le circuit de freinage peut garder de la pression ou se remettre en pression tout seul. Le liquide peut jaillir et des pièces du frein peuvent pincer les mains. Débrancher la batterie ne prouve pas que la pression est tombée. Si votre voiture a ce type de freinage, ou si vous ne le savez pas, ne suivez pas ces étapes : confiez tout le travail à un professionnel formé. Avant toute ouverture du circuit, faites mettre le système de freinage en sécurité et hors pression par un professionnel selon la procédure du constructeur.</p>
<p><b>À réunir :</b>$sec_txt$),
    ('185', 'S4_DEPOSE', '6fa36f252e952807664241c5d6190719', '918f789ea1e5a04f78c26fddcb2e0408', 2,
     $sec_txt$Notez la place de chaque conduite de frein, puis$sec_txt$,
     $sec_txt$N'ouvrez aucun raccord tant que le système de freinage n'a pas été mis en sécurité et hors pression par un professionnel. Notez la place de chaque conduite de frein, puis$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_maitre_cylindre_de_frein_securite_pression_35) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '258' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_maitre_cylindre_de_frein_securite_pression_35 : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_maitre_cylindre_de_frein_securite_pression_35 : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_maitre_cylindre_de_frein_securite_pression_35 LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '258' AND c.sgc_section_type::text = r.section AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_maitre_cylindre_de_frein_securite_pression_35 WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_maitre_cylindre_de_frein_securite_pression_35 : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte
      WHERE sgc_id::text = r.id AND sgc_pg_id::text = '258' AND sgc_section_type::text = r.section AND md5(sgc_content) = r.md5_avant
      RETURNING md5(sgc_content) INTO STRICT v_ecrit;
    IF v_ecrit IS DISTINCT FROM r.md5_apres THEN
      RAISE EXCEPTION 'sec_maitre_cylindre_de_frein_securite_pression_35 : texte relu après écriture différent du texte prévu pour la ligne % ; rien n''est écrit', r.id;
    END IF;
  END LOOP;
END
$sec_maitre_cylindre_de_frein_securite_pression_35$;
