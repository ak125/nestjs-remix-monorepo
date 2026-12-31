-- =============================================================================
-- Migration : Pompe à haute pression, page conseils R3, gestes près d'organes chauds, mobiles ou sous pression
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 3918, 3 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : gestes dangereux dans le texte en ligne : main ou visage près d'organes chauds, mobiles ou sous pression, contrôle sous la voiture, circuit ouvert sans contrôle de la pression.
-- RETOUR : 20261231_seo_r3_pompe_a_haute_pression_gestes.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_pompe_a_haute_pression_gestes$
DECLARE
  v_total constant integer := 3;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_pompe_a_haute_pression_gestes (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_pompe_a_haute_pression_gestes (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-3918-S4_DEPOSE', 'S4_DEPOSE', 'a3f95213f096b1779510dba4c71f1993', 'f7847a686eef486cc3026366975b876b', 1,
     $sec_txt$<b>1.</b> Débrancher la batterie et attendre 10 minutes (dépressurisation du circuit haute pression).<br>$sec_txt$,
     $sec_txt$<b>1.</b> Débrancher la batterie et dépressuriser le circuit haute pression selon la procédure du constructeur. Faites vérifier que la pression est retombée, selon la procédure du constructeur, avant d'ouvrir un raccord : un temps d'attente seul ne le prouve pas. Un jet sous pression peut traverser la peau : si vous êtes touché, consultez immédiatement les urgences, même si la plaie paraît petite.<br>$sec_txt$),
    ('conseil-3918-S4_REPOSE', 'S4_REPOSE', 'ae502fda964fc57a6a64fa756c5fd24a', 'd09efe23e78406fc9ffb7cc777c78317', 1,
     $sec_txt$  <li><strong>Démarrage et contrôle de pression</strong> — Démarrez le moteur et laissez-le tourner au ralenti. Contrôlez l'absence de fuite sur tous les raccords. Vérifiez la pression rail via outil de diagnostic : la pression cible au ralenti est typiquement entre 200 et 400 bar selon le moteur.</li>$sec_txt$,
     $sec_txt$  <li><strong>Démarrage et contrôle de pression</strong> — Démarrez le moteur et laissez-le tourner au ralenti. Regardez les raccords à distance, avec une lampe, sans approcher le visage ni les mains. En cas de fuite suspectée, arrêtez le moteur, éloignez-vous et ne redémarrez pas. N'approchez ni main ni chiffon d'un raccord sous pression, et ne resserrez rien. Faites contrôler le circuit en atelier. Un jet sous pression peut traverser la peau : si vous êtes touché, consultez immédiatement les urgences, même si la plaie paraît petite. Vérifiez la pression rail via outil de diagnostic : la pression cible au ralenti est typiquement entre 200 et 400 bar selon le moteur.</li>$sec_txt$),
    ('conseil-3918-S6', 'S6', '0c7122ae4083d3195e0ab034b8076031', 'edcba07ae3b8419d2971ceb44bfbd1e5', 1,
     $sec_txt$<li><b>Étanchéité :</b> vérifier l'absence de fuite sur les raccords haute pression après 5 minutes de fonctionnement — la moindre fuite haute pression est dangereuse</li>$sec_txt$,
     $sec_txt$<li><b>Étanchéité :</b> après 5 minutes de fonctionnement, regarder à distance, avec une lampe, sans approcher le visage ni les mains, les raccords haute pression. La moindre fuite est dangereuse. En cas de fuite suspectée, arrêtez le moteur, éloignez-vous et ne redémarrez pas. N'approchez ni main ni chiffon d'un raccord sous pression, et ne resserrez rien. Faites contrôler le circuit en atelier.</li>$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_pompe_a_haute_pression_gestes) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '3918' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_pompe_a_haute_pression_gestes : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_pompe_a_haute_pression_gestes : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_pompe_a_haute_pression_gestes LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '3918' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_pompe_a_haute_pression_gestes WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_pompe_a_haute_pression_gestes : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '3918';
  END LOOP;
END
$sec_pompe_a_haute_pression_gestes$;
