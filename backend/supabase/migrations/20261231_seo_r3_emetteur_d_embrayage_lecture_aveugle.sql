-- =============================================================================
-- Migration : Émetteur d'embrayage, page conseils R3, consignes dangereuses signalées par la lecture à l'aveugle
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 234, 5 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : frein électrique, purge, voyant de frein rouge, moteur tourné à la main, moteur mal soutenu, contact coupé en roulant, airbag, liquide de frein.
-- RETOUR : 20261231_seo_r3_emetteur_d_embrayage_lecture_aveugle.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_emetteur_d_embrayage_lecture_aveugle$
DECLARE
  v_total constant integer := 5;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_emetteur_d_embrayage_lecture_aveugle (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_emetteur_d_embrayage_lecture_aveugle (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('167', 'S4_DEPOSE', '7d9057b266a9397814525ded3424eb41', '4f3cb906a37e02065498f0b4aa57b6fe', 1,
     $sec_txt$1. <b>Vidangez le circuit</b> — aspirez le liquide de frein du réservoir avec une seringue. Placez un bac sous l'émetteur.$sec_txt$,
     $sec_txt$1. <b>Identifiez le réservoir</b> — avant de retirer du liquide, identifiez le réservoir selon la notice. S'il alimente aussi les freins ou en cas de doute, ne retirez aucun liquide et confiez l'intervention à un professionnel. Placez un bac sous l'émetteur.$sec_txt$),
    ('168', 'S4_REPOSE', '37ac787b6c2db2f0f2eab6eb91f78bdd', '22e2cfe5a55818c9b70933940cff8824', 1,
     $sec_txt$malgré un émetteur neuf. Ayez à disposition du liquide de frein DOT4 neuf et soit un assistant, soit un purgeur automatique.$sec_txt$,
     $sec_txt$malgré un émetteur neuf.$sec_txt$),
    ('168', 'S4_REPOSE', '37ac787b6c2db2f0f2eab6eb91f78bdd', '22e2cfe5a55818c9b70933940cff8824', 2,
     $sec_txt$Remplissez le réservoir de <b>liquide de frein DOT4</b> jusqu'au niveau MAX. Ne mélangez pas avec du DOT3 ni avec du liquide usagé.</li>
  <li>Purgez le circuit hydraulique d'embrayage par la vis de purge du récepteur (cylindre récepteur ou butée concentrique) : appuyez sur la pédale, ouvrez la vis, fermez avant de relâcher. Répétez jusqu'à obtenir un jet de liquide sans bulle d'air.$sec_txt$,
     $sec_txt$Faites utiliser le liquide et la procédure de purge prescrits pour votre véhicule.$sec_txt$),
    ('168', 'S4_REPOSE', '37ac787b6c2db2f0f2eab6eb91f78bdd', '22e2cfe5a55818c9b70933940cff8824', 3,
     $sec_txt$Effectuez un essai routier en démarrant sur à-plat puis en côte pour confirmer l'absence de patinage et la réponse précise du débrayage.$sec_txt$,
     $sec_txt$Si le réservoir est commun, faites contrôler le freinage en atelier avant de reprendre la route. Ne roulez pas si la pédale est molle, s'enfonce ou ne devient ferme qu'après plusieurs appuis.$sec_txt$),
    ('783', 'S7', 'd6cefe7769bb4b6766b406c9ea320c6f', 'c15b5ff879e5307bbb53980092ba3c1b', 1,
     $sec_txt$La purge se fait comme un circuit de frein : bocal plein → pédale pompée → vis de purge ouverte sur le récepteur → fermer quand le liquide coule sans bulle.$sec_txt$,
     $sec_txt$Faites effectuer la purge selon la procédure et avec le matériel prescrits pour votre véhicule.$sec_txt$),
    ('784', 'S8', '8f01c45f3d3f5cc8336d33e34f76fd2f', '49209c3cf9a480447d31a9e4e66c1fd6', 1,
     $sec_txt$Temporairement en complétant le niveau, mais le risque de perte totale d'embrayage est réel. Intervention à prévoir rapidement.$sec_txt$,
     $sec_txt$Non. Vous risquez de ne plus pouvoir débrayer. Sur certains véhicules, les freins utilisent le même réservoir : une fuite peut aussi les priver de liquide. Faites remorquer la voiture et réparer la fuite.$sec_txt$),
    ('782', 'S6', '22a3886ef5892498a74d8b52eea8b705', '63c4deed69e8ae936ccbf82ce377ecce', 1,
     $sec_txt$<li><strong>Essai routier</strong> : vérifiez le point de patinage, la progressivité du débrayage et l'absence de vibration en démarrage en côte.</li>
<li><strong>Niveau de liquide</strong> : complétez après l'essai si nécessaire. Le niveau se stabilise après quelques actionnements.</li>$sec_txt$,
     $sec_txt$<li><strong>Avant de rouler</strong> : Avant tout déplacement, faites vérifier le niveau de liquide selon la notice et l'absence de fuite. Si le niveau est insuffisant ou baisse, si une fuite est suspectée ou si une pédale reste molle ou s'enfonce anormalement, ne roulez pas. Faites contrôler le véhicule.</li>
<li><strong>Essai</strong> : Si le réservoir est commun, faites aussi contrôler le freinage en atelier avant tout essai. Une fois ces contrôles satisfaisants, faites vérifier sur sol plat la progressivité du débrayage et l'absence de vibrations.</li>$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_emetteur_d_embrayage_lecture_aveugle) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '234' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_emetteur_d_embrayage_lecture_aveugle : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_emetteur_d_embrayage_lecture_aveugle : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_emetteur_d_embrayage_lecture_aveugle LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '234' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_emetteur_d_embrayage_lecture_aveugle WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_emetteur_d_embrayage_lecture_aveugle : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '234';
  END LOOP;
END
$sec_emetteur_d_embrayage_lecture_aveugle$;
