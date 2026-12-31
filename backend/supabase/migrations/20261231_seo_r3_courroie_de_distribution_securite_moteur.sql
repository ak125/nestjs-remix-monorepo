-- =============================================================================
-- Migration : Courroie de distribution, page conseils R3, soutien du moteur, vis de vilebrequin, gaz d'échappement
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 306, 4 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : cric et cale de bois proposés sous le moteur ; moteur tourné au vilebrequin sans garantie
--    que le pignon soit maintenu ; essai moteur tournant sans mise en garde suffisante sur les gaz.
-- RETOUR : 20261231_seo_r3_courroie_de_distribution_securite_moteur.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_courroie_de_distribution_securite_moteur$
DECLARE
  v_total constant integer := 4;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_courroie_de_distribution_securite_moteur (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_courroie_de_distribution_securite_moteur (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('237', 'S4_DEPOSE', '132da9da48e713230771b1d6eb544eb8', '576f51af1ace91cb031176040287f140', 1,
     $sec_txt$soutenez d'abord le moteur par-dessous, avec un cric et une cale de bois.$sec_txt$,
     $sec_txt$faites d'abord soutenir le moteur avec les outils et aux points prévus par le constructeur.$sec_txt$),
    ('237', 'S4_DEPOSE', '132da9da48e713230771b1d6eb544eb8', '576f51af1ace91cb031176040287f140', 2,
     $sec_txt$Retirez la <a href="/pieces/poulie-vilebrequin-3213.html">poulie de vilebrequin</a>. Pour desserrer sa vis, retenez-la avec l'outil de blocage prévu, jamais avec les outils de calage : ils peuvent casser.$sec_txt$,
     $sec_txt$Repérez la vis de la <a href="/pieces/poulie-vilebrequin-3213.html">poulie de vilebrequin</a>. Sur certains moteurs, desserrer cette vis peut décaler la distribution. Avant tout desserrage, suivez l'ordre de calage et d'immobilisation prescrit pour votre moteur. Utilisez l'outil de maintien prévu pour reprendre l'effort de desserrage. N'utilisez pas les piges de calage à sa place. Si le maintien du pignon n'est pas garanti, ne desserrez pas la vis et ne faites pas tourner le moteur. Confiez l'intervention à un professionnel. Retirez la poulie seulement au moment prévu par la notice.$sec_txt$),
    ('237', 'S4_DEPOSE', '132da9da48e713230771b1d6eb544eb8', '576f51af1ace91cb031176040287f140', 3,
     $sec_txt$Tournez le moteur lentement, à la main, par le vilebrequin et dans son sens normal, jusqu'aux repères de calage. Posez les outils de calage du constructeur.$sec_txt$,
     $sec_txt$Placez le moteur au point de calage au moment et de la façon prévus par la notice, pignon de vilebrequin maintenu comme prescrit. Posez les outils de calage du constructeur.$sec_txt$),
    ('238', 'S4_REPOSE', 'a38492134108fb8b325d4c0f61646caf', '2152cb2bd9399e629e317e058267aded', 1,
     $sec_txt$Retirez tous les outils de calage. Faites faire deux tours complets au vilebrequin, lentement, à la main et dans son sens normal. Si vous sentez une résistance, arrêtez : ne forcez pas.$sec_txt$,
     $sec_txt$Retirez tous les outils de calage au moment prévu par la notice. Ne faites tourner le moteur à la main que lorsque la procédure du constructeur le prévoit et que le pignon est maintenu comme prescrit. Suivez cette procédure pour contrôler le calage. En cas de résistance anormale, arrêtez sans forcer.$sec_txt$),
    ('238', 'S4_REPOSE', 'a38492134108fb8b325d4c0f61646caf', '2152cb2bd9399e629e317e058267aded', 2,
     $sec_txt$Remontez les carters, le support moteur et la poulie de vilebrequin.$sec_txt$,
     $sec_txt$Remontez les carters, le support moteur et la poulie de vilebrequin dans l'ordre de la notice.$sec_txt$),
    ('conseil-306-S5-1771439208648', 'S5', '6677a2656dff54a765f84123424ce468', 'ba139cab21d7f8107e978566c327835c', 1,
     $sec_txt$<b>Oublier les deux tours à la main</b> : ils montrent une erreur de calage avant que le démarreur casse le moteur.$sec_txt$,
     $sec_txt$<b>Oublier de contrôler le calage</b> : une erreur de calage peut casser le moteur dès le démarrage. Ne faites tourner le moteur à la main que lorsque la procédure du constructeur le prévoit et que le pignon est maintenu comme prescrit. Suivez cette procédure pour contrôler le calage. En cas de résistance anormale, arrêtez sans forcer.$sec_txt$),
    ('conseil-306-S6-20260301', 'S6', 'f775c3bce0e41888d8475a66f2d6c553', 'e47a17bd5b73477172e8345bac9c1d26', 1,
     $sec_txt$le moteur a fait deux tours à la main et tous les repères sont en face$sec_txt$,
     $sec_txt$le calage a été contrôlé selon la procédure du constructeur et tous les repères sont en face$sec_txt$),
    ('conseil-306-S6-20260301', 'S6', 'f775c3bce0e41888d8475a66f2d6c553', 'e47a17bd5b73477172e8345bac9c1d26', 2,
     $sec_txt$dans un endroit aéré, boîte au point mort et frein serré, démarrez le moteur.$sec_txt$,
     $sec_txt$à l'extérieur, loin des portes et des fenêtres, boîte au point mort et frein serré, démarrez le moteur. Ne le faites jamais dans un garage, même porte ouverte : les gaz d'échappement peuvent tuer.$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_courroie_de_distribution_securite_moteur) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '306' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_courroie_de_distribution_securite_moteur : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_courroie_de_distribution_securite_moteur : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_courroie_de_distribution_securite_moteur LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '306' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_courroie_de_distribution_securite_moteur WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_courroie_de_distribution_securite_moteur : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '306';
  END LOOP;
END
$sec_courroie_de_distribution_securite_moteur$;
