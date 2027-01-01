-- =============================================================================
-- Migration : bougie d'allumage (gamme 686), texte servi de la page conseils R3 corrigé (mandat QN)
-- Date      : 2027-01-02
-- Scope     : public.__seo_gamme_conseil, gamme 686, 9 lignes (S7 comprise) : titre et texte.
--             Aucun DDL, aucun DELETE, aucune ligne ajoutée, aucune adresse de page modifiée. Ordre des lignes inchangé.
--             La ligne META et les textes Google ont leur propre migration.
-- =============================================================================
-- POURQUOI : kilométrages, écartements et couples chiffrés sans deux sources ou contradictoires,
--    réponses coupées, liste de pièces sans raison, liens sans numéro, renvoi vers la page elle-même, accords fautifs.
-- ORDRE : après 20270101_seo_r3_bougie_allumage_danger_en_ligne ; avant la migration Google R3.
-- GARDE : md5 du titre et du texte de chaque ligne. Déjà corrigés : rien à faire. Tout autre état :
--    erreur, rien n'est écrit.
-- RETOUR : 20270102_seo_r3_bougie_d_allumage_texte_corrige_mandat_qn.down.sql, à la main.

DO $qn_bougie_allumage_r3$
DECLARE
  v_total  constant integer := 9;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1) ; chr(2) tient lieu de NULL.
  CREATE TEMP TABLE qn_bougie_allumage_r3 (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO qn_bougie_allumage_r3 (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('457', '686', 'S1', '77d4c5711b89ddbcf75b787af6e9d50f', 'd268b6fb8f3c007fc02b503ad698e7fb',
     'Rôle et emplacement de la bougie d''allumage',
     $qn_txt$<p>La bougie d'allumage est la pièce qui produit l'étincelle dans un moteur à essence. Cette étincelle enflamme le mélange d'air et d'essence, et la combustion pousse le piston. Une bougie usée allume mal : le moteur peut perdre en force et en souplesse.</p>
<p><strong>Où se trouve la bougie d'allumage ?</strong> Elle est vissée dans la culasse, au-dessus du cylindre, souvent au fond d'un logement étroit appelé puits de bougie. Sur beaucoup de moteurs à quatre cylindres, les bougies sont alignées sur le dessus. Un cache en plastique ou les bobines peuvent les masquer.</p>
<p>Le haut de la bougie reçoit la haute tension de la <a href="/blog-pieces-auto/conseils/bobine-d-allumage">bobine d'allumage</a>, directement ou par les fils du <a href="/blog-pieces-auto/conseils/faisceau-d-allumage">faisceau d'allumage</a>. Le bas entre dans le cylindre : l'étincelle y saute d'une électrode à l'autre.</p>
<p>Il y a en général une bougie par cylindre. Certains moteurs en ont deux. Un moteur diesel n'en a pas : il utilise des <a href="/blog-pieces-auto/conseils/bougie-de-prechauffage">bougies de préchauffage</a>.</p>
<p>Pour aller plus loin : <a href="/reference-auto/bougie-d-allumage">définition de la bougie d'allumage</a>.</p>$qn_txt$),
    ('459', '686', 'S2', 'ed9006da7d2565a2ad69f689697a8ad8', '668e8f66435988c928d0a4ea2c1c778d',
     'Quand changer les bougies d''allumage ?',
     $qn_txt$<p>Changez les bougies d'allumage à l'échéance du carnet d'entretien, ou plus tôt si leurs électrodes sont usées. L'échéance dépend du moteur et du type de bougie : il n'existe pas de kilométrage valable pour toutes les voitures.</p>
<p><strong>Les symptômes d'une bougie d'allumage HS :</strong></p>
<ul>
<li><b>Démarrage</b> : il devient long ou difficile, surtout à froid.</li>
<li><b>À-coups</b> : le moteur a des ratés, tremble au ralenti ou accélère mal.</li>
<li><b>Consommation</b> : elle augmente sans autre raison.</li>
<li><b>Odeur d'essence à l'échappement</b> : une partie de l'essence sort sans avoir brûlé.</li>
<li><b>Voyant moteur</b> : il s'allume, ou clignote si les ratés sont importants.</li>
</ul>
<p><strong>Ratés ou voyant moteur clignotant :</strong> arrêtez-vous en sécurité, coupez le moteur, ne redémarrez pas et faites dépanner la voiture. Ne reprenez pas la route pour voir si le défaut revient. Faites contrôler la voiture avant de repartir. L'essence mal brûlée peut surchauffer et détruire le <a href="/blog-pieces-auto/conseils/catalyseur">catalyseur</a>.</p>
<p><strong>Odeur d'essence :</strong> arrêtez-vous en sécurité et coupez le moteur. Si l'odeur persiste ou si vous suspectez une fuite, ne redémarrez pas. Faites sortir les occupants en sécurité, éloignez-vous du véhicule et de la circulation, puis appelez l'assistance depuis un lieu sûr. Ne vous penchez pas sur la sortie d'échappement pour sentir les gaz. Faites contrôler la voiture avant de repartir.</p>
<p>Une bobine, un fil ou un injecteur en panne peut donner les mêmes signes. Faites confirmer la cause avant d'acheter.</p>
<p><strong>Que se passe-t-il si on attend ?</strong> L'écart entre les électrodes grandit avec l'usure. Il faut alors une tension plus forte pour créer l'étincelle, ce qui fatigue la bobine. Le moteur peut consommer plus, et les ratés peuvent abîmer le catalyseur.</p>
<p><strong>Comment tester une bougie d'allumage ?</strong> Le contrôle le plus simple se fait à l'œil, sur la bougie démontée. Avant de la démonter, coupez le contact, retirez la clé, laissez le moteur refroidir complètement et suivez la notice pour la batterie. Regardez ensuite le bout qui était dans le cylindre :</p>
<ul>
<li><b>Dépôt brun clair ou gris</b> : c'est en général l'aspect normal.</li>
<li><b>Électrodes arrondies ou rongées</b> : c'est un signe d'usure.</li>
<li><b>Suie noire et sèche</b> : le mélange contient peut-être trop d'essence, ou le filtre à air est encrassé.</li>
<li><b>Dépôt noir et gras</b> : de l'huile arrive peut-être dans le cylindre.</li>
<li><b>Isolant blanc ou d'aspect vitrifié</b> : la bougie a pu trop chauffer. Vérifiez aussi son indice thermique.</li>
</ul>
<p>L'aspect des électrodes donne des indices, pas une preuve. Des dépôts ou une surchauffe peuvent venir d'un autre défaut du moteur : faites confirmer la cause.</p>
<p>Selon HELLA, toucher un élément sous tension de l'allumage peut être mortel. Ne cherchez pas à voir l'étincelle vous-même : laissez cet essai à un atelier.</p>$qn_txt$),
    ('conseil-686-S3-1771439200870', '686', 'S3', '99e295fded85e3d20d92264bf51751cb', 'ea1c0a1f084c6db60a78b37f38847255',
     'Comment choisir vos bougies d''allumage ?',
     $qn_txt$<p>Voici ce qu'il faut vérifier avant de commander :</p>
<ul>
<li><b>Véhicule</b> : partez de la marque, du modèle, de l'année et de la motorisation exacte. Un moteur essence demande un type précis de bougie.</li>
<li><b>Diamètre et longueur du filetage</b> : ils doivent correspondre à la culasse. Une bougie trop longue peut toucher le piston ou les soupapes.</li>
<li><b>Indice thermique</b> : il indique si la bougie évacue vite ou lentement la chaleur. Trop froide, elle s'encrasse. Trop chaude, elle peut enflammer le mélange trop tôt et percer un piston. Respectez l'indice du constructeur, et méfiez-vous des chiffres : l'échelle change selon le fabricant.</li>
<li><b>Nickel, platine ou iridium</b> : les bougies au platine ou à l'iridium durent plus longtemps que les bougies au nickel. Gardez le type prévu pour votre moteur.</li>
<li><b>Écartement des électrodes</b> : la valeur prescrite est dans la notice. Beaucoup de bougies arrivent déjà réglées. Ne modifiez pas une électrode fine, au platine ou à l'iridium.</li>
<li><b>Résistance antiparasite</b> : elle limite les parasites électriques de l'allumage. Si la bougie prévue pour votre moteur en a une, gardez ce type.</li>
<li><b>Nombre</b> : prévoyez un jeu complet, en comptant une ou deux bougies par cylindre selon le moteur.</li>
</ul>
<p>Sur la page <a href="/pieces/bougie-d-allumage-686.html">bougies d'allumage</a>, sélectionnez votre véhicule, puis vérifiez la référence prescrite pour votre moteur.</p>$qn_txt$),
    ('460', '686', 'S4_DEPOSE', 'e17c95fc99d6e01c30da9930e5a6b6a7', 'e0ce900847beca4861b8ac064425a5e9',
     'Démontage des bougies d''allumage',
     $qn_txt$<p>Volkswagen déconseille de changer ses bougies soi-même : un mauvais outil ou un mauvais serrage peut endommager le moteur. Un bricoleur soigneux peut le faire si les bougies sont faciles d'accès, avec la notice du moteur, une douille à bougie de la bonne taille et une clé dynamométrique. Sinon, confiez ce travail à un atelier dès le départ.</p>
<p>Changez une bougie à la fois : montez et serrez la neuve avant de dévisser la suivante.</p>
<ol>
<li><strong>Arrêter le moteur</strong> : serrez le frein de stationnement, coupez le contact et retirez la clé.</li>
<li><strong>Laisser refroidir</strong> : attendez que le moteur soit complètement froid. Chaud, il brûle la peau, et le filetage de la culasse s'abîme plus facilement.</li>
<li><strong>Débrancher la batterie</strong> : suivez la notice de la voiture et commencez par la borne négative.</li>
<li><strong>Se protéger</strong> : mettez des gants et des lunettes de protection.</li>
<li><strong>Dégager l'accès</strong> : retirez le cache du moteur et, si la notice le demande, le boîtier du <a href="/pieces/filtre-a-air-8.html">filtre à air</a>. Protégez tout de suite toute ouverture de l'admission, pour que rien n'y tombe.</li>
<li><strong>Retirer les bobines ou les fils</strong> : repérez chaque élément avec son cylindre. Débranchez le connecteur de la bobine, retirez sa fixation, puis sortez-la bien droite. Pour un fil, tournez doucement le capuchon puis tirez sur lui, jamais sur le fil.</li>
<li><strong>Si les bobines forment une rampe commune</strong> : débranchez son connecteur, puis suivez la procédure de démontage et de fixation prévue pour ce moteur.</li>
<li><strong>Nettoyer tous les puits</strong> : faites-le avant de dévisser la première bougie, lunettes sur les yeux. Retirez la poussière à l'air comprimé, sans jamais souffler vers une ouverture du moteur. Une saleté qui tombe dans le cylindre peut abîmer le moteur.</li>
<li><strong>Dévisser une seule bougie</strong> : tenez la douille bien droite. Si la bougie résiste, ne forcez pas : arrêtez-vous et demandez l'aide d'un atelier.</li>
<li><strong>Regarder les électrodes</strong> : comparez leur aspect avec la liste de la partie « Quand changer les bougies d'allumage ? ». Montez ensuite la bougie neuve avant de passer à la suivante.</li>
</ol>
<p><strong>Bougie cassée, morceau manquant ou filetage abîmé :</strong> arrêtez-vous, ne forcez pas et ne démarrez pas le moteur. Des morceaux de céramique peuvent rayer le piston et le cylindre. Faites venir un professionnel ou faites remorquer la voiture.</p>$qn_txt$),
    ('461', '686', 'S4_REPOSE', '5e263cec3f6bfc46aac968cd1dd6e1b6', '3ba42a2482e2a1da68ff4ded00482fbb',
     'Remontage des bougies d''allumage',
     $qn_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p>
<p>Pendant tout le remontage, le moteur reste froid, le contact coupé, la clé retirée et la batterie débranchée si la notice le demande. Montez et serrez chaque bougie neuve avant de dévisser la suivante. Le filetage de la culasse s'abîme vite, surtout s'il est en aluminium : prenez votre temps.</p>
<ol>
<li><strong>Comparer</strong> : la référence, la longueur, le filetage et la surface d'appui doivent correspondre à la bougie prévue pour le moteur.</li>
<li><strong>Vérifier l'écartement</strong> : la valeur prescrite est dans la notice. Ne modifiez pas l'écartement d'une bougie à électrode fine, au platine ou à l'iridium : l'électrode se casse facilement. Pour les autres, ne le réglez que si le fabricant l'autorise.</li>
<li><strong>Contrôler le puits</strong> : il doit être propre et sec avant de descendre la bougie neuve. N'y soufflez pas : le cylindre est ouvert.</li>
<li><strong>Garder le filetage sec</strong> : avant d'engager la bougie, vérifiez sa notice. Ni graisse ni huile, sauf si la notice de cette référence le demande.</li>
<li><strong>Visser à la main</strong> : engagez la bougie bien droite, sur plusieurs tours, sans clé. Si elle accroche, dévissez et recommencez sans forcer. Si elle accroche encore, arrêtez-vous et appelez un atelier.</li>
<li><strong>Serrer au couple de la notice</strong> : terminez à la clé dynamométrique. Trop serrée, la bougie abîme le filetage ou casse. Pas assez, elle laisse fuir la compression et surchauffe. Passez ensuite à la bougie suivante.</li>
<li><strong>Contrôler les bobines ou les fils</strong> : cherchez une fissure, de l'humidité, de l'huile ou un connecteur corrodé. Changez l'élément abîmé avant de remonter.</li>
<li><strong>Reposer et rebrancher</strong> : replacez et fixez chaque bobine, ou la rampe commune, selon la notice. Rebranchez les connecteurs et les fils en suivant vos repères. Contrôlez leur tenue.</li>
<li><strong>Refermer l'admission</strong> : retirez d'abord toutes les protections temporaires. Remontez ensuite le boîtier du filtre à air et le cache.</li>
<li><strong>Rebrancher la batterie</strong> : faites-le en dernier, en suivant la notice, une fois tous les connecteurs branchés et toutes les bobines fixées.</li>
<li><strong>Démarrer dehors</strong> : écoutez le ralenti et regardez le voyant moteur, sans approcher les mains du moteur qui tourne. En cas de ratés, de voyant clignotant ou d'odeur d'essence, coupez le moteur, ne redémarrez pas et faites dépanner la voiture. Les contrôles à faire sont dans la partie « Vérifications après le changement des bougies d'allumage ».</li>
</ol>$qn_txt$),
    ('conseil-686-S5-1771439200925', '686', 'S5', 'bf0cfca27bf587319fab0c77d71813ea', 'adce4237b22502584f459b76e5621892',
     'Erreurs à éviter avec les bougies d''allumage',
     $qn_txt$<p>Ces erreurs peuvent abîmer la culasse, la bougie ou la bobine :</p>
<ol>
<li><strong>Travailler sur un moteur chaud</strong> : vous risquez une brûlure et un filetage arraché. Coupez le contact, retirez la clé et attendez que tout soit froid.</li>
<li><strong>Forcer une bougie qui résiste</strong> : elle peut casser ou emporter le filetage. Arrêtez-vous et demandez l'aide d'un atelier.</li>
<li><strong>Nettoyer le puits trop tard</strong> : une fois la bougie retirée, la saleté tombe dans le cylindre. Nettoyez tous les puits avant de dévisser la première bougie.</li>
<li><strong>Commencer le vissage à la clé</strong> : une bougie engagée de travers détruit le filetage. Engagez-la à la main, bien droite.</li>
<li><strong>Serrer au jugé</strong> : trop ou pas assez, les deux abîment le moteur. Prenez une clé dynamométrique et la valeur de la notice, jamais une clé à chocs.</li>
<li><strong>Graisser le filetage</strong> : le serrage réel n'est plus le bon. Montez la bougie à sec, sauf si la notice de cette référence dit le contraire.</li>
<li><strong>Régler l'écartement au hasard</strong> : un mauvais écart provoque des ratés. Vérifiez la valeur prescrite, et ne touchez pas à une électrode fine, au platine ou à l'iridium.</li>
<li><strong>Choisir une bougie à sa forme</strong> : deux bougies semblables peuvent avoir un indice thermique différent. Vérifiez la référence.</li>
<li><strong>Ne changer qu'une seule bougie</strong> : les autres ont le même âge et l'allumage devient inégal. Changez le jeu complet, une bougie après l'autre.</li>
<li><strong>Tirer sur les fils</strong> : la connexion peut casser. Prenez-les par le capuchon.</li>
</ol>$qn_txt$),
    ('conseil-686-S6-20260301', '686', 'S6', '1a357886084cf072ba27be026203cc3d', '9ccd189f7fb30030331420a67f06f2f7',
     'Vérifications après le changement des bougies d''allumage',
     $qn_txt$<p>Faites ces contrôles à l'arrêt, avant de reprendre la route. La voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. N'approchez pas les mains du moteur qui tourne. Ne vous penchez pas sur la sortie d'échappement pour sentir les gaz.</p>
<p><strong>En cas de ratés, de voyant moteur clignotant ou d'odeur d'essence :</strong> arrêtez-vous en sécurité, coupez le moteur et interrompez les vérifications. Ne redémarrez pas et faites dépanner la voiture. Si l'odeur persiste ou si vous suspectez une fuite, faites sortir les occupants en sécurité, éloignez-vous du véhicule et de la circulation, puis appelez l'assistance depuis un lieu sûr.</p>
<ul>
<li><b>Démarrage</b> : le moteur part sans peine.</li>
<li><b>Ralenti</b> : il est régulier, sans raté ni tremblement.</li>
<li><b>Voyant moteur</b> : il s'éteint après le démarrage.</li>
<li><b>Codes défaut</b> : si le voyant reste allumé, faites relever et noter les codes avant tout effacement. Un code de raté donne une piste : la bobine, le fil ou l'injecteur du même cylindre peuvent aussi être en cause.</li>
</ul>
<p>Ne prenez pas la route pour reproduire un raté.</p>$qn_txt$),
    ('462', '686', 'S7', '52d94b4210e5f67eafc2d906f1e1c22d', 'acbfdeacd4710e15732ca609800f05d8',
     'Pièces à contrôler avec les bougies d''allumage',
     $qn_txt$<p>Une bougie neuve ne suffit pas si une pièce voisine est en panne. Faites aussi contrôler :</p>
<ul>
<li><strong><a href="/pieces/bobine-d-allumage-689.html">Bobine d'allumage</a></strong> : elle fournit la haute tension. Une bobine fissurée ou humide peut provoquer les mêmes ratés qu'une bougie usée.</li>
<li><strong><a href="/pieces/faisceau-d-allumage-685.html">Faisceau d'allumage</a></strong> : sur les moteurs qui ont des fils, un fil ou un capuchon abîmé peut laisser fuir la haute tension. N'y touchez jamais contact mis ou moteur en marche.</li>
<li><strong><a href="/pieces/filtre-a-air-8.html">Filtre à air</a></strong> : encrassé, il peut enrichir le mélange et couvrir les électrodes de suie.</li>
<li><strong><a href="/pieces/joint-de-cache-culbuteurs-321.html">Joint de cache-culbuteurs</a></strong> : s'il fuit, l'huile peut descendre dans le puits et abîmer la bougie et la bobine. Lisez nos <a href="/blog-pieces-auto/conseils/joint-de-cache-culbuteurs">conseils sur le joint de cache-culbuteurs</a>.</li>
</ul>$qn_txt$),
    ('conseil-686-S8-1771439200998', '686', 'S8', '71f49cd4444106270394dcac23e7f753', '3b6b64ad0287bb8f00328d651a72fd29',
     'Questions fréquentes sur les bougies d''allumage',
     $qn_txt$<details><summary><b>Comment savoir si une bougie d'allumage est HS ?</b></summary><p>Le moteur démarre mal, a des ratés ou consomme plus, et le voyant moteur peut s'allumer. L'aspect des électrodes donne des indices, mais une bobine ou un autre défaut du moteur peut donner les mêmes signes. Faites confirmer la cause. En cas de ratés, de voyant clignotant ou d'odeur d'essence, arrêtez-vous en sécurité, coupez le moteur, ne redémarrez pas et faites dépanner la voiture.</p></details>
<details><summary><b>Peut-on rouler avec une bougie d'allumage HS ?</b></summary><p>Non, pas au-delà du strict nécessaire pour s'arrêter en sécurité. Coupez ensuite le moteur, ne redémarrez pas et faites dépanner la voiture. Les ratés envoient de l'essence mal brûlée dans l'échappement, et le catalyseur peut surchauffer.</p></details>
<details><summary><b>Faut-il changer toutes les bougies d'allumage en même temps ?</b></summary><p>Oui. Elles s'usent ensemble, et un jeu neuf garde un allumage égal dans tous les cylindres. Moteur froid, contact coupé et clé retirée, remplacez-les une par une : montez la neuve avant de dévisser la suivante.</p></details>
<details><summary><b>Peut-on changer les bougies d'allumage soi-même ?</b></summary><p>Volkswagen le déconseille : un mauvais outil ou un mauvais serrage peut endommager le moteur. Un bricoleur soigneux peut le faire si les bougies sont faciles d'accès, avec la notice, une douille à bougie et une clé dynamométrique. Le moteur doit être froid, le contact coupé, la clé retirée, et la batterie débranchée si la notice le demande. Au moindre doute, allez dans un atelier.</p></details>
<details><summary><b>Tous les combien faut-il changer les bougies d'allumage ?</b></summary><p>À l'échéance écrite dans le carnet d'entretien de votre voiture. Elle varie beaucoup selon le moteur et le type de bougie. Faites-les contrôler plus tôt si le moteur démarre mal. S'il a des ratés, arrêtez-vous en sécurité, coupez-le, ne redémarrez pas et faites dépanner la voiture.</p></details>
<details><summary><b>Bougie d'allumage standard ou iridium ?</b></summary><p>Celle que le constructeur prévoit. Une bougie iridium dure plus longtemps qu'une bougie standard au nickel, mais elle ne convient que si elle est prévue pour votre moteur.</p></details>
<details><summary><b>Que faire si une bougie d'allumage est bloquée ou cassée ?</b></summary><p>Arrêtez-vous sans forcer. Si elle est cassée, s'il manque un morceau ou si le filetage est abîmé, ne démarrez pas le moteur : des morceaux peuvent abîmer le piston et le cylindre. Confiez l'extraction à un professionnel, et faites remorquer la voiture si besoin.</p></details>$qn_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM qn_bougie_allumage_r3) FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_apres)
    INTO v_avant, v_apres
    FROM qn_bougie_allumage_r3 t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  IF v_apres = v_total THEN
    RAISE NOTICE 'mandat QN bougie_allumage_r3 : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat QN bougie_allumage_r3 : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM qn_bougie_allumage_r3);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM qn_bougie_allumage_r3 t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat QN bougie_allumage_r3 : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM qn_bougie_allumage_r3 t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat QN bougie_allumage_r3 : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM qn_bougie_allumage_r3)) THEN
    RAISE EXCEPTION 'mandat QN bougie_allumage_r3 : une autre colonne a changé';
  END IF;
END
$qn_bougie_allumage_r3$;
