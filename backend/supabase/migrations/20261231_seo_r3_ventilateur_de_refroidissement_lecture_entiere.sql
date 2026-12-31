-- =============================================================================
-- Migration : Ventilateur de refroidissement, page conseils R3, gestes dangereux trouvés à la lecture entière des pages
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 508, 2 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : voiture non calée, essai sur route avant le contrôle de la pédale, roulement usé, poussière de frein, gaz d'échappement.
-- RETOUR : 20261231_seo_r3_ventilateur_de_refroidissement_lecture_entiere.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_ventilateur_de_refroidissement_lecture_entiere$
DECLARE
  v_total constant integer := 2;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_ventilateur_de_refroidissement_lecture_entiere (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_ventilateur_de_refroidissement_lecture_entiere (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-508-S5-1771439232320', 'S5', '582019c38877a7f715251fc8b192dede', 'c31b2f3a21b9bbed13af613cfa80cbc8', 1,
     $sec_txt$tester l'alimentation directe 12V sur le ventilateur avant de le remplacer$sec_txt$,
     $sec_txt$faire tester le ventilateur et sa commande selon la procédure du constructeur avant de le remplacer$sec_txt$),
    ('conseil-508-S5-1771439232320', 'S5', '582019c38877a7f715251fc8b192dede', 'c31b2f3a21b9bbed13af613cfa80cbc8', 2,
     $sec_txt$vérifier le sens de rotation en temporisant l'alimentation directe avant le remontage définitif$sec_txt$,
     $sec_txt$faire contrôler le sens de rotation selon la procédure du constructeur, mains et vêtements éloignés de l'hélice$sec_txt$),
    ('conseil-508-S8-1771439232392', 'S8', '555233557c9c672f1641efff70a55607', '3242a59782cc8a82db41ca1d8fd227dc', 1,
     $sec_txt$Oui, pontez le relais ou branchez directement sur la batterie. S'il tourne, le problème est électrique (relais, sonde, câblage).$sec_txt$,
     $sec_txt$Oui, en atelier, avec un outil de diagnostic. Ne pontez pas le relais et ne le branchez pas directement sur la batterie : l'hélice démarre d'un coup et peut blesser, et un court-circuit peut provoquer un feu. S'il tourne pendant l'essai, le problème est électrique (relais, sonde, câblage).$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_ventilateur_de_refroidissement_lecture_entiere) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '508' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_ventilateur_de_refroidissement_lecture_entiere : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_ventilateur_de_refroidissement_lecture_entiere : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_ventilateur_de_refroidissement_lecture_entiere LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '508' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_ventilateur_de_refroidissement_lecture_entiere WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_ventilateur_de_refroidissement_lecture_entiere : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '508';
  END LOOP;
END
$sec_ventilateur_de_refroidissement_lecture_entiere$;
