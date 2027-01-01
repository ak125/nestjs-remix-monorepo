-- =============================================================================
-- Migration : Détendeur de climatisation, page conseils R3, gestes dangereux trouvés à la lecture entière des pages
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 183, 4 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : voiture non calée, essai sur route avant le contrôle de la pédale, roulement usé, poussière de frein, gaz d'échappement.
-- RETOUR : 20261231_seo_r3_detendeur_de_climatisation_lecture_entiere.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_detendeur_de_climatisation_lecture_entiere$
DECLARE
  v_total constant integer := 4;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_detendeur_de_climatisation_lecture_entiere (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_detendeur_de_climatisation_lecture_entiere (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('143', 'S4_DEPOSE', '2f3ffe2e8d083894bc434244a1e43547', '4b7f3e1cf84c5f5474f3efb78277abd9', 1,
     $sec_txt$pour le remplacement de l'évaporateur de climatisation il doit être fait par un professionnel si non il faut se référé à la revue technique de vote voiture.<br>$sec_txt$,
     $sec_txt$Confiez à un professionnel habilité la récupération du fluide, l'ouverture du circuit, la dépose et la repose du détendeur, les raccordements, les contrôles et la recharge. Ne débranchez pas vous-même les canalisations de climatisation. Les étapes suivantes décrivent son travail.<br>$sec_txt$),
    ('143', 'S4_DEPOSE', '2f3ffe2e8d083894bc434244a1e43547', '4b7f3e1cf84c5f5474f3efb78277abd9', 2,
     $sec_txt$- Vidangez le liquide de climatisation.<br>$sec_txt$,
     $sec_txt$- Le professionnel habilité récupère le fluide avant tout démontage. Ce fluide est sous pression et peut geler la peau et les yeux.<br>$sec_txt$),
    ('conseil-183-S6-20260301', 'S6', 'ef24ca31d93d70b85b770cbbbacd7804', 'ee490b179296746f957af823d097609d', 1,
     $sec_txt$Les contrôles suivants valident le bon fonctionnement de la détente dans les conditions réelles de conduite.$sec_txt$,
     $sec_txt$Les contrôles suivants valident le bon fonctionnement de la détente. Confiez la mise sous vide, la recharge, la recherche de fuite et la mesure des pressions à un professionnel habilité. Le fluide de climatisation est sous pression et peut geler la peau et les yeux : ne l'ouvrez jamais vous-même.$sec_txt$),
    ('conseil-183-S6-20260301', 'S6', 'ef24ca31d93d70b85b770cbbbacd7804', 'ee490b179296746f957af823d097609d', 2,
     $sec_txt$<p>Le détendeur régule$sec_txt$,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><p>Le détendeur régule$sec_txt$),
    ('conseil-183-S8-1771439246044', 'S8', '26c0ae579f256d273ce248470d4485b3', '1a0e76d2eec549c8a8ddf3642fca0805', 1,
     $sec_txt$Possible mais nécessite la récupération du gaz et une recharge.$sec_txt$,
     $sec_txt$Non. Confiez à un professionnel habilité la récupération du fluide, l'ouverture du circuit, la dépose et la repose du détendeur, les raccordements, les contrôles et la recharge. Ne débranchez pas vous-même les canalisations de climatisation. Le fluide est sous pression et peut geler la peau et les yeux.$sec_txt$),
    ('144', 'S4_REPOSE', 'afec0db9ddadd2cafe1438216949a33f', '710bf0bdc34339fa3fa26260683d8c7b', 1,
     $sec_txt$<p>Le remontage du détendeur$sec_txt$,
     $sec_txt$<p><strong>À confier à un professionnel habilité :</strong> Confiez à un professionnel habilité la récupération du fluide, l'ouverture du circuit, la dépose et la repose du détendeur, les raccordements, les contrôles et la recharge. Ne débranchez pas vous-même les canalisations de climatisation. Les étapes suivantes décrivent son travail.</p><p>Le remontage du détendeur$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_detendeur_de_climatisation_lecture_entiere) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '183' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_detendeur_de_climatisation_lecture_entiere : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_detendeur_de_climatisation_lecture_entiere : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_detendeur_de_climatisation_lecture_entiere LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '183' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_detendeur_de_climatisation_lecture_entiere WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_detendeur_de_climatisation_lecture_entiere : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '183';
  END LOOP;
END
$sec_detendeur_de_climatisation_lecture_entiere$;
