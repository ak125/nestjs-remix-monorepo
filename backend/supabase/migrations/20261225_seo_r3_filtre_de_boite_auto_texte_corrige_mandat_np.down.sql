-- =============================================================================
-- Retour de 20261225_seo_r3_filtre_de_boite_auto_texte_corrige_mandat_np.sql
-- =============================================================================
-- Remet les textes d'avant, mêmes gardes que l'aller. À lancer à la main seulement :
-- le moteur du dépôt est forward-only et ignore ce fichier.

DO $np_g416_retour$
DECLARE
  v_total  constant integer := 9;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
  v_google text;
  v_autres jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1).
  CREATE TEMP TABLE np_g416_retour (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO np_g416_retour (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('conseil-416-S1', '416', 'S1', 'f4189e3fde55908808fe4dced6ade8c1', '94cf8e0d0ce6e2d13c5577ef757a77a3',
     'Rôle et fonctionnement : filtre de boîte auto',
     $np_txt$<p>Le filtre de boîte automatique a pour fonction de <strong>filtrer l'huile ATF</strong> (Automatic Transmission Fluid) qui circule dans le circuit hydraulique de la boîte de vitesses automatique. Cette huile est à la fois un lubrifiant, un fluide de transmission de puissance et un vecteur de commande hydraulique pour les solénoïdes et les embrayages multidisques.</p>
<p>Au fil du temps, l'huile ATF se charge en particules métalliques issues de l'usure des disques d'embrayage, des planétaires et des pignons. Le filtre <strong>retient</strong> ces particules en suspension avant qu'elles ne circulent vers les électrovannes de la boîte, dont les orifices sont de très faible dimension (quelques centièmes de millimètre). Un filtre colmaté réduit le débit d'huile vers ces composants et entraîne des dysfonctionnements de passage de vitesses.</p>
<p>Le filtre de boîte automatique est généralement situé à l'intérieur du carter inférieur de la boîte, immergé dans l'huile ATF. Il peut prendre la forme :</p>
<ul>
<li>D'un <strong>filtre à mailles métalliques</strong> (réutilisable après nettoyage sur certaines boîtes)</li>
<li>D'un <strong>filtre en papier ou en feutre</strong> (à usage unique, non nettoyable)</li>
<li>D'un <strong>filtre intégré au carter</strong> (inséparable, nécessite le remplacement du carter complet)</li>
</ul>
<p>La fonction de <strong>purification</strong> de l'huile assurée par le filtre protège directement les solénoïdes hydrauliques (électrovannes) et le corps de valve de la boîte, dont la réparation ou le remplacement représente un coût très élevé. Le remplacement du filtre se fait systématiquement lors de chaque vidange de la boîte automatique, entre 60 000 et 100 000 km selon le constructeur.</p>$np_txt$),
    ('conseil-416-S2', '416', 'S2', 'b6b6fab5e1c9898e17289122076bc20e', '43ec56a9d729a3f409c03c99d5adc5c1',
     'Symptômes d''usure : filtre de boîte auto',
     $np_txt$<p>Un filtre de boîte automatique colmaté ou une huile ATF dégradée génèrent des symptômes de passage de vitesses caractéristiques, qui s'aggravent progressivement si l'entretien n'est pas réalisé à temps. Ces signaux méritent une attention immédiate car la boîte automatique est un ensemble coûteux à réparer. Voici les symptômes à surveiller :</p>
<ul>
<li><strong>Passages de vitesses brutaux ou tardifs :</strong> la boîte passe les rapports avec un choc perceptible, ou attend trop longtemps avant de monter ou descendre un rapport. C'est le signe le plus fréquent d'une huile ATF dégradée ou d'un filtre colmaté réduisant la pression hydraulique vers les solénoïdes.</li>
<li><strong>Vibrations lors des changements de rapport :</strong> un à-coup mécanique se produit lors de chaque changement de vitesse. Les disques d'embrayage de la boîte ne s'engagent pas progressivement, ce qui indique un manque de pression hydraulique ou une huile chargée en particules.</li>
<li><strong>Boîte qui patine sous charge :</strong> à l'accélération en montée ou lors d'un dépassement, le moteur monte en régime sans que la vitesse du véhicule suive. La boîte "glisse", signe d'un embrayage multidisque qui ne parvient pas à transmettre la puissance moteur faute de pression hydraulique suffisante.</li>
<li><strong>Huile ATF brune ou avec odeur de brûlé :</strong> une huile ATF saine est rouge et transparente. Une couleur brune ou noire avec une odeur de brûlé indique une dégradation thermique avancée, souvent causée par des passages de vitesses répétés avec une pression insuffisante ayant surchauffé les disques.</li>
<li><strong>Voyant de température de boîte allumé :</strong> un filtre obstrué réduit le refroidissement de l'huile et provoque une surchauffe de la boîte. Ce voyant est un signal d'alarme qui exige un arrêt immédiat pour protéger la boîte de dommages irréversibles.</li>
</ul>$np_txt$),
    ('conseil-416-S3', '416', 'S3', '0197e8efc333a2e327158e86fb75cf36', '0139abf21d577cbd2359731b4cf9613c',
     'Comment bien choisir : filtre de boîte auto',
     $np_txt$<p>Le filtre de boîte automatique est une pièce strictement spécifique à chaque boîte et à chaque véhicule. Les boîtes automatiques sont conçues par des fabricants spécialisés (ZF, Aisin, Jatco, GM) et chaque référence de filtre est adaptée à un modèle précis de boîte. Voici les critères de sélection indispensables :</p>
<ul>
<li><strong>Marque et modèle du véhicule :</strong> premier critère obligatoire. La même motorisation peut être couplée à différentes boîtes automatiques selon les années ou les marchés, ce qui implique des filtres différents.</li>
<li><strong>Année de production et code boîte :</strong> le code de la boîte automatique (gravé sur le carter ou lisible dans la documentation technique) permet d'identifier avec certitude le filtre exact à commander. Un même modèle de véhicule peut avoir reçu plusieurs boîtes différentes au fil des millésimes.</li>
<li><strong>Type de filtre adapté à la boîte (mailles métalliques ou papier) :</strong> certaines boîtes anciennes utilisent un filtre à mailles nettoyable. Les boîtes modernes utilisent un filtre papier ou feutre à usage unique. Ne jamais monter un filtre nettoyable à la place d'un filtre papier si le constructeur spécifie un filtre jetable.</li>
<li><strong>Joint de carter :</strong> lors du remplacement du filtre, le joint du carter de boîte doit impérativement être remplacé simultanément. Ne pas commander de filtre sans le joint correspondant.</li>
<li><strong>Qualité OE ou OES (ZF, Valeo, Bosch) :</strong> la boîte automatique est extrêmement sensible à la qualité du filtrage. Un filtre de qualité inférieure avec une porosité non conforme peut laisser passer des particules qui endommagent les solénoïdes. Toujours choisir une marque équipementier reconnue.</li>
<li><strong>Compatibilité avec l'huile ATF spécifiée :</strong> vérifier que le filtre est compatible avec le grade d'huile ATF spécifié par le constructeur de la boîte (Dexron, Mercon, ZF Lifeguard, Esso ATF, etc.). Certains filtres sont conçus pour des huiles synthétiques spécifiques.</li>
<li><strong>Boîtes "sealed" sans filtre accessible :</strong> certaines boîtes automatiques modernes (dites "scellées à vie") n'ont pas de filtre accessible depuis l'extérieur. Vérifier ce point dans la documentation technique avant de commander.</li>
</ul><p class="mt-4 text-sm"><strong>Pour aller plus loin :</strong> consultez notre <a href="/blog-pieces-auto/guide-achat/filtre-de-boite-auto">guide d'achat filtre de boîte auto</a> — comparatif marques, critères de choix et prix.</p>$np_txt$),
    ('conseil-416-S4_DEPOSE', '416', 'S4_DEPOSE', 'b57895358fb11d6952cf839eb84e1498', '03a1d37f8befb8e193a82b1d379839e0',
     'Dépose et remplacement : filtre de boîte auto',
     $np_txt$<p>Le remplacement du filtre de boîte automatique est une opération d'entretien délicate qui exige de respecter scrupuleusement les procédures de vidange et de remplissage de l'huile ATF. Une erreur de niveau d'huile ou un mauvais joint de carter peut provoquer une panne grave de la boîte. Voici la procédure générale :</p>
<ol>
<li><strong>Vérifier la documentation technique :</strong> avant d'intervenir, s'assurer que la boîte automatique du véhicule dispose d'un filtre accessible et d'une procédure de vidange standard. Certaines boîtes "scellées à vie" nécessitent un outillage spécial et une procédure de remplissage assistée par calculateur.</li>
<li><strong>Préparer le matériel :</strong> bac de vidange de capacité suffisante (la boîte peut contenir 4 à 8 litres d'huile ATF selon le modèle), joint de carter neuf, filtre neuf, huile ATF du grade exact spécifié. Ne jamais utiliser une huile ATF différente de celle prescrite.</li>
<li><strong>Mettre le véhicule en température :</strong> effectuer un court trajet de 5 à 10 minutes pour chauffer l'huile ATF à 60-80°C, ce qui améliore l'écoulement lors de la vidange. Couper le moteur et sécuriser le véhicule sur chandelles.</li>
<li><strong>Placer le bac de vidange et retirer le bouchon de vidange :</strong> si un bouchon de vidange est présent sur le carter, le retirer. Sinon, dévisser progressivement les vis du carter en commençant par les coins pour faire basculer le carter et laisser l'huile s'écouler progressivement.</li>
<li><strong>Déposer le carter de boîte :</strong> retirer les vis de fixation du carter en alternant le dévissage pour éviter de déformer le carter. Nettoyer soigneusement les surfaces d'appui du carter et du plan de joint de la boîte.</li>
<li><strong>Retirer et remplacer le filtre :</strong> déclipser ou dévisser l'ancien filtre selon son mode de fixation. Installer le nouveau filtre dans le même sens, en s'assurant que la bague d'étanchéité (si présente) est correctement engagée sur le corps de valve.</li>
<li><strong>Poser le joint de carter neuf et revisser le carter :</strong> ne jamais réutiliser un joint de carter usagé. Serrer les vis de carter au couple spécifié (généralement 6 à 10 N.m selon les modèles) en croix.</li>
<li><strong>Remplir avec l'huile ATF spécifiée :</strong> la procédure de remplissage est critique. Sur la plupart des boîtes, le niveau se contrôle par un bouchon de niveau sur le côté du carter, avec le moteur en marche et la boîte à température. Respecter exactement la procédure constructeur.</li>
<li><strong>Vérifier l'étanchéité et le niveau après premier trajet :</strong> inspecter le carter pour tout suintement d'huile après le premier trajet de validation. Contrôler à nouveau le niveau d'huile selon la procédure constructeur.</li>
</ol>$np_txt$),
    ('conseil-416-S4_REPOSE', '416', 'S4_REPOSE', 'a17f8d195a48515a47c1d7364bcc83bb', '2f805d9f53eac2e7dfdf0759f78a8c50',
     'Repose du filtre de boîte automatique',
     $np_txt$<p>Après la dépose du filtre usagé et le nettoyage du carter, le remontage du filtre de boîte automatique exige une rigueur absolue sur les couples de serrage et la procédure de remplissage en huile ATF. Une erreur à ce stade peut provoquer une panne de boîte immédiate ou différée.</p>
<ol>
<li><strong>Inspecter et nettoyer soigneusement le fond du carter et les aimants :</strong> les aimants permanents fixés dans le fond du carter récupèrent les particules ferriques en suspension dans l'huile. Nettoyer les aimants avec un chiffon propre et les repositionner. Inspecter les dépôts au fond du carter : des copeaux métalliques importants signalent une usure grave de la boîte nécessitant un diagnostic approfondi.</li>
<li><strong>Installer le nouveau filtre dans le corps de valve en respectant le sens et l'engagement de la bague :</strong> le filtre doit s'engager correctement dans le corps de valve ou le conduit d'aspiration de la pompe. La bague d'étanchéité du filtre doit être correctement positionnée et ne pas être en appui sur un angle ou une arête. Un mauvais engagement du filtre crée une aspiration d'air dans la pompe.</li>
<li><strong>Poser un joint de carter strictement neuf :</strong> ne jamais réutiliser le joint de carter même s'il semble intact. Certains joints de boîte auto utilisent de la pâte à joint (silicone RTV) plutôt qu'un joint solide — respecter le type et la quantité préconisés par le constructeur.</li>
<li><strong>Remettre le carter en place et serrer les vis en croix au couple constructeur :</strong> serrer progressivement et en croix pour comprimer uniformément le joint. Le couple de serrage est généralement de 6 à 10 N.m selon le modèle — ne jamais utiliser une clé à choc sur les vis de carter de boîte.</li>
<li><strong>Revisser le bouchon de vidange s'il est séparé du carter :</strong> monter un joint cuivre neuf sur le bouchon de vidange et serrer au couple prescrit (généralement 30 à 40 N.m). Une rondelle cuivre réutilisée provoque un suintement d'huile difficile à stopper sans dépose du carter.</li>
<li><strong>Procéder au remplissage de l'huile ATF en respectant strictement la procédure constructeur :</strong> la procédure de remplissage d'une boîte automatique est spécifique à chaque modèle. Elle implique généralement : verser une quantité de base définie, démarrer le moteur, passer les rapports, puis ajuster le niveau avec le moteur chaud à la bonne température (entre 35°C et 45°C selon le constructeur) via le bouchon de niveau latéral.</li>
<li><strong>Ne jamais mélanger deux spécifications d'huile ATF différentes :</strong> chaque boîte automatique est conçue pour une huile ATF précise (Dexron VI, Shell ATF M-1375.4, Toyota T-IV, etc.). Un mélange même partiel peut provoquer la perte de friction des embrayages internes et rendre la boîte inutilisable.</li>
<li><strong>Vérifier l'étanchéité après le premier trajet :</strong> effectuer un trajet de 15 à 20 minutes incluant plusieurs passages de rapports et des arrêts. Garer le véhicule sur une surface propre et inspecter le dessous pour tout suintement d'huile ATF au niveau du carter. Contrôler à nouveau le niveau d'huile selon la procédure constructeur.</li>
<li><strong>Effacer les codes défaut éventuels avec un outil OBD :</strong> si des codes défaut liés à la boîte automatique (glissement, rapport manquant, température) s'étaient enregistrés avant l'intervention, les effacer après la repose. Confirmer l'absence de nouveaux codes après le trajet de validation.</li>
</ol>$np_txt$),
    ('conseil-416-S5', '416', 'S5', '578f2aecc08a3a00526d8e36faae4723', '1c215e3d5c34c3a769d230092baa7e53',
     'Erreurs courantes : filtre de boîte auto',
     $np_txt$<p>La vidange de boîte automatique avec remplacement de filtre est une opération où les erreurs sont fréquentes et souvent coûteuses. La boîte automatique ne tolère pas les approximations. Voici les pièges à éviter absolument :</p>
<ul>
<li><strong>Mélanger différentes huiles ATF :</strong> c'est l'erreur la plus grave et la plus fréquente. Chaque fabricant de boîte spécifie une huile ATF avec une formulation chimique précise. Mélanger du Dexron III avec du Mercon V, ou une huile ZF Lifeguard avec une huile générique, provoque une dégradation chimique de l'huile et des dommages aux joints toriques et aux disques d'embrayage. Toujours vidanger complètement avant de remplir avec la nouvelle huile.</li>
<li><strong>Ne pas remplacer le joint de carter lors du remplacement du filtre :</strong> un joint de carter usagé recomprimé avec un nouveau serrage ne garantit pas l'étanchéité. Une fuite d'huile ATF même minime peut vider la boîte en quelques centaines de kilomètres et provoquer une destruction complète de la boîte par manque de lubrification.</li>
<li><strong>Effectuer une vidange par gravité seule sans rinçage :</strong> la vidange par gravité ne récupère que 40 à 60 % de l'huile ATF contenue dans la boîte (une partie reste dans le convertisseur de couple et le circuit hydraulique). Sur les boîtes très encrassées, une simple vidange partielle laisse en place l'ancienne huile dégradée qui contaminera la nouvelle.</li>
<li><strong>Se tromper sur le niveau d'huile ATF :</strong> un niveau trop bas ou trop haut est également néfaste. Un niveau insuffisant provoque une cavitation de la pompe hydraulique et un patinage des embrayages. Un niveau trop haut provoque un moussage de l'huile, qui perd ses propriétés hydrauliques et cause des passages de vitesses irréguliers.</li>
<li><strong>Ignorer les boîtes "sealed" sans procédure de vidange standard :</strong> tenter de vidanger une boîte scellée sans outillage spécifique (pompe de remplissage et adaptateur) aboutit à un niveau d'huile incorrect après remplissage, souvent trop bas, avec risque de casse.</li>
</ul>$np_txt$),
    ('conseil-416-S6', '416', 'S6', '22fecfef4f2c8147d345a1491a2a3776', 'a0f0e49ebfc14b2fd0c995cfc076f120',
     'Vérifications après remplacement : filtre de boîte auto',
     $np_txt$<p>Après le remplacement du filtre de boîte automatique et la vidange/remplissage d'huile ATF, une série de contrôles est indispensable avant de rendre le véhicule opérationnel. Ces vérifications permettent de détecter une erreur de niveau, une fuite ou un dysfonctionnement résiduel :</p>
<ul>
<li><strong>Contrôle du niveau d'huile ATF à température de service :</strong> avec le moteur au ralenti, la boîte en position N ou P et l'huile à la bonne température (60 à 80°C selon le constructeur), vérifier le niveau par la vis de niveau sur le carter ou la jauge selon le système. La procédure exacte de contrôle est spécifique à chaque boîte.</li>
<li><strong>Inspection visuelle du carter pour fuite :</strong> après le premier démarrage, inspecter attentivement le tour du carter de boîte et le bouchon de vidange. Aucune trace d'huile ATF ne doit être visible. Une fuite, même minime, doit être corrigée immédiatement.</li>
<li><strong>Test des passages de vitesses sur route :</strong> effectuer un trajet d'essai en sollicitant la boîte sur tous les rapports, y compris les passages manuels si disponibles. Les changements de vitesse doivent être progressifs et sans choc. Des passages brutaux résiduels peuvent indiquer un niveau d'huile incorrect ou la présence d'air dans le circuit.</li>
<li><strong>Lecture OBD pour vérification des codes de boîte :</strong> certains calculateurs de boîte automatique mémorisent des codes défaut liés à des pressions hydrauliques hors plage. Effectuer une lecture OBD après le trajet d'essai pour s'assurer qu'aucun code de type P07XX ou P08XX n'est apparu.</li>
<li><strong>Vérification après 500 km :</strong> contrôler à nouveau le niveau d'huile ATF et inspecter le carter après 500 km d'utilisation normale pour confirmer l'absence de fuite et la stabilité du niveau.</li>
</ul>$np_txt$),
    ('conseil-416-S7', '416', 'S7', '6886de3b03877e1180949dd286e69b76', '10109ea2069c705da423c2cab0bdfe1d',
     'Pièces associées : filtre de boîte automatique',
     $np_txt$<p>Le filtre de boîte automatique s'intègre dans un ensemble d'entretien complet de la boîte. Ces composants doivent être vérifiés ou remplacés simultanément :</p>
<ul>
<li><strong><a href="/pieces/boite-automatique">Boîte automatique</a></strong> — un filtre colmaté est souvent le symptôme d'une usure interne avancée de la boîte. Si les dépôts au fond du carter sont importants (lamelles d'embrayage, copeaux), un remplacement de filtre seul ne résoudra pas le problème — faire diagnostiquer la boîte par un spécialiste.</li>
<li><strong><a href="/pieces/huile-bva">Huile ATF (huile de boîte automatique)</a></strong> — le filtre et l'huile ATF se remplacent ensemble systématiquement lors d'une vidange de boîte. Utiliser exclusivement la spécification d'huile ATF préconisée par le constructeur (ne jamais mélanger des spécifications différentes).</li>
<li><strong>Joint de carter de boîte automatique</strong> — le joint de carter doit être remplacé à chaque dépose du carter. Un joint de carter réutilisé provoque systématiquement un suintement d'huile. Prévoir le joint dans la commande de pièces avant l'intervention.</li>
<li><strong>Radiateur d'huile de boîte automatique</strong> — refroidit l'huile ATF lors des trajets intensifs (remorquage, circulation urbaine). Un radiateur colmaté provoque une surchauffe de la boîte identique à celle causée par un filtre encrassé. Contrôler le circuit de refroidissement de boîte lors de la vidange.</li>
</ul>$np_txt$),
    ('conseil-416-S8', '416', 'S8', '9633129697024122d4cc7e9d0eeef114', '9afde0419c8a167c1fffaed33c05224e',
     'Questions fréquentes : filtre de boîte auto',
     $np_txt$<h3>Tous les combien faut-il changer le filtre de boîte automatique ?</h3>
<p>L'intervalle de remplacement varie entre 60 000 et 100 000 km selon le constructeur de la boîte. Certains constructeurs ne préconisent pas de vidange (boîtes dites "sealed à vie"), mais la pratique démontre qu'une vidange à 80 000-100 000 km prolonge significativement la durée de vie de la boîte. Le filtre se remplace systématiquement lors de chaque vidange d'huile ATF, jamais seul.</p>
<h3>Peut-on changer le filtre de boîte auto soi-même ?</h3>
<p>L'opération est déconseillée aux débutants en mécanique. La difficulté principale réside dans la procédure de remplissage de l'huile ATF, qui doit se faire avec le moteur en marche et l'huile à température. Un niveau incorrect peut provoquer des dommages graves à la boîte. De plus, certaines boîtes nécessitent un outil de diagnostic pour réinitialiser les paramètres d'adaptation après vidange. Pour les boîtes récentes, l'intervention en atelier spécialisé est fortement recommandée.</p>
<h3>Quelle huile ATF utiliser lors du remplacement du filtre ?</h3>
<p>Utiliser exclusivement l'huile ATF spécifiée par le constructeur de la boîte (ZF Lifeguard, Aisin ATF, Dexron VI, Mercon LV, etc.). Cette information figure dans le carnet d'entretien du véhicule ou sur l'étiquette apposée sur la boîte. Ne jamais utiliser une huile ATF "universelle" ou un grade différent de celui prescrit — les formulations chimiques sont incompatibles et peuvent dégrader les joints et les disques d'embrayage en quelques milliers de kilomètres.</p>
<h3>Quelles erreurs éviter absolument lors de cette opération ?</h3>
<p>Ne jamais mélanger deux marques ou deux grades d'huile ATF différents dans la boîte. Ne jamais oublier de remplacer le joint de carter en même temps que le filtre. Ne pas se fier uniquement à la vidange par gravité sur les boîtes à convertisseur de couple — une partie de l'ancienne huile reste piégée dans le convertisseur. Respecter scrupuleusement le couple de serrage des vis de carter pour ne pas déformer le carter ni créer de fuite.</p>$np_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM np_g416_retour) FOR UPDATE;
  PERFORM 1 FROM public.__seo_r3_keyword_plan WHERE skp_id = 159 FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM np_g416_retour t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  SELECT md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) INTO v_google
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 159 AND p.skp_pg_id = 416;

  IF v_apres = v_total AND v_google IS NOT DISTINCT FROM '33ffc60efee4beb452fbfecc846a9f36' THEN
    RAISE NOTICE 'mandat NP g416_retour : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total OR v_google IS DISTINCT FROM 'db3ab1f0129e14d2cc7edb161aaaabc7' THEN
    RAISE EXCEPTION 'mandat NP g416_retour : % ligne(s) sur % au texte attendu, textes Google % ; rien n''est écrit', v_avant, v_total, CASE WHEN v_google IS NOT DISTINCT FROM 'db3ab1f0129e14d2cc7edb161aaaabc7' THEN 'attendus' ELSE 'différents' END;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM np_g416_retour);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM np_g416_retour t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat NP g416_retour : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM np_g416_retour t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat NP g416_retour : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM np_g416_retour)) THEN
    RAISE EXCEPTION 'mandat NP g416_retour : une autre colonne a changé';
  END IF;

  -- Titre et description Google : deux clés de skp_seo_brief, le reste identique.
  SELECT to_jsonb(p) #- '{skp_seo_brief,meta_title}' #- '{skp_seo_brief,meta_description}' INTO v_autres
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 159;
  UPDATE public.__seo_r3_keyword_plan p
     SET skp_seo_brief = p.skp_seo_brief || jsonb_build_object(
           'meta_title', 'Filtre boîte auto : quand changer ? Signes et vidange'::text,
           'meta_description', 'Passages de vitesses brutaux ou huile ATF brune ? Quand changer le filtre de boîte automatique, comment choisir OE ou adaptable par véhicule.'::text)
   WHERE p.skp_id = 159 AND p.skp_pg_id = 416
     AND md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) = 'db3ab1f0129e14d2cc7edb161aaaabc7';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 OR v_autres IS DISTINCT FROM (
       SELECT to_jsonb(p) #- '{skp_seo_brief,meta_title}' #- '{skp_seo_brief,meta_description}'
         FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 159) THEN
    RAISE EXCEPTION 'mandat NP g416_retour : textes Google, % ligne(s) écrite(s) ou autre valeur changée', v_rows;
  END IF;
END
$np_g416_retour$;
