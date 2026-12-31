-- =============================================================================
-- Migration : Conduite de climatisation, page conseils R3, gestes près d'organes chauds, mobiles ou sous pression
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 2094, 2 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : gestes dangereux dans le texte en ligne : main ou visage près d'organes chauds, mobiles ou sous pression, contrôle sous la voiture, circuit ouvert sans contrôle de la pression.
-- RETOUR : 20261231_seo_r3_conduite_de_climatisation_gestes.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_conduite_de_climatisation_gestes$
DECLARE
  v_total constant integer := 2;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_conduite_de_climatisation_gestes (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_conduite_de_climatisation_gestes (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-2094-S4_DEPOSE', 'S4_DEPOSE', 'f2d2751d6a0a65df8e5668a98cd9efdd', '81de55c8fda2bb3659d4b8f833fe395c', 1,
     $sec_txt$<b>3.</b> Déconnecter les connecteurs électriques et raccords.<br>$sec_txt$,
     $sec_txt$<b>3.</b> Déconnecter les connecteurs électriques. Le circuit de climatisation est sous pression. Confiez à un professionnel équipé la récupération du fluide, l'ouverture du circuit sécurisé, la remise en état et la recharge.<br>$sec_txt$),
    ('conseil-2094-S4_REPOSE', 'S4_REPOSE', '76949c54f74d04b3f5223673e08031d3', 'bb5f95a891b13c6aca89d6ea9df512e2', 1,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><p>Après la pose de la nouvelle conduite et le serrage des raccords, la remise en service du circuit de climatisation suit une procédure stricte que seul un technicien habilité peut accomplir. Voici les étapes de repose dans l'ordre chronologique :</p>
$sec_txt$,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><p>Après la pose de la nouvelle conduite et le serrage des raccords, la remise en service du circuit de climatisation suit une procédure stricte que seul un technicien habilité peut accomplir. Confiez à un professionnel équipé la récupération du fluide, l'ouverture du circuit sécurisé, la remise en état et la recharge. Faites rétablir et contrôler les raccordements avant tout essai moteur. Voici ce que fait le professionnel :</p>
$sec_txt$),
    ('conseil-2094-S4_REPOSE', 'S4_REPOSE', '76949c54f74d04b3f5223673e08031d3', 'bb5f95a891b13c6aca89d6ea9df512e2', 2,
     $sec_txt$<li><strong>Recharger en frigorigène à la quantité exacte prescrite :</strong> utiliser la station de climatisation pour injecter le frigorigène (R134a ou R1234yf selon le véhicule) à la masse exacte indiquée sur l'étiquette du véhicule ou dans la documentation constructeur. Un sous-chargement ou un sur-chargement dégrade les performances et peut endommager le compresseur.</li>
$sec_txt$,
     $sec_txt$<li><strong>Recharger en frigorigène à la quantité exacte prescrite :</strong> utiliser la station de climatisation pour injecter le frigorigène (R134a ou R1234yf selon le véhicule) à la masse exacte indiquée sur l'étiquette du véhicule ou dans la documentation constructeur. Un sous-chargement ou un sur-chargement dégrade les performances et peut endommager le compresseur.</li>
<li><strong>Reconnecter la batterie :</strong> reconnecter la borne négative, une fois les raccordements contrôlés et avant tout essai moteur.</li>
$sec_txt$),
    ('conseil-2094-S4_REPOSE', 'S4_REPOSE', '76949c54f74d04b3f5223673e08031d3', 'bb5f95a891b13c6aca89d6ea9df512e2', 3,
     $sec_txt$<li><strong>Reconnecter la batterie et valider le fonctionnement :</strong> reconnecter la borne négative de la batterie, démarrer le moteur et vérifier le comportement du système climatisation : soufflerie froide, cycle compresseur régulier, absence de bruit anormal dans le circuit.</li>$sec_txt$,
     $sec_txt$<li><strong>Valider le fonctionnement :</strong> vérifier le comportement du système climatisation : soufflerie froide, cycle compresseur régulier, absence de bruit anormal dans le circuit.</li>$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_conduite_de_climatisation_gestes) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '2094' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_conduite_de_climatisation_gestes : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_conduite_de_climatisation_gestes : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_conduite_de_climatisation_gestes LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '2094' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_conduite_de_climatisation_gestes WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_conduite_de_climatisation_gestes : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '2094';
  END LOOP;
END
$sec_conduite_de_climatisation_gestes$;
