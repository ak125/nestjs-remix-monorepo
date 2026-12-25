-- =============================================================================
-- Migration : pages conseils R3, partie « Pièces à contrôler » de 17 gammes jusque-là masquée (mandat OB)
-- Date      : 2026-12-25
-- Scope     : public.__seo_gamme_conseil (sgc_title, sgc_content), 17 lignes : section S7,
--    gammes 2, 13, 50, 62, 74, 78, 243, 247, 259, 307, 429, 655, 685, 809, 854, 2066, 2462.
--    Aucun DDL, aucun DELETE.
-- =============================================================================
-- POURQUOI : ces textes n'étaient pas affichés ; le correctif d'affichage OA les montre au
--    client pour la première fois. Prix à la main, comparaison de marques, chiffres sans
--    source, mots anglais et questions passe-partout.
-- TEXTE : nom de la pièce, puis une à trois phrases utiles. Aucun fait nouveau ; un chiffre
--    sans deux sources sort du texte ou renvoie à la notice du constructeur ; les précautions
--    de sécurité restent.
-- GARDE : chaque ligne est tenue par sa clé, sa gamme, sa section et le md5 de son titre et de
--    son texte. Les 17 lignes à l'état d'origine : corrigées. Toutes déjà corrigées : rien à
--    faire. Tout autre cas : erreur, rien n'est écrit.
-- ORDRE : indépendante des deux autres migrations du mandat OB. Aucune ligne n'est ajoutée ni
--    supprimée.
-- RETOUR : 20261226_seo_r3_pieces_a_controler_groupe_m_mandat_ob.down.sql, à la main.

