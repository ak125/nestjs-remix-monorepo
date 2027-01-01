-- =============================================================================
-- Retour de 20261227_seo_r3_cable_de_frein_a_main_texte_corrige_mandat_ok.sql
-- =============================================================================
-- Remet les textes d'avant, mêmes gardes que l'aller. À lancer à la main seulement :
-- le moteur du dépôt est forward-only et ignore ce fichier.

DO $ok_r3_cable_de_frein_a_main_retour$
DECLARE
  v_total  constant integer := 11;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
  v_google text;
  v_autres jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1).
  CREATE TEMP TABLE ok_r3_cable_de_frein_a_main_retour (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO ok_r3_cable_de_frein_a_main_retour (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('125', '124', 'S1', '13653a84f0803c10f548e0714bf663bc', 'e4ce8bdebf8ac1591cd668605862c091',
     'Avant de commencer',
     $ok_txt$Le rôle du <b>câble de frein à main</b> est d'activer ou désactiver le frein de stationnement pour immobiliser le véhicule lorsqu'elle est en stationnement. Il bloque une ou plusieurs roues sur un même essieu.<br>Le système du <b>frein de stationnement</b> (frein à main) à commande mécanique a la fonction d'agir sur les mécanismes de frein des roues arrière. Il comprend le levier de commande, les câbles de commande, la tringle de commande, le palonnier de frein, les leviers de commande des segments de frein, et aussi le mécanisme de réglage automatique de l'écartement entre le <b><a href="/pieces/tambour-de-frein-123.html">tambour de frein gauche et droite</a></b> et le <b><a href="/pieces/machoires-de-frein-70.html">jeu de mâchoires de frein</a></b>.<br>Le frein à main utilise les pièces habituellement utilisées pour le freinage, <b><a href="/pieces/disque-de-frein-82.html">disques de frein de la voiture</a></b> ou <b><a href="/pieces/tambour-de-frein-123.html">tambour de frein de la voiture</a></b>. C'est un simple câble qui permet d'actionner le dispositif situé dans les roues arrière. La commande est généralement activée par une poignée située entre les sièges avant. Il existe aujourd'hui de nouvelles générations de frein à main à commande au pied ou automatiques.<br>Quelque doit le type de freinage utilisé à <b><a href="/pieces/disque-de-frein-82.html">frein à disque</a></b> ou <b><a href="/pieces/tambour-de-frein-123.html">frein à tambour</a></b>, un dispositif automatique est monté sur les roues arrière pour permettre de maintenir une course constante du levier ou de la pédale de frein de stationnement quelque soit l'usure du <b>câble de frein à main</b>.<br><br><a href="/reference-auto/cable-de-frein-a-main">En savoir plus : câble de frein à main — définition et rôle mécanique</a>
<p class="text-sm mt-3">🚨 <a href="/diagnostic-auto/bruit-cable-de-frein-a-main">Bruit Câble de frein à main : causes et diagnostic</a></p>$ok_txt$),
    ('127', '124', 'S2', '86998c405e2e0e3f1de6153051c6426e', '65fc19f49d8c9d794dd8358c6645ecc0',
     'Symptômes d''un câble de frein à main défaillant',
     $ok_txt$<p>Le câble de frein à main s'use progressivement sous l'effet de la corrosion, de la fatigue des torons métalliques et du grippage dans la gaine. Les premiers signes apparaissent souvent au moment du stationnement sur une pente ou lors d'un serrage ferme du levier.</p>
<table>
<thead><tr><th>Symptôme</th><th>Cause probable</th><th>Action recommandée</th></tr></thead>
<tbody>
<tr><td>Frein à main qui ne tient plus en côte</td><td>Câble étiré, effiloché ou grippé dans sa gaine — transmission de force insuffisante</td><td>Tenter d'abord un réglage de tension. Si la butée de réglage est atteinte sans amélioration, le câble est à remplacer</td></tr>
<tr><td>Course du levier excessive (plus de 7 clics avant blocage)</td><td>Câble allongé par fatigue ou insuffisamment tendu après montage</td><td>Ajuster la tension au compensateur. Si déjà en butée, remplacer le câble. Vérifier aussi l'état des mâchoires</td></tr>
<tr><td>Véhicule qui se déplace frein à main serré</td><td>Câble cassé d'un côté ou déconnecté — une seule roue freine ou aucune</td><td>Inspection immédiate des deux câbles sous le véhicule. Remplacer la paire pour assurer un freinage équilibré</td></tr>
<tr><td>Câble visible effiloché, corrodé ou rouillé</td><td>Usure des torons métalliques par humidité et abrasion — rupture imminente</td><td>Remplacer immédiatement avant rupture complète. Inspecter la gaine pour détecter une entrée d'eau</td></tr>
<tr><td>Bruit de frottement métallique à l'arrière en roulant frein desserré</td><td>Câble grippé dans la gaine — freinage résiduel permanent sur une ou deux roues</td><td>Vérifier la chaleur des tambours ou disques arrière après roulage. Une roue chaude frein desserré = câble grippé</td></tr>
<tr><td>Levier de frein à main mou ou sans résistance</td><td>Câble cassé — aucune tension transmise au mécanisme de frein</td><td>Ne pas rouler avant réparation. Stationner uniquement en vitesse engagée sur une surface plane</td></tr>
</tbody>
</table>$ok_txt$),
    ('c3e080aa-cb99-4e41-97a2-cae9ba59ef89', '124', 'S3', '96ed1191c4bcd36f42f286d1c10c3a3d', 'b4ff2bc1934fa69367de2bd156395e94',
     'Vérifier la compatibilité du câble de frein à main',
     $ok_txt$<div class="conseil-section">
<p>Avant de commander, vérifiez ces caractéristiques :</p>
<ul>
<li><strong>Côté concerné :</strong> câble gauche, droit ou central (câble principal reliant le levier aux deux câbles secondaires)</li>
<li><strong>Longueur totale :</strong> varie selon l'empattement du véhicule et le type de frein arrière (tambour ou disque)</li>
<li><strong>Type d'embout :</strong> embout à clipser, à visser ou à crochet selon le mécanisme de rattrapage</li>
<li><strong>Frein de parking intégré à l'étrier :</strong> sur les véhicules avec freins arrière à disque, le câble actionne un mécanisme dans l'étrier (pas un tambour)</li>
</ul>
<p><strong>Méthode :</strong> comparer la longueur et les embouts avec l'ancien câble, ou utiliser le sélecteur véhicule pour la référence exacte.</p>
<p>➡️ <a href="/pieces/cable-de-frein-a-main-124.html"><strong>Trouver les câbles compatibles avec votre véhicule</strong></a></p>
</div>$ok_txt$),
    ('128', '124', 'S4_DEPOSE', '79630083ad46a5c81f309d50f50834f2', '6293f9bc2c403a7eb86d45a8fb906222',
     'Démontage d''un câble de frein à main :',
     $ok_txt$<p class="text-sm mb-3">📖 Avant de démonter, consultez la <a href="/reference-auto/cable-de-frein-a-main">fiche technique Câble de frein à main</a> pour connaître les spécifications.</p>
- Dans l'habitacle&nbsp;: démontez le cache du levier de frein à main, Desserrez l'écrou de fixation du <b>câble de frein à main</b> et le retirez du support.<br>- Levez et calez le véhicule.<br>- Démontez la roue arrière.<br>- Démontez l'<b><a href="/pieces/etrier-de-frein-78.html">étrier de frein gauche ou droit</a></b>&nbsp;ou les <b><a href="/pieces/machoires-de-frein-70.html">mâchoires de frein gauche ou droite</a></b>&nbsp;suivant l'équipement de votre véhicule.<br>- Retirez le <b>câble de frein à main</b> de l'<b><a href="/pieces/etrier-de-frein-78.html">étrier de frein arrière</a></b> ou des <b><a href="/pieces/machoires-de-frein-70.html">mâchoires de frein arrière</a></b>.<br>- Démontez toutes les fixations du <b>câble de frein à main</b> en dessous du véhicule.<br>- Retirez le <b>câble de frein à main</b>.$ok_txt$),
    ('129', '124', 'S4_REPOSE', 'b2dea44b42fffd23a9c34af146ea37ec', 'a89109ca15b0f6837d1d7073dd57d27a',
     'Repose et remontage : câble de frein à main',
     $ok_txt$<h3>Remontage du câble de frein à main — procédure complète</h3>
<p>Avant toute repose, vérifiez que le câble neuf présente les mêmes dimensions (longueur, embouts, type de gaine) que le câble déposé. Un câble de longueur incorrecte ne peut pas se régler correctement.</p>
<ol>
<li><b>Contrôle des pièces associées</b> — Profitez de l'accès pour inspecter l'état des <b><a href="/pieces/machoires-de-frein-70.html">mâchoires de frein</a></b> : une épaisseur de garniture inférieure à 2 mm impose leur remplacement avant le remontage du câble. Vérifiez également l'état du <b><a href="/pieces/tambour-de-frein-123.html">tambour de frein</a></b> (absence de rayures profondes) et de l'<b><a href="/pieces/etrier-de-frein-78.html">étrier de frein arrière</a></b> (piston non grippé).</li>
<li><b>Lubrification des points de passage</b> — Appliquez une légère couche de graisse silicone (non grasse sur les garnitures) sur chaque guide de câble et chaque œillet de passage sous le plancher. Ne jamais graisser la gaine plastique — le câble intérieur doit coulisser librement sans lubrifiant sur les garnitures.</li>
<li><b>Passage du câble sous le véhicule</b> — Engagez le câble dans ses guides plastiques et ses colliers de maintien de l'arrière vers l'avant, en vous assurant que chaque clip s'enclenche avec un clic franc. Un câble mal guidé frotte contre l'échappement ou le plancher et s'use en quelques semaines.</li>
<li><b>Connexion côté roue</b> — Clipser l'embout du câble dans la came de rattrapage du mécanisme de frein (tambour) ou dans le levier de l'étrier (disque avec frein à main mécanique). L'embout doit être parfaitement logé dans son logement ; forcer provoque une déformation de la came.</li>
<li><b>Remontage des mâchoires</b> — Si les mâchoires ont été déposées, les remonter en respectant l'orientation primaire/secondaire (la mâchoire primaire, plus courte, est côté avant du tambour). Accrocher les ressorts de rappel en s'aidant d'un tournevis à ressort de frein pour éviter toute déformation.</li>
<li><b>Remontage du tambour</b> — Remettre le tambour en place. S'il bloque, vérifier que le réglage du mécanisme de rattrapage est au minimum (mâchoires rapprochées). Serrer les vis de retenue du tambour au couple (environ 8 Nm selon véhicule).</li>
<li><b>Connexion côté habitacle</b> — Passer le câble dans son passage étanche sous le plancher, engager l'extrémité dans la chape du levier de frein à main et serrer l'écrou de tension à la main dans un premier temps.</li>
<li><b>Réglage de la tension</b> — Serrer l'écrou de réglage progressivement. Le frein à main doit bloquer la roue en tirant le levier entre <b>3 et 5 clics</b>. Plus de 7 clics indique un câble trop détendu ou des mâchoires trop usées. Moins de 2 clics indique un câble surtensionné, risque de freinage résiduel.</li>
<li><b>Test de fonctionnement final</b> — Reposer la roue, descendre le véhicule, serrer les écrous de roue au couple constructeur. Tirer le levier à fond, vérifier que la roue est bloquée. Relâcher, vérifier que la roue tourne librement sans frottement résiduel. Effectuer un essai routier avec test d'arrêt en côte.</li>
</ol>
<p class="text-sm mt-3">✅ Après remontage, vérifiez les spécifications dans la <a href="/reference-auto/cable-de-frein-a-main">fiche technique Câble de frein à main</a>.</p>$ok_txt$),
    ('9eb3ac73-c205-4ea5-8bd6-74bdb5e9c2ca', '124', 'S5', 'b83d31fe78887f2b5544fe448b63f918', 'e8d8d352e096b9abe52bbb647dbfed72',
     'Erreurs fréquentes lors du remplacement du câble de frein à main',
     $ok_txt$<div class="conseil-section">
<ol>
<li><strong>Confondre câble gauche et câble droit</strong> — Sur la plupart des véhicules, le câble de frein à main comprend deux câbles secondaires (un par roue) différents en longueur et en courbure selon le côté. Repérer le côté avant démontage (marquage gauche/droit ou photo de référence) et commander la bonne référence constructeur.</li>
<li><strong>Ne pas détendre le câble avant dépose</strong> — Desserrer à fond l'écrou de réglage du levier ou du compensateur avant de déconnecter quoi que ce soit. Un câble sous tension libéré brusquement peut endommager la came de rattrapage du mécanisme de tambour ou tordre le levier. Déposer d'abord le cache du levier, puis détendre.</li>
<li><strong>Forcer le câble dans les guides de passage</strong> — Un câble trop tendu dans son guide se déformera, craquera la gaine plastique et grippera après quelques semaines. Lubrifier chaque point de passage à la graisse silicone et guider le câble sans forcer, en spiralant légèrement si nécessaire.</li>
<li><strong>Oublier de régler la tension après montage</strong> — Un câble non réglé peut être trop lâche (frein à main inefficace en côte, levier à plus de 7 clics) ou trop tendu (freinage résiduel permanent, surchauffe des tambours, usure prématurée des garnitures). La tension cible est un blocage de roue entre 3 et 5 clics.</li>
<li><strong>Réutiliser des clips de maintien de câble cassés</strong> — Si les clips plastiques retenant le câble sous le plancher sont fissurés ou manquants, le câble vibrera contre la caisse ou frôlera l'échappement, s'usant en quelques mois. Remplacer tous les clips de maintien endommagés lors de chaque intervention.</li>
<li><strong>Ne pas contrôler le mécanisme de rattrapage dans le tambour</strong> — Un rattrapage automatique grippé ou corrodé annule l'efficacité du câble neuf. Avant remontage, actionner le mécanisme à la main et vérifier qu'il se déplace sans accroc ; le nettoyer à l'aérosol dégrippant si nécessaire.</li>
<li><strong>Ne pas tester le frein à main sur pente réelle</strong> — Un réglage sur terrain plat ne garantit pas l'efficacité sur une côte à 15-20 %. Effectuer systématiquement un test en côte après montage, moteur coupé, et vérifier que le véhicule ne bouge pas.</li>
<li><strong>Ignorer l'état du câble opposé</strong> — Les deux câbles travaillent dans les mêmes conditions thermiques et mécaniques. Si l'un est usé ou effiloché, l'autre est souvent proche de la rupture. Inspecter les deux câbles et remplacer par paire lorsque l'un est défaillant.</li>
<li><strong>Ne pas respecter le couple de serrage de l'écrou de réglage</strong> — Un écrou insuffisamment serré se desserre par vibrations et fait perdre le réglage. Un écrou sur-serré plastifie le filetage et rend le prochain réglage difficile. Serrer au couple constructeur (généralement 8-12 Nm) avec frein-filet si nécessaire.</li>
</ol>
</div>
<p class="text-sm mt-3">📖 <a href="/reference-auto/cable-de-frein-a-main">Fiche technique Câble de frein à main</a> — spécifications de réglage constructeur.</p>$ok_txt$),
    ('conseil-124-S_GARAGE-1775229926415', '124', 'S_GARAGE', 'f68fbc3d61049a1bf1b33949d0973588', '38d5f6368aa810a455f71dc3c58b7616',
     'Quand confier le remplacement des câble de frein à main à un professionnel :',
     $ok_txt$<div class="garage-callout"><p><strong>Nous vous recommandons de confier cette intervention à un professionnel :</strong></p><br>- Plusieurs causes possibles de défaillance (3 identifiées) nécessitent un diagnostic professionnel<br><br><p>Un garagiste qualifié dispose de l'outillage et de l'expérience nécessaires pour effectuer cette opération en toute sécurité.</p></div>$ok_txt$),
    ('a4c520af-c131-43c7-b0ad-49a9b6aeff48', '124', 'S6', 'b621386c740bef3bfc173dc2c7794c4a', '75465043c543a4bb40db6845e13fbaa5',
     'Vérification finale et essai routier',
     $ok_txt$<div class="conseil-section">
<h4>Contrôles statiques</h4>
<ul>
<li>Vérifier la course du levier de frein à main : blocage des roues arrière en 3 à 5 clics</li>
<li>Contrôler que le câble ne frotte contre aucun élément mobile (échappement, cardan, bras de suspension)</li>
<li>Vérifier le bon encliquetage des embouts aux deux extrémités (levier et mécanisme de frein)</li>
<li>Avec le frein desserré, vérifier que les roues arrière tournent librement (aucun freinage résiduel)</li>
</ul>
<h4>Essai routier</h4>
<ul>
<li>Rouler à 30 km/h et tirer légèrement le frein à main : le véhicule doit ralentir progressivement et droit</li>
<li>Stationner sur une pente montante puis descendante : le véhicule doit rester parfaitement immobile</li>
<li>Contrôler après 50 km que les réglages n'ont pas bougé (câble neuf qui s'allonge légèrement)</li>
</ul>
<div class="warning-box"><strong>⚠️ Arrêter immédiatement si :</strong> le frein à main ne bloque pas les roues, freinage résiduel permanent (roue chaude frein desserré), bruit de frottement métallique, câble qui se détend d'un coup.</div>
</div>
<p class="text-sm mt-3">🚨 <a href="/diagnostic-auto/bruit-cable-de-frein-a-main">Bruit Câble de frein à main : causes et diagnostic</a></p>$ok_txt$),
    ('130', '124', 'S7', '20d1591088105c73f13668b1968beedb', '422f5fdede2954b21377da79e4024ee4',
     'Pièces à contrôler et à remplacer avec le câble de frein à main',
     $ok_txt$<div class="faq-section" itemscope itemtype="https://schema.org/FAQPage"><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Quel est le prix d'un câble de frein à main ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Le prix varie selon le véhicule et la marque. Utilisez notre sélecteur pour trouver le câble de frein à main compatible avec votre véhicule et comparer les tarifs des différents équipementiers.</p></div></div><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Comment savoir si mon câble de frein à main est à changer ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Les signes d'usure les plus courants sont détaillés dans la section diagnostic ci-dessus. En cas de doute, faites contrôler la pièce par un professionnel.</p></div></div><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Peut-on rouler avec un câble de frein à main défaillant ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Cela dépend de la gravité du dysfonctionnement et du rôle de la pièce dans la sécurité du véhicule. Consultez la section symptômes pour évaluer l'urgence du remplacement.</p></div></div></div><hr>- <b><a href="/pieces/etrier-de-frein-78.html">Étrier de frein</a></b>.<br>- <b><a href="/pieces/kit-de-freins-arriere-3859.html">Kit de freins arrière</a></b>.
<p class="text-sm mt-3"><a href="/reference-auto/cable-de-frein-a-main">Fiche technique : câble de frein à main</a></p>$ok_txt$),
    ('5e0e2050-589c-4e4e-ada5-df2ad3acfbb1', '124', 'S8', '74fbb001a54b37bfa570c98e6f235bbe', 'dd877151907961131ace6a50b456ca63',
     'Questions fréquentes sur le câble de frein à main',
     $ok_txt$<div class="conseil-section">
<details><summary><strong>Mon frein à main ne tient plus en côte, est-ce le câble ?</strong></summary>
<p>Pas nécessairement. Vérifier d'abord le réglage (tension du câble). Si le réglage est en butée et que le frein ne tient toujours pas, le câble est probablement étiré ou grippé dans sa gaine. Les garnitures de frein usées peuvent aussi être en cause.</p></details>

<details><summary><strong>Faut-il remplacer les deux câbles en même temps ?</strong></summary>
<p>Ce n'est pas obligatoire, mais recommandé. Si un câble a cédé ou est fortement grippé, l'autre a le même âge et la même usure. Remplacer les deux garantit un freinage de parking équilibré.</p></details>

<details><summary><strong>Le câble central et les câbles latéraux, quelle différence ?</strong></summary>
<p>Le câble central relie le levier à un répartiteur sous le véhicule. Les câbles latéraux (gauche et droit) relient le répartiteur à chaque roue arrière. Certains véhicules n'ont qu'un câble par côté sans répartiteur central.</p></details>

<details><summary><strong>Mon frein à main grince quand je le serre, est-ce normal ?</strong></summary>
<p>Un léger bruit du mécanisme à cliquet est normal. Un grincement métallique fort indique un câble grippé dans sa gaine ou un mécanisme de rattrapage corrodé. Lubrifier la gaine ou remplacer le câble.</p></details>

<details><summary><strong>Puis-je rouler avec un câble de frein à main cassé ?</strong></summary>
<p>Techniquement oui, car le frein à main est indépendant du circuit hydraulique principal. Mais c'est une infraction au contrôle technique et un danger en stationnement. Le remplacement est impératif.</p></details>
</div>
<p class="text-sm mt-3">📖 Pour plus de détails techniques : <a href="/reference-auto/cable-de-frein-a-main">fiche Câble de frein à main</a></p>$ok_txt$),
    ('2c7231df-8ccc-4af0-9922-8cda8c18a302', '124', 'META', '27c59fcb06870361b1297f5d507206fb', '8f56778da11dbd7602e37aa2b03c44e3',
     'Conseils de remplacement du câble de frein à main',
     'Guide complet pour remplacer votre câble de frein à main : compatibilité, erreurs fréquentes, réglage de la tension et FAQ pour un stationnement sûr.');

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM ok_r3_cable_de_frein_a_main_retour) FOR UPDATE;
  PERFORM 1 FROM public.__seo_r3_keyword_plan WHERE skp_id = 203 FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM ok_r3_cable_de_frein_a_main_retour t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  SELECT md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) INTO v_google
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 203 AND p.skp_pg_id = 124;

  IF v_apres = v_total AND v_google IS NOT DISTINCT FROM '21aaee4117f1114839ef54d2b9a5065c' THEN
    RAISE NOTICE 'mandat OK r3_cable_de_frein_a_main_retour : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total OR v_google IS DISTINCT FROM '4aa0ef736cfdd1a15fd63e167626984a' THEN
    RAISE EXCEPTION 'mandat OK r3_cable_de_frein_a_main_retour : % ligne(s) sur % au texte attendu, textes Google % ; rien n''est écrit', v_avant, v_total, CASE WHEN v_google IS NOT DISTINCT FROM '4aa0ef736cfdd1a15fd63e167626984a' THEN 'attendus' ELSE 'différents' END;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM ok_r3_cable_de_frein_a_main_retour);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM ok_r3_cable_de_frein_a_main_retour t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat OK r3_cable_de_frein_a_main_retour : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM ok_r3_cable_de_frein_a_main_retour t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat OK r3_cable_de_frein_a_main_retour : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM ok_r3_cable_de_frein_a_main_retour)) THEN
    RAISE EXCEPTION 'mandat OK r3_cable_de_frein_a_main_retour : une autre colonne a changé';
  END IF;

  -- Titre et description Google : deux clés de skp_seo_brief, déjà présentes au départ ; le reste identique.
  SELECT jsonb_build_array(to_jsonb(p) - 'skp_seo_brief', p.skp_seo_brief - 'meta_title' - 'meta_description') INTO v_autres
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 203 AND jsonb_typeof(p.skp_seo_brief) = 'object';
  IF v_autres IS NULL THEN
    RAISE EXCEPTION 'mandat OK r3_cable_de_frein_a_main_retour : skp_seo_brief n''est pas un objet ; rien n''est écrit';
  END IF;
  UPDATE public.__seo_r3_keyword_plan p
     SET skp_seo_brief = p.skp_seo_brief || jsonb_build_object(
           'meta_title', 'Cable de frein a main : symptomes'::text,
           'meta_description', 'Frein a main qui ne tient plus, levier mou ou cable rouille ? Identifiez les symptomes, choisissez le bon cable et evitez les pieges de montage.'::text)
   WHERE p.skp_id = 203 AND p.skp_pg_id = 124
     AND md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) = '4aa0ef736cfdd1a15fd63e167626984a';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 OR v_autres IS DISTINCT FROM (
       SELECT jsonb_build_array(to_jsonb(p) - 'skp_seo_brief', p.skp_seo_brief - 'meta_title' - 'meta_description')
         FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 203)
     OR '21aaee4117f1114839ef54d2b9a5065c' IS DISTINCT FROM (SELECT md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 203) THEN
    RAISE EXCEPTION 'mandat OK r3_cable_de_frein_a_main_retour : textes Google, % ligne(s) écrite(s) ou autre valeur changée', v_rows;
  END IF;
END
$ok_r3_cable_de_frein_a_main_retour$;
