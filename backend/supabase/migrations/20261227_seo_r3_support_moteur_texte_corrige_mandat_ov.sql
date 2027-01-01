-- =============================================================================
-- Migration : support moteur, texte servi de la page conseils R3 corrigé (mandat OV)
-- Date      : 2026-12-30
-- Scope     : public.__seo_gamme_conseil, gamme 247, 10 lignes (S7 comprise) : titre et texte.
--               Aucun DDL, aucun DELETE, aucune ligne ajoutée, aucune adresse de page modifiée.
--               Titre et description Google, grand titre et ligne S2_DIAG (vide) : non touchés.
-- =============================================================================
-- POURQUOI : couples, cotes, clés, kilométrages et durées sans deux sources, ordre de serrage
--    contradictoire, texte coupé (« offreuvoir »), phrase interne (« 3 identifiées »), accords,
--    lien de diagnostic qui revient sur la même page, marques qui ne sont pas en vente.
-- TEXTE : un fait tient par deux éditeurs indépendants ; adresses et phrases lues au dossier.
-- ORDRE : seule, avant ou après la R1 et le grand titre.
-- GARDE : md5 du titre et du texte de chaque ligne. Déjà corrigés : rien à faire.
--    Tout autre état : erreur, rien n'est écrit.
-- RETOUR : 20261227_seo_r3_support_moteur_texte_corrige_mandat_ov.down.sql, à la main.

