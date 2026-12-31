-- =============================================================================
-- Migration : amortisseur, page conseils R3, gestes dangereux trouvés à la lecture entière des pages
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 854, 2 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : voiture non calée, essai sur route avant le contrôle de la pédale, roulement usé, poussière de frein, gaz d'échappement.
-- RETOUR : 20261231_seo_r3_amortisseur_lecture_entiere.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_amortisseur_lecture_entiere$
DECLARE
  v_total constant integer := 2;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_amortisseur_lecture_entiere (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_amortisseur_lecture_entiere (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('be02a1e8-c07f-4855-80d4-5fb510ad17a5', 'S6', 'd9ec67a2be99e794a2a2f2b8f82421aa', '4052b5f4851d792662d93ec3f71b0be9', 1,
     $sec_txt$<li>Freiner d'urgence : le véhicule doit rester stable et en ligne, sans plongée excessive de l'avant</li>$sec_txt$,
     $sec_txt$<li>Freiner doucement, à basse vitesse et sur une route dégagée : la voiture doit freiner droit. Ne faites pas d'essai de freinage d'urgence sur la route</li>$sec_txt$),
    ('be02a1e8-c07f-4855-80d4-5fb510ad17a5', 'S6', 'd9ec67a2be99e794a2a2f2b8f82421aa', '4052b5f4851d792662d93ec3f71b0be9', 2,
     $sec_txt$<li>Rouler à 30 km/h sur route plane : pas de bruit de cognement ni de grincement</li><li>Passer sur un ralentisseur à 30 km/h : la caisse absorbe le choc sans rebond excessif</li><li>Rouler à 90 km/h : stabilité en ligne droite, pas de flottement ni de louvoiement</li>$sec_txt$,
     $sec_txt$<li>En cas de bruit, de hauteur anormale ou de doute sur le montage, ne roulez pas. Faites contrôler la suspension en atelier.</li>$sec_txt$),
    ('518', 'S4_REPOSE', 'd01cc7708922f65ba65f093c330848e2', '699a759c90b29582d95a772fc88f66ec', 1,
     $sec_txt$Effectuer un essai routier progressif (30 km/h sur dos d'âne, puis 90 km/h). Faire contrôler$sec_txt$,
     $sec_txt$En cas de bruit, de hauteur anormale ou de doute sur le montage, ne roulez pas. Faites contrôler la suspension en atelier. Faire contrôler$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_amortisseur_lecture_entiere) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '854' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_amortisseur_lecture_entiere : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_amortisseur_lecture_entiere : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_amortisseur_lecture_entiere LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '854' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_amortisseur_lecture_entiere WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_amortisseur_lecture_entiere : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '854';
  END LOOP;
END
$sec_amortisseur_lecture_entiere$;
