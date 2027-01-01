-- =============================================================================
-- Migration : Kit de chaîne de distribution, page conseils R3, bruits, pression d'huile et pignons
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 1389, 4 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- La page classe le cliquetis comme signe le plus courant, sans source, et demande au lecteur de monter les pignons.
-- Elle attend un manque d'huile connu pour contrôler la pression. Phrases de Codex, VERDICT-CODEX-groupe-fiche-137.md et -137-v2.md.
-- RETOUR : 20261231_seo_r3_kit_de_chaine_textes_accord_fiche.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_kit_de_chaine_textes_accord_fiche$
DECLARE
  v_total constant integer := 4;
  v_avant integer;
  v_apres integer;
  v_texte text;
  v_ecrit text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_kit_de_chaine_textes_accord_fiche (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_kit_de_chaine_textes_accord_fiche (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('600', 'S2', '889886686503b8f3784b420eeccbfd15', '6398d004e16cf8bd1c430ab30cfd5810', 1,
     $sec_txt$Le plus souvent, le constructeur ne fixe pas d'échéance : suivez le carnet d'entretien et restez attentif aux bruits du moteur.$sec_txt$,
     $sec_txt$Suivez le carnet d'entretien et le programme prévu par le constructeur, et restez attentif aux bruits du moteur.$sec_txt$),
    ('600', 'S2', '889886686503b8f3784b420eeccbfd15', '6398d004e16cf8bd1c430ab30cfd5810', 2,
     $sec_txt$Si le bruit revient à chaque démarrage ou dure plus longtemps, la chaîne, le tendeur ou les guides peuvent être usés.$sec_txt$,
     $sec_txt$La chaîne, le tendeur ou les guides peuvent aussi être usés. Faites contrôler ce bruit sans attendre qu'il se reproduise.$sec_txt$),
    ('conseil-1389-S3-1771439220116', 'S3', '3ba1a5bc2be0724ebcc9fe026674ecdb', 'a870d13fe2fd18784d8ae54d13858ef3', 1,
     $sec_txt$faites contrôler la pompe à huile et le filtre si la chaîne a manqué d'huile. Un kit neuf ne corrige pas une pression trop basse.$sec_txt$,
     $sec_txt$avant de remplacer le kit, l'atelier vérifie la lubrification du moteur. Il contrôle la pression d'huile selon la procédure et les valeurs du constructeur, au stade prévu pour ce moteur. Si la pression est insuffisante, il en recherche la cause, notamment du côté de la pompe et du filtre, et la corrige avant la remise en service. Un kit neuf ne corrige pas une pression trop basse.$sec_txt$),
    ('conseil-1389-S5-1771439220160', 'S5', '9b948d7ab91b3c5544a32540685f1e31', '08bf1f853e7c467fde1eee3c4a87a4ec', 1,
     $sec_txt$<b>Attendre alors que le moteur cliquette au démarrage</b> : une chaîne détendue peut sauter sur un pignon et décaler la distribution → faites contrôler la distribution dès que le bruit revient.$sec_txt$,
     $sec_txt$<b>Attendre alors que le moteur cliquette au démarrage</b> : une chaîne détendue peut sauter sur un pignon et décaler la distribution → faites contrôler la distribution dès le premier bruit inhabituel.$sec_txt$),
    ('conseil-1389-S5-1771439220160', 'S5', '9b948d7ab91b3c5544a32540685f1e31', '08bf1f853e7c467fde1eee3c4a87a4ec', 2,
     $sec_txt$retirez-la après avoir posé la chaîne et serré le tendeur.$sec_txt$,
     $sec_txt$l'atelier la retire au moment indiqué par la notice du moteur.$sec_txt$),
    ('conseil-1389-S5-1771439220160', 'S5', '9b948d7ab91b3c5544a32540685f1e31', '08bf1f853e7c467fde1eee3c4a87a4ec', 3,
     $sec_txt$→ montez toutes les pièces du kit.$sec_txt$,
     $sec_txt$→ l'atelier remplace le tendeur et les guides avec la chaîne.$sec_txt$),
    ('conseil-1389-S8-1771439220251', 'S8', '04b690f50038cecc992e4ec62c31a75e', '957b7507240d9b0c082099ef714574ec', 1,
     $sec_txt$Un cliquetis métallique qui revient au démarrage à froid est le signe le plus courant. Un voyant moteur, des à-coups ou une perte de puissance peuvent s'y ajouter. Seul un contrôle permet de décider, car d'autres pièces font un bruit proche.$sec_txt$,
     $sec_txt$Un cliquetis métallique au démarrage à froid peut avoir plusieurs causes. Faites contrôler tout bruit inhabituel sans attendre qu'il se reproduise. Un voyant moteur, des à-coups ou une perte de puissance peuvent aussi alerter. Seul un contrôle permet de décider.$sec_txt$),
    ('conseil-1389-S8-1771439220251', 'S8', '04b690f50038cecc992e4ec62c31a75e', '957b7507240d9b0c082099ef714574ec', 2,
     $sec_txt$Suivez le carnet d'entretien : le plus souvent, il ne donne pas d'échéance pour la chaîne.$sec_txt$,
     $sec_txt$Suivez le carnet d'entretien et le programme prévu par le constructeur.$sec_txt$),
    ('conseil-1389-S8-1771439220251', 'S8', '04b690f50038cecc992e4ec62c31a75e', '957b7507240d9b0c082099ef714574ec', 3,
     $sec_txt$Oui pour le tendeur et les guides : ils travaillent avec la chaîne et s'usent aussi. Montez également les pignons quand le kit les contient, et changez toujours un pignon aux dents usées.$sec_txt$,
     $sec_txt$Oui pour le tendeur et les guides : ils travaillent avec la chaîne et s'usent aussi. L'atelier suit la procédure du constructeur pour le remplacement des pignons et ne réutilise pas un pignon aux dents usées.$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_kit_de_chaine_textes_accord_fiche) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '1389' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_kit_de_chaine_textes_accord_fiche : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_kit_de_chaine_textes_accord_fiche : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_kit_de_chaine_textes_accord_fiche LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '1389' AND c.sgc_section_type::text = r.section AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_kit_de_chaine_textes_accord_fiche WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_kit_de_chaine_textes_accord_fiche : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte
      WHERE sgc_id::text = r.id AND sgc_pg_id::text = '1389' AND sgc_section_type::text = r.section AND md5(sgc_content) = r.md5_avant
      RETURNING md5(sgc_content) INTO STRICT v_ecrit;
    IF v_ecrit IS DISTINCT FROM r.md5_apres THEN
      RAISE EXCEPTION 'sec_kit_de_chaine_textes_accord_fiche : texte relu après écriture différent du texte prévu pour la ligne % ; rien n''est écrit', r.id;
    END IF;
  END LOOP;
END
$sec_kit_de_chaine_textes_accord_fiche$;
