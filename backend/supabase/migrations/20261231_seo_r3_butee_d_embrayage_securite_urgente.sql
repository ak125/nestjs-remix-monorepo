-- =============================================================================
-- Migration : Butée d'embrayage, page conseils R3, circuits sous pression, marche arrière et échappement
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 48, 2 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : gestes dangereux dans le texte en ligne : main ou chiffon près d'un circuit sous pression, personne derrière la voiture, contrôle d'échappement à la main.
-- RETOUR : 20261231_seo_r3_butee_d_embrayage_securite_urgente.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_butee_d_embrayage_securite_urgente$
DECLARE
  v_total constant integer := 2;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_butee_d_embrayage_securite_urgente (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_butee_d_embrayage_securite_urgente (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('69', 'S4_REPOSE', '92664402ee85019b1705f40f52887d7c', 'aa9cc2554cc51733ec32ba2e5b2be607', 1,
     $sec_txt$s'effectué dans le cadre$sec_txt$,
     $sec_txt$se fait dans le cadre$sec_txt$),
    ('69', 'S4_REPOSE', '92664402ee85019b1705f40f52887d7c', 'aa9cc2554cc51733ec32ba2e5b2be607', 2,
     $sec_txt$reconnectez la <b>canalisation hydraulique</b>, mais n'appuyez pas sur la pédale d'embrayage. Une fois la boîte de vitesses remontée, faites effectuer la purge selon la procédure et avec le matériel prescrits pour votre véhicule.$sec_txt$,
     $sec_txt$raccordez la <b>canalisation hydraulique</b> au moment prévu par la notice, mais n'appuyez pas sur la pédale d'embrayage.$sec_txt$),
    ('69', 'S4_REPOSE', '92664402ee85019b1705f40f52887d7c', 'aa9cc2554cc51733ec32ba2e5b2be607', 3,
     $sec_txt$Serrez les vis de fixation de la boîte au couple constructeur.$sec_txt$,
     $sec_txt$Serrez les vis de fixation de la boîte au couple constructeur. Si la butée est à commande hydraulique, faites ensuite effectuer la purge selon la procédure et avec le matériel prescrits pour votre véhicule, avant tout contrôle de la pédale.$sec_txt$),
    ('69', 'S4_REPOSE', '92664402ee85019b1705f40f52887d7c', 'aa9cc2554cc51733ec32ba2e5b2be607', 4,
     $sec_txt$Passez toutes les vitesses moteur tournant pour confirmer le bon fonctionnement avant de rouler.$sec_txt$,
     $sec_txt$Si la pédale est molle ou anormale, ne démarrez pas et faites contrôler le circuit. Pour l'essai, placez la voiture à l'extérieur, loin des portes et des fenêtres. Ne le faites jamais dans un garage, même porte ouverte : les gaz d'échappement peuvent tuer. À l'arrêt complet, frein de stationnement serré et pied sur la pédale de frein, passez les vitesses moteur tournant pour confirmer le bon fonctionnement avant de rouler.$sec_txt$),
    ('conseil-48-S6-20260301', 'S6', 'bc3ed1f748ac569aaffe0368c76aef52', 'f1c9f1db170d2bda4fe7ad879bf76675', 1,
     $sec_txt$Démarrer le moteur et appuyer plusieurs fois$sec_txt$,
     $sec_txt$Démarrer le moteur à l'extérieur, loin des portes et des fenêtres, frein de stationnement serré et boîte au point mort. Ne le faites jamais dans un garage, même porte ouverte : les gaz d'échappement peuvent tuer. Appuyer ensuite plusieurs fois$sec_txt$),
    ('conseil-48-S6-20260301', 'S6', 'bc3ed1f748ac569aaffe0368c76aef52', 'f1c9f1db170d2bda4fe7ad879bf76675', 2,
     $sec_txt$Effectuer plusieurs passages de vitesse en roulant à basse vitesse (1re, 2e, marche arrière) pour confirmer l'absence d'accrochage$sec_txt$,
     $sec_txt$Effectuer plusieurs passages de vitesse en roulant à basse vitesse (1re, 2e) pour confirmer l'absence d'accrochage. Pour vérifier la marche arrière, immobilisez complètement la voiture avant de l'engager. Ne passez jamais de la marche avant à la marche arrière, ou inversement, tant que la voiture roule.$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_butee_d_embrayage_securite_urgente) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '48' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_butee_d_embrayage_securite_urgente : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_butee_d_embrayage_securite_urgente : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_butee_d_embrayage_securite_urgente LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '48' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_butee_d_embrayage_securite_urgente WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_butee_d_embrayage_securite_urgente : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '48';
  END LOOP;
END
$sec_butee_d_embrayage_securite_urgente$;
