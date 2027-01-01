-- =============================================================================
-- Migration : Démarreur, page conseils R3, nombre de dents du pignon
-- Date      : 2027-01-01
-- Scope     : public.__seo_gamme_conseil, gamme 2, 2 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- Les deux textes en ligne sont trop stricts sur le nombre de dents. Phrases de Codex, groupe-40-v4, VERDICT-CODEX.md.
-- RETOUR : 20270101_seo_r3_demarreur_denture.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_demarreur_denture$
DECLARE
  v_total constant integer := 2;
  v_avant integer;
  v_apres integer;
  v_texte text;
  v_ecrit text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_demarreur_denture (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_demarreur_denture (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('9', 'S3', '47fbd3ba1f397b9774e9a061b910a41d', '3a322199cc731ed9348debceebf958bf', 1,
     $sec_txt$<li><strong>Marque et modèle du véhicule</strong> — la référence constructeur garantit la puissance, le nombre de dents du pignon et le type de solénoïde</li>$sec_txt$,
     $sec_txt$<li><strong>Marque et modèle du véhicule</strong>. Utilisez la référence constructeur pour rechercher le démarreur prévu pour votre véhicule et sa motorisation. Vérifiez la puissance, le type de solénoïde et les caractéristiques du pignon dans le catalogue de l'équipementier. Un démarreur complet de remplacement peut avoir un nombre de dents différent si l'équipementier le prévoit pour ce véhicule.</li>$sec_txt$),
    ('11', 'S4_REPOSE', 'e7b436b709ff465588bc27e2318e1dba', '407a5c667859c39084a30124dc0a1ba3', 1,
     $sec_txt$<b>Comparer le démarreur neuf avec l'ancien</b> : points de fixation, nombre de dents, forme et branchements. S'il diffère, ne pas le monter.$sec_txt$,
     $sec_txt$<b>Comparer le démarreur neuf avec l'ancien</b> et vérifier les fixations, l'encombrement, les branchements, le sens de rotation et le nombre de dents du pignon. Si le nombre de dents diffère, ne monter le démarreur complet que si le catalogue du constructeur ou de l'équipementier confirme cette référence pour le véhicule et sa motorisation. En cas de doute ou d'incompatibilité, ne pas le monter.$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_demarreur_denture) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '2' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_demarreur_denture : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_demarreur_denture : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_demarreur_denture LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '2' AND c.sgc_section_type::text = r.section AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_demarreur_denture WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_demarreur_denture : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte
      WHERE sgc_id::text = r.id AND sgc_pg_id::text = '2' AND sgc_section_type::text = r.section AND md5(sgc_content) = r.md5_avant
      RETURNING md5(sgc_content) INTO STRICT v_ecrit;
    IF v_ecrit IS DISTINCT FROM r.md5_apres THEN
      RAISE EXCEPTION 'sec_demarreur_denture : texte relu après écriture différent du texte prévu pour la ligne % ; rien n''est écrit', r.id;
    END IF;
  END LOOP;
END
$sec_demarreur_denture$;
