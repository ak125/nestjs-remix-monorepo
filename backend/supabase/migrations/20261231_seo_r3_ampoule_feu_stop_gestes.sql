-- =============================================================================
-- Migration : Ampoule feu stop, page conseils R3, gestes près d'organes chauds, mobiles ou sous pression
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 111, 1 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : gestes dangereux dans le texte en ligne : main ou visage près d'organes chauds, mobiles ou sous pression, contrôle sous la voiture, circuit ouvert sans contrôle de la pression.
-- RETOUR : 20261231_seo_r3_ampoule_feu_stop_gestes.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_ampoule_feu_stop_gestes$
DECLARE
  v_total constant integer := 1;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_ampoule_feu_stop_gestes (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_ampoule_feu_stop_gestes (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-111-S6', 'S6', '27c1d64059488947c299ea2902c68050', '435af065a09eac59f708b5925bdeaac9', 1,
     $sec_txt$<li><strong>Test de freinage avec observateur :</strong> demandez à un tiers de se positionner derrière le véhicule, démarrez le moteur et appuyez sur la pédale de frein. Vérifiez que le feu stop s'allume immédiatement et avec une intensité lumineuse identique des deux côtés.</li>$sec_txt$,
     $sec_txt$<li><strong>Test de freinage avec observateur :</strong> immobilisez la voiture, frein de stationnement serré. Placez la personne qui vous aide sur le côté, hors de la trajectoire : personne derrière ni devant. Faites l'essai sans démarrer le moteur, selon la notice, et appuyez sur la pédale de frein. Vérifiez que le feu stop s'allume immédiatement et avec une intensité lumineuse identique des deux côtés.</li>$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_ampoule_feu_stop_gestes) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '111' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_ampoule_feu_stop_gestes : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_ampoule_feu_stop_gestes : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_ampoule_feu_stop_gestes LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '111' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_ampoule_feu_stop_gestes WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_ampoule_feu_stop_gestes : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '111';
  END LOOP;
END
$sec_ampoule_feu_stop_gestes$;
