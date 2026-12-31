-- =============================================================================
-- Migration : Répartiteur de frein, page conseils R3, arrêt en sécurité et pièces en mouvement
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 73, 1 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- La page dit de couper le moteur, de regarder une pièce qui tourne ou d'engager la marche arrière sans dire comment le faire sans danger.
-- RETOUR : 20261231_seo_r3_repartiteur_de_frein_arret_moteur_suite.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_repartiteur_de_frein_arret_moteur_suite$
DECLARE
  v_total constant integer := 1;
  v_avant integer;
  v_apres integer;
  v_texte text;
  v_ecrit text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_repartiteur_de_frein_arret_moteur_suite (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_repartiteur_de_frein_arret_moteur_suite (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('281bc587-b2b5-4479-8e1f-e3dd40ad682f', 'S6', '660f8edd7bacf6d76611518399d5a56a', '9bc426c66d01995beb3005471f721f41', 1,
     $sec_txt$<li>Pomper la pédale de frein : fermeté après 3 à 5 appuis</li>
</ul>
<h4>Essai routier progressif</h4>
<ul>
<li>Freinage doux à 10 km/h : le véhicule doit freiner droit sans blocage arrière</li>
<li>Freinage appuyé à 50 km/h : l'arrière ne doit pas décrocher avant l'avant</li>
<li>Freinage d'urgence sur route dégagée : répartition correcte (pas de survirage au freinage)</li>
</ul>
<div class="warning-box"><strong>⚠️ Arrêter immédiatement si :</strong> blocage des roues arrière avant les avant, pédale molle, fuite de liquide, tirage au freinage.</div>$sec_txt$,
     $sec_txt$</ul>
<div class="warning-box"><strong>⚠️ Avant tout essai.</strong> Si la pédale est molle, si du liquide de frein fuit ou si le freinage vous paraît anormal, ne déplacez pas la voiture. Faites-la remorquer en atelier. Après l'intervention, faites contrôler le freinage par un professionnel selon la procédure du constructeur avant de reprendre la route. Ne faites pas d'essai de freinage d'urgence sur la voie publique.</div>
<div class="warning-box"><strong>⚠️ En roulant.</strong> Si une anomalie apparaît en roulant, notamment une fuite, une pédale molle, un blocage de roue ou une voiture qui tire au freinage, arrêtez-vous dès que vous pouvez le faire en sécurité. Ne repartez pas. Faites remorquer la voiture.</div>$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_repartiteur_de_frein_arret_moteur_suite) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '73' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_repartiteur_de_frein_arret_moteur_suite : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_repartiteur_de_frein_arret_moteur_suite : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_repartiteur_de_frein_arret_moteur_suite LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '73' AND c.sgc_section_type::text = r.section AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_repartiteur_de_frein_arret_moteur_suite WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_repartiteur_de_frein_arret_moteur_suite : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte
      WHERE sgc_id::text = r.id AND sgc_pg_id::text = '73' AND sgc_section_type::text = r.section AND md5(sgc_content) = r.md5_avant
      RETURNING md5(sgc_content) INTO STRICT v_ecrit;
    IF v_ecrit IS DISTINCT FROM r.md5_apres THEN
      RAISE EXCEPTION 'sec_repartiteur_de_frein_arret_moteur_suite : texte relu après écriture différent du texte prévu pour la ligne % ; rien n''est écrit', r.id;
    END IF;
  END LOOP;
END
$sec_repartiteur_de_frein_arret_moteur_suite$;
