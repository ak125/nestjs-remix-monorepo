-- =============================================================================
-- Retour de 20261227_seo_r3_joint_de_cache_culbuteurs_texte_corrige_mandat_ow.sql
-- =============================================================================
-- Remet les textes d'avant, mêmes gardes que l'aller. À lancer à la main seulement :
-- le moteur du dépôt est forward-only et ignore ce fichier.

DO $oo_joint_cache_culbuteurs_r3_retour$
DECLARE
  v_total  constant integer := 10;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1).
  CREATE TEMP TABLE oo_joint_cache_culbuteurs_r3_retour (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO oo_joint_cache_culbuteurs_r3_retour (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('274', '321', 'S1', '3c4eb6d4dcff52e756e1802df001d3f0', '17cc32773f752f773ef38daf4346f30a',
     'Rôle d''un joint de cache culbuteur :',
     $ow_txt$<b>Le rôle du&nbsp;joint de cache culbuteur #LinkGamme_432#</b> est de faire l'étanchéité entre le couvre-culasse et le haut de la <b>culasse</b> pour stoker l'huile dans le haut du moteur pour la lubrification <b>des arbres à cames</b> et <b>des soupapes</b>.&nbsp;La forme du <b>joint de cache culbuteu</b>r change selon la forme du couvre culasse.<br>Il existe plusieurs types de <b>joint de cache culbuteur</b> selon le matériau utilisé dans la construction&nbsp;:<br>- Joint caoutchouc&nbsp;: il est guidé par une empreinte sur le cache culbuteur.<br>- Joint élastomère&nbsp;: il est sous ronde ou carré, préformé à la forme du cache culbuteur et il est le plus utilisé dans les nouvelles motorisations.<br><br><a href="/reference-auto/joint-de-cache-culbuteurs">En savoir plus : joint de cache culbuteurs — définition et rôle mécanique</a>
<p class="text-sm mt-3">🚨 <a href="/diagnostic-auto/bruit-joint-de-cache-culbuteurs">Bruit Joint de cache culbuteurs : causes et diagnostic</a></p>$ow_txt$),
    ('275', '321', 'S2', '244f5cd246bf6afaa3160e588eaf3fed', 'ee575cea2046c03531de9d46b60a733f',
     'Symptômes et pannes d''un joint de cache culbuteur :',
     $ow_txt$Un <b>joint de cache culbuteur</b> n'a pas de période de remplacement mais il est à contrôler si vous constatez une fuite d'huile au niveau du cache culbuteur #LinkGamme_432#.<br>Un <b>joint de cache culbuteur défectueux </b>et qu'il n'est pas remplacé peut causer l'<b><a href="https://www.automecanik.com/pieces/arbre-a-came-566.html">usure de l'arbre à cames </a></b>et des soupapes à cause du manque de lubrification &nbsp;ce qui peut amener aussi à une révision complète du moteur.<br><br><a href="/diagnostic-auto/bruit-joint-de-cache-culbuteurs">Diagnostic complet : identifier une panne de joint de cache culbuteurs</a>$ow_txt$),
    ('conseil-321-S3-1771509136648', '321', 'S3', '8e55648b468649090f38895035702eff', 'e8eb879074ab594c9ec98e22507fc952',
     'Comment bien choisir — Joint de cache culbuteurs',
     $ow_txt$<p>Le joint de cache culbuteurs assure l'étanchéité entre le couvre-culasse et la culasse, retenant l'huile moteur sous pression et empêchant toute contamination extérieure. Un joint inadapté provoque des fuites progressives qui salissent le moteur, dégradent les bougies d'allumage par contact d'huile et génèrent des risques d'incendie au contact des parties chaudes de l'échappement. La conformité dimensionnelle exacte est impérative.</p>
<ul>
<li><strong>Référence constructeur ou OEM équivalente</strong> — Vérifier la référence du couvre-culasse (gravée ou sur étiquette) et la croiser avec le catalogue technique. Une référence générique ne garantit pas l'épaisseur exacte du cordon d'étanchéité ni le positionnement des œillets de bougie.</li>
<li><strong>Matériau du joint</strong> — Les joints en caoutchouc nitrile (NBR) conviennent aux moteurs atmosphériques standard. Pour les moteurs turbocompressés soumis à des températures supérieures à 150 °C en continu, privilégier le caoutchouc fluoré (FKM/Viton) qui résiste jusqu'à 200 °C sans durcir.</li>
<li><strong>Dimensions géométriques exactes</strong> — Longueur, largeur et profil du joint doivent correspondre à la gorge du couvre-culasse au millimètre près. Un joint trop fin ne comprime pas correctement ; un joint trop épais déforme le couvre-culasse à serrage.</li>
<li><strong>Présence des passe-fils de bougies</strong> — Sur de nombreux moteurs à 4 ou 6 cylindres en ligne, le joint intègre des manchons d'étanchéité autour des puits de bougies. Vérifier que le modèle commandé comporte ces manchons si votre moteur les nécessite (consulter la vue éclatée du moteur).</li>
<li><strong>Kit avec joint de vidange et vis</strong> — Certains fabricants (Elring, Payen) proposent le joint accompagné des vis de fixation du couvre-culasse. Préférer ces kits : les vis à serrage plastique ne doivent pas être réutilisées après démontage.</li>
<li><strong>Compatibilité avec la version moteur</strong> — Un même modèle de véhicule peut recevoir plusieurs variantes de culasse selon l'année de production ou la puissance. Toujours renseigner le code moteur (gravé sur le bloc moteur, ou inscrit sur une étiquette ou une plaque) pour lever toute ambiguïté.</li>
<li><strong>Marque, modèle, année et type carburant</strong> — Ces quatre données filtrent le catalogue et éliminent les références incompatibles. L'année de fabrication (et non l'année modèle) est déterminante pour les moteurs ayant subi une évolution en cours de série.</li>
</ul>$ow_txt$),
    ('276', '321', 'S4_DEPOSE', '3a641acc3f66e9fb385c98dc3b0b115a', '5fc2262578c5f6a7072b50f44ccbbd13',
     'Démontage d''un joint cache culbuteur',
     $ow_txt$<p class="text-sm mb-3">📖 Avant de démonter, consultez la <a href="/reference-auto/joint-de-cache-culbuteurs">fiche technique Joint de cache culbuteurs</a> pour connaître les spécifications.</p>
- Arrêtez le moteur et le laissé refroidir.<br>- Ouvrez le capot moteur.<br>- Démontez le cache moteur si équipé.<br>- Localisez le <b>couvre culasse</b> et ses fixations.<br>- Démontez les canalisations monté sur le couvre culasse.<br>- Desserrez les vis de fixation du couvre culasse.<br>- Démontez le couvre culasse.<br>- Retirez le <b>joint cache culbuteur #LinkGamme_432#</b> à l'aide d'un tournevis.$ow_txt$),
    ('277', '321', 'S4_REPOSE', '7a845b811caf7057d8644eaae750e446', '1738f239e5a5ebb88909f0b2a31a68ae',
     'Repose et remontage : joint de cache culbuteurs',
     $ow_txt$<p>La repose du joint de cache culbuteurs doit impérativement s'effectuer sur un couvre-culasse propre et des surfaces de contact parfaitement dégraissées. Un joint posé sur une surface encrassée d'huile ou de résidus de l'ancien joint ne tient pas — la fuite reprend sous quelques centaines de kilomètres.</p>
<ol>
<li>Vérifiez que le <b>joint de cache culbuteurs neuf</b> est identique à l'ancien : comparez le profil de la lèvre d'étanchéité, les encoches de centrage et, si présents, les joints toriques des puits de bougies. Certains kits incluent des joints séparés pour les puits — ne les omettez pas.</li>
<li>Nettoyez parfaitement la gorge du <b>couvre-culasse</b> à l'aide d'un chiffon microfibre et d'un dégraissant compatible élastomère. Retirez tous les résidus de l'ancien joint avec un grattoir plastique — un grattoir métallique risque de rayer les surfaces d'appui.</li>
<li>Nettoyez de même le <b>plan de joint de la culasse</b> pour éliminer toute trace d'huile brûlée. Utilisez de l'air comprimé pour chasser les débris dans les puits de bougies avant de poser les joints de puits.</li>
<li>Si le joint est en caoutchouc moulé, appliquez une <b>légère pellicule de graisse silicone</b> sur les deux faces du joint pour faciliter l'emboîtement dans la gorge sans le déformer. Sur les joints en liège, ne graissez pas.</li>
<li>Positionnez le <b>joint de cache culbuteurs</b> dans la gorge du couvre-culasse en engageant d'abord les picots de centrage, puis en appuyant uniformément sur tout le périmètre. Vérifiez que le joint est bien en butée dans les angles et ne déborde pas.</li>
<li>Posez le <b>couvre-culasse</b> sur la culasse sans le déplacer latéralement pour ne pas chasser le joint hors de sa gorge. Engagez les vis de fixation à la main.</li>
<li>Serrez les <b>vis de fixation du couvre-culasse</b> en partant du centre vers l'extérieur et en croix, en deux passes : une passe à 5 N·m, puis une seconde à 8-10 N·m (ou selon le couple constructeur). Ne dépassez jamais le couple maximal — les passages de vis se fendent facilement sur une culasse en aluminium.</li>
<li>Contrôlez l'état de l'<b>arbre à cames</b> et des linguets pendant que le couvre-culasse est encore ouvert si vous l'aviez déposé en présence d'un bruit de claquement : un claquement persistant après repose du joint indique un problème d'hydraulique de soupape, pas du joint.</li>
<li>Remontez le <b>cache moteur plastique</b> en engageant d'abord les clips arrière, puis les clips avant, et en appuyant fermement sur les points de verrouillage.</li>
<li>Démarrez le moteur et laissez-le atteindre la <b>température de fonctionnement</b>. Contrôlez visuellement le couvre-culasse à chaud : aucune trace de suintement ne doit apparaître dans les premiers kilomètres. Une légère odeur de brûlé peut se produire lors du premier démarrage si des résidus de nettoyant ont touché le collecteur — c'est normal et temporaire.</li>
</ol>
<p class="text-sm mt-3">✅ Après remontage, vérifiez les spécifications dans la <a href="/reference-auto/joint-de-cache-culbuteurs">fiche technique Joint de cache culbuteurs</a>.</p>$ow_txt$),
    ('conseil-321-S5-1771439218549', '321', 'S5', '03905b4deb73d84e8ae52ddfe1885db5', 'f6fd6e0809c394a98b21346a2c2745fa',
     'Erreurs fréquentes avec le joint de cache culbuteurs',
     $ow_txt$<table>
<thead><tr><th>Erreur</th><th>Risque</th><th>Correctif</th></tr></thead>
<tbody>
<tr>
  <td>Ne pas nettoyer les plans de joint sur le cache et la culasse avant montage</td>
  <td>Les résidus de l'ancien joint (huile brûlée, débris de caoutchouc) empêchent le contact étanche ; la fuite reprend sous quelques centaines de kilomètres</td>
  <td>Gratter la gorge avec un grattoir plastique, dégraisser les deux surfaces avec un produit compatible élastomère, souffler les puits de bougies à l'air comprimé</td>
</tr>
<tr>
  <td>Trop serrer les vis du couvre-culasse</td>
  <td>Le cache (souvent en aluminium ou plastique) se déforme ; le joint ne porte plus uniformément et crée de nouveaux points de fuite</td>
  <td>Respecter le couple de serrage constructeur (généralement 8 à 10 N·m) en deux passes, en croix depuis le centre vers l'extérieur</td>
</tr>
<tr>
  <td>Ne pas respecter l'ordre de serrage des vis</td>
  <td>Un serrage désordonné crée des contraintes inégales sur le joint et provoque des micro-déformations qui causent des fuites localisées</td>
  <td>Suivre la séquence en croix prescrite par le constructeur, toujours depuis le centre du couvre-culasse vers les bords</td>
</tr>
<tr>
  <td>Utiliser du silicone liquide à la place du joint d'origine en caoutchouc moulé</td>
  <td>Le silicone peut migrer dans le circuit d'huile et obstruer les gicleurs d'hydraulique de soupapes ou les passages de lubrification</td>
  <td>Utiliser exclusivement le joint de forme d'origine (caoutchouc nitrile ou FKM selon le moteur) ; le silicone RTV n'est admis que si le constructeur le prescrit explicitement</td>
</tr>
<tr>
  <td>Ignorer une fuite d'huile lente au niveau du cache culbuteurs</td>
  <td>L'huile qui s'écoule atteint le collecteur d'échappement chaud, provoquant fumée, odeur de brûlé et risque d'incendie sous capot</td>
  <td>Traiter la fuite dès les premiers signes de suintement ; contrôler visuellement le tour du couvre-culasse à chaque révision</td>
</tr>
<tr>
  <td>Ne pas remplacer les joints de puits de bougies (tubes de bougie) en même temps</td>
  <td>Ces manchons sont souvent intégrés au joint de cache ; les réutiliser provoque une infiltration d'huile dans les puits et des ratés d'allumage sur les bobines</td>
  <td>Vérifier si le kit inclut les joints de puits ; les remplacer systématiquement si l'huile a atteint les puits de bougies lors de la panne</td>
</tr>
<tr>
  <td>Commander un joint générique sans vérifier le matériau par rapport à la motorisation</td>
  <td>Un joint en NBR sur un moteur turbodiesel exposé à plus de 150 °C en continu durcit et fuit prématurément</td>
  <td>Pour les moteurs turbocompressés, choisir un joint en FKM/Viton ; vérifier le matériau dans les spécifications du fabricant (Elring, Victor Reinz, Corteco)</td>
</tr>
</tbody>
</table>$ow_txt$),
    ('conseil-321-S6', '321', 'S6', 'f8915de705066d4e8d63f864a40b95af', '7aa250034dd1901297a8a779bc256fc1',
     'Vérifications après remplacement — Joint de cache culbuteurs',
     $ow_txt$<p>Le joint de cache culbuteurs (ou joint de couvre-culasse) assure l'étanchéité entre le couvre-culasse et la culasse. Après son remplacement, les contrôles suivants permettent de confirmer que la fuite d'huile est définitivement stoppée et qu'aucun problème secondaire n'est apparu lors de l'intervention.</p>
<ul>
<li><strong>Vérification du couple de serrage des vis du couvre-culasse :</strong> les vis du couvre-culasse doivent être serrées en croix au couple constructeur, généralement entre 8 et 12 N·m. Un serrage excessif déforme le couvre-culasse (souvent en plastique ou aluminium léger) et crée de nouvelles fuites. Un serrage insuffisant laisse échapper l'huile.</li>
<li><strong>Contrôle du nettoiement des puits de bougies :</strong> si des traces d'huile étaient présentes dans les puits de bougies, vérifier que les puits sont propres et secs avant remise en route. De l'huile dans un puits de bougie peut provoquer des ratés d'allumage et endommager la bobine d'allumage.</li>
<li><strong>Inspection visuelle de toute la périphérie du joint :</strong> après serrage, passer le doigt tout autour de la jonction couvre-culasse / culasse pour détecter tout écartement ou toute déformation du joint. Une irrégularité visible indique un joint mal positionné ou une surface d'appui non nettoyée.</li>
<li><strong>Premier démarrage — contrôle des fuites immédiates :</strong> démarrer le moteur et maintenir au ralenti 5 minutes. Observer la zone du couvre-culasse sous toutes les faces accessibles. Aucune trace d'huile fraîche ni aucune fumée ne doit apparaître dans les premières minutes.</li>
<li><strong>Contrôle de l'odeur d'huile brûlée :</strong> après 10 minutes de fonctionnement, sentir côté collecteur d'échappement. Si l'odeur d'huile brûlée persiste, il reste de l'huile ancienne sur des surfaces chaudes — elle disparaîtra après quelques kilomètres. Si l'odeur est continue et s'intensifie, une fuite résiduelle est probable.</li>
<li><strong>Contrôle du niveau d'huile :</strong> vérifier le niveau d'huile moteur sur la jauge avant et après les 50 premiers kilomètres. Le niveau ne doit pas baisser. Une chute de niveau indique une fuite non traitée ou une autre origine de consommation d'huile.</li>
<li><strong>Contrôle après plus de 100 km :</strong> pour les joints ayant dépassé 100 000 km avant remplacement, vérifier de nouveau la jonction couvre-culasse après les 100 premiers kilomètres. Certains matériaux de joint nécessitent un léger retassage thermique avant d'être définitivement étanches.</li>
</ul>$ow_txt$),
    ('conseil-321-S_GARAGE-1775901516038', '321', 'S_GARAGE', '876bcc260eb92e7258928068cc116ee8', '0d8e9d9e5ae251e4fa2ffbb9ac47e8c3',
     'Quand confier le remplacement des joint de cache culbuteurs à un professionnel :',
     $ow_txt$<div class="garage-callout"><p><strong>Nous vous recommandons de confier cette intervention à un professionnel :</strong></p><br>- Plusieurs causes possibles de défaillance (4 identifiées) nécessitent un diagnostic professionnel<br><br><p>Un garagiste qualifié dispose de l'outillage et de l'expérience nécessaires pour effectuer cette opération en toute sécurité.</p></div>$ow_txt$),
    ('conseil-321-S7-1771439218601', '321', 'S7', '81d390f8e345f7c782496c578b1df982', '772e1eb9ac79e1ee0d8c1c412e5b3e4f',
     'Pièces à contrôler et à remplacer avec les joint de cache culbuteurs :',
     $ow_txt$<div class="faq-section" itemscope itemtype="https://schema.org/FAQPage"><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Quel est le prix d'un joint de cache culbuteurs ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Le prix varie selon le véhicule et la marque. Utilisez notre sélecteur pour trouver le joint de cache culbuteurs compatible avec votre véhicule et comparer les tarifs des différents équipementiers.</p></div></div><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Comment savoir si mon joint de cache culbuteurs est à changer ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Les signes d'usure les plus courants sont détaillés dans la section diagnostic ci-dessus. En cas de doute, faites contrôler la pièce par un professionnel.</p></div></div><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Peut-on rouler avec un joint de cache culbuteurs défaillant ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Cela dépend de la gravité du dysfonctionnement et du rôle de la pièce dans la sécurité du véhicule. Consultez la section symptômes pour évaluer l'urgence du remplacement.</p></div></div></div><hr>- <b><a href="/pieces/assurer l'etancheite">assurer l'étanchéité</a></b><br>- <b><a href="/pieces/empecher les fuites">empêcher les fuites</a></b><br>- <b><a href="/pieces/separer les fluides">séparer les fluides</a></b>$ow_txt$),
    ('conseil-321-S8-1771509136707', '321', 'S8', 'b54b356c32c328ae43acf9424d0bd315', 'ee99f010d995dbfcea3a7dd59e68022f',
     'Questions fréquentes sur les joint de cache culbuteurs :',
     $ow_txt$<details><summary><b>Comment choisir Joint de cache culbuteurs compatible avec mon véhicule</b></summary><p>Renseignez marque, modèle, type moteur et année, puis vérifiez la référence</p></details>
<details><summary><b>Quand remplacer Joint de cache culbuteurs ?</b></summary><p>En cas de traces d'huile sur le côté du moteur ou de dégradation mesurable,</p></details>
<details><summary><b>Puis-je monter Joint de cache culbuteurs sans vérification atelier ?</b></summary><p>Le montage peut exiger contrôles de couple, alignement et références.</p></details>$ow_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM oo_joint_cache_culbuteurs_r3_retour) FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM oo_joint_cache_culbuteurs_r3_retour t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  IF v_apres = v_total THEN
    RAISE NOTICE 'mandat OW joint_cache_culbuteurs_r3_retour : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat OW joint_cache_culbuteurs_r3_retour : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM oo_joint_cache_culbuteurs_r3_retour);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM oo_joint_cache_culbuteurs_r3_retour t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat OW joint_cache_culbuteurs_r3_retour : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM oo_joint_cache_culbuteurs_r3_retour t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat OW joint_cache_culbuteurs_r3_retour : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM oo_joint_cache_culbuteurs_r3_retour)) THEN
    RAISE EXCEPTION 'mandat OW joint_cache_culbuteurs_r3_retour : une autre colonne a changé';
  END IF;
END
$oo_joint_cache_culbuteurs_r3_retour$;
