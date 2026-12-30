-- =============================================================================
-- Migration : corps papillon (gamme 158), texte servi de la page conseils R3 corrigé (mandat OZ)
-- Date      : 2026-12-30
-- Scope     : public.__seo_gamme_conseil, gamme 158, 9 lignes (S7 comprise) : titre et texte.
--             Aucun DDL, aucun DELETE, aucune ligne ajoutée, aucune adresse de page modifiée. Ordre des lignes inchangé.
--             La ligne META n'est pas touchée ; le titre et la description Google non plus.
-- =============================================================================
-- POURQUOI : diamètres, tensions, couples, kilométrages, régimes et prix sans deux sources, réponses coupées,
--    codes internes affichés, liens morts, renvoi à une section absente, S7 sans raisons,
--    aucune mise en garde sur le volet qui peut blesser les doigts.
-- TEXTE : un fait tient par deux éditeurs indépendants ; aucune précaution retirée.
-- ORDRE : seule, avant ou après la R1 et le grand titre.
-- GARDE : md5 du titre et du texte de chaque ligne. Déjà corrigés : rien à faire. Tout autre état :
--    erreur, rien n'est écrit.
-- RETOUR : 20261227_seo_r3_corps_papillon_texte_corrige_mandat_oz.down.sql, à la main.

