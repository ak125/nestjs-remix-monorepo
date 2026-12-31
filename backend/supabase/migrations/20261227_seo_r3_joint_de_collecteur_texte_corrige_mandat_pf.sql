-- =============================================================================
-- Migration : joint de collecteur (gamme 40), texte servi de la page conseils R3 corrigé (mandat PF)
-- Date      : 2026-12-30
-- Scope     : public.__seo_gamme_conseil, gamme 40, 9 lignes (S7 comprise) : titre et texte.
--             Aucun DDL, aucun DELETE, aucune ligne ajoutée, aucune adresse de page modifiée. Ordre des lignes inchangé.
--             La ligne META n'est pas touchée ; le titre et la description Google non plus.
-- =============================================================================
-- POURQUOI : couples, pressions, températures, durées et prix sans deux sources, geste dangereux
--    (fixation chauffée à la lampe à souder), liens internes affichés en clair, renvoi à une
--    section absente, S7 sans raisons, fautes d'accord, gaz d'échappement sans consigne de danger.
-- ORDRE : seule, avant ou après la R1 et le grand titre.
-- GARDE : md5 du titre et du texte de chaque ligne. Déjà corrigés : rien à faire. Tout autre état :
--    erreur, rien n'est écrit.
-- RETOUR : 20261227_seo_r3_joint_de_collecteur_texte_corrige_mandat_pf.down.sql, à la main.

