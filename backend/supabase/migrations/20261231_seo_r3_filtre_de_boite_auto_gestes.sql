-- =============================================================================
-- Migration : Filtre de boîte auto, page conseils R3, gestes près d'organes chauds, mobiles ou sous pression
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 416, 2 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : gestes dangereux dans le texte en ligne : main ou visage près d'organes chauds, mobiles ou sous pression, contrôle sous la voiture, circuit ouvert sans contrôle de la pression.
-- RETOUR : 20261231_seo_r3_filtre_de_boite_auto_gestes.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_filtre_de_boite_auto_gestes$
DECLARE
  v_total constant integer := 2;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_filtre_de_boite_auto_gestes (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_filtre_de_boite_auto_gestes (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-416-S4_REPOSE', 'S4_REPOSE', 'd8c93bfb3bd6c75a3854c24de2e1636a', '0b5de056e7be3c76adb400552d7c11a8', 1,
     $sec_txt$<li><strong>Faire circuler l'huile et régler le niveau :</strong> moteur au ralenti, passez les rapports l'un après l'autre. Contrôlez ensuite le niveau selon la procédure du constructeur : trop ou pas assez d'huile abîme la boîte.</li>$sec_txt$,
     $sec_txt$<li><strong>Faire circuler l'huile et régler le niveau :</strong> remettez d'abord la voiture au sol. Moteur au ralenti, frein de stationnement serré, pied sur le frein et personne devant, derrière ou dessous, sélectionnez à l'arrêt les seuls rapports admis par la notice. Faites contrôler le niveau selon la procédure du constructeur ; si elle demande le moteur en marche sous la voiture, confiez-la à un atelier équipé : trop ou pas assez d'huile abîme la boîte.</li>$sec_txt$),
    ('conseil-416-S4_REPOSE', 'S4_REPOSE', 'd8c93bfb3bd6c75a3854c24de2e1636a', '0b5de056e7be3c76adb400552d7c11a8', 2,
     $sec_txt$<li><strong>Chercher les fuites :</strong> contrôlez le tour du carter et le bouchon moteur en marche, puis de nouveau après un premier trajet.</li>$sec_txt$,
     $sec_txt$<li><strong>Chercher les fuites :</strong> coupez le moteur et immobilisez la voiture. Regardez le sol depuis le côté, sans vous glisser dessous. Recommencez après un premier trajet. Si le contrôle impose un accès par-dessous moteur en marche, confiez-le à un atelier équipé.</li>$sec_txt$),
    ('conseil-416-S6', 'S6', '84e2802dec5d04b93ae32ccee170f2a9', 'ba94bb302f55364fb05c4b8a9eb989bc', 1,
     $sec_txt$<li><strong>Fuites :</strong> moteur en marche, regardez le tour du carter et le bouchon de vidange. Toute fuite, même légère, doit être réparée tout de suite.</li>$sec_txt$,
     $sec_txt$<li><strong>Fuites :</strong> coupez le moteur et immobilisez la voiture. Regardez le sol depuis le côté, sans vous glisser dessous. Si le contrôle impose un accès par-dessous moteur en marche, confiez-le à un atelier équipé. Toute fuite, même légère, doit être réparée tout de suite.</li>$sec_txt$),
    ('conseil-416-S6', 'S6', '84e2802dec5d04b93ae32ccee170f2a9', 'ba94bb302f55364fb05c4b8a9eb989bc', 2,
     $sec_txt$<li><strong>Contrôle après quelques trajets :</strong> regardez de nouveau sous la boîte pour confirmer l'absence de fuite.</li>$sec_txt$,
     $sec_txt$<li><strong>Contrôle après quelques trajets :</strong> répétez le contrôle du sol depuis le côté, moteur coupé et voiture immobilisée.</li>$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_filtre_de_boite_auto_gestes) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '416' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_filtre_de_boite_auto_gestes : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_filtre_de_boite_auto_gestes : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_filtre_de_boite_auto_gestes LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '416' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_filtre_de_boite_auto_gestes WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_filtre_de_boite_auto_gestes : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '416';
  END LOOP;
END
$sec_filtre_de_boite_auto_gestes$;