DO $ov_support_moteur_r3$
DECLARE
  v_total  constant integer := 10;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1).
  CREATE TEMP TABLE ov_support_moteur_r3 (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO ov_support_moteur_r3 (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('175', '247', 'S1', '1dc8d55f25744598858da8b582852796', '45a6298655c32bad443eab330866a048',
     'Rôle et emplacement du support moteur :',
     $ov_txt$<p>Le <b>support moteur</b> est la pièce qui fixe le moteur sur la caisse de la voiture : il en porte le poids, limite ses mouvements et filtre ses vibrations. On l'appelle aussi silent bloc moteur. Quand il est usé, les vibrations et les bruits passent dans l'habitacle : les symptômes sont détaillés juste après.</p>
<p><b>Où se trouve le support moteur ?</b> Il y en a plusieurs autour du moteur, en général à droite, à gauche et en bas. D'autres tiennent la boîte de vitesses. Leur nombre et leur place changent d'un modèle à l'autre.</p>
<p><b>De quoi est-il fait ?</b> Du caoutchouc est placé entre deux parties en métal. Un support hydraulique contient en plus un liquide qui aide à amortir les vibrations. En bas, la biellette anti-couple retient le moteur quand il veut basculer à l'accélération.</p>
<p><a href="/reference-auto/support-moteur">En savoir plus : la définition du support moteur</a></p>$ov_txt$),
    ('177', '247', 'S2', '9cea95e3e188b0f24e2954c1f705eb38', 'fbe5d0e6b11af480f27a835b40ec2983',
     'Symptômes d''un support moteur HS et quand le changer :',
     $ov_txt$<p>Les symptômes d'un support moteur usé sont des vibrations dans l'habitacle, un bruit sourd à l'accélération et un moteur qui bouge trop.</p>
<ul>
<li><b>Vibrations</b> : vous les sentez au ralenti dans le volant, le plancher ou les sièges.</li>
<li><b>Bruit</b> : un claquement ou un coup sourd se produit quand vous accélérez, quand vous relâchez l'accélérateur ou quand vous engagez une vitesse.</li>
<li><b>À-coups</b> : la voiture donne une secousse au passage des vitesses ou à la reprise.</li>
<li><b>Moteur qui bouge</b> : capot ouvert, il se soulève, se balance ou penche d'un côté.</li>
<li><b>Pièce abîmée</b> : le caoutchouc est fendu, affaissé ou décollé du métal. Un support hydraulique peut laisser couler son liquide.</li>
</ul>
<p><b>Support de boîte de vitesses HS : quels symptômes ?</b> Des à-coups au passage des vitesses et à la reprise, des claquements sourds et des vibrations. Ces signes ressemblent à ceux d'un support moteur : faites contrôler les deux.</p>
<p><b>Ces signes ne suffisent pas à accuser le support.</b> Des vibrations peuvent aussi venir du moteur lui-même, des roues ou de la direction. Au ralenti, un raté d'allumage secoue aussi le moteur : voyez nos conseils sur la <a href="/blog-pieces-auto/conseils/bougie-d-allumage">bougie d'allumage</a>.</p>
<p><b>Comment contrôler sans danger ?</b> Regardez d'abord les supports moteur arrêté et froid. L'essai moteur tournant se fait à deux : frein de stationnement serré, pied appuyé sur la pédale de frein, et la personne qui regarde se tient sur le côté, jamais devant la voiture. Gardez les mains, les cheveux et les vêtements loin des courroies et du ventilateur. Arrêtez tout si le moteur bouge fortement.</p>
<p><b>Quand le changer ?</b> Dès qu'il est fendu, affaissé, décollé ou qu'il fuit. Faites-le avant la panne complète : un support cassé laisse le moteur bouger et abîmer d'autres pièces.</p>$ov_txt$),
    ('conseil-247-S3-1771439229646', '247', 'S3', 'f8e590b48f3b463dbca8bd2f43a0da71', '27a03694311e467893e68a57c7e5cfe9',
     'Comment choisir votre support moteur :',
     $ov_txt$<p>Voici ce qu'il faut vérifier avant de commander :</p>
<ul>
<li><b>Véhicule</b> : choisissez la marque, le modèle, l'année et la motorisation exacte. La carte grise aide à ne pas se tromper.</li>
<li><b>Position</b> : repérez le support à changer, droit, gauche, avant, arrière, supérieur ou inférieur. Ils ne sont pas interchangeables.</li>
<li><b>Type</b> : reprenez le même, en caoutchouc, hydraulique, piloté ou en forme de biellette.</li>
<li><b>Fixations</b> : comparez la forme et l'emplacement des trous avec ceux de l'ancienne pièce.</li>
<li><b>Souplesse</b> : gardez un support équivalent à celui d'origine. Un modèle plus dur laisse passer davantage de vibrations.</li>
<li><b>Support moteur ou support de boîte</b> : ce sont deux pièces différentes. Vérifiez laquelle est abîmée avant de commander.</li>
</ul>
<p>Voyez les <a href="/pieces/support-moteur-247.html">supports moteur prévus pour votre véhicule</a>.</p>$ov_txt$),
    ('178', '247', 'S4_DEPOSE', 'fdbd586bead9e2f6d9060bcb7135bacc', 'fed54a63bffc3a9e7571cf9061ce9203',
     'Démontage du support moteur :',
     $ov_txt$<p>Pendant tout le démontage, le moteur doit rester soutenu : sans son support, il peut basculer ou tomber. L'ordre des gestes change selon la voiture et la position du support. Suivez la notice de réparation de votre modèle.</p>
<p><b>À réunir :</b> la notice, un cric d'atelier, des chandelles, des cales de roue, une barre de soutien du moteur ou un second cric avec une large cale en bois, une clé dynamométrique, du dégrippant, des gants, des lunettes de protection et le support neuf.</p>
<ol>
  <li><strong>Sécuriser la voiture</strong> — Garez-la sur un sol plat et dur. Coupez le contact, serrez le frein de stationnement et calez les roues qui restent au sol. Attendez que le moteur et l'échappement soient froids.</li>
  <li><strong>Débrancher la batterie</strong> — Faites-le quand la notice le demande et avant de travailler près du ventilateur, qui peut démarrer seul. Débranchez la borne négative en premier.</li>
  <li><strong>Lever la voiture</strong> — Posez-la sur des chandelles, aux points de levage prévus par le constructeur. Ne travaillez jamais sous une voiture tenue par un cric seul.</li>
  <li><strong>Retirer le cache sous le moteur</strong> — S'il y en a un, démontez-le pour voir le support et ses fixations. Gardez ses vis.</li>
  <li><strong>Soutenir le moteur</strong> — Installez la barre de soutien, ou le second cric avec la cale en bois à plat entre le cric et le carter. Soulagez le poids du moteur sans le soulever. Faites-le avant de desserrer la moindre vis du support.</li>
  <li><strong>Protéger les mains et le corps</strong> — Ne vous glissez jamais sous un moteur tenu par un cric seul : gardez la barre ou un second appui. Ne mettez pas les doigts entre le moteur, le support et la caisse.</li>
  <li><strong>Dégager l'accès</strong> — Écartez les câbles et les durites qui gênent, sans tirer dessus. Si la notice demande d'ouvrir le circuit de refroidissement, faites-le moteur froid. Récupérez le liquide dans un bac fermé, loin des enfants et des animaux : il est toxique.</li>
  <li><strong>Repérer le montage</strong> — Notez le sens du support et la place de chaque vis et de chaque rondelle. Une photo aide au remontage.</li>
  <li><strong>Débloquer les vis</strong> — Si une vis résiste, mettez du dégrippant et laissez-le agir. Il est très inflammable : tenez-le loin d'une flamme, d'une étincelle ou d'une pièce chaude. Ne forcez pas, la vis pourrait casser.</li>
  <li><strong>Sortir l'ancien support</strong> — Retirez les vis dans l'ordre de la notice, puis dégagez la pièce sans faire bouger le moteur. S'il bouge, arrêtez-vous et reprenez le soutien.</li>
  <li><strong>Contrôler les fixations</strong> — Nettoyez les filetages et les surfaces d'appui. Écartez toute vis tordue, rouillée ou au filetage abîmé.</li>
</ol>$ov_txt$),
    ('179', '247', 'S4_REPOSE', '8f101bd08b368f98c3095bd8f549353e', 'f1d0f485f5a52cef47e581d54ac8bf30',
     'Remontage du support moteur : procédure complète',
     $ov_txt$<p>Le support neuf se pose sans forcer, moteur toujours soutenu. Le serrage final se fait une fois le poids du moteur revenu sur ses supports, sauf si la notice dit autre chose.</p>
<ol>
  <li><strong>Comparer les deux pièces</strong> — La forme, la hauteur et l'emplacement des trous doivent être les mêmes. En cas d'écart, ne montez pas le support neuf.</li>
  <li><strong>Placer le support neuf</strong> — Mettez-le dans le même sens que l'ancien. Si les trous ne tombent pas en face, réglez la hauteur du moteur très peu à la fois. Trop levé, il tire sur les durites, les câbles et l'échappement.</li>
  <li><strong>Poser les vis à la main</strong> — Engagez-les toutes avant d'en serrer une seule. Une vis qui accroche est de travers : ressortez-la. Montez des vis neuves là où la notice le demande et à la place des vis abîmées.</li>
  <li><strong>Descendre le moteur</strong> — Baissez le cric lentement, jusqu'à ce que le poids repose sur le support. Gardez les mains hors de l'espace qui se referme.</li>
  <li><strong>Serrer au couple</strong> — Utilisez la clé dynamométrique, avec le couple et l'ordre de serrage de la notice. Ne serrez jamais au ressenti.</li>
  <li><strong>Remettre ce qui a été démonté</strong> — Rebranchez les connecteurs, replacez les durites et les câbles, puis vérifiez que rien n'est pincé ou trop tendu.</li>
  <li><strong>Retirer les outils et le soutien</strong> — Enlevez la barre ou le second cric, puis remontez le cache sous le moteur avec toutes ses vis.</li>
  <li><strong>Reposer la voiture</strong> — Vérifiez que personne ni aucun outil n'est dessous. Levez-la au cric, retirez les chandelles, puis descendez-la doucement.</li>
  <li><strong>Rebrancher la batterie</strong> — Si vous l'aviez débranchée, commencez par la borne positive. Passez ensuite aux vérifications ci-dessous.</li>
</ol>$ov_txt$),
    ('conseil-247-S5-1771439229697', '247', 'S5', '9b24ed02760f6008456182837dcc4591', 'ad309bdc5d0460d508f014b65d277daf',
     'Erreurs à éviter avec le support moteur :',
     $ov_txt$<ol>
  <li><strong>Toucher aux vis du support avant de soutenir le moteur</strong> — le moteur peut basculer ou tomber → posez la barre de soutien, ou le cric et sa cale en bois, avant tout desserrage</li>
  <li><strong>Appuyer le cric directement sur le carter</strong> — il peut se déformer ou se fendre → placez une large cale en bois à plat entre les deux</li>
  <li><strong>Lever trop haut</strong> — les durites, les câbles et l'échappement sont tirés → soulagez seulement le poids du moteur</li>
  <li><strong>Changer un support sans regarder les autres</strong> — un support abîmé fait travailler davantage ses voisins → contrôlez tous les supports et la biellette anti-couple</li>
  <li><strong>Monter un support plus dur ou d'une autre position</strong> — il transmet davantage de vibrations ou ne se fixe pas → reprenez la même position et le même type</li>
  <li><strong>Serrer au ressenti</strong> — trop ou trop peu serrée, une vis peut casser ou se desserrer → suivez le couple et l'ordre de la notice, avec une clé dynamométrique</li>
  <li><strong>Laisser une fuite d'huile</strong> — l'huile abîme le caoutchouc du support neuf → réparez la fuite avant le montage</li>
</ol>$ov_txt$),
    ('conseil-247-S6', '247', 'S6', '0a26bf7dd1dbec69ffef742efc4608bc', '75b602f348c07c6ca9b1eaba5a32ea6b',
     'Vérifications après remplacement du support moteur',
     $ov_txt$<p>Contrôlez d'abord moteur arrêté, puis au ralenti, puis sur la route à basse vitesse.</p>
<ul>
<li><b>Fixations</b> : toutes les vis sont en place et serrées au couple de la notice.</li>
<li><b>Support neuf</b> : le caoutchouc n'est ni pincé ni tordu, et le moteur est à sa place.</li>
<li><b>Durites, câbles et échappement</b> : rien n'est pincé, tendu ou en contact avec une pièce qui bouge.</li>
<li><b>Courroie</b> : moteur arrêté, vérifiez que la <a href="/blog-pieces-auto/conseils/courroie-d-accessoire">courroie d'accessoire</a> est bien en place et n'est pas abîmée.</li>
<li><b>Au ralenti</b> : démarrez dehors ou dans un lieu bien aéré. Regardez depuis le côté, les mains loin des courroies et du ventilateur. Le moteur ne doit plus se balancer et aucun liquide ne doit couler.</li>
<li><b>Sur la route</b> : essayez la voiture à basse vitesse, dans un endroit dégagé. Les claquements et les à-coups doivent avoir disparu.</li>
</ul>
<p><b>Quand s'arrêter :</b> si le moteur bouge encore, si un claquement revient ou si un liquide coule, coupez le moteur et faites contrôler le montage avant de rouler.</p>$ov_txt$),
    ('conseil-247-S_GARAGE-1774390842598', '247', 'S_GARAGE', 'f3f2dcc7c7fca51fc550d2892155030b', 'f64c66af2ee85ea8bc5be8e3aca678de',
     'Quand confier le remplacement du support moteur à un professionnel :',
     $ov_txt$<div class="garage-callout"><p>Confiez ce travail à un professionnel si vous n'avez pas de quoi soutenir le moteur sans risque. C'est une opération délicate : le moteur peut bouger ou tomber.</p><p><strong>Faites-le aussi si :</strong></p><br>- vous n'avez pas la notice, le couple ou l'ordre de serrage<br>- une vis est bloquée ou cassée, ou un filetage est abîmé<br>- le point de fixation sur la caisse est rouillé ou fendu<br>- il faut ouvrir le circuit de refroidissement ou démonter une courroie pour atteindre le support<br>- les vibrations ou les bruits restent après le changement</div>$ov_txt$),
    ('conseil-247-S7-1771439229748', '247', 'S7', 'be049e5570648a7b33fe307545222ef8', 'a79fb4930ade0fb1125352bc4eb64713',
     'Pièces à contrôler et à remplacer avec le support moteur',
     $ov_txt$<p>Faut-il changer autre chose en même temps ? Seulement ce qui est abîmé, mais profitez de l'accès pour contrôler ces pièces.</p>
<ul>
<li><strong><a href="/pieces/support-de-boite-vitesse-249.html">Support de boîte de vitesses</a></strong> : Contrôlez-le aussi : si un support est affaissé, l'autre travaille davantage.</li>
<li><strong><span data-gamme-link="unresolved">Bras ou biellette anti-couple</span></strong> : Cette pièce limite le mouvement du moteur à l'accélération. Remplacez-la si son caoutchouc est fendu.</li>
<li><strong><a href="/pieces/durite-de-refroidissement-475.html">Durites de refroidissement</a></strong> : Un moteur qui bouge trop tire dessus. Après le remontage, vérifiez qu'aucune n'est pliée ou fendue et qu'il n'y a pas de fuite.</li>
<li><strong><span data-gamme-link="unresolved">Câbles électriques</span></strong> : Après le remontage, vérifiez qu'aucun câble n'est pincé ou trop tendu.</li>
<li><strong><span data-gamme-link="unresolved">Échappement</span></strong> : Les mouvements du moteur le fatiguent. Contrôlez le serrage des colliers et l'état du flexible, le tuyau souple de l'échappement.</li>
</ul>$ov_txt$),
    ('conseil-247-S8-1771439229836', '247', 'S8', '1f1c8e16722b69fe5622f8d802eeb34e', '657005c3641b0bbdf0241e56de0cc7bd',
     'Questions fréquentes sur le support moteur :',
     $ov_txt$<details><summary><b>Peut-on rouler avec un support moteur HS ?</b></summary><p>Non, ne continuez pas à rouler ainsi : faites-le contrôler et changer dès que possible. Si le support est cassé, si une fixation est desserrée ou si le moteur bouge fortement, ne prenez pas la route et faites remorquer la voiture.</p></details>

<details><summary><b>Support moteur HS : quels sont les risques si on attend ?</b></summary><p>Le moteur bouge davantage et abîme les pièces autour de lui : <a href="/blog-pieces-auto/conseils/durite-de-refroidissement">durites de refroidissement</a>, échappement, câbles et transmission. Les autres supports travaillent aussi davantage. Si le support casse, le moteur n'est plus bien tenu.</p></details>

<details><summary><b>Quel bruit fait un support moteur HS ?</b></summary><p>Un claquement ou un coup sourd, surtout quand vous accélérez, quand vous relâchez l'accélérateur ou quand vous engagez une vitesse. Une autre pièce peut faire un bruit proche : faites contrôler avant de commander.</p></details>

<details><summary><b>Comment savoir si un support moteur est mort ?</b></summary><p>Regardez le caoutchouc, moteur arrêté et froid : s'il est fendu, affaissé ou décollé du métal, le support est à changer. Des vibrations au ralenti et un moteur qui bouge trop vont dans le même sens.</p></details>

<details><summary><b>Combien de temps dure un support moteur ?</b></summary><p>Il n'a pas de date de changement fixe : il se contrôle aux révisions et se change selon son état. Une fuite d'huile sur le caoutchouc raccourcit sa durée de vie.</p></details>

<details><summary><b>Peut-on changer un support moteur soi-même ?</b></summary><p>Oui, si vous avez l'expérience, la notice et de quoi soutenir le moteur sans risque. Sinon, confiez le travail à un garage. Ne travaillez jamais sous une voiture ou un moteur tenus par un cric seul.</p></details>

<details><summary><b>Faut-il changer tous les supports moteur en même temps ?</b></summary><p>Pas forcément, mais contrôlez-les tous, avec le support de boîte et la biellette anti-couple. Changez ensemble ceux qui sont abîmés : un support fatigué fait travailler davantage le neuf.</p></details>

<details><summary><b>Contrôle technique : que veut dire « support de moteur, anomalie de fixation » ?</b></summary><p>Le contrôleur a vu un défaut sur la fixation du moteur. Selon sa gravité, la défaillance est mineure, majeure ou critique. Une fixation desserrée ou fêlée est critique : la voiture n'a plus le droit de circuler après le jour du contrôle. Faites-la réparer tout de suite.</p></details>

<details><summary><b>Quel est le prix pour changer un support moteur ?</b></summary><p>Il dépend de la voiture, du type de support et du temps passé au garage. Demandez un devis qui sépare la pièce et la main-d'œuvre. Le prix de la pièce s'affiche sur la page des <a href="/pieces/support-moteur-247.html">supports moteur</a>, une fois votre véhicule choisi.</p></details>$ov_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM ov_support_moteur_r3) FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM ov_support_moteur_r3 t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  IF v_apres = v_total THEN
    RAISE NOTICE 'mandat OV support_moteur_r3 : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat OV support_moteur_r3 : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM ov_support_moteur_r3);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM ov_support_moteur_r3 t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat OV support_moteur_r3 : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM ov_support_moteur_r3 t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat OV support_moteur_r3 : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM ov_support_moteur_r3)) THEN
    RAISE EXCEPTION 'mandat OV support_moteur_r3 : une autre colonne a changé';
  END IF;
END
$ov_support_moteur_r3$;
