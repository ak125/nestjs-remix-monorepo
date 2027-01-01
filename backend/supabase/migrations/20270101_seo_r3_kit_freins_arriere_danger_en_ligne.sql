-- =============================================================================
-- Migration : Kit de freins arrière, page conseils R3, passages dangereux seulement
-- Date      : 2027-01-01
-- Scope     : public.__seo_gamme_conseil, gamme 3859, 2 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- Passages de même nature que ceux relevés par Codex le 1er janvier 2027 dans les nouveaux textes.
-- RETOUR : 20270101_seo_r3_kit_freins_arriere_danger_en_ligne.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_kit_freins_arriere_danger_en_ligne$
DECLARE
  v_total constant integer := 2;
  v_avant integer;
  v_apres integer;
  v_texte text;
  v_ecrit text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_kit_freins_arriere_danger_en_ligne (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_kit_freins_arriere_danger_en_ligne (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-3859-S2', 'S2', '6691b25f994b7e489634d60f0f001a9a', '75a964a353ce26edf39af8ca5bd2a664', 1,
     $sec_txt$cylindre de roue percé, joints internes HS</li>$sec_txt$,
     $sec_txt$cylindre de roue percé, joints internes HS. En cas de fuite, ne roulez pas et faites dépanner la voiture.</li>$sec_txt$),
    ('675', 'S4_REPOSE', 'b54dd59efc10b3783edd3aa7fe6eba05', 'f66be17ee77d009e640f496008f58e45', 1,
     $sec_txt$Connecter la canalisation de frein en la vissant à la main, puis la serrer au couple donné par le constructeur. Ne pas tordre la canalisation lors de la connexion.$sec_txt$,
     $sec_txt$Engagez le raccord à la main sans vriller la canalisation. Si le filetage est abîmé ou si le raccord résiste pendant le vissage à la main, arrêtez le montage et faites contrôler le raccord. Sinon, serrez-le au couple prescrit par le constructeur.$sec_txt$),
    ('675', 'S4_REPOSE', 'b54dd59efc10b3783edd3aa7fe6eba05', 'f66be17ee77d009e640f496008f58e45', 2,
     $sec_txt$Ajuster la roue de réglage (molette étoilée) jusqu'à ce que le tambour s'emboîte avec une légère résistance. Le diamètre des mâchoires doit approcher au maximum le diamètre intérieur du tambour, sans toucher.$sec_txt$,
     $sec_txt$Si le tambour ne rentre pas, ne forcez pas. Faites vérifier la référence et la position des pièces, le câble et le mécanisme de rattrapage avant de modifier le réglage. Suivez la procédure de réglage du constructeur.$sec_txt$),
    ('675', 'S4_REPOSE', 'b54dd59efc10b3783edd3aa7fe6eba05', 'f66be17ee77d009e640f496008f58e45', 3,
     $sec_txt$Tourner le tambour à la main : il doit tourner avec une légère résistance uniforme sans points durs.$sec_txt$,
     $sec_txt$Après remontage, vérifiez selon la notice que le tambour tourne sans point dur. En cas de blocage ou de doute, ne roulez pas et faites contrôler le montage.$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_kit_freins_arriere_danger_en_ligne) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '3859' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_kit_freins_arriere_danger_en_ligne : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_kit_freins_arriere_danger_en_ligne : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_kit_freins_arriere_danger_en_ligne LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '3859' AND c.sgc_section_type::text = r.section AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_kit_freins_arriere_danger_en_ligne WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_kit_freins_arriere_danger_en_ligne : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte
      WHERE sgc_id::text = r.id AND sgc_pg_id::text = '3859' AND sgc_section_type::text = r.section AND md5(sgc_content) = r.md5_avant
      RETURNING md5(sgc_content) INTO STRICT v_ecrit;
    IF v_ecrit IS DISTINCT FROM r.md5_apres THEN
      RAISE EXCEPTION 'sec_kit_freins_arriere_danger_en_ligne : texte relu après écriture différent du texte prévu pour la ligne % ; rien n''est écrit', r.id;
    END IF;
  END LOOP;
END
$sec_kit_freins_arriere_danger_en_ligne$;
