-- =============================================================================
-- Migration : câble d'embrayage (gamme 478), texte servi de la page conseils R3 corrigé (mandat PG)
-- Date      : 2026-12-30
-- Scope     : public.__seo_gamme_conseil, gamme 478, 10 lignes (S7 comprise) : titre et texte.
--             Aucun DDL, aucun DELETE, aucune ligne ajoutée, aucune adresse de page modifiée. Ordre des lignes inchangé.
--             Les lignes META et S2_DIAG ne sont pas touchées ; le titre et la description Google non plus.
-- =============================================================================
-- POURQUOI : garde de la pédale expliquée à l'envers, prix en euros, durées et cotes sans deux sources,
--    classement de marques, phrase interne (« 3 identifiées »), liens morts (261, 262), questions rangées
--    dans la partie des pièces, fautes d'accord.
-- TEXTE : un fait tient par deux éditeurs indépendants ; aucune précaution retirée.
-- ORDRE : seule, avant ou après la R1 et le grand titre.
-- GARDE : md5 du titre et du texte de chaque ligne. Déjà corrigés : rien à faire. Tout autre état :
--    erreur, rien n'est écrit.
-- RETOUR : 20261227_seo_r3_cable_d_embrayage_texte_corrige_mandat_pg.down.sql, à la main.

