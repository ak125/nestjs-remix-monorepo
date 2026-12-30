-- =============================================================================
-- Retour de 20261227_seo_r3_kit_de_chaine_de_distribution_texte_corrige_mandat_pq.sql
-- =============================================================================
-- Remet les textes d'avant, mêmes gardes que l'aller. À lancer à la main seulement :
-- le moteur du dépôt est forward-only et ignore ce fichier.
-- Deux lignes (S2 et S4_REPOSE) reviennent avec l'accent que le déclencheur de la base remet
--    (« s'installé », « s'effectué ») ; l'aller accepte aussi cet état.

DO $oo_kit_chaine_distribution_r3_retour$
DECLARE
  v_total  constant integer := 9;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1).
  CREATE TEMP TABLE oo_kit_chaine_distribution_r3_retour (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO oo_kit_chaine_distribution_r3_retour (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('598', '1389', 'S1', '51319a3385bdd94a25c93921658fcaf2', 'e10a9fe59356ad672fc13ae946f23ba6',
     'Rôle d''un kit chaîne de distribution :',
     $pq_txt$La distribution&nbsp;est le système mécanique qui synchronise par la&nbsp;<b>chaîne de distribution #LinkGamme_1123#</b>&nbsp;le cycle de combustion du moteur.<br>Chaque pièce du&nbsp;<b>kit chaîne de distribution</b>&nbsp;à un rôle bien précis&nbsp;:<br>- La&nbsp;<b>chaîne de distribution</b>&nbsp;: elle est fabriqué en acier. Elle est entraînée par la&nbsp;<b>roue dentée de vilebrequin</b>, qui à son tour entraîne la <b>poulie d'arbre à cames</b>, la roue dentée de&nbsp;<b><a href="/pieces/pompe-a-injection-3904.html">pompe à injection</a></b>&nbsp;(pour les moteurs diesel).<br>- Le&nbsp;<b><a href="/pieces/tendeur-de-chaine-de-distribution-571.html">tendeur&nbsp;de chaîne de distribution</a></b> à pour rôle d'assurer la tension de la chaîne.<br>- Les <b>glissières de chaîne</b>&nbsp;ont pour rôle d'orienter et de guider la&nbsp;chaîne de distribution&nbsp;pour faire fonctionner les autres organes du moteur (<b><a href="/pieces/arbre-a-came-566.html">arbre à cames</a></b>,&nbsp;<b>pompe injection</b>).<br><br><a href="/reference-auto/kit-de-chaine-de-distribution">En savoir plus : kit de chaîne de distribution — définition et rôle mécanique</a>
<p class="text-sm mt-3">🚨 <a href="/diagnostic-auto/bruit-kit-de-chaine-de-distribution">Bruit Kit de chaîne de distribution : causes et diagnostic</a></p>$pq_txt$),
    ('600', '1389', 'S2', '27e59eb103b98694abb0ca3596f454a6', '0ce45942ce9e7ed364d522c18d5ce494',
     'Symptômes d''un kit chaîne de distribution :',
     $pq_txt$<p>Le kit de chaîne de distribution ne possède pas d'intervalle fixe identique à une courroie : sa durée de vie dépend fortement du moteur, de la qualité de l'huile moteur et des habitudes de conduite. Voici les signaux d'alerte qui imposent un contrôle.</p>
<ul>
<li><strong>Cliquetis métallique au démarrage à froid</strong> — C'est le symptôme le plus caractéristique d'une chaîne allongée ou d'un tendeur hydraulique déchargé. Le bruit provient du battement de la chaîne contre les guides avant que la pression d'huile ne monte. S'il persiste plus de 5 secondes ou empire progressivement, agir sans tarder.</li>
<li><strong>Claquement métallique côté distribution</strong> — Un claquement plus grave et rythmique, présent à chaud comme à froid, indique une chaîne très allongée, un patin de guidage en plastique cassé ou un tendeur en fin de course. Risque de saut de maillons.</li>
<li><strong>Voyant moteur allumé avec codes P0016 ou P0017</strong> — Ces codes signalent une corrélation incorrecte entre la position du vilebrequin et celle de l'arbre à cames. Sur les moteurs modernes (TSI, N47, THP), ils apparaissent avant la casse et imposent une intervention immédiate.</li>
<li><strong>Perte de puissance progressive</strong> — Un décalage de calage lié à l'allongement de la chaîne dégrade l'efficacité de la combustion. La perte de puissance s'installé progressivement, souvent confondue avec un problème d'injection ou d'allumage.</li>
<li><strong>Bruit de ferraille qui augmente avec le temps</strong> — Une chaîne qui bat de plus en plus fort ou un bruit qui empire progressivement indiquent une dégradation en cours. Ne pas attendre la rupture : une chaîne qui saute de maillons peut détruire le moteur.</li>
<li><strong>Moteur qui cale ou hésite</strong> — Sur certains moteurs sensibles (N47 BMW, 1.4 TSI Volkswagen), un décalage de chaîne avancé provoque des ratés d'allumage et des calages au ralenti caractéristiques.</li>
<li><strong>Fumée bleue à l'échappement</strong> — Dans les cas les plus graves, un calage de chaîne très décalé perturbe le cycle moteur et génère de la fumée bleue caractéristique d'une combustion incomplète avec huile brûlée.</li>
</ul>$pq_txt$),
    ('conseil-1389-S3-1771439220116', '1389', 'S3', '7e9dc804039b6f32e90302d243817ace', '00d8fd61c1c30a53e02665fb5ee0eae5',
     'Comment bien choisir — Kit de chaîne de distribution',
     $pq_txt$<p>Le kit de chaîne de distribution regroupe la chaîne primaire (parfois secondaire), le tendeur hydraulique, les patins de guidage et les rails de glissement. C'est un ensemble interdépendant : remplacer uniquement la chaîne sans les tendeurs conduit à une usure prématurée en moins de 30 000 km. Les critères de sélection ci-dessous permettent d'éviter les erreurs fréquentes.</p>
<ul>
<li><strong>Référence moteur exacte (code moteur) :</strong> un même modèle de véhicule peut embarquer deux versions moteur aux caractéristiques de chaîne radicalement différentes (pas de chaîne, nombre de maillons, profil de tendeur). Le code moteur gravé sur le bloc (exemple : N47, 9HX, 1KD) est la seule donnée fiable pour sélectionner le bon kit. La marque et l'année seules sont insuffisantes.</li>
<li><strong>Composition du kit : tendeur hydraulique inclus ou non :</strong> le tendeur hydraulique est l'élément le plus sollicité — c'est lui qui produit les cliquetis au démarrage à froid. Vérifier que le kit inclut systématiquement le tendeur et non seulement la chaîne et les patins. Sans tendeur neuf, la tension de chaîne ne peut être correctement assurée dès les premiers kilomètres.</li>
<li><strong>Patins et rails : matière et nombre de pièces :</strong> les patins en polyamide renforcé résistent mieux aux températures d'huile élevées (moteurs turbo, usage sportif). Compter le nombre de patins de guidage requis selon le schéma constructeur : un oubli de patin latéral fragilise le guidage de chaîne et génère des codes défaut P0016 / P0017.</li>
<li><strong>Qualité de fabrication : jeu de chaîne à neuf :</strong> un kit de qualité présente un jeu latéral de chaîne inférieur à 0,5 mm à neuf. Un jeu excessif dès la sortie de boîte trahit une chaîne sous-calibrée ou des maillons en acier de faible dureté, qui atteindra son seuil d'élongation critique (0,8 % d'allongement) bien avant l'échéance théorique.</li>
<li><strong>Vérification de la pompe à huile et du circuit de lubrification :</strong> la chaîne de distribution est lubrifiée sous pression. Si la pression d'huile est insuffisante (pompe à huile en fin de vie, filtre colmaté), un kit neuf s'usera aussi vite que l'ancien. Mesurer la pression d'huile moteur avant toute commande : la valeur cible est généralement 3 à 5 bar à chaud au régime de ralenti.</li>
<li><strong>Compatibilité avec les poulies d'arbres à cames :</strong> sur les moteurs à calage variable (VVT, Valvetronic, VANOS), les poulies d'arbre à cames font partie du système de distribution. Si elles présentent du jeu ou une usure interne, les remplacer en même temps : un kit chaîne parfait associé à des poulies usées ne corrige pas les codes de calage P0016 / P0017.</li>
</ul>$pq_txt$),
    ('601', '1389', 'S4_DEPOSE', 'f4d32648d7b480bb8e822bdea5deb758', '8648bfe011c25e99a8de0badee30c420',
     'Démontage d''un kit chaîne de distribution :',
     $pq_txt$<p class="text-sm mb-3">📖 Avant de démonter, consultez la <a href="/reference-auto/kit-de-chaine-de-distribution">fiche technique Kit de chaîne de distribution #LinkGamme_1123#</a> pour connaître les spécifications.</p>
Note&nbsp;: la méthode de <b>démontage remontage d'un kit chaîne de distribution</b> change d'un moteur à un autre dans ce cas il faut se référer à la revue technique de votre véhicule.<br>- <b>Débranchez la batterie</b>.<br>- Vidanger l'huile moteur et le liquide de refroidissement.<br>- Démontez toutes les pièces nécessaires pour faciliter l'accès à la chaîne de distribution (<b><a href="/pieces/filtre-a-air-8.html">filtre à air #LinkGamme_8#</a></b>, <b><a href="/pieces/turbo-2234.html">turbo</a></b>…).<br>- Levez et calez le véhicule.<br>- Démontez la roue.<br>- Démontez le pare-boue.<br>- <b><a href="/pieces/courroie-d-accessoire-10.html">Démontez la courroie d'accessoires</a></b>.<br>- <b><a href="/pieces/poulie-tendeur-de-courroie-d-accessoire-310.html">Démontez le galet tendeur de la courroie d'accessoires</a></b>.<br>- <b><a href="/pieces/pompe-a-eau-1260.html">Démontez la pompe à eau #LinkGamme_1260#</a></b>.<br>- <b><a href="/pieces/poulie-vilebrequin-3213.html">Démontez la poulie de vilebrequin</a></b>.<br>- Redescendre le véhicule.<br>- Immobilisez l'arbre à cames à l'aide d'une pige de blocage appropriée.<br>- Levez le véhicule.<br>- Immobilisez le vilebrequin à l'aide d'une pige de blocage appropriée.<br>- Redescendre le véhicule.<br>- Desserrez les fixations du carter de <b>kit chaîne de distribution</b>.<br>- Démontez le carter de <b>kit chaîne de distribution</b>.<br>- Poussez et verrouillez le <b>tendeur de chaîne de distribution</b>.<br>- <b>Démontez le tendeur de chaîne de distribution</b>.<br>- <b><a href="/pieces/poulie-d-arbre-a-came-1067.html">Immobilisez la poulie d'arbre à cames</a></b> avec un outil approprié.<br>- Desserrez la <b><a href="/pieces/poulie-d-arbre-a-came-1067.html">fixation de la poulie d'arbre à cames</a></b>.<br>- Démontez l'<b><a href="/pieces/poulie-d-arbre-a-came-1067.html">outil de blocage de la poulie d'arbre à cames</a></b>.<br>- Desserrez la fixation de la <b>roue dentée de vilebrequin</b>.<br>- <b><a href="/pieces/chaine-de-distribution-1123.html">Démontez la chaîne de distribution</a></b> avec la <b>poulie d'arbre à cames</b> et la <b>roue dentée de vilebrequin</b>.<br>- Desserrez les fixations des <b>glissières de chaîne</b>.<br>- Démontez les <b>glissières de chaîne</b>.&nbsp;$pq_txt$),
    ('602', '1389', 'S4_REPOSE', '3c0c29efaf9332bbfacf46f623a3f01d', '15f6584f5d98188a9a052950a75c3cc8',
     'Remontage du kit chaîne de distribution : procédure complète',
     $pq_txt$<p>Le remontage d'un kit chaîne de distribution est une opération de précision qui conditionne la longévité du moteur. Sans calage exact des arbres à cames et du vilebrequin, un démarrage peut provoquer une collision entre soupapes et pistons. Respectez scrupuleusement les couples de serrage et n'utilisez jamais les anciens tendeurs.</p>
<ol>
<li><strong>Vérifier la conformité du kit neuf</strong> — Comparer la <b>chaîne de distribution</b>, les <b>glissières</b> et le <b>tendeur</b> neufs avec les pièces déposées. Toute différence de longueur ou de pas de chaîne est rédhibitoire. Contrôler le bon fonctionnement du pulvérisateur d'huile de lubrification de chaîne avant tout remontage.</li>
<li><strong>Remonter les glissières de chaîne</strong> — Mettre en place les <b>glissières de chaîne</b> neuves et serrer leurs fixations au couple prescrit par le constructeur. Les glissières en plastique guidant la chaîne côté tendu et côté détente ne sont jamais réutilisées.</li>
<li><strong>Poser la chaîne avec les pignons</strong> — Engager la <b>chaîne de distribution</b> simultanément sur la <b>poulie d'arbre à cames</b> et sur la <b>roue dentée de vilebrequin</b>, en respectant les repères de calage gravés sur chaque pignon. Ne pas serrer les fixations à ce stade.</li>
<li><strong>Remonter et débloquer le tendeur</strong> — Mettre en place le <b>tendeur de chaîne</b> neuf et serrer ses fixations au couple prescrit. Retirer ensuite la goupille ou la cale d'immobilisation du tendeur pour que la mise en tension de la chaîne s'effectué automatiquement.</li>
<li><strong>Serrer les fixations des pignons</strong> — Immobiliser la <b>poulie d'arbre à cames</b> à l'aide d'un outil de blocage adapté, puis serrer sa fixation centrale au couple constructeur. Procéder de même pour la <b>roue dentée de vilebrequin</b>. Retirer les outils de blocage.</li>
<li><strong>Remplacer le joint et remonter le carter</strong> — Nettoyer les surfaces de joint, appliquer un joint d'étanchéité neuf (joint papier ou pâte selon modèle) sur le carter de distribution. Remettre en place le <b>carter</b> et serrer ses fixations progressivement en croix au couple prescrit.</li>
<li><strong>Remonter les éléments périphériques</strong> — Reposer dans l'ordre : la <b>poulie de vilebrequin</b> (serrage au couple), la <b>pompe à eau</b> avec joint neuf, le <b>galet tendeur de courroie d'accessoires</b>, puis la <b>courroie d'accessoires</b>. Remonter le pare-boue et la roue.</li>
<li><strong>Remettre les niveaux et purger</strong> — Reposer le <b>filtre à huile</b> neuf et remplir avec l'huile moteur préconisée. Remplir et purger le <b>liquide de refroidissement</b>. Vérifier les niveaux avant tout démarrage.</li>
<li><strong>Rebrancher la batterie et contrôler le calage</strong> — Rebrancher la <b>batterie</b>. Faire tourner le moteur au démarreur quelques secondes sans démarrer pour amorcer la lubrification, puis démarrer et vérifier l'absence de bruit de ferraille ou de cliquetis. Un contrôle du calage à l'oscilloscope ou via l'outil constructeur confirme la synchronisation.</li>
<li><strong>Essai fonctionnel et contrôle final</strong> — Laisser le moteur monter en température, vérifier l'absence de fuite d'huile et de liquide de refroidissement autour du carter de distribution et de la pompe à eau. Contrôler les niveaux après refroidissement complet.</li>
</ol>$pq_txt$),
    ('conseil-1389-S5-1771439220160', '1389', 'S5', 'aefd796d4fc5313cf3e663b97ba106b0', 'a83a967d092a4850f5a21aab68fd3e0f',
     'Erreurs fréquentes avec le kit de chaîne de distribution',
     $pq_txt$<table>
<thead><tr><th>Erreur</th><th>Risque</th><th>Correctif</th></tr></thead>
<tbody>
<tr>
  <td>Croire que la chaîne de distribution est "à vie" et ignorer les symptômes précoces</td>
  <td>Sur les moteurs modernes à chaîne fragile (TSI, THP, N47), la chaîne s'allonge et les tendeurs s'usent ; le calage dérive silencieusement avant la casse</td>
  <td>Surveiller tout cliquetis métallique au démarrage à froid et tout code OBD P0016/P0017 ; consulter l'historique constructeur pour les modèles à chaîne fragile (ex. moteurs TSI Gen1)</td>
</tr>
<tr>
  <td>Ignorer un cliquetis métallique au démarrage à froid</td>
  <td>Le tendeur de chaîne déchargé laisse la chaîne battre et le calage dériver ; en quelques milliers de kilomètres, la chaîne saute et casse les soupapes</td>
  <td>Faire un diagnostic OBD immédiat à l'apparition du cliquetis ; vérifier la pression d'huile au ralenti à chaud (valeur cible constructeur à consulter)</td>
</tr>
<tr>
  <td>Remplacer uniquement la chaîne sans les patins, les glissières et le tendeur hydraulique</td>
  <td>Les patins usés et le tendeur fatigué ne peuvent pas maintenir la nouvelle chaîne en tension correcte ; l'usure prématurée survient en moins de 30 000 km</td>
  <td>Toujours remplacer le kit complet : chaîne + tendeur hydraulique + patins de guidage + glissières ; vérifier que le kit acheté inclut bien le tendeur</td>
</tr>
<tr>
  <td>Ne pas vérifier l'état des poulies d'arbres à cames (calage variable VVT/VANOS) avant repose</td>
  <td>Des poulies de calage variable usées maintiennent les codes P0016/P0017 après remplacement du kit et ne sont pas corrigées par la chaîne neuve</td>
  <td>Contrôler le jeu interne des poulies d'arbres à cames lors de l'intervention ; les remplacer si un jeu est perceptible à la main</td>
</tr>
<tr>
  <td>Ne pas respecter le calage exact au remontage (même d'un maillon)</td>
  <td>Un décalage d'un maillon suffit à provoquer des ratés, une perte de puissance ou une collision pistons-soupapes au démarrage sur les moteurs interférents</td>
  <td>Utiliser les outils de calage spécifiques au moteur ; tourner le moteur manuellement sur 2 tours complets avant le premier démarrage et vérifier l'alignement des repères</td>
</tr>
<tr>
  <td>Oublier de vérifier la pression d'huile et l'état du circuit de lubrification avant pose</td>
  <td>La chaîne est lubrifiée sous pression ; une pression d'huile insuffisante (pompe usée, filtre colmaté) usera le kit neuf aussi vite que l'ancien</td>
  <td>Mesurer la pression d'huile moteur à chaud avant de commander le kit ; changer le filtre à huile et l'huile moteur simultanément ; contrôler l'état du pulvérisateur de chaîne</td>
</tr>
<tr>
  <td>Sous-estimer la complexité de l'intervention et procéder sans outils de calage spécifiques</td>
  <td>Un montage sans piges de calage et sans clé dynamométrique provoque un calage approximatif et un couple de serrage incorrect sur les vis de pignons</td>
  <td>Se procurer le kit de piges de calage adapté au moteur (référence à trouver dans la revue technique) ; confier l'intervention à un professionnel si l'outillage n'est pas disponible</td>
</tr>
</tbody>
</table>$pq_txt$),
    ('conseil-1389-S6', '1389', 'S6', '01d76d8650b1f5e30adf722f3a518fd5', '88263f39efb8697bd34023b3500bf783',
     'Vérifications après remplacement — Kit de chaîne de distribution',
     $pq_txt$<p>Après la pose d'un kit de chaîne de distribution, plusieurs contrôles séquentiels sont indispensables avant de remettre le moteur en service. La chaîne de distribution synchronise vilebrequin et arbre à cames : un calage incorrect expose le moteur à une casse immédiate dès le premier démarrage.</p>
<ul>
<li><strong>Calage de la distribution vérifié au degré près :</strong> contrôler les repères d'alignement sur la poulie de vilebrequin et sur chaque pignon d'arbre à cames selon la procédure constructeur — toute déviation d'une dent provoque des codes P0016 ou P0017 et un risque de contact soupapes/pistons.</li>
<li><strong>Tension de chaîne conforme :</strong> s'assurer que le tendeur hydraulique ou mécanique est correctement positionné et que la chaîne ne présente ni mou excessif (jeu latéral supérieur à 15 mm) ni hypersollicitation. Actionner le moteur à la main sur quelques tours (clé sur vilebrequin) pour vérifier l'absence de résistance anormale.</li>
<li><strong>Patins et glissières inspectés :</strong> confirmer que les patins de guidage et les glissières latéraux sont correctement fixés et qu'aucun fragment de l'ancien patin ne subsiste dans le carter de distribution.</li>
<li><strong>Niveau d'huile moteur à l'optimum :</strong> le tendeur hydraulique fonctionne à la pression d'huile — vérifier le niveau entre les repères MIN et MAX, faire l'appoint si nécessaire avant le premier démarrage. Utiliser une huile conforme à la viscosité prescrite (ex. 5W-30 ou 5W-40 selon constructeur).</li>
<li><strong>Premier démarrage et écoute attentive :</strong> démarrer le moteur à froid et écouter pendant 30 secondes. Aucun cliquetis, aucun claquement métallique côté distribution ne doit se manifester. Un bruit bref au démarrage à froid peut indiquer un retard à la montée en pression de la chaîne : s'il persiste plus de 5 secondes, couper le moteur immédiatement.</li>
<li><strong>Absence de codes défaut OBD :</strong> brancher un outil de diagnostic après démarrage pour s'assurer qu'aucun code de calage (P0016, P0017, P000A, P000B) n'est mémorisé. Effacer les codes appris avant l'intervention.</li>
<li><strong>Pièces associées vérifiées simultanément :</strong> si la pompe à eau ou les joints de culasse ont été déposés dans le cadre de l'intervention, contrôler l'absence de fuite au niveau de ces composants après le retour à température nominale (~90 °C).</li>
</ul>$pq_txt$),
    ('conseil-1389-S7-1771439220207', '1389', 'S7', '46bd6b5669e9d258c4d7a9846f151c8d', 'b500151731bd76eb4b9a2d8a5ed1b453',
     'Pièces à contrôler et à remplacer avec les kit de chaîne de distribution :',
     $pq_txt$<div class="faq-section" itemscope itemtype="https://schema.org/FAQPage"><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Quel est le prix d'un kit de chaîne de distribution ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Le prix varie selon le véhicule et la marque. Utilisez notre sélecteur pour trouver le kit de chaîne de distribution compatible avec votre véhicule et comparer les tarifs des différents équipementiers.</p></div></div><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Comment savoir si mon kit de chaîne de distribution est à changer ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Les signes d'usure les plus courants sont détaillés dans la section diagnostic ci-dessus. En cas de doute, faites contrôler la pièce par un professionnel.</p></div></div><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Peut-on rouler avec un kit de chaîne de distribution défaillant ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Cela dépend de la gravité du dysfonctionnement et du rôle de la pièce dans la sécurité du véhicule. Consultez la section symptômes pour évaluer l'urgence du remplacement.</p></div></div></div><hr>- <b><a href="/pieces/chaine-de-distribution">chaîne de distribution</a></b><br>- <b><a href="/pieces/courroie-d-accessoire">courroie d'accessoire</a></b><br>- <b><a href="/pieces/filtre-a-huile">filtre à huile</a></b><br>- <b><a href="/pieces/pompe-a-eau">pompe à eau</a></b><br>- <b><a href="/pieces/pompe-a-injection">pompe à injection</a></b><br>- <b><a href="/pieces/poulie-d-arbre-a-came">poulie d'arbre à came</a></b><br>- <b><a href="/pieces/poulie-vilebrequin">poulie vilebrequin #LinkGamme_3213#</a></b>$pq_txt$),
    ('conseil-1389-S8-1771439220251', '1389', 'S8', '87c0298ede4946e073b92f64923af635', 'bc46cadde37a6b5b3127aa6975ecbad3',
     'Questions fréquentes sur les kit de chaîne de distribution :',
     $pq_txt$<details><summary>Kit de chaîne OE ou équivalent : que choisir ?</summary><p>Privilégier l'OE ou un équivalent OES de rang 1 (INA, Morse, Iwis). La chaîne de distribution est une pièce critique dont la durée de vie dépend directement de la qualité des maillons et des patins. Les kits économiques présentent souvent un jeu latéral de chaîne excessif dès la sortie de boîte, signant une usure prématurée.</p></details>
<details><summary>Comment savoir si ma chaîne de distribution est usée ?</summary><p>Cliquetis métallique au démarrage à froid qui disparaît avec la chauffe, claquement côté distribution, voyant moteur allumé avec codes P0016 ou P0017, perte de puissance progressive. Sur les moteurs TSI et N47, surveiller ces signes dès 80 000 km.</p></details>
<details><summary>Tous les combien changer le kit de chaîne de distribution ?</summary><p>Entre 150 000 et 250 000 km pour les moteurs normaux. Certains moteurs à chaîne fragile (1.4 TSI, N47, THP) nécessitent un remplacement entre 80 000 et 120 000 km. Vérifier les recommandations constructeur spécifiques à votre code moteur.</p></details>
<details><summary>Peut-on changer le kit de chaîne soi-même ?</summary><p>L'opération est très complexe (10 à 15 heures de main-d'œuvre). Elle nécessite des outils de calage spécifiques au moteur, une clé dynamométrique, et une maîtrise complète des procédures de remontage. Réservé aux mécaniciens expérimentés ayant la revue technique du véhicule.</p></details>
<details><summary>Quelle est la différence entre chaîne de distribution et courroie de distribution ?</summary><p>La courroie de distribution est en caoutchouc renforcé et doit être remplacée périodiquement (60 000 à 150 000 km selon le constructeur). La chaîne de distribution est en métal et a en théorie une durée de vie moteur, mais peut s'allonger et nécessiter un remplacement sur certains moteurs modernes à partir de 80 000 à 150 000 km.</p></details>
<details><summary>Quelle erreur éviter lors du remplacement du kit de chaîne ?</summary><p>Ne jamais réutiliser le tendeur hydraulique même s'il semble en bon état : le tendeur est la pièce qui produit les cliquetis et son remplacement est non négociable. Respecter scrupuleusement le calage des repères sur les pignons. Vérifier l'état des guides en plastique : un fragment oublié dans le carter peut bloquer la chaîne.</p></details>$pq_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM oo_kit_chaine_distribution_r3_retour) FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM oo_kit_chaine_distribution_r3_retour t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  IF v_apres = v_total THEN
    RAISE NOTICE 'mandat PQ kit_chaine_distribution_r3_retour : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat PQ kit_chaine_distribution_r3_retour : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM oo_kit_chaine_distribution_r3_retour);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM oo_kit_chaine_distribution_r3_retour t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat PQ kit_chaine_distribution_r3_retour : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM oo_kit_chaine_distribution_r3_retour t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat PQ kit_chaine_distribution_r3_retour : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM oo_kit_chaine_distribution_r3_retour)) THEN
    RAISE EXCEPTION 'mandat PQ kit_chaine_distribution_r3_retour : une autre colonne a changé';
  END IF;
END
$oo_kit_chaine_distribution_r3_retour$;
