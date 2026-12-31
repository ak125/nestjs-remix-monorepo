-- =============================================================================
-- Retour de 20261231_seo_r3_demarreur_securite_gestes.sql
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 2, 2 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- Remet l'ancien texte, consigne dangereuse comprise. À lancer à la main seulement.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_demarreur_securite_gestes_r$
DECLARE
  v_total constant integer := 2;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_demarreur_securite_gestes_r (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_demarreur_securite_gestes_r (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('10', 'S4_DEPOSE', '85d28c461c483e362e8b9aa0d566a80b', '1cea424de1d4e936c69f5d33529d201d', 1,
     $sec_txt$il faut faire soutenir le moteur avec les outils et aux points prévus par le constructeur, avant de retirer ces vis. N'appuyez jamais un cric au hasard sous le carter. Sans procédure adaptée, confiez l'intervention à un atelier.$sec_txt$,
     $sec_txt$il faut placer un cric sous le moteur afin pour le soutenir.$sec_txt$),
    ('793', 'S6', 'fbab0ebc7169eb127d7f1fc446e7babe', 'bf1b650cffea44a4cdc7c73233f192e3', 1,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p>Vérifications après remplacement du déma$sec_txt$,
     $sec_txt$Vérifications après remplacement du déma$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_demarreur_securite_gestes_r) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '2' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_demarreur_securite_gestes_r : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_demarreur_securite_gestes_r : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_demarreur_securite_gestes_r LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '2' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_demarreur_securite_gestes_r WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_demarreur_securite_gestes_r : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '2';
  END LOOP;
END
$sec_demarreur_securite_gestes_r$;
