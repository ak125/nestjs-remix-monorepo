-- =============================================================================
-- Migration : Transmetteur de pression, page conseils R3, gestes près d'organes chauds, mobiles ou sous pression
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 170, 1 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : gestes dangereux dans le texte en ligne : main ou visage près d'organes chauds, mobiles ou sous pression, contrôle sous la voiture, circuit ouvert sans contrôle de la pression.
-- RETOUR : 20261231_seo_r3_transmetteur_de_pression_gestes.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_transmetteur_de_pression_gestes$
DECLARE
  v_total constant integer := 1;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_transmetteur_de_pression_gestes (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_transmetteur_de_pression_gestes (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-170-S4D-20260328', 'S4_DEPOSE', '79d98d6d5b417d24e7120918ad5b4576', '49765b78f9a6b6ae0f94d2febc30a39e', 1,
     $sec_txt$  <li><strong>Placer un chiffon propre sous le transmetteur</strong> pour récupérer les éventuels résidus de carburant, d'huile ou de liquide de refroidissement lors de la dépose.</li>$sec_txt$,
     $sec_txt$  <li><strong>Mettre le circuit en sécurité</strong>. Ne dévissez aucun transmetteur avant identification du circuit et mise en sécurité selon le constructeur. Faites vérifier la dépressurisation par un professionnel équipé et, si le circuit de climatisation doit être ouvert, faites récupérer le fluide au préalable. Placer ensuite un chiffon propre sous le transmetteur pour récupérer les éventuels résidus de carburant, d'huile ou de liquide de refroidissement lors de la dépose.</li>$sec_txt$),
    ('conseil-170-S4D-20260328', 'S4_DEPOSE', '79d98d6d5b417d24e7120918ad5b4576', '49765b78f9a6b6ae0f94d2febc30a39e', 2,
     $sec_txt$  <li><strong>Dévisser le transmetteur</strong> à l'aide de la clé à douille adaptée au filetage. Tourner dans le sens antihoraire. Si le transmetteur est grippé, appliquer un produit dégrippant et patienter avant de forcer.</li>$sec_txt$,
     $sec_txt$  <li><strong>Dévisser le transmetteur</strong> à l'aide de la clé à douille adaptée au filetage. Tourner dans le sens antihoraire. Si le transmetteur résiste, arrêtez l'intervention et confiez-la à un atelier.</li>$sec_txt$),
    ('conseil-170-S4D-20260328', 'S4_DEPOSE', '79d98d6d5b417d24e7120918ad5b4576', '49765b78f9a6b6ae0f94d2febc30a39e', 3,
     $sec_txt$  <li><strong>Serrer au couple préconisé</strong> par le constructeur ou l'équipementier. En l'absence de données, serrer modérément sans excès (ne pas serrer à l'arrache). Le couple exact est à vérifier selon les recommandations constructeur pour votre application.</li>$sec_txt$,
     $sec_txt$  <li><strong>Serrer au couple prescrit</strong>. Respectez la procédure et le couple prescrits pour ce transmetteur et ce circuit. Sans ces données, arrêtez le montage, ne remettez pas le circuit en pression et confiez la voiture à un atelier équipé.</li>$sec_txt$),
    ('conseil-170-S4D-20260328', 'S4_DEPOSE', '79d98d6d5b417d24e7120918ad5b4576', '49765b78f9a6b6ae0f94d2febc30a39e', 4,
     $sec_txt$  <li><strong>Démarrer le moteur</strong>, laisser tourner au ralenti 2–3 minutes et inspecter visuellement la zone pour détecter toute fuite.</li>$sec_txt$,
     $sec_txt$  <li><strong>Démarrer le moteur</strong>, laisser tourner au ralenti 2–3 minutes et regarder la zone à distance, sans approcher les mains. À la moindre suspicion de fuite, coupez le contact si vous pouvez le faire sans risque, éloignez-vous et ne redémarrez pas. Ne touchez ni ne resserrez rien. Faites contrôler le circuit en atelier.</li>$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_transmetteur_de_pression_gestes) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '170' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_transmetteur_de_pression_gestes : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_transmetteur_de_pression_gestes : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_transmetteur_de_pression_gestes LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '170' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_transmetteur_de_pression_gestes WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_transmetteur_de_pression_gestes : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '170';
  END LOOP;
END
$sec_transmetteur_de_pression_gestes$;
