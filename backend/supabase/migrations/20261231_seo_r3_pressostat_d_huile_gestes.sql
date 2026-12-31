-- =============================================================================
-- Migration : Pressostat d'huile, page conseils R3, gestes près d'organes chauds, mobiles ou sous pression
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 805, 1 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : gestes dangereux dans le texte en ligne : main ou visage près d'organes chauds, mobiles ou sous pression, contrôle sous la voiture, circuit ouvert sans contrôle de la pression.
-- RETOUR : 20261231_seo_r3_pressostat_d_huile_gestes.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_pressostat_d_huile_gestes$
DECLARE
  v_total constant integer := 1;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_pressostat_d_huile_gestes (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_pressostat_d_huile_gestes (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-805-S6', 'S6', '8a5d894349dbc88e87489f2bab89dd38', 'dbbbc0118455fa68decc97e3c10424a2', 1,
     $sec_txt$<li><b>Étanchéité du raccord fileté</b> : dès le démarrage moteur, vérifier immédiatement l'absence de suintement d'huile au pied du pressostat. Le couple de serrage constructeur doit être respecté — généralement entre 15 et 25 Nm selon le diamètre du filetage (M10×1 ou M14×1,5 les plus courants). Un serrage excessif risque d'endommager le filetage dans le bloc, un serrage insuffisant provoque une fuite immédiate.</li>$sec_txt$,
     $sec_txt$<li><b>Étanchéité du raccord fileté</b> : dès le démarrage moteur, regarder à distance l'absence de suintement d'huile au pied du pressostat. Le couple de serrage constructeur doit être respecté — généralement entre 15 et 25 Nm selon le diamètre du filetage (M10×1 ou M14×1,5 les plus courants). Un serrage excessif risque d'endommager le filetage dans le bloc, un serrage insuffisant provoque une fuite immédiate.</li>$sec_txt$),
    ('conseil-805-S6', 'S6', '8a5d894349dbc88e87489f2bab89dd38', 'dbbbc0118455fa68decc97e3c10424a2', 2,
     $sec_txt$<li><b>Extinction du voyant huile</b> : mettre le contact, puis démarrer. Le voyant huile (pictogramme huilier rouge) doit s'éteindre en moins de 3 secondes après le démarrage à froid. S'il reste allumé à 1000 tr/min ou plus, la pression d'huile est insuffisante ou le pressostat ne commute pas au bon seuil — seuil typique entre 0,3 et 0,7 bar selon motorisation.</li>$sec_txt$,
     $sec_txt$<li><b>Extinction du voyant huile</b> : mettre le contact, puis démarrer. Le voyant huile (pictogramme huilier rouge) doit s'éteindre en moins de 3 secondes après le démarrage à froid. Si le témoin rouge de pression reste allumé ou revient, coupez aussitôt le moteur en sécurité. Ne poursuivez pas la chauffe et ne redémarrez pas avant diagnostic.</li>$sec_txt$),
    ('conseil-805-S6', 'S6', '8a5d894349dbc88e87489f2bab89dd38', 'dbbbc0118455fa68decc97e3c10424a2', 3,
     $sec_txt$<li><b>Absence de clignotement au ralenti chaud</b> : après 10 à 15 minutes de chauffe, maintenir le ralenti à 750 tr/min. Aucun clignotement du voyant huile ne doit apparaître. Un clignotement au ralenti moteur chaud sur un pressostat neuf indique une pression d'huile réellement basse — vérifier le niveau d'huile, l'état du filtre à huile et la pompe à huile.</li>$sec_txt$,
     $sec_txt$<li><b>Absence de clignotement au ralenti chaud</b> : après 10 à 15 minutes de chauffe, maintenir le ralenti à 750 tr/min. Aucun clignotement du voyant huile ne doit apparaître. En cas de clignotement, coupez aussitôt le moteur en sécurité et ne redémarrez pas avant diagnostic. Faites vérifier le niveau d'huile, l'état du filtre à huile et la pompe à huile.</li>$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_pressostat_d_huile_gestes) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '805' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_pressostat_d_huile_gestes : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_pressostat_d_huile_gestes : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_pressostat_d_huile_gestes LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '805' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_pressostat_d_huile_gestes WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_pressostat_d_huile_gestes : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '805';
  END LOOP;
END
$sec_pressostat_d_huile_gestes$;
