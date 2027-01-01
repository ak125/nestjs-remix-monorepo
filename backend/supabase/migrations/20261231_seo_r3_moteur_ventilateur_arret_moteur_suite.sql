-- =============================================================================
-- Migration : Moteur électrique de ventilateur, page conseils R3, arrêt en sécurité et pièces en mouvement
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 792, 1 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- La page dit de couper le moteur, de regarder une pièce qui tourne ou d'engager la marche arrière sans dire comment le faire sans danger.
-- RETOUR : 20261231_seo_r3_moteur_ventilateur_arret_moteur_suite.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_moteur_ventilateur_arret_moteur_suite$
DECLARE
  v_total constant integer := 1;
  v_avant integer;
  v_apres integer;
  v_texte text;
  v_ecrit text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_moteur_ventilateur_arret_moteur_suite (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_moteur_ventilateur_arret_moteur_suite (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-792-S4_REPOSE', 'S4_REPOSE', '71d69471d72cee5124f82e9ac66e2854', 'f0a1ef36d1e305eb9dcdec0412999ab2', 1,
     $sec_txt$<li><strong>Reconnecter la batterie et effectuer un test électrique préliminaire :</strong> reconnecter la borne négative de la batterie. Sur certains véhicules, il est possible de commander manuellement le ventilateur via l'outil de diagnostic (activation forcée des actuateurs). Vérifier le fonctionnement à basse vitesse et haute vitesse si le véhicule dispose de cette architecture. Une absence de fonctionnement après reconnexion indique soit un problème de connecteur, soit un fusible de ventilateur soufflé à remplacer.</li>
<li><strong>Remonter toutes les protections et vérifier le dégagement des pales :</strong> avant de démarrer le véhicule, s'assurer qu'aucun outil, chiffon ou câble ne se trouve dans la zone de rotation des pales. Vérifier visuellement que les pales ne touchent pas le radiateur, les conduits d'air ou les supports de fixation lors d'une rotation manuelle lente.</li>
$sec_txt$,
     $sec_txt$<li><strong>Remonter toutes les protections et vérifier le dégagement des pales :</strong> batterie encore débranchée, s'assurer qu'aucun outil, chiffon ou câble ne se trouve dans la zone de rotation des pales. Avant toute remise sous tension, faites contrôler en atelier la fixation et le dégagement des pales, alimentation du ventilateur isolée selon la procédure du constructeur. Ne faites pas tourner les pales à la main. Faites remettre toutes les protections avant tout essai.</li>
<li><strong>Reconnecter la batterie et effectuer un test électrique préliminaire :</strong> reconnecter la borne négative de la batterie. Restez à distance dès la remise sous tension : le ventilateur peut démarrer à tout moment. Sur certains véhicules, il est possible de commander le ventilateur avec l'outil de diagnostic (activation forcée des actuateurs). Vérifier le fonctionnement à basse vitesse et haute vitesse si le véhicule dispose de cette architecture. Une absence de fonctionnement après reconnexion indique soit un problème de connecteur, soit un fusible de ventilateur soufflé à remplacer.</li>
$sec_txt$),
    ('conseil-792-S4_REPOSE', 'S4_REPOSE', '71d69471d72cee5124f82e9ac66e2854', 'f0a1ef36d1e305eb9dcdec0412999ab2', 2,
     $sec_txt$vérifier visuellement la rotation régulière.$sec_txt$,
     $sec_txt$regarder à distance, mains et vêtements éloignés, si la rotation est régulière.$sec_txt$),
    ('conseil-792-S4_REPOSE', 'S4_REPOSE', '71d69471d72cee5124f82e9ac66e2854', 'f0a1ef36d1e305eb9dcdec0412999ab2', 3,
     $sec_txt$arrêter immédiatement et vérifier l'espace de libre dégagement.$sec_txt$,
     $sec_txt$couper le moteur et faire contrôler l'espace autour des pales en atelier. Le ventilateur peut démarrer à tout moment, même moteur coupé : gardez les mains éloignées.$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_moteur_ventilateur_arret_moteur_suite) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '792' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_moteur_ventilateur_arret_moteur_suite : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_moteur_ventilateur_arret_moteur_suite : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_moteur_ventilateur_arret_moteur_suite LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '792' AND c.sgc_section_type::text = r.section AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_moteur_ventilateur_arret_moteur_suite WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_moteur_ventilateur_arret_moteur_suite : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte
      WHERE sgc_id::text = r.id AND sgc_pg_id::text = '792' AND sgc_section_type::text = r.section AND md5(sgc_content) = r.md5_avant
      RETURNING md5(sgc_content) INTO STRICT v_ecrit;
    IF v_ecrit IS DISTINCT FROM r.md5_apres THEN
      RAISE EXCEPTION 'sec_moteur_ventilateur_arret_moteur_suite : texte relu après écriture différent du texte prévu pour la ligne % ; rien n''est écrit', r.id;
    END IF;
  END LOOP;
END
$sec_moteur_ventilateur_arret_moteur_suite$;