DO $oo_corps_papillon_r3$
DECLARE
  v_total  constant integer := 9;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1).
  CREATE TEMP TABLE oo_corps_papillon_r3 (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO oo_corps_papillon_r3 (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('133', '158', 'S1', '4c4e9bc94bd58e0b633f6f9dc7e0351f', '71b6f949fc2506294246320ace6c9acc',
     'Rôle et emplacement du boîtier papillon (corps papillon) :',
     $oz_txt$<p>Le <b>boîtier papillon</b>, ou <b>corps papillon</b>, est la pièce qui règle l'arrivée d'air dans le moteur : un volet rond, le papillon, y pivote pour laisser passer plus ou moins d'air. Sur un moteur essence, il s'ouvre quand vous accélérez et il est presque fermé au ralenti.</p>
<p><b>Où se trouve le boîtier papillon ?</b> Il se trouve entre le <a href="/blog-pieces-auto/conseils/filtre-a-air">filtre à air</a> et le collecteur d'admission, la pièce qui répartit l'air entre les cylindres. Suivez le gros tuyau d'air qui part du filtre : il arrive sur le boîtier.</p>
<p><b>À quoi ressemble un corps papillon ?</b> À un conduit court et rond, avec un disque mobile à l'intérieur. Sur le côté, il porte soit un câble, soit un petit moteur électrique et son connecteur.</p>
<p><b>Comment fonctionne le papillon ?</b> Sur les voitures anciennes, un câble relie la pédale d'accélérateur au papillon. Sur les autres, un capteur lit la position de la pédale, le calculateur choisit l'ouverture et un petit moteur électrique fait tourner le volet. Un capteur de position indique en retour au calculateur l'ouverture du papillon.</p>
<p><b>Et sur un moteur diesel ?</b> Le papillon reste ouvert la plupart du temps : c'est normal. Il se ferme en partie pour aider la <a href="/blog-pieces-auto/conseils/vanne-egr">vanne EGR</a> à recycler les gaz d'échappement, et à l'arrêt du moteur pour éviter les secousses.</p>
<p>On dit aussi corps de papillon ou corps d'accélérateur. Pour en savoir plus, lisez la <a href="/reference-auto/corps-papillon">définition du boîtier papillon</a>.</p>$oz_txt$),
    ('135', '158', 'S2', '2de54c69c3aac13fe29a3a00b501ade6', '0698745dc3d763a0bb9daf592d89233f',
     'Quand changer le boîtier papillon :',
     $oz_txt$<p>Changez le boîtier papillon si son volet reste bloqué, ou si son moteur électrique ou son capteur est en panne. S'il est seulement encrassé, un nettoyage peut suffire. Voici les symptômes d'un corps papillon encrassé ou HS :</p>
<ul>
<li><b>Ralenti instable</b> : le régime monte et descend tout seul, ou le moteur cale quand la voiture s'arrête.</li>
<li><b>À-coups à l'accélération</b> : la voiture hésite ou répond en retard à la pédale.</li>
<li><b>Perte de puissance</b> : la voiture peut passer en mode dégradé, qui limite la puissance.</li>
<li><b>Voyant moteur allumé</b> : faites lire les codes défaut. Les codes P0120 à P0124 désignent le circuit du capteur de position du papillon ou de la pédale, pas forcément une pièce à changer.</li>
<li><b>Consommation en hausse</b> : le moteur reçoit mal son air ou son carburant.</li>
<li><b>Sifflement à l'admission</b> : il vient le plus souvent d'une fuite d'air, au joint ou à un tuyau.</li>
</ul>
<p>Ces signes ne prouvent pas que le boîtier papillon est en cause. Une fuite d'air, un connecteur oxydé ou un <a href="/blog-pieces-auto/conseils/debitmetre-d-air">débitmètre d'air</a> en panne peuvent donner les mêmes.</p>
<p><b>Comment savoir si un boîtier papillon est encrassé ou en panne ?</b> Regardez l'intérieur, contact coupé et moteur froid, après avoir retiré le tuyau d'air : un dépôt noir et gras montre qu'il est encrassé. Si le défaut revient après un nettoyage, faites contrôler le moteur électrique, le capteur et les fils avant d'acheter.</p>
<p><b>Un bruit veut-il dire que le boîtier papillon est HS ?</b> Pas forcément. Un sifflement fait d'abord penser à une fuite d'air autour du boîtier : contrôlez le joint et les colliers. Un bruit accompagné du voyant moteur ou d'un ralenti instable demande un contrôle au garage.</p>
<p><b>Peut-on rouler avec un boîtier papillon défectueux ?</b> Non, pas si le moteur cale, perd sa puissance ou répond mal à la pédale. Arrêtez-vous dans un endroit sûr et faites remorquer la voiture. Si elle roule encore normalement, faites-la contrôler sans attendre.</p>
<p><b>Que risque-t-on si on attend ?</b> On risque surtout de caler ou de perdre la puissance du moteur en pleine circulation, par exemple pendant un dépassement. La consommation peut aussi augmenter.</p>
<p><b>Combien de temps dure un boîtier papillon ?</b> Il n'a pas de durée fixée : il dure en général longtemps et se change quand il est en panne. Des vapeurs d'huile et de la suie l'encrassent peu à peu. Un filtre à air changé à temps limite ces dépôts.</p>$oz_txt$),
    ('conseil-158-S3-1771439207334', '158', 'S3', 'cda6a5adae6f440d03e879d00e69ca1a', 'dc2eafad185f92a6c484a114d3195001',
     'Comment choisir votre boîtier papillon :',
     $oz_txt$<p>Voici ce qu'il faut vérifier avant de commander :</p>
<ul>
<li><b>Véhicule et moteur</b> : choisissez la marque, le modèle, l'année et la motorisation exacte. Un même modèle peut avoir un boîtier différent selon le moteur. Le numéro d'identification du véhicule (VIN), en case E, aide à trouver la bonne référence.</li>
<li><b>Commande</b> : à câble ou électrique, reprenez le même type.</li>
<li><b>Diamètre du conduit</b> : il doit être le même que sur l'ancienne pièce.</li>
<li><b>Capteur de position du papillon</b> : il est souvent intégré au boîtier. Regardez s'il est compris, et s'il est du même type que l'ancien.</li>
<li><b>Connecteur</b> : comparez sa forme et son nombre de broches.</li>
<li><b>Raccords</b> : comptez les petits tuyaux d'air ou de liquide de refroidissement qui arrivent sur le boîtier. Le nouveau doit avoir les mêmes.</li>
<li><b>Joint</b> : regardez s'il est fourni, sinon commandez-le en même temps.</li>
<li><b>Apprentissage</b> : cherchez dans la notice si votre voiture demande un outil de diagnostic après le montage.</li>
</ul>
<p>Comparez l'ancienne et la nouvelle pièce avant le montage. Vous pouvez aussi voir les <a href="/pieces/corps-papillon-158.html">boîtiers papillon prévus pour votre véhicule</a>.</p>$oz_txt$),
    ('136', '158', 'S4_DEPOSE', 'b498800b223572df734fb67e56354fed', '39b8acb5dbfbb4362f061a65dc46f819',
     'Démontage du boîtier papillon :',
     $oz_txt$<p>Pour changer un boîtier papillon, on retire le tuyau d'air, on débranche le connecteur, on dévisse la pièce, puis on remonte la nouvelle avec un joint neuf. La notice de votre voiture passe avant les étapes ci-dessous.</p>
<ol>
<li>Garez la voiture sur un sol plat, serrez le frein de stationnement et coupez le contact.</li>
<li>Laissez refroidir le moteur : ses pièces et son liquide de refroidissement peuvent brûler.</li>
<li>Débranchez la batterie, en commençant par la borne négative. Le volet ne doit pas pouvoir bouger pendant le travail. Mettez des gants et des lunettes de protection.</li>
<li>Desserrez les colliers et retirez le tuyau d'air. Si l'accès est gêné, démontez aussi le boîtier du filtre à air.</li>
<li>Débranchez le connecteur en tirant sur la prise, jamais sur les fils. Sur un modèle à câble, décrochez le câble d'accélérateur.</li>
<li>Notez la place des petits tuyaux. Retirez ceux qui transportent de l'air.</li>
<li>Si du liquide de refroidissement passe dans le boîtier, débranchez ses tuyaux seulement quand le moteur est froid, et n'ouvrez jamais le circuit à chaud. Bouchez les tuyaux et récupérez le liquide dans un bac : il est toxique. Gardez-le loin des enfants et des animaux, puis portez-le en déchetterie.</li>
<li>Retirez les vis sans en laisser tomber. Ne forcez pas sur le volet.</li>
<li>Sortez le boîtier, puis retirez l'ancien joint.</li>
<li>Bouchez l'entrée du collecteur avec un chiffon propre. Une vis ou un débris tombé dedans peut casser le moteur.</li>
</ol>$oz_txt$),
    ('137', '158', 'S4_REPOSE', '26386a53f4c5e3845dc407e3e0cdba78', '85cfa9ee387e63b585bb03b604a7eb94',
     'Remontage du boîtier papillon :',
     $oz_txt$<p>Le remontage se fait contact coupé, batterie débranchée et moteur froid, avec des gants et des lunettes.</p>
<ol>
<li>Comparez le nouveau boîtier avec l'ancien : diamètre, trous de vis, connecteur et raccords.</li>
<li>Nettoyez la surface du collecteur où s'appuie le joint, sans la rayer et sans rien laisser tomber dans le moteur.</li>
<li>Retirez le chiffon. Posez un joint neuf. Ne le remplacez pas par de la pâte à joint au silicone : elle peut abîmer la sonde lambda.</li>
<li>Présentez le boîtier et vissez toutes les vis à la main.</li>
<li>Serrez peu à peu, en croix, au couple de la notice, avec une clé dynamométrique.</li>
<li>Remettez chaque petit tuyau à sa place. Poussez le connecteur jusqu'au verrouillage. Sur un modèle à câble, raccrochez le câble d'accélérateur.</li>
<li>Remontez le tuyau d'air et serrez ses colliers. Si le <a href="/pieces/filtre-a-air-8.html">filtre à air</a> est sale, changez-le.</li>
<li>Si vous avez débranché un tuyau de liquide de refroidissement, complétez le niveau moteur froid, avec le liquide demandé par la notice.</li>
<li>Rebranchez la batterie, en commençant par la borne positive. À partir de là, ne mettez plus les doigts dans le conduit : le volet peut bouger dès que le contact est mis.</li>
<li>Faites l'apprentissage du papillon comme l'indique la notice. Sans lui, le ralenti peut rester instable.</li>
</ol>$oz_txt$),
    ('conseil-158-S5-1771439207388', '158', 'S5', '29922e3fa8305c8b6a10fc4132f54418', '5422defda5a6c4384c84f6d05c02476e',
     'Erreurs à éviter avec le boîtier papillon :',
     $oz_txt$<ol>
<li><strong>Forcer le volet d'un papillon motorisé</strong> — le petit moteur ou ses engrenages peuvent casser → ne l'ouvrez pas à la main.</li>
<li><strong>Mettre les doigts dans le conduit, contact mis</strong> — le volet peut se fermer d'un coup et vous blesser → coupez le contact et débranchez la batterie avant de travailler.</li>
<li><strong>Changer la pièce sans chercher la panne</strong> — un fil abîmé, un connecteur oxydé ou une fuite d'air donne les mêmes signes → faites lire les codes défaut et contrôler le câblage.</li>
<li><strong>Prendre un nettoyant quelconque, par exemple pour freins ou pour carburateur</strong> — il peut abîmer le revêtement ou les pièces électroniques → prenez un produit prévu pour les boîtiers papillon.</li>
<li><strong>Vaporiser le produit sur le volet ou le connecteur d'un modèle électrique</strong> — il peut couler jusqu'aux pièces électroniques → mettez-le sur un chiffon.</li>
<li><strong>Remonter l'ancien joint</strong> — de l'air entre par la fuite et le ralenti devient instable → montez un joint neuf.</li>
<li><strong>Oublier l'apprentissage</strong> — le calculateur garde les réglages de l'ancienne pièce → suivez la procédure de la notice après le montage ou le nettoyage.</li>
<li><strong>Commander sans comparer les pièces</strong> — une pièce d'un autre diamètre ou avec un autre connecteur ne convient pas → partez de la motorisation exacte et comparez avec l'ancien boîtier.</li>
</ol>$oz_txt$),
    ('conseil-158-S6-20260301', '158', 'S6', 'bc27a26ca98f5dcfbcccf1b820bf9dfa', '83cdc860204cde76f576ba03aee73e8a',
     'Vérifications après le changement du boîtier papillon',
     $oz_txt$<p>Contrôlez le ralenti et l'étanchéité avant de reprendre la route, dans cet ordre :</p>
<ol>
<li><b>Montage</b> : vérifiez que le connecteur, les tuyaux et les colliers sont bien en place, et qu'aucun outil ni chiffon ne reste près du moteur.</li>
<li><b>Démarrage</b> : dans un endroit aéré, frein de stationnement serré, laissez tourner le moteur au ralenti. Gardez les mains, les cheveux et les vêtements loin des courroies et du ventilateur.</li>
<li><b>Ralenti</b> : il doit devenir stable une fois le moteur chaud. S'il monte et descend, l'apprentissage est peut-être à refaire.</li>
<li><b>Fuite d'air</b> : écoutez autour du boîtier. Un sifflement montre un joint mal posé ou un collier mal serré.</li>
<li><b>Liquide de refroidissement</b> : si vous avez débranché un tuyau, cherchez une fuite, puis contrôlez le niveau moteur froid.</li>
<li><b>Accélération</b> : à l'arrêt, au point mort, appuyez doucement sur la pédale. Le régime doit monter sans à-coup et redescendre quand vous la relâchez.</li>
<li><b>Voyant moteur</b> : il doit rester éteint. Sinon, faites relire les codes défaut.</li>
<li><b>Premier trajet</b> : roulez un peu à basse vitesse, loin de la circulation, et vérifiez que la voiture répond bien à la pédale.</li>
</ol>
<p>Si le moteur cale ou s'emballe, coupez le contact à l'arrêt et faites contrôler le montage avant de rouler.</p>$oz_txt$),
    ('conseil-158-S7-1771439207438', '158', 'S7', '8f17f7cc000c688680277672f7c22cb7', '8dc71b49c410546b74be0a7aa7f957e0',
     'Pièces à contrôler et à remplacer avec le boîtier papillon',
     $oz_txt$<p>Ces pièces touchent aussi à l'arrivée d'air. Contrôlez-les en même temps :</p>
<ul>
<li><strong>Joint du boîtier papillon</strong> : il se change à chaque démontage. L'ancien peut laisser entrer de l'air.</li>
<li><strong><a href="/pieces/filtre-a-air-8.html">Filtre à air</a></strong> : trop sale, il laisse passer des impuretés qui se déposent sur le papillon.</li>
<li><strong><a href="/pieces/debitmetre-d-air-3927.html">Débitmètre d'air</a></strong> : il mesure l'air qui entre. En panne, il donne aussi un ralenti instable et des à-coups.</li>
<li><strong><a href="/pieces/vanne-egr-1145.html">Vanne EGR</a></strong> : elle renvoie des gaz d'échappement dans l'admission, et leur suie encrasse le papillon.</li>
<li><strong><a href="/pieces/valve-de-reglage-du-ralenti-1298.html">Valve de réglage du ralenti</a></strong> : sur certains modèles à câble, c'est elle qui règle l'air au ralenti. Elle s'encrasse comme le papillon.</li>
</ul>$oz_txt$),
    ('conseil-158-S8-1771439207485', '158', 'S8', 'b4f961d4e20f66d8efac283f35af90a6', 'e9620e5d9b4e9d7f4464fdd1d071fd5f',
     'Questions fréquentes sur le boîtier papillon :',
     $oz_txt$<details><summary><b>Comment nettoyer un boîtier papillon ?</b></summary><p>Frottez doucement le volet et le conduit avec un chiffon propre et un nettoyant prévu pour les boîtiers papillon. Travaillez contact coupé, batterie débranchée et moteur froid, avec des gants et des lunettes, dans un endroit aéré. Ce produit s'enflamme facilement : tenez-le loin de toute flamme et des enfants. Ne forcez pas le volet et, s'il est motorisé, ne l'ouvrez pas à la main. Laissez sécher avant de remonter.</p></details>
<details><summary><b>Comment réinitialiser un boîtier papillon sans valise ?</b></summary><p>Cela dépend de la voiture : suivez la notice. Certains modèles refont l'apprentissage seuls, ou après une suite de gestes avec le contact et la pédale. D'autres demandent un outil de diagnostic, aussi appelé valise. N'essayez pas une méthode prévue pour une autre voiture.</p></details>
<details><summary><b>Peut-on changer un boîtier papillon soi-même ?</b></summary><p>Oui, si l'accès est simple et si vous avez la notice, une clé dynamométrique et, quand il le faut, l'outil de diagnostic. Confiez le travail à un professionnel si du liquide de refroidissement passe dans le boîtier et que vous ne savez pas refaire le niveau, ou au moindre doute.</p></details>
<details><summary><b>Quelle différence entre le boîtier et le capteur de position du papillon ?</b></summary><p>Le boîtier règle l'air, le capteur mesure l'ouverture du volet. Le capteur est souvent intégré au boîtier : dans ce cas, on change en général l'ensemble. Quand il est séparé, il peut parfois se changer seul.</p></details>
<details><summary><b>Quel est le prix d'un boîtier papillon ?</b></summary><p>Le prix dépend du véhicule, du type de commande et de la marque. Il s'affiche sur chaque produit une fois votre véhicule sélectionné. Comptez aussi le joint et, en garage, la main-d'œuvre et le réglage avec un outil de diagnostic.</p></details>$oz_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM oo_corps_papillon_r3) FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM oo_corps_papillon_r3 t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  IF v_apres = v_total THEN
    RAISE NOTICE 'mandat OZ corps_papillon_r3 : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat OZ corps_papillon_r3 : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM oo_corps_papillon_r3);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM oo_corps_papillon_r3 t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat OZ corps_papillon_r3 : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM oo_corps_papillon_r3 t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat OZ corps_papillon_r3 : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM oo_corps_papillon_r3)) THEN
    RAISE EXCEPTION 'mandat OZ corps_papillon_r3 : une autre colonne a changé';
  END IF;
END
$oo_corps_papillon_r3$;
