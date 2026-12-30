-- =============================================================================
-- Migration : galet tendeur de courroie d'accessoire (gamme 310), texte servi de la page conseils R3 corrigé (mandat PK)
-- Date      : 2026-12-30
-- Scope     : public.__seo_gamme_conseil, gamme 310, 10 lignes (S7 comprise) : titre et texte.
--             Aucun DDL, aucun DELETE, aucune ligne ajoutée, aucune adresse de page modifiée. Ordre des lignes inchangé.
--             La ligne META n'est pas touchée ; le titre et la description Google non plus.
-- =============================================================================
-- POURQUOI : flèches de courroie contradictoires, couples et tensions chiffrés sans deux sources, démontage
--    remplacé par un diagnostic, marques classées ou absentes de la vente, liens internes affichés en clair,
--    S7 sans raisons, phrase interne, fautes d'accord, moteur mis en marche sans consigne de sécurité.
-- TEXTE : un fait tient par deux éditeurs indépendants ; aucune précaution retirée.
-- ORDRE : seule, avant ou après la R1 et le grand titre.
-- GARDE : md5 du titre et du texte de chaque ligne. Déjà corrigés : rien à faire. Tout autre état :
--    erreur, rien n'est écrit.
-- RETOUR : 20261227_seo_r3_galet_tendeur_accessoire_texte_corrige_mandat_pk.down.sql, à la main.