DO $ob_pieces_groupe_m$
DECLARE
  v_total  constant integer := 17;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1).
  CREATE TEMP TABLE ob_pieces_groupe_m (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO ob_pieces_groupe_m (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('794', '2', 'S7', 'eaee03abc46b928ca3f1d5c4af673293', 'dd441fd65065c50e43f368f81e0779d4',
     'Pièces à contrôler et à remplacer avec le démarreur',
     $ob_txt$<p>Une panne de démarrage ne vient pas toujours du démarreur. Contrôlez aussi ces pièces :</p>
<ul>
<li><strong><span data-gamme-link="unresolved">Batterie</span></strong> : Faites-la tester en premier : une batterie faible donne les mêmes signes qu'un démarreur en panne.</li>
<li><strong><span data-gamme-link="unresolved">Relais de démarrage</span></strong> : S'il est en panne, vous pouvez entendre un claquement sans que le moteur tourne. Faites-le tester avant de commander un démarreur.</li>
<li><strong><span data-gamme-link="unresolved">Câbles et cosses de batterie</span></strong> : Contrôlez les cosses et le câble de masse, relié à la carrosserie. Oxydés ou desserrés, ils peuvent gêner le démarrage.</li>
<li><strong><a href="/pieces/alternateur-4.html">Alternateur</a></strong> : Si la batterie se décharge souvent, même avec un démarreur neuf, faites contrôler l'alternateur et sa poulie.</li>
<li><strong><a href="/pieces/bougie-d-allumage-686.html">Bougie d'allumage</a></strong> : Sur un moteur à essence difficile à lancer, contrôlez l'allumage. Un démarreur sollicité trop longtemps s'abîme.</li>
<li><strong><a href="/pieces/bougie-de-prechauffage-243.html">Bougie de préchauffage</a></strong> : Sur un moteur diesel difficile à lancer, contrôlez le préchauffage avant de changer le démarreur.</li>
<li><strong><a href="/pieces/volant-moteur-577.html">Volant moteur</a></strong> : Si un grincement reste après le montage, faites contrôler les dents de sa couronne. Si elles sont cassées ou usées, il faut la remplacer.</li>
</ul>$ob_txt$),
    ('71dbfd37-97ec-435d-8346-4a15b2b44c75', '13', 'S7', '5cb8be43b70d45e4df6f0766759772fb', '4bfabce69954896b264f3d501214065b',
     'Pièces à contrôler et à remplacer avec le cardan',
     $ob_txt$<p>La roue et la transmission sont accessibles : profitez-en pour contrôler ces pièces.</p>
<ul>
<li><strong><a href="/pieces/soufflet-de-cardan-193.html">Soufflet de cardan</a></strong> : Il est fourni avec un cardan neuf. Sur un cardan remis en état (échange standard), vérifiez-le avant le montage. S'il est déchiré, l'eau et la boue abîment le joint.</li>
<li><strong><a href="/pieces/roulement-de-roue-655.html">Roulement de roue</a></strong> : Roue levée et voiture bien calée, secouez la roue de haut en bas. S'il y a du jeu, faites contrôler le roulement.</li>
<li><strong><span data-gamme-link="unresolved">Écrou de moyeu</span></strong> : Ne le réutilisez pas : il peut se desserrer en roulant. Montez un écrou neuf et serrez-le au couple indiqué par la notice du constructeur.</li>
<li><strong><a href="/pieces/bague-d-etancheite-cardan-624.html">Bague d'étanchéité de cardan</a></strong> : Elle est accessible une fois le cardan retiré, à la sortie de la boîte de vitesses. Remplacez-la si l'huile fuit.</li>
<li><strong><a href="/pieces/rotule-de-suspension-2462.html">Rotule de suspension</a></strong> : Vérifiez son jeu avant de tout remonter.</li>
<li><strong><span data-gamme-link="unresolved">Huile de boîte de vitesses</span></strong> : De l'huile s'écoule quand on retire le cardan. Refaites le niveau avec l'huile indiquée par la notice du constructeur.</li>
</ul>$ob_txt$),
    ('conseil-50-S7-1771439228488', '50', 'S7', '58f5634db8a4af60e90188d796cab84b', 'c5b3a91084ef03d39dffb663f7bb3103',
     'Pièces à contrôler avec le rétroviseur extérieur',
     $ob_txt$<p>Selon la panne, une seule pièce peut suffire, sans changer tout le rétroviseur.</p>
<ul>
<li><strong><span data-gamme-link="unresolved">Glace de rétroviseur</span></strong> : Si seule la glace est fissurée ou décollée, elle peut se remplacer seule. Elle se clipse ou se colle selon le modèle. Vérifiez qu'elle existe pour votre véhicule.</li>
<li><strong><span data-gamme-link="unresolved">Coque de rétroviseur</span></strong> : Si seule la coque est abîmée, elle se remplace seule sur la plupart des modèles. Vérifiez la couleur : prête à peindre ou déjà peinte.</li>
<li><strong><span data-gamme-link="unresolved">Moteur de réglage de la glace</span></strong> : Si la glace ne bouge plus ou bouge par à-coups, contrôlez d'abord le fusible et le connecteur. Le moteur se remplace seul sur certains modèles.</li>
<li><strong><span data-gamme-link="unresolved">Mécanisme de rabattage</span></strong> : Si le rétroviseur ne se replie plus, contrôlez d'abord le fusible, puis regardez si l'axe est cassé.</li>
<li><strong><span data-gamme-link="unresolved">Clignotant du rétroviseur</span></strong> : S'il est grillé, réparez-le sans attendre. L'ampoule ou le module peut se remplacer seul.</li>
<li><strong><span data-gamme-link="unresolved">Dégivrage</span></strong> : S'il ne marche plus, contrôlez d'abord son fusible. Sur certains modèles, il se remplace avec la glace.</li>
<li><strong><span data-gamme-link="unresolved">Connecteur et câbles</span></strong> : Un contact oxydé ou un fil coupé peut donner la même panne. Contrôlez-les avant de commander une pièce.</li>
</ul>$ob_txt$),
    ('conseil-62-S7-1771439214172', '62', 'S7', 'eb3ed9b0925dc543e8b6d44ac79c8f28', 'fef86a1ea4b0840f449c10cb20a193e8',
     'Pièces à contrôler et à remplacer avec le feu clignotant',
     $ob_txt$<p>Le feu est démonté : profitez-en pour contrôler ces pièces.</p>
<ul>
<li><strong><span data-gamme-link="unresolved">Ampoule de clignotant</span></strong> : Remplacez-la si elle est noircie ou moins lumineuse. Reprenez le type indiqué par la notice du constructeur.</li>
<li><strong><span data-gamme-link="unresolved">Relais de clignotant</span></strong> : Si le clignotant bat trop vite après le remplacement, vérifiez le relais et la puissance de l'ampoule.</li>
<li><strong><span data-gamme-link="unresolved">Connecteur et câbles</span></strong> : Cherchez des traces d'oxydation. Nettoyez les contacts, ou remplacez le connecteur s'ils sont verts.</li>
<li><strong><span data-gamme-link="unresolved">Joint du feu</span></strong> : Remplacez-le s'il est écrasé ou absent, sinon l'eau peut entrer dans le feu.</li>
<li><strong><a href="/pieces/commande-d-eclairage-809.html">Commande d'éclairage</a></strong> : Si le clignotant ne marchait que par moments avant le remplacement, faites contrôler ce levier placé sous le volant.</li>
</ul>$ob_txt$),
    ('98', '74', 'S7', 'ef985fdc4110d4f34bc5a8a4aa3bb0a5', '3f000c28261a07f4260ec1d475a9d41a',
     'Pièces à contrôler et à remplacer avec le servo-frein',
     $ob_txt$<p>Le servo-frein vous aide à freiner. Contrôlez aussi les pièces qui travaillent avec lui.</p>
<ul>
<li><strong><span data-gamme-link="unresolved">Clapet anti-retour</span></strong> : Remplacez-le toujours avec le servo-frein : son usure ne se voit pas. S'il est en panne, l'aide au freinage ne marche plus, même avec un servo-frein neuf.</li>
<li><strong><span data-gamme-link="unresolved">Tuyau de dépression</span></strong> : Contrôlez-le sur toute sa longueur. Remplacez-le s'il est craquelé, ramolli ou fissuré.</li>
<li><strong><span data-gamme-link="unresolved">Joint entre le servo-frein et la cloison du moteur</span></strong> : Remplacez-le s'il est écrasé ou déformé.</li>
<li><strong><span data-gamme-link="unresolved">Liquide de frein</span></strong> : Si le maître-cylindre a été démonté, la purge aux quatre roues est obligatoire. Utilisez le liquide indiqué par la notice du constructeur.</li>
<li><strong><a href="/pieces/maitre-cylindre-de-frein-258.html">Maître-cylindre de frein</a></strong> : Il est fixé directement sur le servo-frein. S'il y a des traces humides ou si la pédale est molle, remplacez-le en même temps.</li>
<li><strong><a href="/pieces/disque-de-frein-82.html">Disque de frein</a></strong> : Contrôlez son épaisseur et son état. Un disque voilé freine mal, même avec un servo-frein neuf.</li>
<li><strong><a href="/pieces/plaquette-de-frein-402.html">Plaquettes de frein</a></strong> : Contrôlez l'épaisseur des garnitures. Usées, elles réduisent le freinage.</li>
<li><strong><a href="/pieces/flexible-de-frein-83.html">Flexible de frein</a></strong> : Contrôlez l'état de chaque flexible. Si une roue reste freinée quand vous relâchez la pédale, le flexible peut être abîmé à l'intérieur : faites-le contrôler.</li>
<li><strong><a href="/pieces/pompe-a-vide-de-freinage-387.html">Pompe à vide de freinage</a></strong> : Sur un moteur diesel, faites-la contrôler avant d'acheter un servo-frein : quand elle est en panne, la pédale devient dure aussi.</li>
</ul>
<p>Avec un servo-frein en panne, il faut appuyer beaucoup plus fort pour freiner. C'est dangereux en cas d'urgence : faites réparer la voiture avant de reprendre la route.</p>$ob_txt$),
    ('104', '78', 'S7', '5de83a5fc05426a52c233fd06c9edee7', '99f1f50830a79e3b53eec90a882d1160',
     'Pièces à contrôler et à remplacer avec l''étrier de frein',
     $ob_txt$<p>L'étrier travaille avec les plaquettes, le disque et le circuit de freinage. Contrôlez ces pièces en même temps que lui.</p>
<ul>
<li><strong><a href="/pieces/plaquette-de-frein-402.html">Plaquettes de frein</a></strong> : Si l'étrier était bloqué, elles se sont usées de façon inégale. Remplacez les plaquettes des deux roues de l'essieu et ne mélangez pas deux types de garniture. Choisissez-les homologuées ECE R90, la norme européenne des plaquettes de remplacement.</li>
<li><strong><a href="/pieces/disque-de-frein-82.html">Disque de frein</a></strong> : Regardez les deux faces : cherchez une usure inégale ou des traces de surchauffe. Si l'épaisseur est irrégulière ou sous la limite du constructeur, remplacez les deux disques de l'essieu.</li>
<li><strong><a href="/pieces/flexible-de-frein-83.html">Flexible de frein</a></strong> : Si l'étrier était en panne depuis longtemps, remplacez aussi le flexible en cas de doute. Si la roue reste freinée quand vous relâchez la pédale, faites-le contrôler même si l'étrier est neuf.</li>
<li><strong><a href="/pieces/maitre-cylindre-de-frein-258.html">Maître-cylindre de frein</a></strong> : Si la pédale reste molle ou descend trop loin après la purge, ne roulez pas. Faites contrôler le maître-cylindre et l'étrier.</li>
<li><strong><a href="/pieces/capteur-abs-412.html">Capteur ABS</a></strong> : Il est fixé près de l'étrier. Si le voyant ABS était déjà allumé, profitez de l'accès pour le faire contrôler.</li>
<li><strong><span data-gamme-link="unresolved">Liquide de frein</span></strong> : Après le remplacement de l'étrier, la purge du circuit est obligatoire : l'air resté dans le circuit rend la pédale molle et le freinage dangereux. Suivez l'ordre des roues et le type de liquide indiqués par la notice du constructeur.</li>
</ul>$ob_txt$),
    ('conseil-243-S7-1771439201318', '243', 'S7', '70e092792d4a7935f2385cdc20f863ba', 'b63f58876f964c9b5776b17e701d2765',
     'Pièces à contrôler et à remplacer avec les bougies de préchauffage',
     $ob_txt$<p>Un démarrage difficile à froid ne vient pas toujours des bougies de préchauffage. Contrôlez aussi ces pièces du moteur diesel :</p>
<ul>
<li><strong><a href="/pieces/boitier-de-prechauffage-1750.html">Boîtier de préchauffage</a></strong> : Il commande le chauffage des bougies. Si le voyant reste allumé avec des bougies neuves, faites-le contrôler.</li>
<li><strong><a href="/pieces/filtre-a-carburant-9.html">Filtre à carburant</a></strong> : Vérifiez la date de son dernier remplacement. S'il sépare l'eau du carburant, purgez-le comme l'indique la notice du constructeur.</li>
<li><strong><a href="/pieces/injecteur-3902.html">Injecteur</a></strong> : Si le moteur démarre toujours mal avec des bougies neuves, faites tester les injecteurs.</li>
<li><strong><span data-gamme-link="unresolved">Batterie</span></strong> : Faites-la tester avant l'hiver. Trop faible, elle chauffe mal les bougies et peut faire croire à une panne de bougie.</li>
<li><strong><a href="/pieces/alternateur-4.html">Alternateur</a></strong> : Faites mesurer sa tension de charge : s'il charge mal, les signes peuvent être les mêmes.</li>
<li><strong><a href="/pieces/sonde-de-refroidissement-830.html">Sonde de refroidissement</a></strong> : Elle indique si le moteur est froid. En panne, elle peut empêcher le préchauffage et rendre le démarrage difficile.</li>
</ul>$ob_txt$),
    ('conseil-247-S7-1771439229748', '247', 'S7', '8e2e53675ef06f8c144d44ea393a0354', 'be049e5570648a7b33fe307545222ef8',
     'Pièces à contrôler et à remplacer avec le support moteur',
     $ob_txt$<p>Le moteur est soulevé pour changer le support. Contrôlez ces pièces avant et après le remontage.</p>
<ul>
<li><strong><a href="/pieces/support-de-boite-vitesse-249.html">Support de boîte de vitesses</a></strong> : Contrôlez-le aussi : si un support est affaissé, l'autre travaille davantage.</li>
<li><strong><span data-gamme-link="unresolved">Biellette anti-couple</span></strong> : Elle limite le mouvement du moteur à l'accélération. Remplacez-la si son caoutchouc est fendu.</li>
<li><strong><a href="/pieces/durite-de-refroidissement-475.html">Durites de refroidissement</a></strong> : Après le remontage, vérifiez qu'aucune durite n'est pliée ou fendue et qu'il n'y a pas de fuite.</li>
<li><strong><span data-gamme-link="unresolved">Câbles électriques</span></strong> : Après le remontage, vérifiez qu'aucun câble n'est pincé ou trop tendu.</li>
<li><strong><span data-gamme-link="unresolved">Échappement</span></strong> : Contrôlez le serrage des colliers et l'état du flexible, le tuyau souple de l'échappement.</li>
</ul>$ob_txt$),
    ('conseil-259-S7-1771439213446', '259', 'S7', '501be7fed0c848a4100295009ca4aac0', '9b454c719d9753ef0122bba16bbba928',
     'Pièces à contrôler et à remplacer avec le feu avant',
     $ob_txt$<p>Le phare est démonté : profitez-en pour contrôler ces pièces.</p>
<ul>
<li><strong><span data-gamme-link="unresolved">Ampoules</span></strong> : Remplacez une ampoule noircie ou moins lumineuse. Changez-les par deux, pour éclairer pareil à gauche et à droite.</li>
<li><strong><span data-gamme-link="unresolved">Boîtier d'alimentation du xénon</span></strong> : Si le phare au xénon clignote ou tarde à s'allumer, faites contrôler ce boîtier par un professionnel.</li>
<li><strong><span data-gamme-link="unresolved">Moteur de réglage de la hauteur</span></strong> : Si la hauteur du phare ne change plus avec la commande, contrôlez ce moteur pendant que le phare est démonté.</li>
<li><strong><span data-gamme-link="unresolved">Connecteur et câbles</span></strong> : Regardez les contacts du connecteur. Oxydés, ils peuvent couper l'éclairage par moments.</li>
<li><strong><span data-gamme-link="unresolved">Joint et capuchon arrière</span></strong> : Refermez bien le capuchon après avoir changé l'ampoule. Mal fermé, il laisse entrer l'humidité dans le phare.</li>
</ul>$ob_txt$),
    ('conseil-307-S7-1771439220701', '307', 'S7', '23119740d393f0f870a965a4396d43f5', 'f2210dc28f2fdc822ee952c963276ced',
     'Pièces à contrôler et à remplacer avec le kit de distribution',
     $ob_txt$<p>La distribution est démontée : profitez-en pour contrôler ces pièces.</p>
<ul>
<li><strong><a href="/pieces/pompe-a-eau-1260.html">Pompe à eau</a></strong> : Si la courroie de distribution l'entraîne, remplacez-la en même temps. Vous évitez un deuxième démontage en cas de fuite.</li>
<li><strong><a href="/pieces/bagues-d-etancheite-moteur-3874.html">Bagues d'étanchéité moteur</a></strong> : Cherchez une fuite d'huile au vilebrequin et à l'arbre à cames, côté distribution. Remplacez une bague qui fuit : l'huile abîme la courroie neuve.</li>
<li><strong><a href="/pieces/thermostat-316.html">Thermostat</a></strong> : Sur certains moteurs, il est accessible quand la pompe à eau est retirée. Contrôlez-le si le moteur chauffe trop par moments.</li>
<li><strong><span data-gamme-link="unresolved">Liquide de refroidissement</span></strong> : La vidange est obligatoire si vous changez la pompe à eau. Mettez le liquide indiqué par la notice du constructeur, puis purgez le circuit.</li>
<li><strong><span data-gamme-link="unresolved">Galets tendeur et enrouleur</span></strong> : Ils sont fournis dans le kit. Ne remontez jamais les anciens galets avec une courroie neuve.</li>
</ul>$ob_txt$),
    ('conseil-429-S7-1771439203490', '429', 'S7', '851694d52c4177dd8a3606b04212726f', 'c17b096dc62b54841ab826805fb5aecc',
     'Pièces à contrôler et à remplacer avec le catalyseur',
     $ob_txt$<p>L'échappement est démonté : profitez-en pour contrôler ces pièces.</p>
<ul>
<li><strong><a href="/pieces/sonde-lambda-3922.html">Sondes lambda avant et après le catalyseur</a></strong> : Faites contrôler les deux avant de monter un catalyseur neuf. Si celle placée après le catalyseur est en panne, le voyant moteur reste allumé.</li>
<li><strong><span data-gamme-link="unresolved">Joints et colliers d'échappement</span></strong> : Montez des joints neufs et remplacez les colliers déformés, pour éviter une fuite de gaz.</li>
<li><strong><span data-gamme-link="unresolved">Flexible d'échappement</span></strong> : Remplacez ce tuyau souple s'il est fissuré : il laisse fuir des gaz chauds.</li>
<li><strong><a href="/pieces/fap-1256.html">Filtre à particules (FAP)</a></strong> : Sur un moteur diesel, faites vérifier qu'il n'est pas bouché avant de monter le catalyseur neuf.</li>
</ul>$ob_txt$),
    ('da0d52ba-5c79-4ece-99ca-7d8bad834c01', '655', 'S7', '37e3ffc6f789dec963aed2df692d9e9e', '5b47feeea429bf4da0504e63aaa08f81',
     'Pièces à contrôler et à remplacer avec le roulement de roue',
     $ob_txt$<p>La roue et le moyeu sont démontés : profitez-en pour contrôler ces pièces.</p>
<ul>
<li><strong><span data-gamme-link="unresolved">Écrou de moyeu</span></strong> : Montez toujours un écrou neuf : l'ancien peut se desserrer. Serrez-le au couple indiqué par la notice du constructeur.</li>
<li><strong><a href="/pieces/capteur-abs-412.html">Capteur ABS</a></strong> : Contrôlez le câble sur toute sa longueur et le connecteur : ni fissure, ni écrasement, ni corrosion. Si le capteur est séparé du roulement, nettoyez son emplacement.</li>
<li><strong><a href="/pieces/disque-de-frein-82.html">Disque de frein</a></strong> : Pendant qu'il est accessible, vérifiez qu'il n'est pas voilé. La limite est dans la notice du constructeur.</li>
<li><strong><a href="/pieces/cardan-13.html">Cardan et son soufflet</a></strong> : Regardez le soufflet côté roue. S'il est fendu ou s'il y a de la graisse autour, remplacez-le.</li>
<li><strong><a href="/pieces/rotule-de-suspension-2462.html">Rotule de suspension</a></strong> : Vérifiez qu'elle n'a de jeu dans aucun sens. Si elle en a, remplacez-la.</li>
<li><strong><span data-gamme-link="unresolved">Porte-moyeu</span></strong> : Contrôlez le logement du roulement. S'il est déformé ou rayé en profondeur, ne montez pas le roulement neuf : faites d'abord contrôler la pièce.</li>
</ul>$ob_txt$),
    ('456', '685', 'S7', '92046754b5d316cf7a9bd230513bfd2a', '270ab6638e4eed869148c3f33c71ef1a',
     'Pièces à contrôler et à remplacer avec le faisceau d''allumage',
     $ob_txt$<p>Le faisceau relie la bobine aux bougies. Contrôlez aussi ces pièces de l'allumage :</p>
<ul>
<li><strong><a href="/pieces/bougie-d-allumage-686.html">Bougies d'allumage</a></strong> : Remplacez-les en même temps si elles sont usées. L'intervalle est dans la notice du constructeur.</li>
<li><strong><a href="/pieces/bobine-d-allumage-689.html">Bobine d'allumage</a></strong> : Elle produit la haute tension qui passe dans le faisceau. Faites-la contrôler pendant le même démontage.</li>
<li><strong><span data-gamme-link="unresolved">Allumeur</span></strong> : Si votre moteur en a un, regardez sa tête. Remplacez-la si elle est fissurée ou si ses contacts sont oxydés.</li>
<li><strong><a href="/pieces/filtre-a-air-8.html">Filtre à air</a></strong> : Vérifiez qu'il n'est pas bouché et remplacez-le si besoin.</li>
<li><strong><a href="/pieces/injecteur-3902.html">Injecteur</a></strong> : Si les ratés continuent avec un faisceau et des bougies neufs, faites contrôler les injecteurs.</li>
<li><strong><span data-gamme-link="unresolved">Module d'allumage</span></strong> : S'il y en a un et que les ratés continuent, faites-le contrôler : un faisceau neuf ne corrige pas cette panne.</li>
</ul>$ob_txt$),
    ('conseil-809-S7-1771439204692', '809', 'S7', 'dc5e3a86afbe479ea1672b1e4e4d3f36', '0fb12c40fbbfb16b78ad537ab05e9958',
     'Pièces à contrôler et à remplacer avec la commande d''éclairage',
     $ob_txt$<p>La commande d'éclairage est le levier placé sous le volant. Avant de la remplacer, vérifiez que la panne ne vient pas d'une de ces pièces :</p>
<ul>
<li><strong><span data-gamme-link="unresolved">Commande d'essuie-glace</span></strong> : Elle est souvent placée à côté, et parfois dans le même bloc. Vérifiez que les essuie-glaces et le lave-glace fonctionnent.</li>
<li><strong><a href="/pieces/feu-avant-259.html">Feu avant</a></strong> : Contrôlez d'abord les ampoules. Si les deux côtés s'éteignent en même temps, la panne peut venir de la commande ou de l'alimentation.</li>
<li><strong><a href="/pieces/feu-arriere-290.html">Feu arrière</a></strong> : Contrôlez les ampoules et les connecteurs. Un connecteur oxydé peut faire croire à une panne de la commande.</li>
<li><strong><a href="/pieces/feu-clignotant-62.html">Feu clignotant</a></strong> : Si le clignotant bat trop vite ou ne marche plus, contrôlez son relais avant de changer la commande.</li>
<li><strong><span data-gamme-link="unresolved">Fusibles de l'éclairage</span></strong> : Si le même fusible grille plusieurs fois, faites chercher un court-circuit avant de commander une pièce.</li>
<li><strong><span data-gamme-link="unresolved">Relais d'éclairage</span></strong> : Un relais en panne peut couper les feux de croisement ou de route alors que la commande fonctionne.</li>
</ul>$ob_txt$),
    ('31ec6770-1fcc-42ac-8176-734cc0872359', '854', 'S7', 'ccf982a969e843442342cef11f288df6', '4ffc2168c27c5466f0b9f59f60b384cf',
     'Pièces à contrôler avec les amortisseurs',
     $ob_txt$<p>Lors du remplacement des amortisseurs, contrôlez aussi ces pièces :</p>
<ul>
<li><strong><span data-gamme-link="unresolved">Coupelle d'amortisseur</span></strong> : Si la suspension craque quand vous braquez, contrôlez la coupelle et son roulement. Remplacez-la en même temps que l'amortisseur.</li>
<li><strong><a href="/pieces/butee-elastique-d-amortisseur-1182.html">Butée élastique d'amortisseur</a></strong> : Elle amortit les fins de course et s'abîme avec le temps. Remplacez-la avec l'amortisseur.</li>
<li><strong><span data-gamme-link="unresolved">Soufflet de protection</span></strong> : Il protège la tige de l'amortisseur de la corrosion. Regardez s'il est fourni avec le kit de protection.</li>
<li><strong><a href="/pieces/ressort-de-suspension-188.html">Ressort de suspension</a></strong> : Vérifiez qu'il n'est pas cassé et comparez la hauteur des deux côtés.</li>
<li><strong><a href="/pieces/biellette-de-barre-stabilisatrice-3230.html">Biellette de barre stabilisatrice</a></strong> : Elle est souvent accessible au démontage : contrôlez le jeu de ses rotules.</li>
<li><strong><a href="/pieces/bras-de-suspension-273.html">Bras de suspension</a></strong> : Contrôlez ses bagues en caoutchouc, appelées silentblocs. Usées, elles laissent passer les chocs, même avec des amortisseurs neufs.</li>
<li><strong><a href="/pieces/roulement-de-roue-655.html">Roulement de roue</a></strong> : Vérifiez qu'il n'a pas de jeu : son bruit peut être confondu avec celui d'un amortisseur.</li>
</ul>
<p>En cas de doute sur une de ces pièces, faites-la contrôler par un professionnel avant de reprendre la route.</p>$ob_txt$),
    ('1a72f0c7-1915-42ed-aabd-be469cfd7376', '2066', 'S7', '13d4f33a99038b9a2c99dd17a150101c', '4b84783e41bd52a3681a2be7294ad24d',
     'Pièces à contrôler avec la rotule de direction',
     $ob_txt$<p>Lors du remplacement d'une rotule de direction, contrôlez aussi ces pièces :</p>
<ul>
<li><strong><span data-gamme-link="unresolved">Biellette de direction</span></strong> : Si elle a du jeu, remplacez-la en même temps que la rotule.</li>
<li><strong><a href="/pieces/barre-de-direction-285.html">Barre de direction</a></strong> : Vérifiez qu'il n'y a pas de jeu du côté de la crémaillère.</li>
<li><strong><a href="/pieces/soufflet-de-direction-191.html">Soufflet de direction</a></strong> : S'il est déchiré, remplacez-le : il ne protège plus la crémaillère de la corrosion.</li>
<li><strong><a href="/pieces/rotule-de-suspension-2462.html">Rotule de suspension</a></strong> : Contrôlez-la aussi : son jeu peut être confondu avec un jeu de direction.</li>
<li><strong><a href="/pieces/roulement-de-roue-655.html">Roulement de roue</a></strong> : Vérifiez qu'il n'a pas de jeu : les signes se ressemblent parfois.</li>
<li><strong><span data-gamme-link="unresolved">Pneus</span></strong> : Contrôlez leur usure. Si elle est plus forte d'un côté, faites contrôler le parallélisme.</li>
</ul>
<p>En cas de doute sur une de ces pièces, faites-la contrôler par un professionnel avant de reprendre la route.</p>$ob_txt$),
    ('7035953e-9ad5-43a4-8a06-e71b894f02e4', '2462', 'S7', '0c27d959d15e20631a603cca74dc9914', 'fdd8a3c740cafde7393d7c8841c02302',
     'Pièces à contrôler avec la rotule de suspension',
     $ob_txt$<p>Lors du remplacement d'une rotule de suspension, contrôlez aussi ces pièces :</p>
<ul>
<li><strong><a href="/pieces/bras-de-suspension-273.html">Bras de suspension</a></strong> : Si la rotule fait partie du bras, remplacez le bras complet. Sinon, contrôlez ses bagues en caoutchouc, appelées silentblocs.</li>
<li><strong><a href="/pieces/roulement-de-roue-655.html">Roulement de roue</a></strong> : Vérifiez son jeu : il est souvent confondu avec celui d'une rotule.</li>
<li><strong><a href="/pieces/rotule-de-direction-2066.html">Rotule de direction</a></strong> : Roue levée et voiture bien calée, secouez la roue de gauche à droite. S'il y a du jeu, faites contrôler la rotule.</li>
<li><strong><a href="/pieces/biellette-de-barre-stabilisatrice-3230.html">Biellette de barre stabilisatrice</a></strong> : Elle est souvent accessible au démontage : contrôlez ses rotules.</li>
<li><strong><a href="/pieces/amortisseur-854.html">Amortisseur</a></strong> : Vérifiez qu'il ne fuit pas. Un amortisseur usé fait travailler davantage la rotule.</li>
<li><strong><span data-gamme-link="unresolved">Soufflet de rotule</span></strong> : Il est fourni avec la rotule neuve. Vérifiez qu'il est bien en place.</li>
</ul>
<p>En cas de doute sur une de ces pièces, faites-la contrôler par un professionnel avant de reprendre la route.</p>$ob_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM ob_pieces_groupe_m) FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM ob_pieces_groupe_m t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  IF v_apres = v_total THEN
    RAISE NOTICE 'mandat OB pieces_groupe_m : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat OB pieces_groupe_m : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM ob_pieces_groupe_m);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM ob_pieces_groupe_m t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat OB pieces_groupe_m : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM ob_pieces_groupe_m t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat OB pieces_groupe_m : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM ob_pieces_groupe_m)) THEN
    RAISE EXCEPTION 'mandat OB pieces_groupe_m : une autre colonne a changé';
  END IF;
END
$ob_pieces_groupe_m$;
