-- =============================================================================
-- Migration : thermostat (gamme 316), texte servi de la page conseils R3 corrigé (mandat PD)
-- Date      : 2026-12-30
-- Scope     : public.__seo_gamme_conseil, gamme 316, 9 lignes (S7 comprise) : titre et texte.
--             Aucun DDL, aucun DELETE, aucune ligne ajoutée, aucune adresse de page modifiée. Ordre des lignes inchangé.
--             La ligne META n'est pas touchée ; le titre et la description Google non plus.
-- =============================================================================
-- POURQUOI : températures, diamètres, couple, kilométrages, durées et prix sans deux sources, sens de montage
--    annoncé à l'envers (« reste bloqué ouvert »), lame de rasoir sur les surfaces d'appui, bouchon entrouvert
--    moteur tournant, classement de marques, tableaux bruts.
-- TEXTE : un fait tient par deux éditeurs indépendants ; aucune précaution retirée.
-- ORDRE : seule, avant ou après la R1 et le grand titre.
-- GARDE : md5 du titre et du texte de chaque ligne. Déjà corrigés : rien à faire. Tout autre état :
--    erreur, rien n'est écrit.
-- RETOUR : 20261227_seo_r3_thermostat_texte_corrige_mandat_pd.down.sql, à la main.

DO $pd_thermostat_r3$
DECLARE
  v_total  constant integer := 9;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1).
  CREATE TEMP TABLE pd_thermostat_r3 (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO pd_thermostat_r3 (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('265', '316', 'S1', '7f0f4da42c1fa556572099f10e6ceeec', 'd2dc5353bd1b04ccedabde17a38504e3',
     'Rôle et emplacement du thermostat :',
     $pd_txt$<p>Le <b>thermostat</b> d'une voiture est la vanne qui règle le passage du liquide de refroidissement entre le moteur et le <a href="/blog-pieces-auto/conseils/radiateur-de-refroidissement">radiateur</a>. Il aide le moteur à chauffer vite, puis à rester à la bonne température. On l'appelle aussi calorstat ou thermostat d'eau. Cette page parle du thermostat du moteur, pas de celui qui règle le chauffage d'une maison.</p>
<p><b>Comment fonctionne-t-il ?</b> Moteur froid, il reste fermé : le liquide tourne dans un petit circuit et le moteur chauffe plus vite. Quand le liquide est assez chaud, une cire se dilate dans le thermostat et ouvre le passage vers le radiateur. Sur certaines voitures, le calculateur du moteur commande aussi l'ouverture : on parle de thermostat piloté.</p>
<p><b>Où se trouve le thermostat ?</b> Il se trouve le plus souvent dans un boîtier fixé sur le moteur, au bout de la grosse <a href="/blog-pieces-auto/conseils/durite-de-refroidissement">durite</a> qui vient du haut du radiateur. Sa place change selon le moteur : la notice de votre voiture la donne.</p>
<p><b>Thermostat ou boîtier de thermostat ?</b> Le boîtier est l'enveloppe qui contient le thermostat. Selon la voiture, le thermostat se change seul ou avec son boîtier, en un seul bloc.</p>
<p>Pour en savoir plus, lisez la <a href="/reference-auto/thermostat">définition du thermostat</a>.</p>$pd_txt$),
    ('267', '316', 'S2', '266259045bc186efdd2ea35d0b23874d', 'd502a2160bbf416f35947169fe754505',
     'Quand changer le thermostat :',
     $pd_txt$<p>Le thermostat se change quand il reste bloqué, ouvert ou fermé, ou quand son boîtier fuit ou se fend. Les signes dépendent de la panne :</p>
<ul>
<li><b>Bloqué fermé</b> : le liquide ne passe plus par le radiateur et le moteur surchauffe. L'aiguille de température monte vers le rouge ou un voyant s'allume.</li>
<li><b>Bloqué ouvert</b> : le moteur met longtemps à chauffer, le chauffage souffle de l'air tiède et la consommation de carburant augmente. Le voyant moteur peut s'allumer.</li>
<li><b>Fuite</b> : du liquide de refroidissement apparaît autour du boîtier et le niveau baisse.</li>
</ul>
<p><b>Le moteur surchauffe : que faire ?</b> Arrêtez-vous dès que vous pouvez le faire sans danger et coupez le moteur. Si de la vapeur sort, éloignez-vous et laissez le capot fermé. N'ouvrez jamais le bouchon du radiateur ou du vase d'expansion tant que le moteur est chaud : le liquide sous pression peut jaillir et vous brûler. Laissez refroidir, puis faites contrôler ou remorquer la voiture.</p>
<p><b>Avant d'accuser le thermostat</b>, contrôlez, moteur froid, le niveau du liquide et les fuites. Une <a href="/blog-pieces-auto/conseils/sonde-de-refroidissement">sonde de température</a>, une <a href="/blog-pieces-auto/conseils/pompe-a-eau">pompe à eau</a> ou un radiateur en mauvais état peuvent donner les mêmes signes. Moteur chaud, ne touchez ni aux durites ni au boîtier : vous pourriez vous brûler.</p>
<p><b>Et s'il fonctionne encore ?</b> Il est utile de le changer pendant un gros travail sur le circuit de refroidissement, comme le changement de la pompe à eau ou du radiateur : cela évite de vider le circuit une seconde fois.</p>$pd_txt$),
    ('conseil-316-S3-1771509185510', '316', 'S3', '0133a8ab0d7530b3945444bec30566c1', '70f09eab658439f1e09f0bb0040cee9f',
     'Comment choisir votre thermostat :',
     $pd_txt$<p>Voici ce qu'il faut vérifier avant de commander :</p>
<ul>
<li><b>Véhicule et moteur</b> : choisissez la marque, le modèle, l'année et la motorisation exacte, essence ou diesel. Le numéro d'identification du véhicule (VIN), en case E, aide à trouver la bonne référence.</li>
<li><b>Température d'ouverture</b> : elle est souvent gravée sur le thermostat. Reprenez celle que le constructeur prévoit pour votre moteur, sans en choisir une plus basse ni plus haute.</li>
<li><b>Forme et diamètre</b> : comparez le thermostat neuf avec l'ancien. Il doit entrer dans son logement sans jeu et sans forcer.</li>
<li><b>Avec ou sans boîtier</b> : regardez si votre voiture demande le thermostat seul ou le bloc complet avec son boîtier.</li>
<li><b>Mécanique ou piloté</b> : un thermostat piloté a une prise électrique. Reprenez le même type que l'ancien, prévu pour votre voiture.</li>
<li><b>Prises et sorties d'eau</b> : sur un boîtier complet, les prises électriques et les raccords des durites doivent être les mêmes et à la même place.</li>
<li><b>Joint</b> : vérifiez s'il est fourni. Sinon, commandez-le en même temps.</li>
</ul>$pd_txt$),
    ('268', '316', 'S4_DEPOSE', '42fa3d5899e4b97207159728a0a6b67f', 'cb5ef4b14ea3ed9a73f21a7e5430d6c4',
     'Démontage du thermostat :',
     $pd_txt$<p>Pour changer un thermostat, on vide une partie du liquide de refroidissement, on ouvre le boîtier, on remplace le thermostat et son joint, puis on remplit et on purge le circuit. La notice de votre voiture passe avant les étapes ci-dessous.</p>
<p>L'accès change beaucoup d'une voiture à l'autre. S'il faut démonter d'autres pièces du moteur, ou si la purge demande un appareil spécial, confiez le travail à un professionnel.</p>
<ol>
<li>Garez la voiture sur un sol plat, serrez le frein de stationnement et coupez le contact.</li>
<li>Attendez que le moteur soit complètement froid. Chaud, le liquide est sous pression et peut vous brûler gravement.</li>
<li>Débranchez la batterie, en commençant par la borne négative. Mettez des gants et des lunettes de protection.</li>
<li>S'il faut passer dessous, calez les roues, levez la voiture aux points prévus par la notice et posez-la sur des chandelles. Ne vous glissez jamais sous une voiture tenue par un cric seul.</li>
<li>Moteur froid, dévissez lentement le bouchon du vase d'expansion ou du radiateur pour faire tomber la pression.</li>
<li>Placez un bac sous le radiateur et videz une partie du liquide, par le bouchon de vidange ou par la durite du bas. Refermez le bouchon ou remettez la durite avant de continuer.</li>
<li>Mettez aussitôt ce liquide dans un récipient fermé, loin des enfants et des animaux : il est toxique si on l'avale. Portez-le en déchetterie, sans jamais le verser à l'égout ni sur le sol.</li>
<li>Repérez le boîtier du thermostat. Débranchez sa prise électrique, s'il en a une.</li>
<li>Desserrez le collier de la durite et retirez-la du boîtier. Gardez le bac dessous : il reste du liquide.</li>
<li>Dévissez le boîtier et retirez-le sans forcer.</li>
<li>Avant de sortir le thermostat, notez ou photographiez son sens et la position de son petit clapet d'air, s'il en a un.</li>
<li>Retirez tout l'ancien joint et nettoyez les deux surfaces avec un grattoir en plastique, sans les rayer. Vérifiez que le logement du thermostat n'est pas abîmé.</li>
</ol>$pd_txt$),
    ('269', '316', 'S4_REPOSE', '80a83696376e8e039196ed913c0872d0', '83fbdd98df866c1b0352b3c3897d619b',
     'Remontage du thermostat :',
     $pd_txt$<p>Le thermostat se remonte dans le même sens que l'ancien, avec un joint neuf, sur des surfaces propres et sèches.</p>
<ol>
<li>Comparez le thermostat neuf avec l'ancien : température d'ouverture, diamètre et forme doivent être les mêmes.</li>
<li>Placez-le dans son logement, la partie à ressort, sensible à la chaleur, du côté du moteur. S'il a un petit clapet d'air, mettez-le en haut, sauf autre consigne de la notice.</li>
<li>Posez le joint neuf bien à plat, sans le tordre ni le plier. N'ajoutez pas de pâte à joint, sauf si le constructeur la demande.</li>
<li>Remettez le boîtier et vissez d'abord toutes les vis à la main. Serrez-les ensuite peu à peu, en croix, à la clé dynamométrique, au couple donné par la notice.</li>
<li>Remettez la durite et son collier, puis la prise électrique du boîtier, jusqu'au déclic.</li>
<li>Remplissez lentement le circuit avec le liquide de refroidissement prévu par le constructeur. S'il est à diluer, utilisez de l'eau déminéralisée.</li>
<li>Rebranchez la batterie, en commençant par la borne positive.</li>
<li>Purgez l'air du circuit en suivant la notice, par la vis de purge ou par le vase d'expansion. Commencez moteur froid, chauffage réglé au plus chaud. Le liquide doit finir par couler sans bulles.</li>
<li>Si le moteur tourne pendant la purge, travaillez dans un endroit aéré. Gardez les mains, les cheveux et les vêtements loin des courroies et du ventilateur, qui peut démarrer seul.</li>
</ol>
<p>Une fois le moteur chaud, ne rouvrez plus le circuit : attendez qu'il soit froid pour compléter le niveau.</p>$pd_txt$),
    ('conseil-316-S5-1771438093429', '316', 'S5', 'cd4d8c494a1612e2285655a04f7276ad', '977e997813d46fac0155ad3bd4ddd7a7',
     'Erreurs à éviter avec le thermostat :',
     $pd_txt$<ol>
<li><strong>Ouvrir le bouchon moteur chaud</strong> — le liquide brûlant peut jaillir → attendez que le moteur soit froid, puis dévissez lentement.</li>
<li><strong>Monter le thermostat à l'envers</strong> — il ne sent plus la chaleur du moteur, qui peut surchauffer → placez la partie à ressort du côté du moteur.</li>
<li><strong>Garder l'ancien joint</strong> — le boîtier peut fuir → mettez un joint neuf, bien à plat.</li>
<li><strong>Laisser des restes de joint</strong> — le joint neuf porte mal et le liquide fuit → nettoyez les deux surfaces, sans les rayer.</li>
<li><strong>Oublier la purge</strong> — une bulle d'air gêne le passage du liquide et le moteur peut surchauffer, même avec un thermostat neuf → purgez le circuit, puis contrôlez le niveau à froid.</li>
<li><strong>Choisir une autre température d'ouverture</strong> — le moteur peut chauffer mal ou trop → reprenez celle prévue par le constructeur.</li>
<li><strong>Trop serrer les vis</strong> — le boîtier peut se fendre ou le joint se déformer → serrez peu à peu, au couple de la notice.</li>
<li><strong>Mettre de l'eau seule dans le circuit</strong> — elle favorise la corrosion et le calcaire → utilisez le liquide de refroidissement prévu par le constructeur.</li>
<li><strong>Continuer à rouler avec un moteur qui surchauffe</strong> — le <a href="/blog-pieces-auto/conseils/joint-de-culasse">joint de culasse</a> ou le moteur peut casser → arrêtez-vous et coupez le moteur.</li>
</ol>$pd_txt$),
    ('conseil-316-S6', '316', 'S6', 'd2862f4b4047c47879e40f50dfd8b968', '5008deccb799dbb56976363059e89fbe',
     'Vérifications après le changement du thermostat',
     $pd_txt$<p>Contrôlez le niveau, la température et les fuites avant de reprendre la route, dans cet ordre :</p>
<ol>
<li><b>Niveau</b> : moteur froid, le liquide doit être entre les repères MIN et MAX du vase d'expansion. Refermez bien le bouchon.</li>
<li><b>Démarrage</b> : dans un endroit aéré, faites tourner le moteur au ralenti. Gardez les mains, les cheveux et les vêtements loin des courroies et du ventilateur.</li>
<li><b>Température</b> : l'aiguille doit monter, puis se stabiliser dans sa zone habituelle. Si elle va vers le rouge ou si un voyant s'allume, coupez aussitôt le moteur.</li>
<li><b>Chauffage</b> : réglé au plus chaud, il doit souffler de l'air chaud une fois le moteur chaud. S'il reste froid, il peut rester de l'air dans le circuit.</li>
<li><b>Fuites</b> : regardez le boîtier et les durites sans les toucher. Regardez de nouveau quand tout est froid : certaines fuites n'apparaissent qu'à chaud, d'autres qu'à froid.</li>
<li><b>Premier trajet</b> : roulez un peu à basse vitesse en surveillant la température, puis garez-vous sur un sol propre. Il ne doit pas y avoir de tache sous le moteur.</li>
<li><b>Second contrôle du niveau</b> : une fois le moteur froid, regardez encore le vase d'expansion et complétez si besoin.</li>
</ol>
<p>Si la température reste anormale, ne reprenez pas la route : faites contrôler le circuit de refroidissement.</p>$pd_txt$),
    ('conseil-316-S7-1771438093479', '316', 'S7', '4692db25b40c680b53ec742573b2f1e2', 'f068878065aad025c1ae5b4380fb0124',
     'Pièces à contrôler et à remplacer avec le thermostat',
     $pd_txt$<p>Le circuit est déjà en partie vidé : c'est le bon moment pour contrôler ou changer ces pièces.</p>
<ul>
<li><strong>Joint neuf</strong> : l'ancien peut fuir s'il est remonté.</li>
<li><strong>Liquide de refroidissement neuf</strong> : il remplace celui qui a été vidé. Prenez le type indiqué par le constructeur.</li>
<li><strong><a href="/pieces/pompe-a-eau-1260.html">Pompe à eau</a></strong> : elle fait circuler le liquide. Si elle fuit ou si son axe a du jeu, remplacez-la en même temps.</li>
<li><strong><a href="/pieces/durite-de-refroidissement-475.html">Durites de refroidissement</a></strong> : l'une d'elles se démonte avec le boîtier. Remplacez une durite dure ou craquelée : elle peut fuir après le remontage.</li>
<li><strong><a href="/pieces/radiateur-de-refroidissement-470.html">Radiateur de refroidissement</a></strong> : bouché ou fissuré, il refroidit mal, même avec un thermostat neuf.</li>
<li><strong><a href="/pieces/vase-d-expansion-397.html">Vase d'expansion</a></strong> : vérifiez qu'il n'est pas fissuré et que son bouchon est bien celui prévu par le constructeur : c'est lui qui tient la pression du circuit.</li>
<li><strong><a href="/pieces/ventilateur-de-refroidissement-508.html">Ventilateur de refroidissement</a></strong> : il refroidit le radiateur à l'arrêt et dans les embouteillages. S'il ne démarre pas quand le moteur chauffe, la surchauffe revient.</li>
<li><strong><a href="/pieces/sonde-de-refroidissement-830.html">Sonde de température</a></strong> : en panne, elle peut donner une mauvaise température et faire accuser le thermostat à tort.</li>
</ul>$pd_txt$),
    ('conseil-316-S8-1771509185553', '316', 'S8', '9c02eab113a55da10a2056d71c5d6841', '652d3f1a73e1623b10c606554ff671d7',
     'Questions fréquentes sur le thermostat :',
     $pd_txt$<details><summary><b>Comment savoir si le thermostat de la voiture est HS ?</b></summary><p>Le moteur surchauffe si le thermostat reste fermé, ou chauffe trop lentement s'il reste ouvert. Dans ce second cas, le chauffage est tiède et la consommation augmente. Vérifiez aussi le niveau du liquide, la sonde de température et la pompe à eau, qui peuvent donner les mêmes signes.</p></details>
<details><summary><b>Peut-on rouler avec un thermostat HS ?</b></summary><p>Non, pas si le moteur surchauffe ou si le boîtier fuit : arrêtez-vous, coupez le moteur et faites remorquer la voiture. Si le thermostat est bloqué ouvert, le moteur reste trop froid. Le danger est moins immédiat, mais faites-le contrôler sans tarder.</p></details>
<details><summary><b>Que risque-t-on si on attend pour changer le thermostat ?</b></summary><p>Bloqué fermé, il peut faire casser le joint de culasse, puis le moteur, à cause de la surchauffe. Bloqué ouvert, il fait consommer plus de carburant et user le moteur plus vite.</p></details>
<details><summary><b>Quelle est la durée de vie d'un thermostat de voiture ?</b></summary><p>Il n'y a pas de durée fixe ni de kilométrage valable pour toutes les voitures. Changez-le s'il montre des signes de panne, ou pendant un gros travail sur le circuit de refroidissement.</p></details>
<details><summary><b>Peut-on changer le thermostat soi-même ?</b></summary><p>Oui, si le boîtier est facile à atteindre et si vous savez vider, remplir et purger le circuit de refroidissement. Travaillez toujours moteur froid. Si l'accès est difficile ou si le moteur a déjà surchauffé, confiez le travail à un professionnel.</p></details>
<details><summary><b>Quel est le prix d'un changement de thermostat de voiture ?</b></summary><p>Le prix dépend de la voiture, du type de thermostat et du temps de travail. Le joint et le liquide de refroidissement s'y ajoutent. Le prix de chaque thermostat s'affiche sur la <a href="/pieces/thermostat-316.html">page des thermostats</a> une fois votre véhicule choisi. Pour la main-d'œuvre, demandez un devis.</p></details>
<details><summary><b>Faut-il changer autre chose en même temps que le thermostat ?</b></summary><p>Oui, le joint, et le liquide de refroidissement qui a été vidé. Contrôlez aussi la pompe à eau, les durites et le bouchon du vase d'expansion. Remplacez ce qui fuit ou s'abîme.</p></details>
<details><summary><b>Calorstat et thermostat : est-ce la même pièce ?</b></summary><p>Oui, le calorstat est un autre nom du thermostat du moteur. « Thermostat d'eau » désigne aussi cette pièce, car elle règle le passage du liquide de refroidissement.</p></details>
<details><summary><b>Un thermostat piloté se remplace-t-il comme un thermostat classique ?</b></summary><p>Non, pas tout à fait : il est relié au calculateur du moteur par une prise électrique. Il faut le même type de thermostat et une prise bien verrouillée. Si un voyant reste allumé, faites lire les défauts avec un appareil de diagnostic.</p></details>
<details><summary><b>Le couple de serrage est-il le même sur un 1.6 HDi et un 2.0 TDI ?</b></summary><p>Ne reprenez jamais le couple d'un autre moteur : suivez celui de la notice de votre voiture. La place du thermostat et la façon de purger le circuit changent aussi d'un moteur à l'autre, en essence comme en diesel.</p></details>$pd_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM pd_thermostat_r3) FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM pd_thermostat_r3 t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  IF v_apres = v_total THEN
    RAISE NOTICE 'mandat PD thermostat_r3 : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat PD thermostat_r3 : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM pd_thermostat_r3);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM pd_thermostat_r3 t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat PD thermostat_r3 : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM pd_thermostat_r3 t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat PD thermostat_r3 : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM pd_thermostat_r3)) THEN
    RAISE EXCEPTION 'mandat PD thermostat_r3 : une autre colonne a changé';
  END IF;
END
$pd_thermostat_r3$;
