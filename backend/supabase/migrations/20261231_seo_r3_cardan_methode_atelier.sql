-- =============================================================================
-- Migration : Cardan, page conseils R3, méthode complète, travail à confier à un atelier
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 13, 4 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- Demande de Fafa du 31 déc. 2026 : expliquer la méthode, confirmer « professionnel, en atelier ».
-- Les consignes de sécurité déjà en base gardent chaque condition et chaque interdiction ; seule la forme du verbe change.
-- RETOUR : 20261231_seo_r3_cardan_methode_atelier.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_cardan_methode_atelier$
DECLARE
  v_total constant integer := 4;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_cardan_methode_atelier (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_cardan_methode_atelier (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('49', 'S4_DEPOSE', '4956b4fdeeb56528a7503d3c41862a47', '786f2e1d22a1fe26bfc25874d62be06e', 1,
     $sec_txt$<p class="text-sm mb-3">📖 Avant de démonter, consultez la <a href="/reference-auto/cardan">fiche technique Cardan</a> pour connaître les spécifications.</p>
- Garez la voiture sur un sol plat et stable, puis calez les roues qui restent au sol. Levez-la aux points de levage prévus et posez-la tout de suite sur des chandelles. Ne travaillez jamais dessous si elle tient avec le cric seul.<br>- Démontez la roue.<br>- Vidanger la boîte de vitesses.<br>- Dévissez l'écrou ou lavis centrale qui maintien le <b>cardan</b> dans le moyeu de roue.<br>- Dans le cas d'un écrou frein à goupille il faut démontez la goupille puis l'écrou.<br>- Démontez le <b>cardan </b>côté roue.<br>- Si le cardan est vissé côté boîte de vitesses, desserrez les vis de fixation du <b>cardan</b> côté boîte de vitesses.<br>- Retirer le <b>cardan</b>.<br>- Dans le cas où le <b>cardan</b> n'est pas vissé à la boîte de vitesse ou au différentiel&nbsp;:<br>- Selon le montage, le bras de suspension peut rester sous tension même roue levée. Avant de desserrer une fixation du bras, faites identifier et maîtriser ces efforts avec la méthode et l'outillage du constructeur. Sans cette garantie, ne désaccouplez rien et confiez le véhicule à un atelier.<br>- Désaccoupler le <b><a href="/pieces/bras-de-suspension-273.html">bras de suspension</a></b>, si nécessaire.<br>- Écarter la fusée d'essieu.<br>- Désaccoupler la <b>tête de cardan </b>du moyeu.<br>- Retirez le <b>cardan</b> en désaccouplant l'autre extrémité côté boîte de vitesse ou différentiel.<br>- Il existe des modèles où le <b>cardan</b> est soutenu par un pallier à roulement, situé au milieu et fixé au bloc moteur il faut le démontez afin de sortir le <b>cardan</b>.$sec_txt$,
     $sec_txt$<p><strong>À faire par un professionnel, en atelier.</strong> Voici les principales étapes en atelier. L'ordre exact, les outils et les couples de serrage sont ceux de la procédure du constructeur pour le véhicule.</p>
<p class="text-sm mb-3">📖 Avant de démonter, consultez la <a href="/reference-auto/cardan">fiche technique Cardan</a> pour connaître les spécifications.</p>
<ol>
<li><b>Identifier le montage.</b> Côté boîte de vitesses, le <b>cardan</b> est soit vissé sur une bride, soit emboîté et retenu par un anneau d'arrêt. Certains cardans passent aussi dans un palier à roulement, fixé au bloc moteur.</li>
<li><b>Immobiliser la voiture</b> sur un sol plat et stable selon la procédure du constructeur. Caler les roues qui restent au sol avant tout effort sur la fixation du moyeu ou tout levage.</li>
<li><b>Débloquer le moyeu, lever la voiture et déposer la roue.</b> Respecter l'ordre de déblocage et de levage prévu pour ce véhicule. Pour débloquer l'écrou ou la vis de moyeu, retirer d'abord la goupille ou le frein d'écrou, s'il y en a un, puis retenir le moyeu comme le prévoit le constructeur, car le serrage est très fort. Lever la voiture aux points de levage prévus et la poser tout de suite sur des chandelles. Ne jamais travailler dessous si elle tient avec le cric seul.</li>
<li><b>Prévoir l'écoulement d'huile.</b> Vidanger la boîte de vitesses si la procédure le demande. Dans tous les cas, placer un bac sous la sortie du cardan : de l'huile peut couler.</li>
<li><b>Dégager le moyeu.</b> Débrancher ou écarter le capteur ABS s'il gêne. Si l'étrier de frein doit être retiré, l'accrocher à un support : il ne doit jamais pendre au bout de son flexible.</li>
<li><b>Libérer la suspension.</b> Selon le montage, le bras de suspension peut rester sous tension même roue levée. Avant de desserrer une fixation du bras, identifier et maîtriser ces efforts avec la méthode et l'outillage du constructeur. Sans cette garantie, ne rien désaccoupler et confier le véhicule à un atelier équipé pour cette opération. Une fois ces efforts maîtrisés, désaccoupler le <b><a href="/pieces/bras-de-suspension-273.html">bras de suspension</a></b> ou sa rotule, si nécessaire, puis écarter la fusée d'essieu.</li>
<li><b>Sortir le cardan du moyeu.</b> Retirer l'écrou ou la vis, puis pousser la tête de cardan hors du moyeu, avec un extracteur si elle résiste. Soutenir le cardan : il ne doit pas pendre ni se plier trop fort.</li>
<li><b>Libérer le palier</b>, si le cardan en a un, en retirant ses fixations sur le bloc moteur.</li>
<li><b>Séparer le cardan de la boîte de vitesses.</b> S'il est vissé, retirer les vis de la bride. S'il est emboîté, le dégager avec l'outil prévu, sans tirer sur le joint ni abîmer la bague d'étanchéité.</li>
<li><b>Retirer le cardan</b> en le tenant par l'arbre, jamais par les soufflets. Si la dépose laisse la boîte ouverte, protéger l'ouverture avec l'obturateur prévu par le constructeur.</li>
</ol>$sec_txt$),
    ('50', 'S4_REPOSE', 'ad5aa7a56d91209874770e6d3df75b4a', 'ba2d38d36d09afa5b015b527d44e4aea', 1,
     $sec_txt$- Contrôler le <b>cardan </b>neuf avec celui démonté (longueur, le nombre de dents et la présence de la couronne ABS si le véhicule équipé).<br>- Remplacez la <b>bague d'étanchéité de cardan</b> côté boîte de vitesses.<br>- Refaire le niveau d'huile de la boîte de vitesses.<br>- Graissez le <b>cardan </b>avant de le remontez.<br>- Remontez le <b>cardan </b>côté boîte de vitesses et côté roue.<br>- Serrez les vis de fixation du <b>cardan</b> au couple donné par le constructeur.<br>- Montez une vis ou un écrou de moyeu neuf, selon le montage de votre véhicule, et serrez au couple et selon la méthode du constructeur. Si l'écrou se bloque avec une goupille, mettez une goupille neuve.<br>- Remontez la roue.<br>- Redescendre le véhicule.<br>- Resserrer la roue.<br>- Avant de rouler, appuyez plusieurs fois sur la pédale, jusqu'à ce qu'elle soit ferme. Si elle est molle ou descend, ne roulez pas.<br>- Faites contrôler la fixation du moyeu, son verrouillage et le montage du cardan selon la procédure du constructeur pour la vis ou l'écrou de votre véhicule. Faites vérifier le niveau de boîte, l'absence de fuite, le freinage et l'ABS avant tout déplacement. En cas de doute, de bruit ou de vibration, ne roulez pas.$sec_txt$,
     $sec_txt$<p><strong>À faire par un professionnel, en atelier.</strong> Voici la méthode de remontage et les contrôles qui la terminent.</p>
<ol>
<li><b>Comparer le cardan neuf avec l'ancien</b> : longueur, nombre de dents, diamètres et couronne ABS si le véhicule en a une. S'il diffère, ne pas le monter.</li>
<li><b>Préparer la sortie de boîte.</b> Remplacer la <b>bague d'étanchéité de cardan</b> côté boîte de vitesses et nettoyer son logement. Nettoyer aussi les dents du moyeu.</li>
<li><b>Graisser seulement ce que la procédure prévoit</b>, avec le produit demandé. Ne pas graisser les dents du cardan si elle ne le demande pas.</li>
<li><b>Monter le côté boîte.</b> Présenter le cardan bien droit, sans blesser la bague d'étanchéité. S'il est emboîté, l'enfoncer jusqu'à ce que l'anneau d'arrêt se verrouille, puis vérifier cette retenue comme le prévoit le constructeur. S'il est vissé, poser les vis de la bride et les serrer au couple du constructeur.</li>
<li><b>Refixer le palier</b>, si le cardan en a un, au couple du constructeur.</li>
<li><b>Monter le côté roue.</b> Engager les dents du cardan dans le moyeu sans forcer, puis remettre en place la rotule ou le bras de suspension. Serrer leurs fixations au couple et dans la position prévus par le constructeur.</li>
<li><b>Remonter l'étrier et le capteur ABS</b>, s'ils ont été retirés. Le flexible de frein ne doit être ni tordu ni tendu.</li>
<li><b>Fixer le moyeu.</b> Monter une vis ou un écrou de moyeu neuf, selon le montage du véhicule, et serrer au couple et selon la méthode du constructeur. Si l'écrou se bloque avec une goupille, mettre une goupille neuve.</li>
<li><b>Remonter la roue</b>, redescendre le véhicule, puis serrer les vis de roue au couple du constructeur.</li>
<li><b>Refaire le niveau d'huile de la boîte de vitesses</b> avec l'huile demandée par le constructeur, puis rechercher une fuite à la sortie de boîte.</li>
<li><b>Contrôler les freins.</b> Avant de rouler, appuyer plusieurs fois sur la pédale, jusqu'à ce qu'elle soit ferme. Si elle est molle ou descend, ne pas rouler.</li>
<li><b>Contrôler le montage.</b> Contrôler la fixation du moyeu, son verrouillage et le montage du cardan selon la procédure du constructeur pour la vis ou l'écrou du véhicule. Vérifier le niveau de boîte, l'absence de fuite, le freinage et l'ABS avant tout déplacement. En cas de doute, de bruit ou de vibration, ne pas rouler. Contrôler aussi la géométrie du train si la suspension a été démontée.</li>
</ol>$sec_txt$),
    ('conseil-13-S_GARAGE-1775229744721', 'S_GARAGE', '4daff00be61b8a0279a4e38d6391bb32', 'bfd9065ee7c9d7c68617d51a7e963d90', 1,
     $sec_txt$<strong>Nous vous recommandons de confier cette intervention à un professionnel :</strong>$sec_txt$,
     $sec_txt$<strong>Le remplacement d'un cardan est à faire par un professionnel, en atelier :</strong>$sec_txt$),
    ('5c0f24e1-b9ce-41a5-9898-f244738f8add', 'S8', '6dd855a20c377d00723114b165c267c4', '4864870cd7c33f7ba0befa82c5387d6e', 1,
     $sec_txt$<p>Oui mais technique. Dépose roue, étrier, moyeu. Attention à la vis de moyeu (très serrée, souvent à usage unique). Prévoir 2h par côté.</p>$sec_txt$,
     $sec_txt$<p>Non, ce travail est à faire par un professionnel, en atelier. Il faut lever la voiture, séparer le cardan du moyeu et de la boîte de vitesses, puis monter une vis ou un écrou de moyeu neuf au couple du constructeur. La méthode est expliquée étape par étape sur cette page.</p>$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_cardan_methode_atelier) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '13' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_cardan_methode_atelier : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_cardan_methode_atelier : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_cardan_methode_atelier LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '13' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_cardan_methode_atelier WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_cardan_methode_atelier : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '13';
  END LOOP;
END
$sec_cardan_methode_atelier$;
