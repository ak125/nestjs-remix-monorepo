-- =============================================================================
-- Migration : Radiateur de chauffage, page conseils R3, consignes dangereuses signalées par la lecture à l'aveugle
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 467, 4 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : frein électrique, purge, voyant de frein rouge, moteur tourné à la main, moteur mal soutenu, contact coupé en roulant, airbag, liquide de frein.
-- RETOUR : 20261231_seo_r3_radiateur_de_chauffage_lecture_aveugle.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_radiateur_de_chauffage_lecture_aveugle$
DECLARE
  v_total constant integer := 4;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_radiateur_de_chauffage_lecture_aveugle (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_radiateur_de_chauffage_lecture_aveugle (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('353', 'S4_DEPOSE', 'fecc9924ed6ecc5eabf024914ebb5568', 'c8ec3665f0223988b9d38cda730c9ecc', 1,
     $sec_txt$- Débranchez la <b>batterie</b>.<br>- Vidanger le <b>liquide de refroidissement</b>.<br>- Démontez le volant de direction.<br>$sec_txt$,
     $sec_txt$- Arrêtez le moteur et laissez-le refroidir complètement. Confiez à un professionnel formé la mise en sécurité du système d'airbags, le respect du délai constructeur et la dépose nécessaire avant toute intervention sur le volant ou le tableau de bord. Un airbag peut se déclencher et blesser gravement.<br>- N'ouvrez jamais le circuit quand le moteur est chaud : le liquide et la vapeur sont sous pression et brûlent gravement.<br>- Laissez le professionnel assurer la déconnexion et la reconnexion de la batterie selon la procédure du constructeur.<br>- Vidanger le <b>liquide de refroidissement</b>.<br>- Démontez le volant de direction, une fois l'airbag déposé.<br>$sec_txt$),
    ('354', 'S4_REPOSE', '317325c5bb8b0ed93c1eb071cf8621ca', '16d5b2a46a78f56f5c88d0544685eae2', 1,
     $sec_txt$- Remontez le volant de direction.<br>$sec_txt$,
     $sec_txt$- Remontez le volant de direction. Faites remonter et remettre en service les airbags par ce professionnel formé, selon la notice du constructeur, y compris le rebranchement de la batterie.<br>$sec_txt$),
    ('354', 'S4_REPOSE', '317325c5bb8b0ed93c1eb071cf8621ca', '16d5b2a46a78f56f5c88d0544685eae2', 2,
     $sec_txt$<b>circuit de chauffage</b>.
$sec_txt$,
     $sec_txt$<b>circuit de chauffage</b>.<br>- Ne roulez pas si le voyant d'airbag ou de direction reste allumé.
$sec_txt$),
    ('354', 'S4_REPOSE', '317325c5bb8b0ed93c1eb071cf8621ca', '16d5b2a46a78f56f5c88d0544685eae2', 3,
     $sec_txt$- Remplissez le <b>liquide de refroidissement</b>.<br>- Rebranchez la <b>batterie</b>.<br>$sec_txt$,
     $sec_txt$- Remplissez le <b>liquide de refroidissement</b>.<br>$sec_txt$),
    ('conseil-467-S5-1771439226892', 'S5', '629283fcdb75dc6d0170e0fe74a76ec0', '240250237841290017df6d0ee294eb34', 1,
     $sec_txt$Purger le circuit en ouvrant les vis de purge (boîtier thermostat ou durite haute) jusqu'à écoulement de liquide sans bulles$sec_txt$,
     $sec_txt$Purger le circuit selon la procédure du constructeur. N'ouvrir une vis de purge ou le bouchon que sur un circuit froid et sans pression$sec_txt$),
    ('conseil-467-S8-1771509166350', 'S8', 'e8a96003ce771b28da67cf1f435ed1b8', 'a5b4eecc575096d8ff31c86a5514676f', 1,
     $sec_txt$<details><summary>Peut-on changer le radiateur de chauffage soi-même ?</summary><p>$sec_txt$,
     $sec_txt$<details><summary>Peut-on changer le radiateur de chauffage soi-même ?</summary><p>Non, si la voiture a des airbags dans le volant ou le tableau de bord : leur dépose est réservée à un professionnel formé. $sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_radiateur_de_chauffage_lecture_aveugle) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '467' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_radiateur_de_chauffage_lecture_aveugle : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_radiateur_de_chauffage_lecture_aveugle : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_radiateur_de_chauffage_lecture_aveugle LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '467' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_radiateur_de_chauffage_lecture_aveugle WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_radiateur_de_chauffage_lecture_aveugle : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '467';
  END LOOP;
END
$sec_radiateur_de_chauffage_lecture_aveugle$;
