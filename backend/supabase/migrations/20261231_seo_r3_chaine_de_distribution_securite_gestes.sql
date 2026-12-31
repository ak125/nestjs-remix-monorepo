-- =============================================================================
-- Migration : Chaîne de distribution, page conseils R3, gestes dangereux
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 1123, 3 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : ces pages faisaient passer sous une voiture moteur en marche, ouvrir le circuit moteur chaud,
--    chercher une fuite à la main moteur en marche, soutenir un moteur ou une boîte sans point prévu, ou défaire le calage.
-- RETOUR : 20261231_seo_r3_chaine_de_distribution_securite_gestes.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_chaine_de_distribution_securite_gestes$
DECLARE
  v_total constant integer := 3;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_chaine_de_distribution_securite_gestes (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_chaine_de_distribution_securite_gestes (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('537', 'S4_DEPOSE', '2b779e1c849e298d644437a4bfdb7487', '2c64cddc648a125993811128113f19dd', 1,
     $sec_txt$<br>-&nbsp;<b><a href="/pieces/poulie-vilebrequin-3213.html">Démontez la poulie de vilebrequin</a></b>.<br>$sec_txt$,
     $sec_txt$<br>- Repérez la vis de la <b><a href="/pieces/poulie-vilebrequin-3213.html">poulie de vilebrequin</a></b>. Sur certains moteurs, desserrer cette vis peut décaler la distribution. Avant tout desserrage, suivez l'ordre de calage et d'immobilisation prescrit pour votre moteur. Utilisez l'outil de maintien prévu pour reprendre l'effort de desserrage. N'utilisez pas les piges de calage à sa place. Si le maintien du pignon n'est pas garanti, ne desserrez pas la vis et ne faites pas tourner le moteur. Confiez l'intervention à un professionnel. Suivez l'ordre de la notice, même s'il est différent de cette liste. Retirez la poulie seulement au moment qu'elle prévoit.<br>$sec_txt$),
    ('537', 'S4_DEPOSE', '2b779e1c849e298d644437a4bfdb7487', '2c64cddc648a125993811128113f19dd', 2,
     $sec_txt$<br>- Vidanger l'huile moteur et le liquide de refroidissement.$sec_txt$,
     $sec_txt$<br>- Moteur complètement froid, vidanger l'huile moteur et le liquide de refroidissement.$sec_txt$),
    ('537', 'S4_DEPOSE', '2b779e1c849e298d644437a4bfdb7487', '2c64cddc648a125993811128113f19dd', 3,
     $sec_txt$<br>- Levez et calez le véhicule.$sec_txt$,
     $sec_txt$<br>- Levez le véhicule et posez-le sur des chandelles, aux points prévus par le constructeur.$sec_txt$),
    ('537', 'S4_DEPOSE', '2b779e1c849e298d644437a4bfdb7487', '2c64cddc648a125993811128113f19dd', 4,
     $sec_txt$<br>- Desserrez la fixation de la&nbsp;<b>roue dentée de vilebrequin</b>.$sec_txt$,
     $sec_txt$<br>- Desserrez la fixation de la&nbsp;<b>roue dentée de vilebrequin</b> au moment prévu par la notice, en retenant la roue avec l'outil de maintien prévu. La pige de calage sert au positionnement. Pour desserrer ou serrer, utilisez l'outil de maintien prévu par le constructeur. Sans cet outil, confiez l'intervention à un professionnel.$sec_txt$),
    ('537', 'S4_DEPOSE', '2b779e1c849e298d644437a4bfdb7487', '2c64cddc648a125993811128113f19dd', 5,
     $sec_txt$<br>- Redescendre le véhicule.<br>- Immobilisez l'arbre à cames$sec_txt$,
     $sec_txt$<br>- Roue déposée, maintenez le véhicule sur des appuis sûrs aux points prescrits. Ne le reposez pas au sol sans sa roue. Si la hauteur doit changer, confiez cette opération à un atelier équipé.<br>- Immobilisez l'arbre à cames$sec_txt$),
    ('537', 'S4_DEPOSE', '2b779e1c849e298d644437a4bfdb7487', '2c64cddc648a125993811128113f19dd', 6,
     $sec_txt$<br>- Levez le véhicule.<br>- Immobilisez le vilebrequin$sec_txt$,
     $sec_txt$<br>- Immobilisez le vilebrequin$sec_txt$),
    ('537', 'S4_DEPOSE', '2b779e1c849e298d644437a4bfdb7487', '2c64cddc648a125993811128113f19dd', 7,
     $sec_txt$<br>- Redescendre le véhicule.<br>- Desserrez les fixations du carter$sec_txt$,
     $sec_txt$<br>- Desserrez les fixations du carter$sec_txt$),
    ('538', 'S4_REPOSE', 'cf2d29ceb2313f681d2bc620598f229d', '5d3a2e21e53f02c44db0ee90a3a9852c', 1,
     $sec_txt$Serrez ensuite la fixation de la <b>roue dentée de vilebrequin</b>.$sec_txt$,
     $sec_txt$Serrez ensuite la fixation de la <b>roue dentée de vilebrequin</b> en retenant la roue avec l'outil de maintien prévu, jamais avec une pige de calage.$sec_txt$),
    ('538', 'S4_REPOSE', 'cf2d29ceb2313f681d2bc620598f229d', '5d3a2e21e53f02c44db0ee90a3a9852c', 2,
     $sec_txt$Démarrez et vérifiez l'absence$sec_txt$,
     $sec_txt$Contrôlez le calage selon la procédure du constructeur avant de démarrer. Démarrez le moteur à l'extérieur, loin des portes et des fenêtres. Ne le faites jamais dans un garage, même porte ouverte : les gaz d'échappement peuvent tuer. Vérifiez l'absence$sec_txt$),
    ('conseil-1123-S6-20260301', 'S6', 'afad358a84ba21418fae333f3f2655d2', 'b909b19a054378bf81dd4d2a3cdae051', 1,
     $sec_txt$<li>Vérifiez le calage de la distribution en positionnant le moteur au PMH (point mort haut) du cylindre 1 et confirmez l'alignement des repères sur les pignons d'arbre à cames et vilebrequin.$sec_txt$,
     $sec_txt$<li>Avant toute rotation du moteur, contrôlez le niveau d'huile et retirez les piges de calage au moment prévu par la notice.</li>
  <li>Avant de refermer les carters, contrôlez le calage de la distribution et l'alignement des repères sur les pignons d'arbre à cames et de vilebrequin. Ne faites tourner le moteur à la main que lorsque la procédure du constructeur le prévoit et que le pignon est maintenu comme prescrit. Suivez cette procédure pour contrôler le calage. En cas de résistance anormale, arrêtez sans forcer.$sec_txt$),
    ('conseil-1123-S6-20260301', 'S6', 'afad358a84ba21418fae333f3f2655d2', 'b909b19a054378bf81dd4d2a3cdae051', 2,
     $sec_txt$Démarrez le moteur et écoutez pendant 10 secondes à froid :$sec_txt$,
     $sec_txt$Démarrez le moteur à l'extérieur, loin des portes et des fenêtres. Ne le faites jamais dans un garage, même porte ouverte : les gaz d'échappement peuvent tuer. Écoutez pendant 10 secondes à froid :$sec_txt$),
    ('conseil-1123-S6-20260301', 'S6', 'afad358a84ba21418fae333f3f2655d2', 'b909b19a054378bf81dd4d2a3cdae051', 3,
     $sec_txt$après 15 minutes de chauffe.$sec_txt$,
     $sec_txt$après 15 minutes de chauffe, une fois le moteur arrêté.$sec_txt$),
    ('conseil-1123-S6-20260301', 'S6', 'afad358a84ba21418fae333f3f2655d2', 'b909b19a054378bf81dd4d2a3cdae051', 4,
     $sec_txt$Contrôlez la tension du tendeur hydraulique : après le premier démarrage, la pression d'huile doit tendre automatiquement la chaîne — aucun jeu excessif visible.$sec_txt$,
     $sec_txt$Avant de démarrer, contrôlez le niveau d'huile et vérifiez que les carters sont remontés et les outils retirés. Ne faites pas tourner le moteur carter ouvert pour observer la chaîne. Confiez le contrôle du tendeur à un atelier.$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_chaine_de_distribution_securite_gestes) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '1123' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_chaine_de_distribution_securite_gestes : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_chaine_de_distribution_securite_gestes : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_chaine_de_distribution_securite_gestes LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '1123' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_chaine_de_distribution_securite_gestes WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_chaine_de_distribution_securite_gestes : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '1123';
  END LOOP;
END
$sec_chaine_de_distribution_securite_gestes$;
