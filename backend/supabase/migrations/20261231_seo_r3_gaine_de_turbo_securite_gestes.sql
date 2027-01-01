-- =============================================================================
-- Migration : Gaine de turbo, page conseils R3, gestes dangereux
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 3314, 2 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : ces pages faisaient passer sous une voiture moteur en marche, ouvrir le circuit moteur chaud,
--    chercher une fuite à la main moteur en marche, soutenir un moteur ou une boîte sans point prévu, ou défaire le calage.
-- RETOUR : 20261231_seo_r3_gaine_de_turbo_securite_gestes.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_gaine_de_turbo_securite_gestes$
DECLARE
  v_total constant integer := 2;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_gaine_de_turbo_securite_gestes (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_gaine_de_turbo_securite_gestes (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-3314-S4_REPOSE', 'S4_REPOSE', '23e351f1f9387acdbfe131f6141ce7ae', 'c9ea38fa296311ec34b9c0112eb3f093', 1,
     $sec_txt$<strong>Contrôle d'étanchéité moteur tournant</strong> : démarrer le moteur, laisser tourner au ralenti puis monter en régime progressivement. Passer la main (avec précaution, sans contact avec les organes tournants) autour des raccords pour sentir un souffle d'air. Écouter un sifflement caractéristique d'une fuite. Vérifier également côté intercooler.$sec_txt$,
     $sec_txt$<strong>Contrôle d'étanchéité, moteur arrêté</strong> : vérifier que chaque raccord est bien emboîté et chaque collier bien placé, côté turbo et côté intercooler. Ne passez jamais la main près des raccords moteur en marche : une pièce qui tourne peut la happer et le turbo peut être brûlant. Si vous soupçonnez une fuite, faites faire en atelier un essai du circuit sous pression d'air.$sec_txt$),
    ('conseil-3314-S8', 'S8', 'ee53278a098067dc4e259145922f5664', '9cc7c40b7982723d0ebfd24ca974704b', 1,
     $sec_txt$Pour confirmer une fuite non visible, faire tourner le moteur à vide et passer lentement la main (à distance prudente des pièces chaudes et tournantes) le long de la gaine : un souffle d'air chaud trahit la fuite.$sec_txt$,
     $sec_txt$Pour confirmer une fuite non visible, faites faire en atelier un essai du circuit sous pression d'air, moteur arrêté. Ne cherchez jamais une fuite à la main moteur en marche.$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_gaine_de_turbo_securite_gestes) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '3314' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_gaine_de_turbo_securite_gestes : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_gaine_de_turbo_securite_gestes : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_gaine_de_turbo_securite_gestes LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '3314' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_gaine_de_turbo_securite_gestes WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_gaine_de_turbo_securite_gestes : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '3314';
  END LOOP;
END
$sec_gaine_de_turbo_securite_gestes$;