DO $oo_cable_embrayage_r3$
DECLARE
  v_total  constant integer := 10;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1).
  CREATE TEMP TABLE oo_cable_embrayage_r3 (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO oo_cable_embrayage_r3 (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('385', '478', 'S1', '7431993f9eb6d537f274205b66abea06', '239e032717b521911b114fac70d51175',
     'Rôle et emplacement du câble d''embrayage :',
     $pg_txt$<p>Le <b>câble d'embrayage</b> est un câble en acier, logé dans une gaine, qui relie la pédale d'embrayage à la fourchette, le levier placé sur la boîte de vitesses. Il sert à débrayer, c'est-à-dire à séparer le moteur de la boîte, pour changer de vitesse.</p>
<p>Quand vous appuyez sur la pédale, le câble déplace la fourchette. Elle pousse la <a href="/blog-pieces-auto/conseils/butee-d-embrayage">butée d'embrayage</a> contre le mécanisme du <a href="/blog-pieces-auto/conseils/kit-d-embrayage">kit d'embrayage</a>, qui libère le disque.</p>
<p><b>Où se trouve le câble d'embrayage ?</b> Il part de la pédale, dans l'habitacle, traverse la cloison du compartiment moteur et rejoint la boîte de vitesses.</p>
<p><b>Toutes les voitures ont-elles un câble d'embrayage ?</b> Non : beaucoup de voitures récentes ont une commande hydraulique. Un <a href="/blog-pieces-auto/conseils/emetteur-d-embrayage">émetteur d'embrayage</a>, un récepteur et du liquide y remplacent le câble.</p>
<p>Il existe deux types de câbles d'embrayage : à réglage manuel, avec un écrou, et à rattrapage automatique, avec un mécanisme qui reprend le jeu tout seul. Pour en savoir plus, lisez la <a href="/reference-auto/cable-d-embrayage">définition du câble d'embrayage</a>.</p>$pg_txt$),
    ('387', '478', 'S2', '2d5e59609b970814084a49d4744ccfe9', '7c949dd75375467e7ab2571008f9c093',
     'Symptômes d''un câble d''embrayage HS :',
     $pg_txt$<p>Un câble d'embrayage HS se reconnaît surtout à une pédale dure, à une pédale qui remonte mal ou à des vitesses difficiles à passer. S'il casse, la pédale tombe au plancher. Ces signes doivent vous alerter :</p>
<ul>
<li><b>Pédale d'embrayage dure</b> : le câble se grippe dans sa gaine, souvent à cause de l'humidité et de la rouille.</li>
<li><b>Pédale qui remonte mal ou reste en bas</b> : le câble coince, ou il est cassé.</li>
<li><b>Vitesses difficiles à passer ou qui craquent</b> : le câble ne tire plus assez la fourchette et l'embrayage débraye mal.</li>
<li><b>Grincement ou frottement à la pédale</b> : le câble frotte dans une gaine abîmée.</li>
<li><b>Fils cassés, rouille, gaine pliée ou écrasée</b> : regardez le câble côté pédale et côté boîte de vitesses, moteur arrêté.</li>
</ul>
<p><b>Embrayage dur : que faire ?</b> Faites d'abord contrôler le câble et sa gaine : un câble grippé ou effiloché durcit la pédale. Si le câble et la gaine sont intacts, la cause peut être l'axe de la pédale, la fourchette, la butée ou un mécanisme d'embrayage usé. Avec une commande hydraulique, il faut contrôler l'émetteur, le récepteur et le liquide.</p>
<p><b>Câble d'embrayage qui lâche en roulant : que faire ?</b> Arrêtez-vous dès que possible dans un endroit sûr, puis appelez un dépanneur. Avec un câble cassé, l'embrayage ne débraye plus et vous ne pouvez plus changer de vitesse. Ne reprenez pas la route.</p>
<p><b>Peut-on rouler avec un câble d'embrayage abîmé ?</b> Non s'il est cassé : faites remorquer la voiture. S'il est seulement dur ou effiloché, changez-le sans attendre, car il peut casser sans prévenir.</p>
<p><b>Que risque-t-on si on attend ?</b> On risque la panne en pleine route. Un câble qui débraye mal peut aussi abîmer la boîte de vitesses, la butée et le kit d'embrayage.</p>
<p><b>Combien de temps dure un câble d'embrayage ?</b> Il n'a pas de durée fixée. L'humidité, la chaleur de l'échappement et le pied laissé sur la pédale l'abîment plus vite.</p>
<p>Pour vous aider à trouver la cause, utilisez notre <a href="/diagnostic-auto">outil de diagnostic gratuit</a>.</p>$pg_txt$),
    ('389', '478', 'S4_REPOSE', '451fe159a45192cddcb0114cb9121959', 'ca2b478832099023e2b53b39abc0f70e',
     'Remontage du câble d''embrayage :',
     $pg_txt$<p>Le remontage se fait contact coupé et batterie débranchée, avec les mêmes protections : gants, lunettes, et chandelles si la voiture est levée.</p>
<ol>
<li>Comparez le câble neuf avec l'ancien : longueur, embouts et type de réglage.</li>
<li>Vérifiez que le câble neuf coulisse librement dans sa gaine.</li>
<li>Contrôlez la fourchette et sa rotule, l'axe de la pédale et le passe-cloison avant de continuer.</li>
<li>Passez le câble dans la cloison en suivant le trajet d'origine, sans le plier ni le couder. Gardez-le loin de l'échappement et des pièces en mouvement.</li>
<li>Remettez le passe-cloison en place, sans espace autour du câble.</li>
<li>Accrochez le câble à la pédale et remettez le clip ou la goupille. Graissez le point d'accrochage si la notice le demande.</li>
<li>Fixez l'arrêt de gaine sur son support, accrochez le câble à la fourchette, puis refermez les colliers.</li>
<li>Un câble à rattrapage automatique neuf peut être livré avec une sangle qui bloque son mécanisme : retirez-la seulement quand le câble est accroché des deux côtés.</li>
<li>Avec un réglage manuel, réglez la garde à la valeur de la notice, puis serrez le contre-écrou.</li>
<li>Remontez le bac, la batterie et le boîtier du filtre à air. Rebranchez la borne positive, puis la borne négative.</li>
</ol>$pg_txt$),
    ('conseil-478-S3-1771439237630', '478', 'S3', '4c5ca29548b6f2cc1a6bdb500683418f', 'a28bf5cd9fb1bb5d106d09d155be5772',
     'Comment choisir votre câble d''embrayage :',
     $pg_txt$<p>Voici ce qu'il faut vérifier avant de commander :</p>
<ul>
<li><b>Véhicule et motorisation</b> : choisissez la marque, le modèle, l'année et la motorisation exacte. Le numéro d'identification du véhicule (VIN), en case E, aide à trouver la bonne référence.</li>
<li><b>Commande</b> : vérifiez que votre voiture a bien un câble, et pas une commande hydraulique.</li>
<li><b>Longueur</b> : le câble et sa gaine doivent avoir la même longueur que les anciens.</li>
<li><b>Embouts</b> : la forme des deux extrémités doit être la même, côté pédale et côté fourchette.</li>
<li><b>Diamètre</b> : ne prenez jamais un câble plus fin que l'ancien.</li>
<li><b>Réglage</b> : reprenez le même type, manuel ou à rattrapage automatique.</li>
<li><b>Gaine</b> : regardez si elle est fournie avec le câble. Si l'ancienne est pliée, écrasée ou rouillée, prenez un câble avec sa gaine neuve.</li>
<li><b>Passe-cloison</b> : ce caoutchouc protège le passage du câble vers l'habitacle. S'il est craquelé ou absent, prévoyez-en un neuf.</li>
</ul>
<p>Les références prévues pour votre voiture sont sur la page <a href="/pieces/cable-d-embrayage-478.html">câble d'embrayage</a>.</p>$pg_txt$),
    ('conseil-478-S7-1771439202173', '478', 'S7', '536271a1117f02afb03352a59249864f', 'edf88016ea02e06b9e6eebcb30395817',
     'Pièces à contrôler et à remplacer avec le câble d''embrayage',
     $pg_txt$<p>Contrôlez ces pièces en même temps que le câble, car elles peuvent donner les mêmes signes :</p>
<ul>
<li><strong><a href="/pieces/butee-d-embrayage-48.html">Butée d'embrayage</a></strong> : grippée, elle durcit la pédale. Un bruit quand vous débrayez doit la faire contrôler.</li>
<li><strong><a href="/pieces/kit-d-embrayage-479.html">Kit d'embrayage</a></strong> : si l'embrayage patine avec un câble bien réglé, le disque ou le mécanisme est peut-être usé.</li>
<li><strong><a href="/pieces/fourchette-d-embrayage-3419.html">Fourchette d'embrayage</a></strong> : fissurée ou usée à son point d'appui, elle transmet mal le mouvement du câble.</li>
<li><strong>Axe de la pédale</strong> : grippé, il rend la pédale dure, comme un câble usé.</li>
<li><strong>Passe-cloison</strong> : craquelé, il laisse entrer l'eau autour du câble.</li>
</ul>
<p>Changez une pièce seulement si le contrôle montre un défaut.</p>$pg_txt$),
    ('conseil-478-S_GARAGE-1775229751798', '478', 'S_GARAGE', '37ef6e3833e28fd5ec7de40c8ac466a0', '1a156d855d61562e72e8fec8de7d50b5',
     'Quand confier le changement du câble d''embrayage à un professionnel :',
     $pg_txt$<div class="garage-callout"><p>Au moindre doute, confiez cette intervention à un professionnel.</p><p><strong>Faites-le aussi si :</strong></p><br>- le câble est cassé et la voiture ne peut plus rouler<br>- vous n'avez pas de quoi lever et caler la voiture en sécurité<br>- vous n'avez pas la notice pour régler la garde ou bloquer le rattrapage automatique<br>- la pédale reste dure ou molle avec un câble neuf<br>- l'embrayage patine ou fait du bruit : il faut alors contrôler la butée, le disque et le mécanisme<br>- votre voiture a une commande hydraulique</div>$pg_txt$),
    ('conseil-478-S5-1771439202121', '478', 'S5', 'a8ada66e71cc6381f67398cf5d90752c', '225131f7974889dec01a0dc19a9db871',
     'Erreurs à éviter avec le câble d''embrayage :',
     $pg_txt$<ol>
<li><strong>Monter un câble différent de l'ancien</strong> — il ne suit pas le trajet prévu et se règle mal → comparez la longueur, les embouts et le type de réglage avant le montage.</li>
<li><strong>Plier ou trop couder le câble</strong> — il coulisse mal et la pédale durcit → suivez le trajet d'origine, avec des courbes larges.</li>
<li><strong>Passer le câble trop près de l'échappement</strong> — la chaleur l'abîme → remettez tous les colliers et les supports à leur place.</li>
<li><strong>Mal régler la garde</strong> — sans assez de jeu, l'embrayage patine et la butée s'use ; avec trop de jeu, il débraye mal et les vitesses craquent → réglez à la valeur de la notice.</li>
<li><strong>Mettre de l'huile ordinaire dans la gaine</strong> — elle ne convient pas au câble → utilisez seulement le produit prévu par la notice.</li>
<li><strong>Oublier la fourchette et sa rotule</strong> — usées ou fissurées, elles transmettent mal le mouvement, même avec un câble neuf → contrôlez-les avant le remontage.</li>
<li><strong>Garder un câble effiloché</strong> — il peut casser sans prévenir → changez-le dès le premier fil cassé.</li>
<li><strong>Rouler le pied posé sur la pédale</strong> — le câble et la butée s'usent plus vite → posez le pied à côté de la pédale.</li>
</ol>$pg_txt$),
    ('conseil-478-S6-20260301', '478', 'S6', '090dae6968c098584d857a660c7e3e07', '3c5e52afcb812940c311d7289bc972b3',
     'Vérifications après le changement du câble d''embrayage',
     $pg_txt$<p>Contrôlez la pédale moteur arrêté, puis moteur tournant, avant de reprendre la route :</p>
<ol>
<li><b>Fixations</b> : le clip ou la goupille côté pédale, l'arrêt de gaine et l'accroche côté fourchette doivent être bien en place.</li>
<li><b>Trajet</b> : le câble ne fait aucun coude serré et ne touche ni l'échappement ni une pièce en mouvement.</li>
<li><b>Pédale</b> : moteur arrêté, enfoncez-la à fond plusieurs fois. Elle doit descendre sans craquement et remonter seule.</li>
<li><b>Garde</b> : avec un réglage manuel, contrôlez-la une seconde fois et comparez-la à la valeur de la notice.</li>
<li><b>Démarrage</b> : dans un endroit aéré, frein de stationnement serré et levier au point mort, démarrez le moteur. Gardez les mains, les cheveux et les vêtements loin des courroies et du ventilateur.</li>
<li><b>Vitesses</b> : à l'arrêt, pédale enfoncée et pied sur le frein, elles doivent toutes passer sans craquer.</li>
<li><b>Essai</b> : roulez à basse vitesse sur une route dégagée. L'embrayage ne doit pas patiner.</li>
</ol>
<p>Si la pédale reste dure, molle ou au plancher, ne roulez pas : reprenez le montage ou appelez un professionnel.</p>$pg_txt$),
    ('conseil-478-S8-1771439237677', '478', 'S8', 'ee57ff8628aa9817c74bbebe32ddc8c2', '86b319d3b5732a369392baefb7e5a954',
     'Questions fréquentes sur le câble d''embrayage :',
     $pg_txt$<details><summary><b>Réglage du câble d'embrayage : comment faire ?</b></summary><p>Desserrez le contre-écrou, tournez l'écrou de réglage jusqu'à la garde indiquée par la notice, puis resserrez le contre-écrou. La garde est la petite course à vide de la pédale, avant que le câble ne tire. Faites ce réglage moteur arrêté et contact coupé, puis enfoncez la pédale plusieurs fois et contrôlez à nouveau la garde.</p></details>
<details><summary><b>Comment régler un câble d'embrayage à rattrapage automatique ?</b></summary><p>Il ne se règle pas à la main : son mécanisme reprend le jeu tout seul. Après le montage, enfoncez la pédale à fond plusieurs fois, moteur arrêté, pour le mettre en place. Si la pédale reste dure ou molle, faites contrôler le câble et son mécanisme. Certains Peugeot Partner et Citroën Berlingo ont un câble de ce type.</p></details>
<details><summary><b>Peut-on réparer un câble d'embrayage cassé ?</b></summary><p>Non, on change le câble complet, même si un seul fil est cassé. Une gaine pliée ou écrasée demande aussi un câble neuf.</p></details>
<details><summary><b>Peut-on changer un câble d'embrayage soi-même ?</b></summary><p>Oui, si l'accès est simple et si vous avez la notice de votre voiture, de quoi la caler et des chandelles s'il faut la lever. Le réglage demande du soin. Au moindre doute, confiez le travail à un professionnel.</p></details>
<details><summary><b>Combien de temps faut-il pour changer un câble d'embrayage ?</b></summary><p>Le temps dépend surtout de l'accès : sur certaines voitures, il faut démonter la batterie ou le boîtier du filtre à air. Demandez au garage le temps prévu pour votre modèle.</p></details>
<details><summary><b>Combien coûte un câble d'embrayage ?</b></summary><p>Le prix dépend du véhicule, du type de réglage et de la marque. Il s'affiche sur la page <a href="/pieces/cable-d-embrayage-478.html">câble d'embrayage</a> une fois votre véhicule choisi. En garage, la main-d'œuvre s'ajoute : demandez un devis avant l'intervention.</p></details>
<details><summary><b>Faut-il changer autre chose en même temps que le câble ?</b></summary><p>Pas toujours. Faites contrôler la fourchette, la butée et l'axe de la pédale, et changez seulement les pièces abîmées.</p></details>
<details><summary><b>Faut-il graisser un câble d'embrayage ?</b></summary><p>Suivez la notice : certaines gaines glissent sans graisse, d'autres demandent un produit prévu pour les câbles. N'utilisez pas d'huile ordinaire.</p></details>$pg_txt$),
    ('388', '478', 'S4_DEPOSE', 'cd70d519108c02e2abe2a7a68bc78a15', '61a3fbc06e28e94f06e1f2a507831ba9',
     'Démontage du câble d''embrayage :',
     $pg_txt$<p>Pour changer un câble d'embrayage, on le décroche de la boîte de vitesses et de la pédale, on le retire, puis on passe le neuf par le même chemin. La notice de votre voiture passe avant les étapes ci-dessous.</p>
<ol>
<li>Garez la voiture sur un sol plat, serrez le frein de stationnement, coupez le contact et calez les roues.</li>
<li>Laissez refroidir le moteur et l'échappement. Mettez des gants et des lunettes de protection.</li>
<li>Débranchez la batterie, en commençant par la borne négative.</li>
<li>Dégagez l'accès à la boîte de vitesses si nécessaire : boîtier du <a href="/pieces/filtre-a-air-8.html">filtre à air</a>, batterie, puis bac de batterie.</li>
<li>Si l'accès se fait par le dessous, levez la voiture aux points prévus et posez-la sur des chandelles. Ne travaillez jamais sous une voiture tenue par un cric seul.</li>
<li>Photographiez le trajet du câble, ses colliers et la position de l'écrou de réglage.</li>
<li>Avec un réglage manuel, desserrez le contre-écrou puis l'écrou pour détendre le câble. Avec un rattrapage automatique, bloquez le mécanisme comme l'indique la notice.</li>
<li>Décrochez le câble de la fourchette, puis sortez l'arrêt de gaine de son support.</li>
<li>Dans l'habitacle, retirez le clip ou la goupille et décrochez le câble de la pédale.</li>
<li>Ouvrez les colliers et retirez le câble par le compartiment moteur. S'il coince, ne forcez pas : cherchez le collier ou le support oublié.</li>
</ol>$pg_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM oo_cable_embrayage_r3) FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM oo_cable_embrayage_r3 t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  IF v_apres = v_total THEN
    RAISE NOTICE 'mandat PG cable_embrayage_r3 : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat PG cable_embrayage_r3 : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM oo_cable_embrayage_r3);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM oo_cable_embrayage_r3 t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat PG cable_embrayage_r3 : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM oo_cable_embrayage_r3 t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat PG cable_embrayage_r3 : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM oo_cable_embrayage_r3)) THEN
    RAISE EXCEPTION 'mandat PG cable_embrayage_r3 : une autre colonne a changé';
  END IF;
END
$oo_cable_embrayage_r3$;