DO $oo_galet_tendeur_r3$
DECLARE
  v_total  constant integer := 10;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1).
  CREATE TEMP TABLE oo_galet_tendeur_r3 (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO oo_galet_tendeur_r3 (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('251', '310', 'S2', 'd824d69be6073284144220fbd27be0bc', 'b4cde2d9666cb2fa0cf0e61c776bb1e2',
     'Quand changer le galet tendeur de courroie d''accessoire :',
     $pk_txt$<p>Changez le galet tendeur s'il fait du bruit, s'il a du jeu, si son bras se bloque ou s'il ne garde plus la courroie tendue. Ces signes doivent vous alerter :</p>
<ul>
<li><b>Bruit de roulement côté courroie</b> : le roulement du galet est peut-être abîmé.</li>
<li><b>Sifflement</b> : la courroie patine, souvent parce qu'elle manque de tension.</li>
<li><b>Bras du tendeur qui bat ou tremble</b> : le tendeur n'amortit plus les secousses, ou la poulie de l'alternateur est bloquée.</li>
<li><b>Courroie décalée, effilochée ou sortie de sa place</b> : le galet n'est peut-être plus aligné avec les autres poulies.</li>
<li><b>Trace d'huile sur un tendeur à vérin</b> : le vérin fuit et la courroie risque de se détendre.</li>
<li><b>Voyant de batterie allumé en roulant</b> : la courroie est peut-être détendue ou cassée, et l'alternateur ne recharge plus la batterie.</li>
<li><b>Direction plus dure ou climatisation sans effet</b> : la courroie n'entraîne peut-être plus ces équipements.</li>
</ul>
<p><b>Comment savoir si le galet tendeur est à changer ?</b> Il est à changer s'il tourne mal à la main ou si le bras du tendeur accroche. Contrôlez-le moteur arrêté et froid, clé retirée. Regardez d'abord la courroie : fissures, bords effilochés ou nervures arrachées. Avec l'outil prévu, faites bouger le bras d'un tendeur automatique : il doit se déplacer sans à-coup et revenir contre la courroie. Une fois la courroie retirée, tournez le galet à la main : il doit tourner sans bruit, sans point dur et sans jeu.</p>
<p>Un même bruit peut venir de la courroie, du galet enrouleur ou d'une poulie. Faites contrôler l'ensemble avant de changer une seule pièce.</p>
<p><b>Peut-on rouler avec un galet tendeur abîmé ?</b> Non, c'est risqué : si le galet se bloque ou casse, la courroie peut sauter. L'alternateur ne recharge alors plus la batterie et la direction peut devenir dure. Si la courroie entraîne aussi la pompe à eau, le moteur peut surchauffer. Si le voyant de batterie s'allume ou si la courroie a sauté, arrêtez-vous dans un endroit sûr, coupez le moteur et faites appel à un professionnel.</p>
<p><b>Que se passe-t-il si on attend ?</b> La courroie s'abîme plus vite, puis elle peut casser ou sortir des poulies. Une mauvaise tension fatigue aussi les roulements de l'alternateur, de la pompe à eau et du compresseur de climatisation.</p>
<p><b>Combien de temps dure un galet tendeur ?</b> Aucun kilométrage ne vaut pour toutes les voitures : suivez le carnet d'entretien. C'est une pièce d'usure. Faites-la contrôler aux révisions et à chaque changement de courroie.</p>$pk_txt$),
    ('conseil-310-S_GARAGE-1772504556390', '310', 'S_GARAGE', 'fce5d7eb2fd42aa374f0b99b78b34d5f', '9a8e44103c409b6c26c4ffd64b1430e0',
     'Quand confier le changement du galet tendeur de courroie d''accessoire à un professionnel :',
     $pk_txt$<div class="garage-callout"><p>Au moindre doute, confiez cette intervention à un professionnel : la façon de relâcher et de régler la tension change d'un moteur à l'autre.</p><p><strong>Faites-le aussi si :</strong></p><br>- vous n'avez pas la notice, l'outil du tendeur ou une clé dynamométrique<br>- le tendeur est manuel et vous ne pouvez pas mesurer la tension de la courroie<br>- une vis est bloquée ou cassée, ou un filetage est abîmé<br>- la courroie a sauté ou s'est cassée en roulant<br>- le bruit ou le voyant de batterie reste présent après le changement<br>- la direction est devenue plus dure<br>- vous n'avez pas de quoi lever et caler la voiture en sécurité</div>$pk_txt$),
    ('conseil-310-S6', '310', 'S6', '95000d85f456be6e8b38fbffc5cafb46', 'a4c06f6e68e8cc00df848877b952685f',
     'Vérifications après le changement du galet tendeur de courroie d''accessoire',
     $pk_txt$<p>Contrôlez la courroie moteur arrêté, puis moteur en marche, dans cet ordre :</p>
<ol>
<li><b>Avant de démarrer</b> : les vis sont serrées au couple de la notice, les outils sont retirés et les protections sont en place.</li>
<li><b>Courroie</b> : elle est bien posée sur chaque poulie, nervures dans les gorges. Sa tension se contrôle avec la méthode de la notice.</li>
<li><b>Démarrage</b> : dans un endroit aéré, faites tourner le moteur au ralenti. Gardez les mains, les cheveux et les vêtements loin des courroies, des poulies et du ventilateur. Portez des lunettes de protection pour regarder la courroie tourner.</li>
<li><b>Bruit</b> : vous ne devez entendre ni sifflement ni bruit de roulement, et le bras du tendeur ne doit pas battre. Sinon, coupez le moteur et contrôlez l'alignement.</li>
<li><b>Voyant de batterie</b> : il doit s'éteindre après le démarrage. S'il reste allumé, coupez le moteur et faites contrôler la charge de l'alternateur.</li>
<li><b>Direction et climatisation</b> : la direction reste souple et la climatisation fonctionne.</li>
<li><b>Second contrôle</b> : coupez le contact, retirez la clé et laissez refroidir le moteur. Vérifiez que la courroie n'a pas bougé et que la fixation du tendeur est toujours serrée.</li>
</ol>
<p>Si un doute reste, ne prenez pas la route : faites contrôler le montage par un atelier.</p>$pk_txt$),
    ('conseil-310-S7-1771439217415', '310', 'S7', 'e271dddf16212f86300b8bc8f43303df', '46ae1c2a225ea903bf51e9e6b5c2e4a0',
     'Pièces à contrôler et à remplacer avec le galet tendeur de courroie d''accessoire',
     $pk_txt$<p>La courroie est démontée : profitez-en pour contrôler les pièces qu'elle relie.</p>
<ul>
<li><strong><a href="/pieces/courroie-d-accessoire-10.html">Courroie d'accessoire</a></strong> : elle se change avec le galet tendeur. Une courroie déjà utilisée ne se remonte pas.</li>
<li><strong><a href="/pieces/galet-enrouleur-de-courroie-d-accessoire-312.html">Galet enrouleur de courroie d'accessoire</a></strong> : il tourne avec la même courroie et s'use avec elle. Changez-le en même temps s'il y en a un.</li>
<li><strong><a href="/pieces/poulie-d-alternateur-1108.html">Poulie d'alternateur</a></strong> : une poulie à roue libre bloquée secoue la courroie et abîme le tendeur neuf.</li>
<li><strong><a href="/pieces/poulie-vilebrequin-3213.html">Poulie de vilebrequin</a></strong> : c'est elle qui entraîne la courroie. Contrôlez son état et son alignement.</li>
<li><strong><a href="/pieces/alternateur-4.html">Alternateur</a></strong> : une mauvaise tension fatigue son roulement. Il doit tourner sans bruit ni point dur.</li>
<li><strong><a href="/pieces/compresseur-de-climatisation-447.html">Compresseur de climatisation</a></strong> : si la courroie l'entraîne, sa poulie doit être alignée et tourner sans bruit.</li>
<li><strong><a href="/pieces/pompe-de-direction-assistee-12.html">Pompe de direction assistée</a></strong> : si la courroie l'entraîne, une courroie détendue peut durcir la direction. Contrôlez aussi sa poulie.</li>
</ul>$pk_txt$),
    ('conseil-310-S5-1771439217361', '310', 'S5', 'ff1a6c2a6b7a734181b67fa30d54edd9', '96a55cdd3cba0c877937e7eda4460f57',
     'Erreurs à éviter avec le galet tendeur de courroie d''accessoire :',
     $pk_txt$<ol>
<li><strong>Garder l'ancienne courroie</strong> — déjà usée, elle peut casser et le travail est à refaire → montez une courroie neuve en même temps.</li>
<li><strong>Lâcher d'un coup le bras du tendeur</strong> — son ressort est puissant et peut blesser → ramenez-le lentement, avec l'outil prévu.</li>
<li><strong>Laisser une courroie trop lâche ou trop tendue</strong> — trop lâche, elle patine et siffle ; trop tendue, elle fatigue les roulements → suivez la méthode de réglage de la notice.</li>
<li><strong>Confondre galet tendeur et galet enrouleur</strong> — le premier tend la courroie, le second la guide → comparez la pièce neuve avec l'ancienne avant le montage.</li>
<li><strong>Monter le tendeur dans le mauvais sens</strong> — il ne tend plus bien la courroie → respectez la flèche et l'ergot de positionnement.</li>
<li><strong>Serrer la vis sans clé dynamométrique</strong> — trop serrée, elle peut abîmer la fixation ; pas assez serrée, elle peut se desserrer → serrez au couple de la notice.</li>
<li><strong>Oublier le capuchon</strong> — l'eau et la poussière entrent dans le roulement → remontez toutes les pièces fournies.</li>
<li><strong>Ne pas regarder les autres poulies</strong> — une poulie bloquée ou mal alignée peut abîmer le galet neuf → contrôlez-les toutes, surtout celle de l'alternateur.</li>
</ol>$pk_txt$),
    ('252', '310', 'S4_DEPOSE', 'c3ed013611e805c10a020a579694232c', '0c2ad45e349560194288f14f2fe1371c',
     'Comment changer le galet tendeur de courroie d''accessoire : démontage',
     $pk_txt$<p>Pour changer un galet tendeur de courroie d'accessoire, on relâche la tension, on retire la courroie, puis on dévisse le galet ou l'ensemble tendeur. Gardez la notice de votre voiture sous la main : elle donne le trajet de la courroie, l'outil à utiliser et les couples de serrage.</p>
<ol>
<li>Garez la voiture sur un sol plat et dur, serrez le frein de stationnement, coupez le contact et retirez la clé. Le ventilateur du moteur peut se mettre en marche tout seul.</li>
<li>Laissez refroidir le moteur : il peut brûler. Mettez des gants et des lunettes de protection.</li>
<li>Débranchez la batterie si la notice le demande, en commençant par la borne négative.</li>
<li>Si l'accès se fait par le dessous ou par le passage de roue, calez les roues qui restent au sol. Levez la voiture aux points prévus et posez-la sur des chandelles, puis retirez la roue et la protection qui gênent. Ne travaillez jamais sous une voiture tenue par un cric seul.</li>
<li>Repérez le trajet de la courroie : prenez une photo ou faites un dessin.</li>
<li>Relâchez la tension. Sur un tendeur automatique, placez l'outil prévu sur le bras et tournez-le sans forcer, dans le sens indiqué par la notice. Sur un tendeur manuel, desserrez les vis dans l'ordre de la notice. Gardez les doigts loin du bras : son ressort est puissant.</li>
<li>Retirez la courroie, puis ramenez lentement le bras du tendeur, sans le lâcher. Un retour brusque peut blesser. Si la notice prévoit une goupille ou un outil de blocage, mettez-le en place.</li>
<li>Dévissez le galet ou l'ensemble tendeur. Notez la place de chaque vis et du capuchon.</li>
<li>Tournez à la main le galet enrouleur et la poulie de chaque équipement. Un bruit, un point dur ou du jeu demande un contrôle avant le remontage.</li>
</ol>$pk_txt$),
    ('conseil-310-S8-1771439217507', '310', 'S8', '3dec5caebb68ef1a6aebeb1e25bab455', '00d463891c8f96aa5d1fe4a4d60d7cdd',
     'Questions fréquentes sur le galet tendeur de courroie d''accessoire :',
     $pk_txt$<details><summary><b>Peut-on changer un galet tendeur soi-même ?</b></summary><p>C'est possible si l'accès est simple et si vous avez la notice, l'outil du tendeur et une clé dynamométrique. Les fabricants conseillent pourtant un atelier qualifié : le ressort du tendeur est puissant et la méthode change d'un moteur à l'autre. Sans la notice, ne commencez pas.</p></details>
<details><summary><b>Faut-il changer la courroie et le galet tendeur en même temps ?</b></summary><p>Oui, montez une courroie neuve avec le galet tendeur : les fabricants le conseillent. Il faut de toute façon retirer la courroie pour changer le galet.</p></details>
<details><summary><b>Faut-il changer aussi le galet enrouleur ?</b></summary><p>Oui, si votre moteur en a un. Il tourne avec la même courroie, et le travail pour l'atteindre est déjà fait.</p></details>
<details><summary><b>Peut-on changer seulement le galet, sans le tendeur ?</b></summary><p>Oui, mais seulement si le galet est vendu séparément pour votre tendeur. Sur certains modèles, il ne se démonte pas du bras : il faut alors changer l'ensemble.</p></details>
<details><summary><b>Que contient un kit galet tendeur et courroie d'accessoire ?</b></summary><p>Il contient la courroie et un ou plusieurs galets, selon le moteur. La composition change d'un kit à l'autre : lisez la fiche du produit avant de commander.</p></details>
<details><summary><b>Quel est le prix d'un galet tendeur de courroie d'accessoire ?</b></summary><p>Le prix dépend du véhicule, du type de tendeur et de la marque. Il s'affiche sur chaque produit de la page <a href="/pieces/galet-tendeur-de-courroie-d-accessoire-310.html">galet tendeur de courroie d'accessoire</a>, une fois votre véhicule sélectionné. En garage, la main-d'œuvre s'ajoute.</p></details>$pk_txt$),
    ('249', '310', 'S1', '0ee9b503977de32c064e60728c502bdc', '252263138435ecde4f28a003e8a22ca8',
     'Rôle et emplacement du galet tendeur de courroie d''accessoire :',
     $pk_txt$<p>Le <b>galet tendeur de courroie d'accessoire</b> est la roue qui appuie sur la courroie pour la garder tendue. Bien tendue, la <a href="/blog-pieces-auto/conseils/courroie-d-accessoire">courroie d'accessoire</a> entraîne sans glisser l'<a href="/blog-pieces-auto/conseils/alternateur">alternateur</a> et, selon la voiture, le compresseur de climatisation, la pompe de direction assistée et la pompe à eau.</p>
<p><b>Où se trouve le galet tendeur ?</b> Il se trouve sur le côté du moteur où passe la courroie, au milieu des poulies. Selon la voiture, on l'atteint par le dessus ou par le dessous.</p>
<p><b>Tendeur automatique ou manuel ?</b> Un tendeur automatique garde lui-même la courroie tendue, grâce à un ressort ou à un petit vérin rempli d'huile. Un tendeur manuel se règle avec une ou plusieurs vis, à la valeur donnée par le constructeur. Certains moteurs n'ont pas de tendeur : leur courroie est élastique et se tend toute seule.</p>
<p><b>Galet tendeur ou galet enrouleur ?</b> Le galet tendeur règle la tension de la courroie. Le <a href="/blog-pieces-auto/conseils/galet-enrouleur-de-courroie-d-accessoire">galet enrouleur de courroie d'accessoire</a> reste fixe et la guide sur son trajet. Un moteur peut avoir les deux, et l'un ne remplace pas l'autre.</p>
<p>On parle aussi de galet d'accessoire ou de galet de courroie d'alternateur. Ne le confondez pas avec le galet tendeur de la courroie de distribution, qui appartient à un autre circuit. Pour en savoir plus, lisez la <a href="/reference-auto/galet-tendeur-de-courroie-d-accessoire">définition du galet tendeur</a>.</p>$pk_txt$),
    ('253', '310', 'S4_REPOSE', '4b1a689beb8784fb41c12299c588c80e', '06097a3f546adc666e0e3d88e39b1fc5',
     'Remontage du galet tendeur de courroie d''accessoire :',
     $pk_txt$<p>Montez une courroie neuve avec le galet tendeur neuf, dans cet ordre :</p>
<ol>
<li>Comparez la pièce neuve et l'ancienne : diamètre, largeur, fixation et sens de montage.</li>
<li>Nettoyez la surface d'appui sur le moteur : elle doit être propre et sans rouille.</li>
<li>Placez le tendeur : son ergot doit entrer dans le logement prévu. S'il porte une flèche, respectez son sens.</li>
<li>Vissez d'abord à la main, puis serrez à la clé dynamométrique, au couple de la notice. Changez les vis que la notice dit de ne pas réutiliser.</li>
<li>Remettez le capuchon et toutes les pièces fournies. Sans capuchon, l'eau et la poussière entrent dans le roulement.</li>
<li>Passez la courroie neuve sur les poulies en suivant le trajet repéré. Chaque nervure doit être dans sa gorge. Ne la forcez jamais avec un tournevis.</li>
<li>Tendez la courroie. Sur un tendeur automatique, tenez le bras avec l'outil, retirez la goupille s'il y en a une, puis ramenez-le lentement contre la courroie. Sur un tendeur manuel, réglez la tension à la valeur de la notice, puis serrez les vis.</li>
<li>Contact toujours coupé, faites faire deux tours au moteur à la main, avec une clé, dans son sens de rotation. La courroie doit rester en place sur toutes les poulies. Sur un tendeur manuel, contrôlez de nouveau la tension.</li>
<li>Retirez tous les outils, puis remontez les protections et la roue. Reposez la voiture au sol et serrez la roue au couple de la notice.</li>
<li>Rebranchez la batterie si vous l'avez débranchée, en commençant par la borne positive.</li>
</ol>
<p>Ne démarrez pas le moteur tant qu'une protection manque ou qu'un outil reste sur le tendeur.</p>$pk_txt$),
    ('conseil-310-S3-1771439217320', '310', 'S3', '689c088ab6c01faa52caae2cddb1d398', 'b2be80621ef81632536be0b81255e4b4',
     'Comment choisir votre galet tendeur de courroie d''accessoire :',
     $pk_txt$<p>Voici ce qu'il faut vérifier avant de commander :</p>
<ul>
<li><b>Véhicule et moteur</b> : choisissez la marque, le modèle, l'année et la motorisation exacte. Le numéro d'identification du véhicule (VIN), en case E, aide à trouver la bonne référence.</li>
<li><b>Équipements</b> : avec ou sans climatisation, la courroie et ses galets peuvent être différents.</li>
<li><b>Type de tendeur</b> : automatique à ressort, automatique à vérin ou manuel à vis. Reprenez celui de votre moteur.</li>
<li><b>Galet seul ou ensemble complet</b> : sur certains tendeurs, le galet ne se sépare pas du bras. Il faut alors l'ensemble complet.</li>
<li><b>Dimensions</b> : le diamètre et la largeur du galet doivent être les mêmes que sur l'ancien. Regardez aussi si sa surface est lisse ou à nervures.</li>
<li><b>Fixation</b> : comparez le nombre de vis, leur place et l'ergot de positionnement.</li>
<li><b>Contenu de la boîte</b> : regardez si le capuchon et les vis sont fournis.</li>
<li><b>Galet tendeur ou galet enrouleur</b> : ce sont deux pièces différentes. Lisez bien le nom du produit avant de commander.</li>
</ul>
<p>Un kit peut réunir le galet tendeur, la courroie et le galet enrouleur : c'est utile, car ces pièces se changent ensemble. Les références prévues pour votre voiture sont sur la page <a href="/pieces/galet-tendeur-de-courroie-d-accessoire-310.html">galet tendeur de courroie d'accessoire</a>.</p>$pk_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM oo_galet_tendeur_r3) FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM oo_galet_tendeur_r3 t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  IF v_apres = v_total THEN
    RAISE NOTICE 'mandat PK galet_tendeur_r3 : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat PK galet_tendeur_r3 : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM oo_galet_tendeur_r3);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM oo_galet_tendeur_r3 t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat PK galet_tendeur_r3 : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM oo_galet_tendeur_r3 t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat PK galet_tendeur_r3 : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM oo_galet_tendeur_r3)) THEN
    RAISE EXCEPTION 'mandat PK galet_tendeur_r3 : une autre colonne a changé';
  END IF;
END
$oo_galet_tendeur_r3$;