DO $pf_joint_collecteur_r3$
DECLARE
  v_total  constant integer := 9;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1).
  CREATE TEMP TABLE pf_joint_collecteur_r3 (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO pf_joint_collecteur_r3 (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('59', '40', 'S1', '93984346c3f3292b539d098800146978', '1fce7c6a9cb894c1f44540a05c0c287e',
     'Rôle et emplacement du joint de collecteur :',
     $pf_txt$<p>Le <b>joint de collecteur</b> est une pièce plate serrée entre la culasse, qui est le haut du moteur, et un collecteur. Il empêche l'air ou les gaz de passer entre les deux.</p>
<p>Il en existe deux sortes, à ne pas confondre :</p>
<ul>
<li><b>Joint de collecteur d'échappement</b> : il retient les gaz brûlés très chauds qui passent du moteur au <a href="/pieces/collecteur-d-echappement-1543.html">collecteur d'échappement</a>.</li>
<li><b>Joint de collecteur d'admission</b> : il empêche l'air extérieur d'entrer par le côté, entre le collecteur d'admission et la culasse. Sur certains moteurs, il retient aussi le liquide de refroidissement.</li>
</ul>
<p><b>Où se trouve le joint de collecteur ?</b> Il se trouve contre la culasse, caché derrière le collecteur. Selon le moteur, l'admission et l'échappement sont du même côté ou de chaque côté. Un moteur en V a un collecteur d'échappement pour chaque rangée de cylindres. Une plaque de protection contre la chaleur peut cacher celui d'échappement.</p>
<p><b>Un seul joint ou plusieurs ?</b> Cela dépend du moteur. Un seul joint peut couvrir toutes les sorties de la culasse, ou bien le joint est en plusieurs parties.</p>
<p><b>Et le joint de sortie du collecteur d'échappement ?</b> C'est une autre pièce. Il se place plus loin, entre le collecteur et le tube d'échappement ou le <a href="/blog-pieces-auto/conseils/turbo">turbo</a>. Pour en savoir plus, lisez la <a href="/reference-auto/joint-de-collecteur">définition du joint de collecteur</a>.</p>$pf_txt$),
    ('61', '40', 'S2', '5d8c0fa7817d09cd9cc18ec4d8b8cc3e', 'fe803f4ffe93302eced0a49aa6e90d8b',
     'Quand changer le joint de collecteur :',
     $pf_txt$<p>Un joint de collecteur est à changer quand il laisse passer les gaz ou l'air. À l'échappement, ces signes doivent vous alerter :</p>
<ul>
<li><b>Bruit de souffle ou de claquement à froid</b> : il peut diminuer ou disparaître quand le moteur chauffe, car le métal se dilate.</li>
<li><b>Bruit plus fort à l'accélération</b> : un souffle ou un sifflement vient du moteur, pas de l'arrière de la voiture.</li>
<li><b>Traces de suie noire</b> : elles marquent souvent l'endroit de la fuite, au bord du collecteur.</li>
<li><b>Odeur de gaz d'échappement</b> : sous le capot, elle signale une fuite. Dans l'habitacle, elle signale un danger : ne roulez pas.</li>
<li><b>Perte de puissance ou consommation en hausse</b> : ces signes ont d'autres causes possibles, à contrôler aussi.</li>
</ul>
<p><b>Comment savoir si le joint de collecteur d'admission fuit ?</b> Le ralenti devient instable, le moteur perd de la puissance et le voyant moteur peut s'allumer : de l'air entre sans être mesuré. Sur certains moteurs, le niveau du liquide de refroidissement baisse aussi. Contrôlez-le moteur froid.</p>
<p><b>Peut-on rouler avec un joint de collecteur d'échappement qui fuit ?</b> Non, si vous sentez les gaz d'échappement dans l'habitacle. Ils contiennent du monoxyde de carbone, un gaz sans couleur et sans odeur qui peut tuer. Ouvrez toutes les vitres, arrêtez-vous dès que vous pouvez le faire en sécurité, coupez le moteur et sortez de la voiture. Faites-la remorquer. Sans odeur dans l'habitacle, faites quand même contrôler la fuite sans attendre.</p>
<p><b>Que se passe-t-il si on attend ?</b> Une fuite à l'échappement peut fausser la mesure de la <a href="/blog-pieces-auto/conseils/sonde-lambda">sonde lambda</a> : le moteur consomme alors davantage. À l'admission, une fuite de liquide de refroidissement peut faire chauffer le moteur.</p>
<p>Le joint n'est pas toujours en cause. Un collecteur fissuré ou déformé et une vis desserrée ou cassée donnent les mêmes signes. Faites chercher l'origine de la fuite avant de commander.</p>$pf_txt$),
    ('conseil-40-S3-1771439218850', '40', 'S3', '13e65d9ecc77c73063f6e61bf6b7baea', 'a88cb13f8b7572e27780a1aad15c91fd',
     'Comment choisir votre joint de collecteur :',
     $pf_txt$<p>Voici ce qu'il faut vérifier avant de commander :</p>
<ul>
<li><b>Admission ou échappement</b> : ce sont deux pièces différentes. Un joint d'admission ne va jamais à l'échappement, car il n'est pas prévu pour cette chaleur.</li>
<li><b>Véhicule et moteur</b> : choisissez la marque, le modèle, l'année et la motorisation exacte. Un même modèle peut avoir plusieurs moteurs, donc plusieurs joints. Le numéro d'identification du véhicule (VIN), en case E, aide à trouver la bonne référence.</li>
<li><b>Forme et trous</b> : le contour, le nombre d'ouvertures et la place des trous doivent être les mêmes que sur l'ancien joint et sur le collecteur.</li>
<li><b>Un joint ou plusieurs</b> : comptez ceux de votre moteur, puis regardez dans la fiche du produit combien de pièces sont fournies.</li>
<li><b>Moteur turbo ou sans turbo</b> : prenez le joint prévu pour votre version. S'il y a un joint entre le collecteur et le turbo, il se commande à part.</li>
<li><b>Matière et épaisseur</b> : reprenez celles qui sont prévues pour votre moteur. À l'échappement, le joint est souvent en métal ou en graphite.</li>
<li><b>Fixations</b> : contrôlez l'état des goujons, ces tiges filetées qui tiennent le collecteur, et prévoyez des écrous neufs.</li>
</ul>
<p>Vous pouvez voir les <a href="/pieces/joint-de-collecteur-40.html">joints de collecteur prévus pour votre véhicule</a>, puis comparer le joint reçu avec l'ancien avant le montage.</p>$pf_txt$),
    ('62', '40', 'S4_DEPOSE', '9f055ea4e1c38b348d24b9d32b3cbe4f', '57e3f0eef734e946f50dadb1297fd767',
     'Démontage du joint de collecteur :',
     $pf_txt$<p>Pour changer un joint de collecteur, on démonte le collecteur, on retire l'ancien joint, on nettoie les surfaces, puis on remonte avec un joint neuf. La notice de votre voiture passe avant les étapes ci-dessous.</p>
<p>L'accès change beaucoup d'une voiture à l'autre. S'il faut ouvrir le circuit de carburant ou démonter le turbo, ou si les fixations sont très rouillées, confiez le travail à un professionnel. Le carburant peut être sous pression et prendre feu.</p>
<p><b>Voiture ancienne</b> : selon le ministère de l'Agriculture, les joints de collecteur des véhicules mis en vente avant 1997 peuvent contenir de l'amiante. Ne grattez pas ces joints à sec, n'utilisez pas d'air comprimé et confiez le travail à un professionnel équipé.</p>
<ol>
<li>Garez la voiture sur un sol plat, serrez le frein de stationnement, coupez le contact et calez les roues.</li>
<li>Laissez refroidir complètement le moteur et l'échappement : ils peuvent brûler longtemps après l'arrêt.</li>
<li>Débranchez la batterie, borne négative d'abord. Mettez des gants et des lunettes.</li>
<li>S'il faut passer sous la voiture, posez-la sur des chandelles. Ne travaillez jamais sous une voiture tenue par un cric seul.</li>
<li>À l'échappement, mettez du dégrippant sur les écrous et laissez-le agir, toute une nuit si possible. En aérosol, il s'enflamme facilement : utilisez-le moteur froid, loin de toute flamme. Ne chauffez jamais les fixations avec une flamme.</li>
<li>Démontez ce qui gêne l'accès : <a href="/blog-pieces-auto/conseils/filtre-a-air">filtre à air</a>, <a href="/blog-pieces-auto/conseils/debitmetre-d-air">débitmètre d'air</a>, tuyaux ou plaque de protection contre la chaleur. Notez la place de chaque branchement.</li>
<li>À l'admission, si du liquide de refroidissement passe dans le collecteur, vidangez le circuit moteur froid. N'ouvrez jamais le bouchon à chaud : le liquide et la vapeur brûlent. Récupérez le liquide dans un bac, loin des enfants et des animaux, car il est toxique.</li>
<li>À l'échappement, séparez d'abord le collecteur du tube d'échappement.</li>
<li>Desserrez les fixations du collecteur sans forcer. Si un écrou résiste, remettez du dégrippant. Si un goujon casse dans la culasse, arrêtez-vous et confiez la suite à un professionnel.</li>
<li>Démontez le collecteur, puis retirez l'ancien joint. Bouchez les conduits avec un chiffon propre : rien ne doit tomber dans le moteur.</li>
</ol>$pf_txt$),
    ('63', '40', 'S4_REPOSE', '9e4edabdc7fec4a9e7756f65dd89449c', 'de7ecf0ab2550e79b3f3c6219dfaee49',
     'Remontage du joint de collecteur :',
     $pf_txt$<p>Le remontage se fait contact coupé, batterie débranchée et moteur froid, avec la même protection : gants et lunettes.</p>
<ol>
<li>Comparez le joint neuf avec l'ancien : position (admission ou échappement), contour, nombre d'ouvertures et place des trous.</li>
<li>Nettoyez la surface de la culasse et celle du collecteur avec un grattoir en plastique, sans les rayer. Il ne doit rester ni ancien joint, ni suie, ni huile. Enlevez les débris avec un chiffon. Un dégraissant en aérosol s'enflamme facilement : utilisez-le moteur froid, loin de toute flamme.</li>
<li>Contrôlez le collecteur : il ne doit pas être fissuré. Posez une règle bien droite sur sa surface. S'il est déformé au-delà de la limite donnée par la notice, faites-le contrôler par un professionnel ou changez-le.</li>
<li>Contrôlez les goujons. Changez avant le montage ceux qui sont rouillés, étirés ou dont le filetage est abîmé, et prévoyez des écrous neufs.</li>
<li>Retirez tous les chiffons des conduits, puis posez le joint neuf en alignant chaque trou. N'ajoutez de la pâte à joint que si la notice le demande.</li>
<li>Respectez le sens du joint : suivez la flèche ou le repère « TOP » ou « HAUT » s'il y en a un.</li>
<li>Présentez le collecteur sans déplacer le joint. Engagez toutes les fixations à la main avant d'en serrer une seule.</li>
<li>Serrez du centre vers les extrémités, en plusieurs passes, avec une clé dynamométrique. Suivez l'ordre et le couple de la notice, sans les dépasser : le collecteur ou un goujon peut casser.</li>
<li>Remontez les pièces enlevées, les tuyaux, leurs colliers et la plaque de protection contre la chaleur. Rebranchez chaque connecteur à sa place.</li>
<li>Si vous avez vidangé le liquide de refroidissement, refaites le niveau avec le liquide demandé par la notice. Rebranchez la batterie à la fin.</li>
</ol>
<p><b>Quel est le sens de montage d'un joint de collecteur d'échappement ?</b> Suivez la flèche ou le repère marqué sur le joint. Sans repère, vérifiez que tous les trous tombent en face et regardez la notice. Un joint monté à l'envers peut fuir.</p>$pf_txt$),
    ('conseil-40-S5-1771439218903', '40', 'S5', '4c31289b76da0283a1274c2776bbd45f', '8ef92f8a1921bc20bb83b80859048fda',
     'Erreurs à éviter avec le joint de collecteur :',
     $pf_txt$<ol>
<li><strong>Remettre l'ancien joint</strong> — il a déjà été écrasé et peut fuir → mettez un joint neuf à chaque démontage du collecteur.</li>
<li><strong>Confondre admission et échappement</strong> — le joint d'admission ne tient pas la chaleur de l'échappement → vérifiez la position dans la fiche du produit.</li>
<li><strong>Laisser des restes de joint</strong> — le joint neuf porte mal et la fuite revient → nettoyez les deux surfaces au grattoir en plastique, sans les rayer.</li>
<li><strong>Trop serrer</strong> — le joint s'écrase, le collecteur ou un goujon peut casser → serrez en plusieurs passes, au couple de la notice.</li>
<li><strong>Forcer sur un écrou grippé</strong> — le goujon peut casser dans la culasse → laissez agir le dégrippant, puis faites appel à un professionnel si l'écrou résiste.</li>
<li><strong>Chauffer une fixation avec une flamme</strong> — le dégrippant peut prendre feu → travaillez à froid, loin de toute flamme.</li>
<li><strong>Oublier de contrôler le collecteur</strong> — fissuré ou déformé, il fuit même avec un joint neuf → contrôlez-le avec une règle bien droite avant le montage.</li>
<li><strong>Monter le joint à l'envers</strong> — les gaz peuvent passer à côté → suivez le repère du joint et la notice.</li>
<li><strong>Rouler avec une odeur de gaz dans l'habitacle</strong> — le monoxyde de carbone peut tuer → ne roulez pas et faites remorquer la voiture.</li>
</ol>$pf_txt$),
    ('conseil-40-S6', '40', 'S6', 'd82cc86f4d49be0742fdd34cd6a5e53c', '58dfb17e0826f8d9e05d5bcaf871896f',
     'Vérifications après le changement du joint de collecteur',
     $pf_txt$<p>Contrôlez l'absence de fuite avant de reprendre la route, dans cet ordre :</p>
<ol>
<li><b>Avant de démarrer</b> : vérifiez que les outils et les chiffons sont retirés et que les fixations, les tuyaux et les connecteurs sont en place.</li>
<li><b>Démarrage</b> : démarrez moteur froid, dehors et jamais dans un garage fermé, car les gaz d'échappement peuvent tuer. Gardez les mains, les cheveux et les vêtements loin des courroies et du ventilateur.</li>
<li><b>Bruit</b> : écoutez sans approcher le visage ni les mains du collecteur. Si vous entendez un souffle, un sifflement ou un claquement, coupez le moteur, laissez-le refroidir et cherchez la fuite.</li>
<li><b>Odeur</b> : si vous sentez les gaz d'échappement dans l'habitacle, ne roulez pas.</li>
<li><b>Côté admission</b> : le ralenti doit être régulier. Une fois le moteur froid, contrôlez aussi le niveau du liquide de refroidissement s'il a été vidangé.</li>
<li><b>Serrage</b> : après la première chauffe, laissez refroidir le moteur, puis contrôlez le serrage au couple de la notice. Ne serrez pas au-delà.</li>
<li><b>Essai</b> : roulez d'abord à basse vitesse, près de chez vous. Si le voyant moteur s'allume, faites lire le code défaut.</li>
<li><b>Traces</b> : après quelques trajets, moteur froid, regardez le bord du collecteur. Une trace de suie noire signale une fuite qui reste.</li>
</ol>
<p>Si vous entendez ou sentez encore une fuite, coupez le moteur et faites reprendre le montage avant de rouler.</p>$pf_txt$),
    ('conseil-40-S7-1771439218967', '40', 'S7', '16119598534c938843ab8cef47f6fd34', '0907c451ed6ae70786854a72e6e2f372',
     'Pièces à contrôler et à changer avec le joint de collecteur',
     $pf_txt$<p>Ces pièces se contrôlent ou se changent en même temps, car le collecteur est déjà démonté :</p>
<ul>
<li><strong>Goujons et écrous</strong> : la chaleur et la rouille les abîment. Prenez des écrous neufs et changez les goujons rouillés, étirés ou cassés.</li>
<li><strong><a href="/pieces/collecteur-d-echappement-1543.html">Collecteur d'échappement</a></strong> : s'il est fissuré ou déformé, un joint neuf ne suffit pas.</li>
<li><strong>Joint du tube d'échappement ou du turbo</strong> : s'il a été démonté pour sortir le collecteur, remontez un joint neuf.</li>
<li><strong><a href="/pieces/sonde-lambda-3922.html">Sonde lambda</a></strong> : si elle est vissée sur le collecteur, contrôlez son câble et son connecteur avant de la remonter.</li>
<li><strong><a href="/pieces/filtre-a-air-8.html">Filtre à air</a></strong> : s'il a fallu l'enlever pour passer, regardez son état avant de le remettre.</li>
</ul>
<p>Le <a href="/blog-pieces-auto/conseils/joint-de-culasse">joint de culasse</a> est une autre pièce, placée sous la culasse. Il ne se change pas pour une simple fuite au collecteur.</p>$pf_txt$),
    ('conseil-40-S8-1771439219009', '40', 'S8', 'febb61ec9b4f583fe2026647f4045842', '2c3bb0ae6115d12f20aa084a8c7b34d7',
     'Questions fréquentes sur le joint de collecteur :',
     $pf_txt$<details><summary><b>Quelle différence entre un joint de collecteur d'admission et d'échappement ?</b></summary><p>Le joint d'admission évite les entrées d'air, le joint d'échappement retient les gaz brûlés. Le second supporte une chaleur bien plus forte. Leur forme et leur matière ne sont pas les mêmes : l'un ne remplace jamais l'autre.</p></details>
<details><summary><b>Peut-on changer un joint de collecteur soi-même ?</b></summary><p>Oui, si l'accès est simple et si vous avez une clé dynamométrique et la notice de votre voiture. Côté échappement, le travail est souvent plus difficile : les écrous rouillés peuvent casser les goujons. Au moindre doute, confiez-le à un professionnel.</p></details>
<details><summary><b>Faut-il changer le joint quand on change le collecteur d'échappement ?</b></summary><p>Oui, un collecteur neuf se monte toujours avec un joint neuf. L'ancien joint a déjà été écrasé et peut fuir.</p></details>
<details><summary><b>Faut-il changer les goujons en même temps que le joint ?</b></summary><p>Oui, s'ils sont rouillés, étirés, cassés ou si leur filetage est abîmé. Prévoyez aussi des écrous neufs. Un goujon abîmé ne serre plus assez le collecteur, et la fuite peut revenir.</p></details>
<details><summary><b>Le joint de collecteur est-il le même avec un turbo ?</b></summary><p>Pas toujours : prenez celui qui est prévu pour votre moteur. Pour un moteur turbo, comme un 1.9 TDI, choisissez la motorisation exacte. S'il y a un joint entre le collecteur et le turbo, c'est une autre référence.</p></details>
<details><summary><b>Combien coûte un joint de collecteur ?</b></summary><p>Le prix dépend du véhicule, du côté (admission ou échappement) et de la marque. Il s'affiche sur chaque produit une fois votre véhicule sélectionné. En garage, la main-d'œuvre s'ajoute et varie selon l'accès : demandez un devis.</p></details>$pf_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM pf_joint_collecteur_r3) FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM pf_joint_collecteur_r3 t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  IF v_apres = v_total THEN
    RAISE NOTICE 'mandat PF joint_collecteur_r3 : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat PF joint_collecteur_r3 : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM pf_joint_collecteur_r3);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM pf_joint_collecteur_r3 t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat PF joint_collecteur_r3 : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM pf_joint_collecteur_r3 t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat PF joint_collecteur_r3 : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM pf_joint_collecteur_r3)) THEN
    RAISE EXCEPTION 'mandat PF joint_collecteur_r3 : une autre colonne a changé';
  END IF;
END
$pf_joint_collecteur_r3$;
