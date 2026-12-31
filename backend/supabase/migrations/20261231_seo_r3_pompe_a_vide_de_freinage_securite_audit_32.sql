-- =============================================================================
-- Migration : Pompe à vide de freinage, page conseils R3, freinage, levage, liquide sous pression, gaz
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 387, 3 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- Gestes dangereux relevés par l'audit QD du 31 décembre 2026 et relus en base.
-- RETOUR : 20261231_seo_r3_pompe_a_vide_de_freinage_securite_audit_32.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_pompe_a_vide_de_freinage_securite_audit_32$
DECLARE
  v_total constant integer := 3;
  v_avant integer;
  v_apres integer;
  v_texte text;
  v_ecrit text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_pompe_a_vide_de_freinage_securite_audit_32 (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_pompe_a_vide_de_freinage_securite_audit_32 (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('282', 'S2', 'd0f387abfcb6d75218a12b5c569997ed', 'b7dcde9ad724ebc29c7c9ec6e56f9ef9', 1,
     $sec_txt$<p>La pompe à vide de freinage alimente en dépression$sec_txt$,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><p>La pompe à vide de freinage alimente en dépression$sec_txt$),
    ('282', 'S2', 'd0f387abfcb6d75218a12b5c569997ed', 'b7dcde9ad724ebc29c7c9ec6e56f9ef9', 2,
     $sec_txt$Localiser la fuite à l'oreille ou avec un aérosol détecteur de fumée ; inspecter toute la longueur de la durite de vide$sec_txt$,
     $sec_txt$Faire localiser la fuite en atelier. Moteur arrêté et refroidi, inspecter toute la longueur de la durite de vide$sec_txt$),
    ('285', 'S7', 'df26fced728200323aa03a866c33eff1', '01b0d8f450c25df7e93effa388ef7a60', 1,
     $sec_txt$Cela dépend de la gravité du dysfonctionnement et du rôle de la pièce dans la sécurité du véhicule. Consultez la section symptômes pour évaluer l'urgence du remplacement.$sec_txt$,
     $sec_txt$Non. Ne coupez jamais le moteur en roulant. Si la pédale devient anormalement dure en route, appuyez fermement et de façon continue, sans pomper, et arrêtez-vous dès que possible en sécurité. Ne reprenez pas la route. Faites remorquer la voiture pour contrôler le freinage.$sec_txt$),
    ('c54bd969-0ca8-4a41-a492-4437852ca012', 'S8', '5d60cbe9d6c198c2e0f3e8b585af4c23', 'f6bf9579b029635af5e6571132689520', 1,
     $sec_txt$Le freinage reste possible mais très pénible, surtout en urgence.$sec_txt$,
     $sec_txt$La distance d'arrêt peut s'allonger dangereusement. Ne coupez jamais le moteur en roulant. Si la pédale devient anormalement dure en route, appuyez fermement et de façon continue, sans pomper, et arrêtez-vous dès que possible en sécurité. Ne reprenez pas la route. Faites remorquer la voiture pour contrôler le freinage.$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_pompe_a_vide_de_freinage_securite_audit_32) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '387' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_pompe_a_vide_de_freinage_securite_audit_32 : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_pompe_a_vide_de_freinage_securite_audit_32 : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_pompe_a_vide_de_freinage_securite_audit_32 LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '387' AND c.sgc_section_type::text = r.section AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_pompe_a_vide_de_freinage_securite_audit_32 WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_pompe_a_vide_de_freinage_securite_audit_32 : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte
      WHERE sgc_id::text = r.id AND sgc_pg_id::text = '387' AND sgc_section_type::text = r.section AND md5(sgc_content) = r.md5_avant
      RETURNING md5(sgc_content) INTO STRICT v_ecrit;
    IF v_ecrit IS DISTINCT FROM r.md5_apres THEN
      RAISE EXCEPTION 'sec_pompe_a_vide_de_freinage_securite_audit_32 : texte relu après écriture différent du texte prévu pour la ligne % ; rien n''est écrit', r.id;
    END IF;
  END LOOP;
END
$sec_pompe_a_vide_de_freinage_securite_audit_32$;
