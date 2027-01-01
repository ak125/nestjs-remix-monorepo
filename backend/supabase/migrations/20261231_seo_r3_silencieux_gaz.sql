-- =============================================================================
-- Migration : Silencieux, page conseils R3, gaz d'échappement
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 26, 2 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : ces parties font tourner le moteur sans mise en garde sur les gaz d'échappement.
-- RETOUR : 20261231_seo_r3_silencieux_gaz.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_silencieux_gaz$
DECLARE
  v_total constant integer := 2;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_silencieux_gaz (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_silencieux_gaz (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-26-S4_REPOSE', 'S4_REPOSE', 'd633e73de404cf0c8f3bb5fe56f4ab1f', '1d9b03b571a1edd6e8f12dfea89945ea', 1,
     $sec_txt$<p>Après avoir positionné le silencieux neuf sous le véhicule, le remontage doit garantir l'étanchéité des raccords et la bonne tenue des supports caoutchouc. Les gaz d'échappement chauds mettront en évidence immédiatement toute fuite de joint non détectée lors de la repose.</p>
$sec_txt$,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><p>Après avoir positionné le silencieux neuf sous le véhicule, le remontage doit garantir l'étanchéité des raccords et la bonne tenue des supports caoutchouc. Les gaz d'échappement chauds mettront en évidence immédiatement toute fuite de joint non détectée lors de la repose.</p>
$sec_txt$),
    ('conseil-26-S6', 'S6', '20c1f3c7b3215ec76a1d71ec7dca4eb8', 'a83e00b307af72caced0b79eb43f016a', 1,
     $sec_txt$<p>Après l'installation du nouveau silencieux, plusieurs contrôles doivent être effectués à froid puis après remise en chauffe du moteur pour valider l'étanchéité et la bonne tenue mécanique de la ligne :</p>
$sec_txt$,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><p>Après l'installation du nouveau silencieux, plusieurs contrôles doivent être effectués à froid puis après remise en chauffe du moteur pour valider l'étanchéité et la bonne tenue mécanique de la ligne :</p>
$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_silencieux_gaz) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '26' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_silencieux_gaz : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_silencieux_gaz : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_silencieux_gaz LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '26' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_silencieux_gaz WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_silencieux_gaz : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '26';
  END LOOP;
END
$sec_silencieux_gaz$;
