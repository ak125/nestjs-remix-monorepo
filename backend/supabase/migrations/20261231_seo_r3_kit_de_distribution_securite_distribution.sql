-- =============================================================================
-- Migration : Kit de distribution, page conseils R3, soutien du moteur, vis de vilebrequin, gaz et contrôle des fuites
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 307, 6 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : cric et cale de bois proposés sous le moteur ; moteur tourné au vilebrequin sans garantie
--    que le pignon soit maintenu ; essai moteur tournant sans mise en garde suffisante sur les gaz.
--    Fuites : la page faisait regarder sous la voiture pendant que le moteur tourne.
-- RETOUR : 20261231_seo_r3_kit_de_distribution_securite_distribution.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_kit_de_distribution_securite_distribution$
DECLARE
  v_total constant integer := 6;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_kit_de_distribution_securite_distribution (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_kit_de_distribution_securite_distribution (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('242', 'S4_DEPOSE', '898a80b47c81ab0489b0e8555caf17de', '8f820149efeff3dc2e1ddb4e27ad00cd', 1,
     $sec_txt$soutenez d'abord le moteur, par exemple avec un cric et une cale de bois. Il ne doit pas pouvoir bouger.$sec_txt$,
     $sec_txt$faites d'abord soutenir le moteur avec les outils et aux points prévus par le constructeur. Il ne doit pas pouvoir bouger. Sans procédure adaptée, confiez l'intervention à un atelier.$sec_txt$),
    ('242', 'S4_DEPOSE', '898a80b47c81ab0489b0e8555caf17de', '8f820149efeff3dc2e1ddb4e27ad00cd', 2,
     $sec_txt$Desserrez la vis de la <a href="/blog-pieces-auto/conseils/poulie-vilebrequin">poulie de vilebrequin</a> avec l'outil de maintien prévu. Ne bloquez jamais le moteur avec les piges de calage pour cette vis : elles peuvent casser.$sec_txt$,
     $sec_txt$Repérez la vis de la <a href="/blog-pieces-auto/conseils/poulie-vilebrequin">poulie de vilebrequin</a>. Sur certains moteurs, desserrer cette vis peut décaler la distribution. Avant tout desserrage, suivez l'ordre de calage et d'immobilisation prescrit pour votre moteur. Utilisez l'outil de maintien prévu pour reprendre l'effort de desserrage. N'utilisez pas les piges de calage à sa place. Si le maintien du pignon n'est pas garanti, ne desserrez pas la vis et ne faites pas tourner le moteur. Confiez l'intervention à un professionnel. Retirez la poulie seulement au moment prévu par la notice.$sec_txt$),
    ('242', 'S4_DEPOSE', '898a80b47c81ab0489b0e8555caf17de', '8f820149efeff3dc2e1ddb4e27ad00cd', 3,
     $sec_txt$Tournez le moteur à la main, dans son sens de rotation, par la vis du vilebrequin. Amenez-le au point de calage de la notice, puis vérifiez que tous les repères sont alignés.$sec_txt$,
     $sec_txt$Placez le moteur au point de calage au moment et de la façon prévus par la notice, pignon de vilebrequin maintenu comme prescrit. Ensuite, vérifiez que tous les repères sont alignés.$sec_txt$),
    ('243', 'S4_REPOSE', '17ef233fa44e808bb82a45e672228e8e', 'd7e0615e0ad7fa9f71f28ec114ffe50f', 1,
     $sec_txt$<li>Retirez tous les outils de blocage.</li>$sec_txt$,
     $sec_txt$<li>Retirez tous les outils de blocage au moment prévu par la notice.</li>$sec_txt$),
    ('243', 'S4_REPOSE', '17ef233fa44e808bb82a45e672228e8e', 'd7e0615e0ad7fa9f71f28ec114ffe50f', 2,
     $sec_txt$Tournez le moteur à la main de deux tours complets, dans son sens de rotation, par la vis du vilebrequin. Si vous sentez une résistance anormale, arrêtez et cherchez la cause.$sec_txt$,
     $sec_txt$Ne faites tourner le moteur à la main que lorsque la procédure du constructeur le prévoit et que le pignon est maintenu comme prescrit. Suivez cette procédure pour contrôler le calage. En cas de résistance anormale, arrêtez sans forcer.$sec_txt$),
    ('243', 'S4_REPOSE', '17ef233fa44e808bb82a45e672228e8e', 'd7e0615e0ad7fa9f71f28ec114ffe50f', 3,
     $sec_txt$puis remontez les carters et la poulie de vilebrequin.$sec_txt$,
     $sec_txt$puis remontez les carters et la poulie de vilebrequin dans l'ordre de la notice.$sec_txt$),
    ('conseil-307-S5-1771439220654', 'S5', '6ead99a987f1d2c5e8522814b13efc8e', '385f1cb522ef025bbf3555c41ace2987', 1,
     $sec_txt$faites d'abord deux tours complets à la main, dans son sens de rotation, puis vérifiez les repères.$sec_txt$,
     $sec_txt$ne faites tourner le moteur à la main que lorsque la procédure du constructeur le prévoit et que le pignon est maintenu comme prescrit. Suivez cette procédure pour contrôler le calage. En cas de résistance anormale, arrêtez sans forcer.$sec_txt$),
    ('conseil-307-S6', 'S6', '3b84d131d415be7ac07972b3c6767f94', '85b6d900bce7828341075e075cd8912b', 1,
     $sec_txt$le calage a été contrôlé après deux tours à la main$sec_txt$,
     $sec_txt$le calage a été contrôlé selon la procédure du constructeur$sec_txt$),
    ('conseil-307-S6', 'S6', '3b84d131d415be7ac07972b3c6767f94', '85b6d900bce7828341075e075cd8912b', 2,
     $sec_txt$dans un endroit aéré, boîte au point mort et frein serré, démarrez le moteur.$sec_txt$,
     $sec_txt$à l'extérieur, loin des portes et des fenêtres, boîte au point mort et frein serré, démarrez le moteur. Ne le faites jamais dans un garage, même porte ouverte : les gaz d'échappement peuvent tuer.$sec_txt$),
    ('conseil-307-S6', 'S6', '3b84d131d415be7ac07972b3c6767f94', '85b6d900bce7828341075e075cd8912b', 3,
     $sec_txt$<li><b>Fuites</b> : regardez autour de la pompe à eau et sous la voiture, sans approcher les mains des pièces qui tournent. Si du liquide coule, coupez le moteur.</li>
<li><b>Température</b> : elle doit rester normale. Si l'aiguille monte dans le rouge, arrêtez le moteur et laissez-le refroidir.</li>$sec_txt$,
     $sec_txt$<li><b>Température</b> : dès le démarrage, surveillez la température. Si elle devient anormale ou si vous voyez du liquide couler, coupez aussitôt le moteur. Laissez-le refroidir.</li>
<li><b>Fuites</b> : pour rechercher une fuite, immobilisez la voiture et coupez le moteur. Depuis le côté, regardez le sol sous la voiture sans vous glisser dessous. Contrôlez visuellement le pourtour de la pompe à eau sans toucher aux pièces chaudes ni vous approcher du ventilateur. En cas de fuite, ne redémarrez pas et faites contrôler le circuit. Ne vous glissez jamais sous une voiture dont le moteur tourne.</li>$sec_txt$),
    ('conseil-307-S8-1771439258376', 'S8', 'bcfc210aba321ab9513f267f6ba907bf', '753ddee7f76626febb81c18d56a9fb9e', 1,
     $sec_txt$Faites ensuite deux tours à la main et vérifiez que les piges se remettent sans forcer.$sec_txt$,
     $sec_txt$Ne faites tourner le moteur à la main que lorsque la procédure du constructeur le prévoit et que le pignon est maintenu comme prescrit. Suivez cette procédure pour contrôler le calage. En cas de résistance anormale, arrêtez sans forcer.$sec_txt$),
    ('conseil-307-S_GARAGE-1775519653930', 'S_GARAGE', '142da047ac57b56e908fa5c1bbb49989', 'ed92ca53937c9a791fc4e7844ca17780', 1,
     $sec_txt$les repères ne sont plus alignés après deux tours à la main$sec_txt$,
     $sec_txt$les repères ne sont plus alignés au contrôle du calage$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_kit_de_distribution_securite_distribution) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '307' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_kit_de_distribution_securite_distribution : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_kit_de_distribution_securite_distribution : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_kit_de_distribution_securite_distribution LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '307' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_kit_de_distribution_securite_distribution WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_kit_de_distribution_securite_distribution : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '307';
  END LOOP;
END
$sec_kit_de_distribution_securite_distribution$;
