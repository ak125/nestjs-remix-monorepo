-- =============================================================================
-- Retour de 20261227_seo_r3_galet_enrouleur_accessoire_texte_corrige_mandat_pl.sql
-- =============================================================================
-- Remet les textes d'avant, mêmes gardes que l'aller. À lancer à la main seulement :
-- le moteur du dépôt est forward-only et ignore ce fichier.

DO $oo_galet_enrouleur_r3_retour$
DECLARE
  v_total  constant integer := 9;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1).
  CREATE TEMP TABLE oo_galet_enrouleur_r3_retour (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO oo_galet_enrouleur_r3_retour (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('256', '312', 'S2', 'ed6c500cf84fac82e2e4a3ca3060cff1', 'c100a204d8bd2297adab1bace43bf42a',
     'Symptômes et pannes d''un galet enrouleur de courroie d''accessoires :',
     $pl_txt$Un <b>galet enrouleur défectueux </b>présente plusieurs symptômes&nbsp;:<br>- <b><a href="/pieces/courroie-d-accessoire-10.html">Courroie d'accessoires qui siffle</a></b>.<br>- <b><a href="/pieces/courroie-d-accessoire-10.html">Courroie d'accessoires détendu</a></b>.<br>- Un jeu au niveau du galet enrouleur.<br>Un <b>galet enrouleur usé</b> et qu'il n'est pas remplacé à temps peut provoquer plusieurs problèmes&nbsp;:<br>- <b><a href="/pieces/courroie-d-accessoire-10.html">Rupture de la courroie d'accessoires</a></b>.<br>- Rupture du vilebrequin.<br>- Usure de la <b><a href="/pieces/poulie-vilebrequin-3213.html">poulie de vilebrequin</a></b>, de la <b><a href="/pieces/poulie-d-alternateur #LinkGamme_4#-1108.html">poulie d'alternateur #LinkGamme_1108#</a></b>, de le <b><a href="/pieces/compresseur-de-climatisation-447.html">poulie de compresseur de climatisation #LinkGamme_447#</a></b>, de la <b><a href="/pieces/pompe-de-direction-assistee-12.html">poulie de la pompe de direction assistée #LinkGamme_12#</a></b>....<br><br><a href="/diagnostic-auto/bruit-galet-enrouleur-de-courroie-d-accessoire">Diagnostic complet : identifier une panne de galet enrouleur de courroie d'accessoire #LinkGamme_10#</a>$pl_txt$),
    ('conseil-312-S3-1771439253378', '312', 'S3', 'ecfdb7f1bcfca52f8c4587f4870f4447', 'a1105e9f3c2bffe2d3bcb21e09312b87',
     'Comment bien choisir — Galet enrouleur de courroie d''accessoire',
     $pl_txt$<p>Le galet enrouleur de courroie d'accessoire guide et maintient la tension de la courroie qui entraîne l'alternateur, la pompe de direction assistée, le compresseur de climatisation et parfois la pompe à eau. Un galet défaillant (roulement grippé, jeu axial excessif) provoque des sifflement caractéristiques, use prématurément la courroie et peut conduire à sa rupture, entraînant la panne simultanée de l'alternateur et du refroidissement. Voici les critères de sélection à respecter.</p>
<ul>
<li><strong>Référence constructeur et code moteur</strong> — La géométrie du galet (diamètre extérieur, largeur de gorge, profil de gorge : poly-V 6PK ou 7PK, plat) est définie par le constructeur pour chaque motorisation. Le code moteur (ex. : N47, EA189, 9HZ) est indispensable pour identifier la référence exacte, car deux véhicules de même modèle avec des motorisations différentes peuvent utiliser des galets de diamètres différents.</li>
<li><strong>Type de roulement intégré et classe de précision</strong> — Le galet intègre un roulement à billes scellé (joints Z ou 2RS). Privilégiez les roulements de classe de précision P5 ou P6 (norme ISO 492) pour garantir un jeu radial minimal et une rotation silencieuse sur la durée. Les roulements de classe C3 sont adaptés aux applications à forte dilatation thermique (moteurs soumis à des variations de température importantes).</li>
<li><strong>Matériau de la poulie : acier embouti, aluminium, polymère chargé</strong> — Les galets polymère sont courants sur les moteurs modernes pour leur légèreté et leur amortissement des vibrations. Sur les applications à forte puissance (V8, gros diesels), les galets acier ou aluminium sont à privilégier pour leur résistance à la chaleur et aux charges radiales élevées. Vérifiez le matériau d'origine avant de substituer.</li>
<li><strong>Axe de fixation et couple de serrage</strong> — Le galet est fixé par un axe fileté centré (M8, M10 ou M12 selon les moteurs) avec un couple de serrage précis (généralement 20 à 45 N.m). Un couple insuffisant provoque un desserrage en fonctionnement ; un couple excessif brise l'axe ou déforme la poupée. Renseignez-vous sur la valeur constructeur avant montage.</li>
<li><strong>Compatibilité avec le lot complet de remplacement</strong> — Sur un véhicule ayant dépassé 80 000 km, il est techniquement justifié de remplacer simultanément le galet enrouleur, le galet tendeur et la courroie d'accessoire. Ces pièces ont des durées de vie similaires ; remplacer le galet seul sur une courroie usée ou un tendeur fatigué réduit la durée de vie du nouveau galet.</li>
<li><strong>Jeu radial admissible à froid</strong> — Avant toute commande, effectuez le test manuel : faites tourner le galet à la main sur le véhicule (capot ouvert, moteur froid et coupé). Tout jeu axial ou radial perceptible au toucher, tout point dur ou craquement, confirme la défaillance. Ce test valide aussi que le nouveau galet doit présenter une rotation parfaitement fluide et silencieuse au déballage.</li>
<li><strong>Éviter les pièces sans référence OEM vérifiable</strong> — Les galets commercialisés sans référence constructeur associée ni code EAN traçable ne permettent aucune vérification de conformité dimensionnelle. Sur ce type de pièce mécanique tournante à grande vitesse (entre 3 000 et 8 000 tr/min), un défaut de fabrication du roulement peut provoquer un éclatement et endommager la courroie, l'alternateur et le carter moteur.</li>
</ul>$pl_txt$),
    ('258', '312', 'S4_REPOSE', '230cde42acf7045d7c7f1ebc382ddc69', '2c4ffd5a683f76d384d8b8996b16410d',
     'Repose du galet enrouleur : étapes de remontage',
     $pl_txt$<p>Le remontage correct du galet enrouleur conditionne la tension et l'alignement de la courroie. Un galet désaxé use la courroie sur un seul bord et provoque un sifflement caractéristique dès le premier démarrage.</p>
<ol>
<li><strong>Vérifier que le galet neuf est identique à l'ancien</strong> : diamètre extérieur, largeur de gorge, profil de gorge (poly-V 6PK ou 7PK, plat) et type de fixation doivent correspondre exactement.</li>
<li><strong>Faire tourner le galet neuf à la main avant montage</strong> : il doit tourner librement, sans point dur ni jeu radial perceptible. Un roulement défectueux sur une pièce neuve doit être retourné avant montage.</li>
<li><strong>Positionner le galet neuf sur l'axe de fixation</strong> en alignant les trous. Engager la vis centrale à la main sur plusieurs tours avant d'utiliser l'outil.</li>
<li><strong>Serrer la vis centrale au couple constructeur</strong> à la clé dynamométrique (généralement 20 à 45 N·m selon le moteur). Un couple insuffisant provoque un desserrage en fonctionnement ; un couple excessif brise l'axe ou déforme la poupée.</li>
<li><strong>Vérifier l'alignement du galet dans le plan de la courroie</strong> : le galet doit être parfaitement dans l'axe des autres poulies (alternateur, compresseur, pompe à eau). Toute désaxation provoque une usure anormale sur le bord de la courroie.</li>
<li><strong>Remettre la courroie en place</strong> en respectant scrupuleusement le cheminement photographié avant la dépose. Commencer par les poulies fixes, terminer par la poulie du tendeur.</li>
<li><strong>Relâcher le tendeur progressivement</strong> pour que la courroie reprenne sa tension. Vérifier que la courroie est bien engagée dans les gorges de toutes les poulies sur toute la largeur.</li>
<li><strong>Reconnecter la batterie</strong>, démarrer le moteur et écouter attentivement l'absence de sifflement ou de grondement au niveau de la courroie d'accessoire.</li>
</ol>$pl_txt$),
    ('conseil-312-S8-1771439253429', '312', 'S8', 'bfa1dd761eb1d4eb92c7f945a35071c2', '73d6718794803cf49897f944875b9860',
     'FAQ galet enrouleur de courroie d''accessoire',
     $pl_txt$<details><summary>Quelle est la différence entre un galet enrouleur et un galet tendeur ?</summary><p>Le galet tendeur maintient et règle la tension de la courroie d'accessoire — il est équipé d'un mécanisme de réglage ou d'un ressort intégré. Le galet enrouleur guide le cheminement de la courroie sans assurer la tension : il force simplement la courroie à suivre un trajet précis autour des poulies. Les deux pièces ne sont pas interchangeables et correspondent à des emplacements distincts dans le train d'accessoires. Sur un véhicule donné, il peut y avoir plusieurs galets enrouleurs et un seul tendeur, ou l'inverse selon la configuration du constructeur.</p></details>
<details><summary>Comment diagnostiquer un galet enrouleur défaillant ?</summary><p>Le test le plus fiable se réalise moteur froid et coupé : faire tourner le galet à la main. Tout jeu axial ou radial perceptible au toucher, tout point dur, craquement ou résistance irrégulière confirme la défaillance du roulement interne. Moteur tournant, un grondement ou sifflement localisé au niveau de la courroie d'accessoire qui s'intensifie avec le régime moteur est également caractéristique. Une courroie qui s'use anormalement sur un seul bord peut signaler un galet désaxé.</p></details>
<details><summary>À quel intervalle remplacer le galet enrouleur ?</summary><p>Le galet enrouleur doit être remplacé à chaque changement de courroie d'accessoire. La durée de vie de la courroie est généralement indiquée entre 60 000 et 100 000 km selon les constructeurs (à vérifier dans la revue technique du véhicule). Réutiliser un ancien galet sur une courroie neuve expose à une rupture prématurée de la courroie neuve si le roulement du galet lâche peu après. Le coût du galet est marginal par rapport au coût d'une intervention complète répétée.</p></details>
<details><summary>Peut-on changer le galet enrouleur sans changer la courroie d'accessoire ?</summary><p>Techniquement oui, mais ce n'est recommandé que si la courroie est récente (moins de 20 000 km) et en bon état visuel (nervures intactes, bords nets, aucune craquelure). Si la courroie approche ou dépasse les 60 000 km, la remplacer simultanément est plus économique sur la durée : la dépose de la courroie est déjà nécessaire pour accéder au galet, donc la main-d'oeuvre est identique que vous changiez la courroie ou non.</p></details>
<details><summary>Galet enrouleur OE ou équipementier — lequel choisir ?</summary><p>Les galets enrouleurs d'équipementiers reconnus (Gates, Continental/Contitech, Dayco, SKF, INA) sont fabriqués selon les spécifications constructeur et intègrent des roulements de précision équivalents à l'OE. Éviter les galets sans référence constructeur associée ni code EAN traçable : un roulement de mauvaise qualité dans ce type de pièce peut éclater à grande vitesse et endommager la courroie, l'alternateur et le carter moteur simultanément. La différence de prix entre un galet OES et un galet générique non référencé ne justifie pas le risque.</p></details>$pl_txt$),
    ('259', '312', 'S7', '030762afa0fef37b843a902f035526ec', '965d5aacfbea87ae2ededdeec8a122f2',
     'Pièces à contrôler et à remplacer avec le galet enrouleur de courroie d''accessoire',
     $pl_txt$<div class="faq-section" itemscope itemtype="https://schema.org/FAQPage"><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Quel est le prix d'un galet enrouleur de courroie d'accessoire ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Le prix varie selon le véhicule et la marque. Utilisez notre sélecteur pour trouver le galet enrouleur de courroie d'accessoire compatible avec votre véhicule et comparer les tarifs des différents équipementiers.</p></div></div><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Comment savoir si mon galet enrouleur de courroie d'accessoire est à changer ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Les signes d'usure les plus courants sont détaillés dans la section diagnostic ci-dessus. En cas de doute, faites contrôler la pièce par un professionnel.</p></div></div><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Peut-on rouler avec un galet enrouleur de courroie d'accessoire défaillant ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Cela dépend de la gravité du dysfonctionnement et du rôle de la pièce dans la sécurité du véhicule. Consultez la section symptômes pour évaluer l'urgence du remplacement.</p></div></div></div><hr>- <b><a href="/pieces/courroie-d-accessoire-10.html">Courroie d'accessoire #LinkGamme_10#</a></b>.<br>- <b><a href="/pieces/galet-tendeur-de-courroie-d-accessoire-310.html">Galet tendeur de courroie d'accessoire</a></b>.
<p class="text-sm mt-3"><a href="/reference-auto/galet-enrouleur-de-courroie-d-accessoire">Fiche technique : galet enrouleur de courroie d'accessoire</a></p>$pl_txt$),
    ('254', '312', 'S1', '0d1494f6f19c13849eaf54a353aa0057', '45c600381b2b3d57b0a6304465e4b268',
     'Rôle et fonctionnement du galet enrouleur de courroie d''accessoires :',
     $pl_txt$Le <b>galet enrouleur de courroie d'accessoires</b> est&nbsp;sous forme d'une poulie avec ou sans étrier qui permettent le guidage correct de la <b>courroie d'accessoires</b> dans sa trajectoire.<br>Dans le cheminement la <b>courroie d'accessoire #LinkGamme_10#</b> on utilise un&nbsp;galet enrouleur&nbsp;qui a pour but d'assurer l'alignement de la courroie d'accessoires. On peut trouver plus qu'un&nbsp;<b>galet enrouleur</b>&nbsp;au niveau du montage de la <b>courroie d'accessoires</b> puisque sa dépend de la longueur de la courroie. Tournant sur son axe grâce à un mécanisme à roulement, il fait appui, selon les cas, à l'intérieur ou à l'extérieur de la courroie.&nbsp;<br><br><a href="/reference-auto/galet-enrouleur-de-courroie-d-accessoire">En savoir plus : galet enrouleur de courroie d'accessoire — définition et rôle mécanique</a>
<p class="text-sm mt-3">🚨 <a href="/diagnostic-auto/bruit-galet-enrouleur-de-courroie-d-accessoire">Bruit Galet enrouleur de courroie d'accessoire : causes et diagnostic</a></p>$pl_txt$),
    ('conseil-312-S5-1771439217400', '312', 'S5', '1afcb3050514d601f86657bda7919e43', '47b7163d7f96a417f35d9260b3f43567',
     'Erreurs fréquentes — Galet enrouleur de courroie d''accessoire',
     $pl_txt$<div class="callout-warning"><strong>Erreurs fréquentes à éviter avec le galet enrouleur de courroie d'accessoire</strong></div>
<table>
<thead><tr><th>Erreur</th><th>Risque</th><th>Correctif</th></tr></thead>
<tbody>
<tr><td>Ne pas remplacer le galet en même temps que la courroie d'accessoire</td><td>Un galet usé fait vibrer et déporter la courroie neuve, réduisant sa durée de vie de moitié</td><td>Remplacer systématiquement galet enrouleur, galet tendeur et courroie ensemble dès 80 000 km</td></tr>
<tr><td>Confondre galet tendeur et galet enrouleur</td><td>Ces pièces ne sont pas interchangeables : formes, positionnement et fonctions diffèrent</td><td>Identifier précisément le galet défaillant (enrouleur = guidage, tendeur = tension) avant commande</td></tr>
<tr><td>Ignorer un sifflement ou grondement côté accessoires</td><td>Roulement interne en fin de vie : la casse peut survenir à tout moment, avec rupture de courroie</td><td>Localiser la source sonore moteur froid (test à la main) et intervenir sans attendre</td></tr>
<tr><td>Ne pas vérifier l'alignement des poulies après montage</td><td>Un galet désaxé use la courroie sur un bord, génère un bruit de frottement et raccourcit la durée de vie</td><td>Vérifier visuellement l'alignement dans le plan des poulies d'alternateur, compresseur et pompe à eau</td></tr>
<tr><td>Réutiliser la vis de fixation du galet sans contrôle</td><td>Une vis fatiguée par les cycles thermiques se desserre en fonctionnement et peut provoquer une perte de galet</td><td>Remplacer la vis de fixation ou vérifier son état et appliquer le couple constructeur à la clé dynamométrique</td></tr>
<tr><td>Choisir un galet sans référence OEM vérifiable</td><td>Un roulement de bas de gamme peut s'éclater entre 3 000 et 8 000 tr/min, endommageant courroie et carter</td><td>Utiliser uniquement des galets de marques traçables (Gates, Continental, SKF, INA, Dayco) avec référence croisée constructeur</td></tr>
<tr><td>Ne pas tester le nouveau galet au déballage</td><td>Un galet neuf présentant déjà un jeu radial ou un point dur sera défaillant rapidement</td><td>Faire tourner le galet à la main avant montage : rotation parfaitement fluide et silencieuse exigée</td></tr>
</tbody>
</table>$pl_txt$),
    ('conseil-312-S6-20260301', '312', 'S6', '11f5ce29057ccf22280d3837f11894e8', '759ff82bbca556c8188da88c90b3ea83',
     'Vérifications après remplacement — Galet enrouleur de courroie d''accessoire',
     $pl_txt$<p>Après la pose du nouveau galet enrouleur de courroie d'accessoire, les vérifications portent sur la tension de courroie, l'alignement du galet et l'absence de bruits de roulement au démarrage. Une courroie d'accessoire mal tendue peut lâcher et entraîner simultanément la panne de l'alternateur, de la direction assistée et de la pompe à eau.</p><ul><li><b>Tension de courroie dans la plage constructeur</b> — La flèche de la courroie d'accessoire ne doit pas dépasser 5 à 7 mm sous une pression de 10 N appliquée au milieu du brin le plus long (valeur indicative, vérifiez la préconisation constructeur). Une courroie trop lâche glisse et siffle ; trop tendue, elle sollicite excessivement les roulements.</li><li><b>Alignement du galet dans le plan de la courroie</b> — Vérifiez visuellement que le galet est parfaitement dans l'axe des autres poulies (alternateur, compresseur de climatisation, pompe à eau). Toute désaxation de plus de 1 mm provoque une usure anormale sur le bord de la courroie et génère un sifflement caractéristique.</li><li><b>Absence de bruit de roulement au démarrage</b> — Démarrez le moteur et écoutez attentivement au niveau de la courroie d'accessoire. Aucun grondement, sifflement ni crissement ne doit être audible. Un bruit persistant indique soit un galet défectueux (roulement interne), soit une mauvaise tension de courroie.</li><li><b>Rotation libre du galet à froid avant démarrage</b> — Faites tourner le galet à la main avant de remettre la courroie : il doit tourner librement sans point dur ni jeu radial perceptible. Un jeu radial supérieur à 0,5 mm ou une résistance franche indique un roulement déjà défectueux sur la pièce neuve.</li><li><b>Disparition de l'odeur de caoutchouc chaud</b> — Après 10 minutes de fonctionnement moteur, aucune odeur de caoutchouc surchauffé ne doit être perceptible. Cette odeur était le signe du galet défaillant qui faisait frotter la courroie : elle doit disparaître avec la pièce neuve.</li><li><b>Vérification de l'ensemble de la courroie d'accessoire</b> — Profitez de l'intervention pour inspecter l'état de la courroie elle-même : craquelures, effilochage des nervures, perte de côtes. Une courroie présentant ces signes à moins de 80 000 km doit être remplacée simultanément pour éviter une nouvelle intervention à court terme.</li><li><b>Contrôle des poulies associées</b> — Vérifiez la rotation des poulies de l'alternateur, du compresseur de climatisation et de la pompe à eau. Toute poulie grippée ou avec jeu axial doit être remplacée avant de remettre la courroie neuve en service.</li></ul>$pl_txt$),
    ('257', '312', 'S4_DEPOSE', '88601178d8801b6a86c0e1db9fd6d3ec', '706743655079a2773853237d8eb4161f',
     'Remplacement du galet enrouleur : étapes de dépose',
     $pl_txt$<p>La dépose du galet enrouleur de courroie d'accessoire est une intervention accessible, mais elle nécessite de repérer précisément le cheminement de la courroie avant tout démontage. Un cheminement incorrect lors de la repose provoque une courroie décentrée et une rupture prématurée.</p>
<ol>
<li><strong>Couper le moteur et laisser refroidir</strong> au minimum 30 minutes. La courroie d'accessoire tourne à grande vitesse et les composants proches (alternateur, compresseur) restent chauds longtemps après l'arrêt.</li>
<li><strong>Photographier le cheminement de la courroie</strong> depuis plusieurs angles avant toute dépose. Cette référence visuelle est indispensable pour la remise en place correcte sur toutes les poulies.</li>
<li><strong>Débrancher la borne négative de la batterie</strong> pour sécuriser l'intervention sur le compartiment moteur.</li>
<li><strong>Détendre la courroie d'accessoire</strong> en localisant le tendeur automatique (si présent) : insérer une clé ou un outil de retenue dans l'oeil du tendeur et pivoter dans le sens de relâchement de tension pour dégager la courroie. Sur les véhicules à tendeur manuel, desserrer la vis de réglage.</li>
<li><strong>Retirer la courroie d'accessoire</strong> en la glissant hors de la gorge du galet enrouleur. Poser la courroie à plat pour éviter de la tordre ou de la contaminer.</li>
<li><strong>Dévisser la vis centrale du galet enrouleur</strong> (généralement M8, M10 ou M12 selon le véhicule). Utiliser une douille à six pans pour éviter d'arrondir la tête. Maintenir le galet fixe si nécessaire.</li>
<li><strong>Retirer le galet usé</strong> et inspecter l'axe de fixation et le filetage dans le carter. Si les filetages sont endommagés, les retravailler avant de monter le galet neuf.</li>
<li><strong>Vérifier l'état de la courroie</strong> : craquelures sur les nervures, bord effiloché, côtes manquantes. Une courroie défaillante sur un galet neuf impose son remplacement simultané.</li>
</ol>$pl_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM oo_galet_enrouleur_r3_retour) FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM oo_galet_enrouleur_r3_retour t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  IF v_apres = v_total THEN
    RAISE NOTICE 'mandat PL galet_enrouleur_r3_retour : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat PL galet_enrouleur_r3_retour : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM oo_galet_enrouleur_r3_retour);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM oo_galet_enrouleur_r3_retour t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat PL galet_enrouleur_r3_retour : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM oo_galet_enrouleur_r3_retour t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat PL galet_enrouleur_r3_retour : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM oo_galet_enrouleur_r3_retour)) THEN
    RAISE EXCEPTION 'mandat PL galet_enrouleur_r3_retour : une autre colonne a changé';
  END IF;
END
$oo_galet_enrouleur_r3_retour$;
