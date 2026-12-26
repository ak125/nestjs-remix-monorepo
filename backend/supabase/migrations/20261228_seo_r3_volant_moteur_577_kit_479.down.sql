-- R3 577 et 479. Après OC et OI puis 20261227_seo_r3_kit_embrayage_butee_479.
-- Retour atomique. L’article 103 rend les sections 577 accessibles par la route existante.
-- L’accentuation native change « endommage » dans deux anciens textes au retour.
-- Les deux empreintes de départ sont explicites. Aucune désactivation de déclencheur.
SET LOCAL lock_timeout = '3s';
SET LOCAL statement_timeout = '25s';
SET LOCAL TIME ZONE 'UTC';
SET LOCAL DateStyle = 'ISO, YMD';

DO $volant$
DECLARE
  v_retour constant boolean := true;
  v_article constant jsonb := $txt${"ba_id":"103","ba_pg_id":"577","ba_alias":"volant-moteur-hs-ou-embrayage-use","ba_h1":"Volant moteur HS ou embrayage usé ? Les contrôles à demander","ba_title":"Volant moteur HS ou embrayage usé ? Symptômes et contrôle","ba_descrip":"Claquement au démarrage, vibrations ou embrayage qui patine ? Découvrez comment faire contrôler le volant bimasse et comparer deux devis de remplacement.","ba_preview":"Vous entendez un claquement quand le moteur s’arrête. Ou bien le moteur monte dans les tours, mais la voiture accélère à peine. Ces deux observations orientent le contrôle vers des pistes différentes. Avant d’accepter un devis pour un kit d’embrayage et un volant moteur, demandez ce qui justifie le remplacement de chaque pièce.","ba_content":"<p>Pour comparer deux devis, repérez la ligne du volant moteur. Demandez au garage quel défaut il a constaté et combien coûterait la pose du kit seul si le volant pouvait être conservé.</p>","ba_primary_gamme_slug":"volant-moteur","ba_content_type":"DIAGNOSTIC","ba_cta_link":"https://www.automecanik.com/pieces/volant-moteur-577.html","ba_cta_anchor":"Trouver un volant moteur compatible","ba_visit":"0","ba_tools_count":0}$txt$::jsonb;
  v_kit_initial constant jsonb := $txt${"ba_title":"Changer un kit d'embrayage et volant moteur : guide complet [2026]","ba_h1":"Changer un kit d'embrayage et volant moteur","ba_descrip":"Comment remplacer un kit d'embrayage et volant moteur ? Dépose boîte, outils, couple de serrage, erreurs à éviter. Guide étape par étape [2026].","ba_h2":"Comment changer un kit d'embrayage","ba_preview":"Un kit d’embrayage usé ne transfèrent pas correctement la puissance du moteur a la boîte de vitesses, le passage des vitesses sera difficile voir impossible et le véhicule n’avancera plus","ba_content":"Un <strong>kit d'embrayage</strong> usé ne transfèrent pas correctement la puissance du moteur a la boîte de vitesses, le passage des vitesses sera difficile voir impossible et le véhicule n'avancera plus<br>\n<h3>Pour aller plus loin</h3>\n<ul>\n<li><a href=\"/reference-auto/kit-d-embrayage\">En savoir plus : kit d'embrayage — définition et rôle mécanique</a></li>\n<li><a href=\"/blog-pieces-auto/guide-achat/kit-d-embrayage\">Guide d’achat kit d'embrayage : choisir la bonne référence</a></li>\n<li><a href=\"/pieces/kit-d-embrayage-479.html\">Trouver votre kit d'embrayage compatible avec votre véhicule</a></li>\n</ul>","ba_cta_anchor":"Acheter un kit d'embrayage à prix pas cher"}$txt$::jsonb;
  v_kit_final constant jsonb := $txt${"ba_title":"Kit d’embrayage : symptômes et remplacement","ba_h1":"Kit d’embrayage : quand le changer et que vérifier sur le devis ?","ba_descrip":"Votre embrayage patine ou les vitesses passent mal ? Identifiez les contrôles à demander au garage et comparez les pièces incluses dans chaque devis.","ba_h2":"Comment choisir le kit adapté à votre véhicule ?","ba_preview":"Votre embrayage patine ou les vitesses passent mal ? Identifiez les contrôles à demander au garage et comparez les pièces incluses dans chaque devis.","ba_content":"<p>Votre embrayage patine ou les vitesses passent mal ? Identifiez les contrôles à demander au garage et comparez les pièces incluses dans chaque devis.</p>\n<h3>Pour aller plus loin</h3>\n<ul>\n<li><a href=\"/reference-auto/kit-d-embrayage\">En savoir plus : kit d'embrayage — définition et rôle mécanique</a></li>\n<li><a href=\"/blog-pieces-auto/guide-achat/kit-d-embrayage\">Guide d’achat kit d'embrayage : choisir la bonne référence</a></li>\n<li><a href=\"/pieces/kit-d-embrayage-479.html\">Trouver votre kit d'embrayage compatible avec votre véhicule</a></li>\n</ul>","ba_cta_anchor":"Trouver un kit d’embrayage compatible"}$txt$::jsonb;
  v_kit jsonb;
  v_avant constant jsonb := $txt${"meta_title":"Volant Moteur : Guide Symptomes Bimasse ou Rigide","meta_description":"Bruit au ralenti ou vibrations ? Decouvrez les 6 symptomes d un volant moteur use, bimasse vs rigide, et les erreurs critiques a eviter au remplacement."}$txt$::jsonb;
  v_apres constant jsonb := $txt${"meta_title":"Volant moteur HS ou embrayage usé ? Symptômes et contrôle","meta_description":"Claquement au démarrage, vibrations ou embrayage qui patine ? Découvrez comment faire contrôler le volant bimasse et comparer deux devis de remplacement."}$txt$::jsonb;
  v_date text := to_char(transaction_timestamp(), 'YYYY-MM-DD"T"HH24:MI:SS"Z"');
  v_present boolean;
  v_ligne record;
  v_signature text;
  v_meta jsonb;
  v_billet jsonb;
  v_pass integer;
  r record;
BEGIN
  -- Les alias et les paires gamme/section ne sont pas uniques en base.
  LOCK TABLE public.__blog_advice, public.__seo_gamme_conseil, public.__seo_r3_keyword_plan
    IN SHARE ROW EXCLUSIVE MODE;
  IF (SELECT count(*) FROM public.pieces_gamme WHERE pg_display = '1'
        AND (pg_id, pg_alias) IN ((577,'volant-moteur'), (479,'kit-d-embrayage'))) <> 2
     OR (SELECT count(*) FROM public.__blog_advice WHERE ba_pg_id = '479') <> 1
     OR NOT EXISTS (SELECT FROM public.__blog_advice WHERE ba_pg_id='479' AND ba_id='33')
     OR EXISTS (SELECT FROM public.__blog_guide WHERE bg_alias = v_article->>'ba_alias')
     OR EXISTS (SELECT FROM public.__blog_advice_h2 WHERE ba2_ba_id = '103')
     OR EXISTS (SELECT FROM public.__blog_advice_cross WHERE bac_ba_id='103' OR bac_ba_id_cross='103')
     OR (SELECT count(*) FROM public.__seo_gamme_conseil WHERE sgc_pg_id = '479') <> 12
     OR (SELECT count(*) FROM public.__seo_gamme_conseil WHERE sgc_pg_id = '577') <> 11
     OR NOT EXISTS (SELECT FROM public.__seo_gamme_conseil WHERE sgc_pg_id = '577'
          AND sgc_id = '415' AND sgc_section_type = 'META' AND md5(sgc_content) = 'e422a40ddf764b56dc1c6e59ecf9c349') THEN
    RAISE EXCEPTION 'R3 577/479 : gamme, article ou rattachement inattendu';
  END IF;

  -- 1 : valider tout le lot, 2 : écrire, 3 : relire les valeurs après déclencheurs.
  FOR v_pass IN 1..3 LOOP
    IF v_pass <> 2 THEN
      SELECT count(*) > 0 INTO v_present FROM public.__blog_advice
        WHERE ba_id='103' OR ba_pg_id='577' OR ba_alias=v_article->>'ba_alias'
           OR ba_primary_gamme_slug='volant-moteur';
      IF v_present THEN
        SELECT jsonb_strip_nulls(to_jsonb(b)) INTO STRICT v_billet FROM public.__blog_advice b
          WHERE ba_id='103' OR ba_pg_id='577' OR ba_alias=v_article->>'ba_alias'
             OR ba_primary_gamme_slug='volant-moteur';
        IF (v_billet - 'ba_create' - 'ba_update') IS DISTINCT FROM v_article
            OR v_billet->>'ba_create' IS NULL OR v_billet->>'ba_create' IS DISTINCT FROM v_billet->>'ba_update' THEN
          RAISE EXCEPTION 'R3 577 : article tiers, modifié ou collision';
        END IF;
      END IF;
      IF NOT EXISTS (SELECT FROM public.__blog_advice AS b
            WHERE ba_id='33' AND ba_pg_id='479'
              AND ba_alias='changement-kit-embrayage-et-volant-moteur-use' AND ba_primary_gamme_slug='kit-d-embrayage'
              AND to_jsonb(b) @> (CASE WHEN v_present THEN v_kit_final ELSE v_kit_initial END)) THEN
        RAISE EXCEPTION 'R3 479 : article ou titre modifié';
      END IF;
      SELECT jsonb_build_object('meta_title', skp_seo_brief->'meta_title',
               'meta_description', skp_seo_brief->'meta_description')
        INTO STRICT v_meta FROM public.__seo_r3_keyword_plan
       WHERE skp_pg_id = 577 AND skp_seo_brief IS NOT NULL;
      IF v_meta IS DISTINCT FROM (CASE WHEN v_present THEN v_apres ELSE v_avant END)
         OR NOT EXISTS (SELECT FROM public.__seo_r3_keyword_plan WHERE skp_pg_id=577
              AND skp_id=66 AND skp_status='validated' AND skp_seo_brief IS NOT NULL)
         OR (v_pass = 3 AND v_present = v_retour) THEN
        RAISE EXCEPTION 'R3 577 : métadonnées ou état incohérents';
      END IF;
    END IF;

    FOR r IN SELECT * FROM (VALUES
    ('804', '479', 'S6',
     '0f710967bdb2ac82c55d4f95974525f6', '0f710967bdb2ac82c55d4f95974525f6', '20f86fa96107f5fa3f41b47d552f4f9a',
     $txt$Durée de vie et bonnes pratiques d'entretien$txt$, $txt$<h2>Durée de vie et bonnes pratiques d'entretien</h2>

<p>Un kit d'embrayage dure <b>80 000 à 150 000 km</b> selon le style de conduite, le type de véhicule et les conditions d'utilisation. La conduite urbaine intensive, les remorquages fréquents et les montées répétées raccourcissent significativement cette durée. À l'inverse, une conduite souple sur route peut repousser le remplacement au-delà de 120 000 km.</p>

<h3>Conduire pour préserver l'embrayage</h3>
<ul>
  <li><b>Éviter le semi-embrayage prolongé</b> : tenir la pédale à mi-course pendant plusieurs secondes (manœuvres en côte, embouteillages) chauffe le disque de friction et accélère l'usure. Utiliser le frein à main en côte plutôt que l'embrayage.</li>
  <li><b>Ne pas rester le pied sur la pédale d'embrayage</b> : même une légère pression permanente maintient la butée en contact avec le mécanisme et l'use prématurément.</li>
  <li><b>Ne pas bloquer en 1ère au feu rouge</b> : attendre en point mort plutôt qu'en 1ère avec l'embrayage enfoncé. La butée supporte alors la charge du ressort de pression en continu.</li>
  <li><b>Rétrograder plutôt que freiner avec l'embrayage</b> : utiliser le frein moteur correctement réduit les sollicitations sur le disque.</li>
</ul>

<h3>Reconnaître l'usure progressive</h3>
<ul>
  <li><b>Glissement en côte</b> : le régime monte sans que la vitesse suive — signe que le disque ne transmet plus le couple correctement.</li>
  <li><b>Point de patinage qui monte</b> : si le point d'engagement de la pédale remonte progressivement vers le haut, le disque est usé.</li>
  <li><b>Odeur de brûlé</b> après une côte ou un démarrage sportif : signe de friction excessive sur un disque en fin de vie.</li>
  <li><b>Vibrations ou à-coups au démarrage</b> : peuvent indiquer un disque voilé ou un mécanisme affaibli.</li>
</ul>

<h3>Disque seul ou kit complet ?</h3>
<p>Le remplacement du <b>disque seul</b> n'est justifié que si le mécanisme (plateau de pression) est encore en parfait état et que le kilométrage est faible. Dans la grande majorité des cas, le remplacement du <b>kit complet (disque + mécanisme + butée)</b> est recommandé pour deux raisons :</p>
<ul>
  <li>Le coût de main-d'œuvre est identique que l'on change une ou trois pièces (dépose boîte obligatoire).</li>
  <li>Monter un disque neuf sur un mécanisme usé annule le bénéfice du remplacement.</li>
</ul>

<div class="callout-warning">
  <strong>Butée d'embrayage : toujours la changer</strong><br>
  Même si la butée semble encore en état, sa durée de vie est identique à celle du disque. Ne pas la remplacer lors d'un remplacement de kit complet est une économie risquée : une butée défaillante nécessite une nouvelle dépose boîte complète. Le surcoût de la pièce seule est négligeable.
</div>$txt$, 6, 82, $txt$[{"type": "rag", "ref": "gammes/kit-d-embrayage.md", "field": "maintenance.good_practices"}, {"type": "rag", "ref": "gammes/kit-d-embrayage.md", "field": "maintenance.wear_signs"}]$txt$, $txt$conseil-batch-agent$txt$, $txt$2026-04-04T21:40:00.238495+00:00$txt$, $txt$standard$txt$),
    ('390', '479', 'S1',
     '37bebc252130306656f7fe4e4a4bcdba', '37bebc252130306656f7fe4e4a4bcdba', '28a9abd88f38f41459fd730d6827c47e',
     $txt$Fonction des kit d'embrayage :$txt$, $txt$Le kit d'embrayage transmet le couple moteur à la boîte de vitesses et permet la séparation temporaire lors des changements de rapport. Il se compose de trois pièces principales : le <b>disque d'embrayage</b> (garniture de friction), le <b>mécanisme</b> (plateau de pression + diaphragme) et la <b>butée d'embrayage</b>.<br><br><b>Niveau de difficulté :</b> Avance — impose la dépose de la boîte de vitesses, qui représente l'essentiel du temps de travail. Comptez 4 à 8 h selon le véhicule (traction avant = plus complexe que propulsion).<br><b>Outils nécessaires :</b><br><ul><li>Cric de boîte de vitesses ou cric hydraulique rouleur</li><li>Chandelles de sécurité</li><li>Jeu de clés/douilles 10-19 mm + Torx selon véhicule</li><li>Mandrin de centrage d'embrayage (outil d'alignement du disque)</li><li>Repousse-piston ou outil de réglage de la butée hydraulique</li></ul><br>Pièces liées : <b>butée d'embrayage</b>, <b>volant moteur</b>, <b>émetteur d'embrayage</b>, <b>récepteur d'embrayage</b>, <b>câble d'embrayage</b>.$txt$, 10, 80, $txt$[{"type":"rag","ref":"gammes/kit-d-embrayage.md","field":"domain.role"}]$txt$, $txt$pipeline-v5-legacy-enrich$txt$, $txt$2026-03-28T18:58:49.462+00:00$txt$, NULL),
    ('391', '479', 'S2',
     '39b30b7031a06d2d3f0eba052de8a2d3', '39b30b7031a06d2d3f0eba052de8a2d3', '984a45b05c77e2f78d7a88f54322cca4',
     $txt$Quand changer les kit d'embrayage :$txt$, $txt$<p>Le kit d'embrayage regroupe le disque de friction, le mécanisme (plateau de pression) et la butée d'embrayage. Ces trois composants s'usent solidairement et se remplacent toujours ensemble. L'usure dépend fortement du style de conduite (conduite urbaine avec embrayage fréquent) et des kilométrages parcourus. Un embrayage défaillant peut rendre le véhicule non manœuvrable ou endommager la boîte de vitesses si l'on tarde à intervenir.</p>
<ul>
  <li><strong>Patinage de l'embrayage — le régime monté mais la vitesse n'augmente pas</strong> — En accélération franche, notamment en montée, le régime moteur s'emballe mais la voiture n'accélère pas de manière proportionnelle. C'est le signe le plus caractéristique d'un disque d'embrayage usé jusqu'à la garniture. Cause : garniture de friction consumée, surface du disque vitrifiée par le glissement excessif. Action : tester en 4e ou 5e vitesse en accélération progressive sur route dégagée ; si le régime monté sans que la voiture suive, l'embrayage doit être remplacé sans délai pour éviter la casse du mécanisme.</li>
  <li><strong>Odeur de brûlé après une côte ou un démarrage en charge</strong> — Odeur caractéristique de friction brûlée (proche de l'odeur de caoutchouc ou de garniture chaude) après une manœuvre demandant un usage intensif de la pédale. Cause : glissement prolongé du disque contre le plateau pendant le passage en douceur. Action : aérer et laisser refroidir ; l'odeur ponctuelle n'est pas forcément critique, mais si elle devient fréquente elle signale une usure avancée.</li>
  <li><strong>Pédale d'embrayage anormalement haute ou qui accroche</strong> — Le point d'engagement de l'embrayage se déplace : soit la pédale engage très haut (disque usé, câble allongé ou circuit hydraulique mal réglé), soit elle accroche brutalement (plateau voilé ou butée défaillante). Action : observer à quel point de course la voiture commence à partir ; un point d'engagement très haut indique une usure avancée du disque ; une pédale qui accroche ou vibre pendant le dégagement peut signaler un plateau déformé.</li>
  <li><strong>Vibrations ou à-coups au démarrage et en insertion des vitesses</strong> — La voiture repart par saccades plutôt que de démarrer progressivement, ou les passages de vitesses s'accompagnent de tremblements perceptibles dans l'habitacle. Cause : disque voilé, garniture à usure inégale, ou plateau présentant des points durs. Action : tester le démarrage en 1re vitesse sur sol plat sans accélération ; des vibrations à ce moment signalent un disque à remplacer.</li>
  <li><strong>Difficulté à passer les vitesses, craquements au dégagement</strong> — Les vitesses passent mal ou avec un craquement même lorsque la pédale est complètement enfoncée. Cause : butée d'embrayage usée ou bloquée qui ne dégage pas complètement le disque, ou fourchette de débrayage défaillante. Action : essayer de passer en 1re à l'arrêt avec le moteur tournant ; si la boîte résiste, c'est la confirmation d'un dégagement incomplet.</li>
  <li><strong>Kilométrage supérieur à 150 000 km ou utilisation intensive en ville</strong> — Même sans symptôme manifeste, un embrayage proche ou dépassant ce kilométrage (variable selon constructeur et usage) est en fin de vie statistique. La conduite urbaine avec nombreux démarrages et embrayages fréquents accélère significativement l'usure. Action : à l'occasion d'une révision ou d'un démontage de boîte, faire inspecter l'épaisseur de la garniture ; le remplacement préventif est économique comparé à une panne en route.</li>
</ul>$txt$, 20, 87, $txt$[{"type":"rag","ref":"gammes/kit-d-embrayage.md","field":"maintenance.interval"}]$txt$, $txt$content-gen-skill$txt$, $txt$2026-04-11T10:27:18.497957+00:00$txt$, NULL),
    ('conseil-479-S2_DIAG-1774724235817', '479', 'S2_DIAG',
     'a16a27ab8542405d9478495b2a7cd974', 'a16a27ab8542405d9478495b2a7cd974', 'e50fdb5374d982b44d0d1a4209a8cdb4',
     $txt$Diagnostic rapide des kit d'embrayage :$txt$, $txt$$txt$, 25, 85, $txt$[{"type":"rag","ref":"gammes/kit-d-embrayage.md","field":"diagnostic.symptoms"}]$txt$, $txt$content-gen-skill$txt$, $txt$2026-04-04T21:43:49.246+00:00$txt$, NULL),
    ('392', '479', 'S3',
     '81d8203ad297077b7a17dfcb9b63472b', '81d8203ad297077b7a17dfcb9b63472b', '2f18d5e298767e62d4d20ed0812957fa',
     $txt$Comment choisir vos kit d'embrayage :$txt$, $txt$<p>Le kit d'embrayage transmet le couple moteur à la boîte de vitesses et permet la séparation temporaire pour changer de rapport. Un kit inadapté — diamètre de disque incorrect, mécanisme trop souple ou trop dur — provoque patinage, vibrations ou difficulté de passage des vitesses dès la mise en route.</p>

<h4>Critères de sélection</h4>
<ul>
  <li><strong>Marque et modèle du véhicule</strong> — la référence constructeur garantit le diamètre de disque, le nombre de cannelures et le type de mécanisme</li>
  <li><strong>Motorisation et couple moteur</strong> — un moteur à fort couple (diesel) requiert un embrayage de capacité supérieure</li>
  <li><strong>Kit complet (disque + mécanisme + butée)</strong> — remplacer les trois composants ensemble : la butée usée détruit un mécanisme neuf rapidement</li>
  <li><strong>Vérifier le volant moteur</strong> — un volant voilé ou portant des stries doit être remplacé ou rectifié simultanément</li>
  <li><strong>Vérifier l'émetteur et le récepteur</strong> — si le circuit hydraulique fuit, le remplacer avec l'embrayage</li>
  <li><strong>Ne pas confondre</strong> avec le volant moteur (pièce séparée, plus lourde) ou le guide d'embrayage</li>
</ul>

<h4>Marques recommandées</h4>
<ul>
  <li><strong>Premium :</strong> LuK, Sachs — équipementiers d'origine sur la quasi-totalité des constructeurs européens</li>
  <li><strong>Standard :</strong> Valeo, Exedy — qualité OES fiable pour la grande majorité des véhicules</li>
  <li><strong>Budget :</strong> Ridex — adaptables, vérifier le diamètre de disque et le type de cannelures avant commande</li>
</ul>

<h3>Le kit contient-il la bonne butée d’embrayage ?</h3>
<p>Sur un montage classique, une fourchette actionne la butée. La <strong>butée hydraulique concentrique</strong> intègre le récepteur et fonctionne sans fourchette.</p>
<p>Avant de commander, comparez le montage prévu pour votre véhicule avec la liste des pièces fournies. Si la fiche indique seulement « kit complet », faites confirmer que la butée adaptée est bien incluse.</p>$txt$, 30, 87, $txt$[{"type":"rag","ref":"gammes/kit-d-embrayage.md","field":"selection.criteria"}]$txt$, $txt$content-gen-skill$txt$, $txt$2026-04-11T10:48:08.745986+00:00$txt$, $txt$standard$txt$),
    ('393', '479', 'S4_DEPOSE',
     '1d24cbf898ccfa790eab40eca59c776d', '1d24cbf898ccfa790eab40eca59c776d', '0222ef55a739330cca8619a05354ac2d',
     $txt$Démontage du kit d'embrayage$txt$, $txt$<p class="text-sm mb-3">📖 Avant de démonter, consultez la <a href="/reference-auto/kit-d-embrayage">fiche technique Kit d'embrayage</a> pour connaître les spécifications.</p>
- Débranchez la <b>batterie</b>.<br>- Levez et calez le véhicule.<br>- Vidangez la boîte de vitesses.<br>- Démontez la <b><a href="/pieces/tringle-de-vitesses-1650.html">tringle de vitesses</a></b>.<br>- Démontez la commande d'embrayage.<br>Note&nbsp;: la commande peut être mécanique par <b>câble d'embrayage</b> ou hydraulique suivant le niveau d'équipement du véhicule. Dans le montage hydraulique seulement le <b>récepteur d'embrayage</b>&nbsp;doit être démontez.<br>- Démontez le <b><a href="/pieces/demarreur-2.html">démarreur #LinkGamme_2#</a></b>.<br>- Démontez les <b>cardans</b>.<br>- Débranchez les capteurs de boîte de vitesse (capteur de feu de recule, capteur de vitesses, capteur point mort haut...).<br>- Soutenez le moteur avec crique ou un palan ou une chèvre ou barre de fer et un crochet avant de démontez les supports de la boîte de vitesses.<br>- Démontez les <b>supports de la boîte de vitesse</b>.<br>- Démontez les fixations de la boîte de vitesses.<br>- Immobilisez le <b>volant moteur</b> à l'aide d'un outil approprié.<br>- Démontez les vis de fixation du <b>kit d'embrayage</b> sur le <b>volant moteur</b>.<br>- Démontez le <b><a href="/pieces/mecanisme-d-embrayage-261.html">mécanisme d'embrayage #LinkGamme_261#</a></b> et le <b><a href="/pieces/disque-d-embrayage-262.html">disque d'embrayage</a></b>.<br>- Démontez la <b>butée d'embrayage #LinkGamme_48#</b>.$txt$, 40, 85, $txt$[{"type":"rag","ref":"gammes/kit-d-embrayage.md","field":"diagnostic.causes"}]$txt$, $txt$content-gen-skill$txt$, NULL, NULL),
    ('394', '479', 'S4_REPOSE',
     '43ae0136d54591455e6c510855b0008b', '43ae0136d54591455e6c510855b0008b', '0e9a686a1f531c5bd431825af21b51c7',
     $txt$Remontage du kit d'embrayage$txt$, $txt$- Vérifier que le <b>kit d'embrayage</b> neuf est identique à celui démonté (diamètre de <b>disque d'embrayage</b>, le type de la <b>butée</b> et les fixations du <b>mécanisme</b>).<br>- Contrôlez le joint d'étanchéité de la boîte de vitesses et le remplacée si nécessaire.<br>- Contrôlez la <b><a href="/pieces/bague-d-etancheite-cardan #LinkGamme_13#-624.html">bague d'étanchéité de cardan</a></b> et la remplacée si nécessaire.<br>- Contrôlez le <b>volant moteur</b> et le remplacée si volantbi-masse.<br>- Graissez la <b>butée d'embrayage #LinkGamme_48#</b> et l'arbre primaire.<br>- Mettre en place la <b>butée d'embrayage</b>.<br>- Remontez le <b>disque d'embrayage</b> en utilisant un centreur d'embrayage.<br>- Remontez le <b>mécanisme d'embrayage</b>.<br>- Serrez dans l'ordre préconisé les vis de fixation du <b>mécanisme d'embrayage</b>.<br>- Remontez la boîte de vitesses.<br>- Serrez les vis de fixation de la boîte de vitesses sur le moteur.<br>- Remontez les <b>supports de la boîte de vitesse</b>.<br>- Rebranchez les capteurs de la boîte de vitesse.<br>- Remontez les <b>cardans</b>.<br>- Remontez le <b>démarreur #LinkGamme_2#</b>.<br>- Remontez la commande d'embrayage (<b>câble d'embrayage</b> ou&nbsp;<b>récepteur d'embrayage</b>).<br>- Remontez la <b>tringle de vitesses</b>.<br>- Rebranchez la <b>batterie</b>.<br>- Faire l'appoint d'huile de la boîte de vitesses.<br>- Purgez l'embrayage si le système d'embrayage est hydraulique.<br>- Contrôlez le passage des rapports de vitesses en appuyant sur la <b>pédale d'embrayage</b>.<br>- Démarrez le moteur.<br>- Vérifiez le bonfonctionnement de l'<b>embrayage</b>.
<p class="text-sm mt-3">✅ Après remontage, vérifiez les spécifications dans la <a href="/reference-auto/kit-d-embrayage">fiche technique Kit d'embrayage</a>.</p>$txt$, 50, 85, $txt$[{"type":"rag","ref":"gammes/kit-d-embrayage.md","field":"installation.steps"}]$txt$, $txt$content-gen-skill$txt$, NULL, NULL),
    ('803', '479', 'S5',
     '463f572f7e871aedb02580df7953ffce', '463f572f7e871aedb02580df7953ffce', '6d7af24f1968d2bed7da5ddd14153079',
     $txt$Erreurs à éviter avec les kit d'embrayage :$txt$, $txt$<p>Le kit d'embrayage est une intervention lourde qui ne se refait pas facilement. Des erreurs lors du remplacement peuvent condamner des pièces neuves dès les premiers kilomètres.</p>
<ol>
  <li><strong>Oubli de remplacer la butée d'embrayage en même temps que le kit</strong> — une butée usée sur un kit neuf se détériore rapidement → le kit complet inclut disque + mécanisme + butée, toujours remplacer les trois en même temps</li>
  <li><strong>Mauvais centrage du disque lors du remontage de la boîte</strong> — un disque non centré empêche l'insertion de la boîte ou casse l'embrayage dès les premiers mètres → utiliser un mandrin de centrage adapté au diamètre de l'arbre primaire</li>
  <li><strong>Contamination du disque par de la graisse lors du montage</strong> — la graisse de montage des cannelures sur le disque détruit le matériau de friction → ne jamais mettre de graisse sur la face de friction du disque, uniquement sur les cannelures</li>
  <li><strong>Remplacement du kit sans vérifier l'état du volant moteur</strong> — un volant moteur voilé ou rayé détruit le disque neuf rapidement → mesurer le voile du volant et l'état de sa surface avant de reposer le kit</li>
  <li><strong>Oubli de la purge hydraulique sur embrayage à commande hydraulique</strong> — un circuit hydraulique avec de l'air rend la commande d'embrayage inefficace → purger intégralement le circuit émetteur-récepteur après tout remplacement</li>
</ol>$txt$, 60, 87, $txt$[{"type":"rag","ref":"gammes/kit-d-embrayage.md","field":"selection.anti_mistakes"}]$txt$, $txt$content-gen-skill$txt$, $txt$2026-04-04T21:43:49.246+00:00$txt$, $txt$standard$txt$),
    ('conseil-479-S_GARAGE-1774724235817', '479', 'S_GARAGE',
     '3252f890f6f85be29b65d5ccd1e6a4fb', '3252f890f6f85be29b65d5ccd1e6a4fb', '04c842c21b383e3a04af46902a75a3ba',
     $txt$Quand confier le remplacement des kit d'embrayage à un professionnel :$txt$, $txt$<div class="garage-callout"><p><strong>Nous vous recommandons de confier cette intervention à un professionnel :</strong></p><br>- Plusieurs causes possibles de défaillance (4 identifiées) nécessitent un diagnostic professionnel<br><br><p>Un garagiste qualifié dispose de l'outillage et de l'expérience nécessaires pour effectuer cette opération en toute sécurité.</p></div>$txt$, 67, 70, $txt$[{"type":"rag","ref":"gammes/kit-d-embrayage.md","field":"installation.difficulty"}]$txt$, NULL, $txt$2026-04-04T21:43:49.246+00:00$txt$, NULL),
    ('805', '479', 'S7',
     'ff96d1c4b0d4565286794098f4f7b21e', 'ff96d1c4b0d4565286794098f4f7b21e', 'ac20b20b10794b25b5811c7bfb81b403',
     $txt$Pièces à contrôler et à remplacer avec les kit d'embrayage :$txt$, $txt$- <b><a href="/pieces/butee-d-embrayage">butée d'embrayage</a></b><br>- <b><a href="/pieces/cable-d-embrayage">câble d'embrayage</a></b><br>- <b><a href="/pieces/emetteur-d-embrayage">émetteur d'embrayage</a></b><br>- <b><a href="/pieces/recepteur-d-embrayage">récepteur d'embrayage</a></b><br>- <b><a href="/pieces/volant-moteur">volant moteur</a></b>$txt$, 80, 84, $txt$[{"type":"rag","ref":"gammes/kit-d-embrayage.md","field":"domain.related_parts"}]$txt$, $txt$conseil-batch-agent$txt$, $txt$2026-04-04T21:43:49.246+00:00$txt$, $txt$standard$txt$),
    ('806', '479', 'S8',
     '201a082d12995e0dd7198689b3e2e41d', '201a082d12995e0dd7198689b3e2e41d', '087d99e707f51b1a7a8ba4deaad173d5',
     $txt$Questions fréquentes sur les kit d'embrayage :$txt$, $txt$<details><summary><b>Kit embrayage OE ou OES : que choisir ?</b></summary><p>Les kits OES (Sachs, LuK, Valeo) sont de qualité équivalente à l'OE et moins chers. Ces équipementiers fournissent les constructeurs. Évitez les kits premiers prix.</p></details>
<details><summary><b>Comment savoir si mon embrayage est usé ?</b></summary><p>Embrayage qui patine (régime monté sans accélération), pédale haute, odeur de brûlé, difficulté à passer les vitesses, vibrations au démarrage.</p></details>
<details><summary><b>Tous les combien changer le kit d'embrayage ?</b></summary><p>Entre 120 000 et 200 000 km selon conduite. Usage urbain ou remorquage l'use plus vite. Pas de périodicité fixe, c'est l'usure qui décide.</p></details>
<details><summary><b>Peut-on changer le kit d'embrayage soi-même ?</b></summary><p>Opération complexe : dépose de la boîte de vitesses obligatoire. Nécessite pont ou fosse, outils spécifiques, centrage du disque. Réservé aux bricoleurs expérimentés.</p></details>
<details><summary><b>Quelle erreur éviter avec le kit d'embrayage ?</b></summary><p>Ne jamais changer une seule pièce. Vérifier le volant moteur et le remplacer si bimasse ou usé. Graisser légèrement les cannelures. Ne pas toucher les garnitures.</p></details>$txt$, 85, 100, $txt$[{"type":"rag","ref":"gammes/kit-d-embrayage.md","field":"rendering.faq"}]$txt$, $txt$content-gen-skill$txt$, $txt$2026-04-04T21:43:49.246+00:00$txt$, NULL),
    ('conseil-577-S5-1771509197644', '577', 'S5',
     '790f20ad364f62369ae623e7e98b7d19', '1b3a549acccf8fbf712b43c64e57131e', '8f9765455d0a5cbc686089a409f6568f',
     $txt$Erreurs fréquentes lors du remplacement du volant moteur$txt$, $txt$<table>
  <thead><tr><th>Erreur</th><th>Risque</th><th>Correctif</th></tr></thead>
  <tbody>
    <tr>
      <td>Réutiliser les vis de fixation du volant au vilebrequin</td>
      <td>Les vis autobloquantes perdent leur frein-filet après un premier montage : desserrage en fonctionnement, destruction du volant et du flasque de vilebrequin</td>
      <td>Utiliser impérativement des vis neuves à chaque montage ; certains constructeurs imposent des vis à usage unique</td>
    </tr>
    <tr>
      <td>Usiner la surface d'appui d'un volant bimasse pour "regagner de l'épaisseur"</td>
      <td>Le bimasse comporte des ressorts hélicoïdaux et des masses mobiles internes — l'usinage détruit l'amortisseur rotatif et entraîne des vibrations immédiates</td>
      <td>Ne jamais usiner un volant bimasse ; le remplacer si la surface est marquée ou le jeu angulaire supérieur à 25–30 mm en périphérie</td>
    </tr>
    <tr>
      <td>Ne pas vérifier le joint spi de vilebrequin arrière lors de la dépose du volant</td>
      <td>Un spi qui suinte contaminera le disque d'embrayage neuf par l'huile — usure accélérée et patinage, obligation de réintervenir</td>
      <td>Inspecter et remplacer préventivement le joint spi côté boîte pendant que la boîte est déposée</td>
    </tr>
    <tr>
      <td>Monter le disque d'embrayage sans centreur d'embrayage</td>
      <td>Le disque mal centré rend l'introduction de l'arbre primaire impossible ou endommage les cannelures</td>
      <td>Utiliser un centreur d'embrayage adapté au diamètre de l'arbre primaire ; ne retirer le centreur qu'après serrage complet du mécanisme</td>
    </tr>
    <tr>
      <td>Tirer la boîte de vitesses contre le moteur avec les vis de fixation pour forcer l'arbre primaire dans le disque</td>
      <td>Déformation du disque d'embrayage, endommagement des cannelures de l'arbre primaire</td>
      <td>L'arbre primaire doit entrer librement ; s'il résiste, retirer la boîte et recentrer le disque</td>
    </tr>
    <tr>
      <td>Ne pas vérifier le couple de serrage et l'ordre de serrage des vis du volant</td>
      <td>Un serrage inégal crée un balourd : vibrations résiduelles au ralenti caractéristiques d'un volant déséquilibré</td>
      <td>Serrer les vis en étoile en au moins 2 passes au couple final prescrit (généralement 60 à 100 Nm selon le moteur, avec angulaire si requis)</td>
    </tr>
    <tr>
      <td>Ne pas effectuer un essai routier incluant 30 km pour contrôler l'absence de fuite d'huile vilebrequin</td>
      <td>Un joint spi endommagé lors de la dépose laisse passer de l'huile sur le disque neuf — contamination invisible jusqu'au patinage</td>
      <td>Inspecter le carter embrayage par dessous après les premiers 30 km ; toute trace d'huile neuve impose une réintervention immédiate</td>
    </tr>
  </tbody>
</table>$txt$, 5, 82, $txt$[{"type":"rag","ref":"gammes/volant-moteur.md","field":"conseil_v5.S4_REPOSE"},{"type":"rag","ref":"gammes/volant-moteur.md","field":"installation"},{"type":"rag","ref":"gammes/volant-moteur.md","field":"selection.criteria"}]$txt$, $txt$conseil-batch-agent$txt$, $txt$2026-04-04T16:04:25.722188+00:00$txt$, $txt$standard$txt$),
    ('410', '577', 'S1',
     'a9fe1e83ae34eb9998d503e7bf0cd958', 'a9fe1e83ae34eb9998d503e7bf0cd958', '074a5d07092b2e40afebc816d164e07d',
     $txt$Rôle d'un volant moteur :$txt$, $txt$<p>Le <strong>volant moteur</strong> est un disque massif en fonte fixé à l'extrémité du vilebrequin. Il remplit trois fonctions : <strong>lisser les vibrations</strong> du moteur en accumulant l'inertie entre les cycles d'explosion, <strong>supporter le disque d'embrayage</strong> (sa surface est la face de friction de l'embrayage), et <strong>porter la couronne dentée de démarrage</strong> sur laquelle s'engage le démarreur.</p>
<p>Sur les véhicules diesel et les moteurs modernes, le volant moteur est souvent un <strong>volant bimasse</strong> (DMF — Dual Mass Flywheel) : deux masses reliées par des ressorts amortisseurs absorbent les irrégularités de couple du moteur diesel avant qu'elles atteignent la boîte de vitesses. Sa durée de vie est généralement de 150 000 à 200 000 km et il doit être contrôlé lors de tout remplacement d'embrayage.</p>
<a href="/reference-auto/volant-moteur">En savoir plus : volant moteur — définition et rôle mécanique</a>$txt$, 10, 87, $txt$[{"type":"rag","ref":"gammes/volant-moteur.md","field":"domain.role"}]$txt$, $txt$content-gen-skill$txt$, NULL, NULL),
    ('412', '577', 'S2',
     '6e93dd50c1973cc758f22176ce1dce47', '6e93dd50c1973cc758f22176ce1dce47', 'e88474599335996648c0a9619bd06726',
     $txt$Symptômes et pannes d'un volant moteur :$txt$, $txt$Un <b>volant moteur</b> défaillant présente plusieurs symptômes&nbsp;:<br>- Passage difficile des vitesses.<br>- Vibration lors du changement des rapports de vitesses.<br>- A coups de transmission.<br>- Claquements du moteur.<br>Un <b>volant moteur</b> défectueux et qu'il n'est pas remplacé à temps peut causer plusieurs problèmes&nbsp;:<br>- Usure du <b>kit d'embrayage #LinkGamme_479#</b>.<br>- Usure du <b>démarreur #LinkGamme_2#</b>.<br>- Usure du vilebrequin.<br>- Usure de la boîte de vitesses.<br><br><a href="/diagnostic-auto/bruit-volant-moteur">Diagnostic complet : identifier une panne de volant moteur</a>$txt$, 20, 85, $txt$[{"type":"rag","ref":"gammes/volant-moteur.md","field":"maintenance.interval"}]$txt$, $txt$content-gen-skill$txt$, NULL, NULL),
    ('conseil-577-S2_DIAG-1774143138', '577', 'S2_DIAG',
     'e4b0b6bf28caafd020f71d7bdba1414b', 'e4b0b6bf28caafd020f71d7bdba1414b', '06a6d6cab07644aefcae2e8b55dcc537',
     $txt$Diagnostic rapide des volant moteur :$txt$, $txt$<table><thead><tr><th>Symptôme</th><th>Cause probable</th><th>Action</th></tr></thead><tbody>
<tr><td>Claquement ou cognement sourd au ralenti (moteur chaud)</td><td>Volant bimasse usé — ressorts amortisseurs internes dégradés, jeu angulaire entre les deux masses</td><td>Écouter au ralenti fenêtre ouverte : claquement sourd et régulier synchronisé avec le moteur = volant bimasse à diagnostiquer. Mesurer le jeu angulaire au démontage (seuil : 20-25 mm sur le bord)</td></tr>
<tr><td>Vibrations anormales transmises à l'habitacle</td><td>Volant bimasse en fin de vie — amortissement insuffisant des acyclismes diesel</td><td>Vibrations ressenties au plancher et au levier de vitesses au ralenti et à bas régime. Un volant simple en remplacement d'un bimasse aggrave les vibrations — vérifier la compatibilité boîte</td></tr>
<tr><td>Jeu angulaire perceptible, volant déposé à la main</td><td>Usure des ressorts amortisseurs — jeu excessif entre masse primaire et secondaire</td><td>Déposer le volant et contrôler manuellement : saisir les deux masses et tester la rotation relative. Jeu > 25 mm sur la périphérie = seuil dépassé</td></tr>
</tbody></table>$txt$, 25, 90, $txt$[{"type":"observable","ref":"__seo_observable","field":"observable_fallback"}]$txt$, $txt$content-gen-skill$txt$, $txt$2026-03-22T01:32:18.035128+00:00$txt$, NULL),
    ('conseil-577-S3-1771509197605', '577', 'S3',
     'fdfbbbc2683e0effc0eab47d82e110aa', 'fdfbbbc2683e0effc0eab47d82e110aa', '01951ee4ef924a3664dc677e3689a71d',
     $txt$Comment bien choisir — Volant moteur$txt$, $txt$<p>Le volant moteur (ou volant bimasse sur les véhicules modernes) stocke l'énergie cinétique entre les impulsions de combustion et lisse les vibrations torsionnelles transmises à la boîte de vitesses. Sur les motorisations diesel post-2000, le volant bimasse remplace le volant monobloc traditionnel en intégrant des amortisseurs à ressorts hélicoïdaux — deux technologies radicalement différentes que l'on ne peut pas confondre lors du remplacement.</p>
<ul>
<li><strong>Volant monobloc ou bimasse</strong> — Le volant monobloc (fonte ou acier) est une pièce rigide adaptée aux moteurs essence et aux diesels jusqu'à fin des années 1990. Le volant bimasse (DMF — Dual Mass Flywheel) comporte deux masses reliées par des ressorts et est obligatoire sur les moteurs diesel à fort couple (à partir de 200 Nm). Ces deux versions ne sont pas interchangeables.</li>
<li><strong>Diamètre extérieur et diamètre de centrage</strong> — Le diamètre de la couronne de démarrage (en contact avec le pignon du démarreur) et le diamètre d'appui du disque d'embrayage doivent correspondre à la millimètre. Un diamètre différent rend le démarrage impossible ou abîme le disque d'embrayage neuf.</li>
<li><strong>Nombre de dents de la couronne de démarrage</strong> — La couronne de démarrage (souvent soudée sur le volant) comporte un nombre de dents précis (exemple : 124, 128 ou 132 dents) dimensionné pour le rapport de réduction du démarreur. Un nombre de dents erroné provoque un bruit de toc lors du démarrage et use le pignon de démarreur.</li>
<li><strong>Référence bimasse et contrôle du jeu angulaire</strong> — Avant de commander un volant bimasse neuf, mesurez le jeu angulaire entre les deux masses sur l'ancien volant : un jeu supérieur à 25-30 mm (mesuré en périphérie) confirme la fin de vie. En dessous de ce seuil, un nettoyage peut suffire sur certaines configurations.</li>
<li><strong>Kit complet volant + embrayage</strong> — Le volant bimasse se remplace systématiquement avec le kit embrayage complet (disque + mécanisme + butée). Les surfaces d'appui du mécanisme d'embrayage sont usinées pour le volant d'origine ; un nouveau mécanisme sur un vieux volant marqué peut provoquer une vibration résiduelle.</li>
<li><strong>Couple de serrage des vis de fixation</strong> — Les vis de fixation du volant au vilebrequin sont serrées à un couple précis (généralement 60 à 100 Nm selon le moteur) avec une séquence angulaire spécifique. Utilisez des vis neuves à chaque montage ; certains constructeurs imposent des vis à usage unique pour ce point de serrage critique.</li>
</ul><p class="mt-4 text-sm"><strong>Pour aller plus loin :</strong> consultez notre <a href="/blog-pieces-auto/guide-achat/volant-moteur">guide d'achat volant moteur</a> — comparatif marques, critères de choix et prix.</p>$txt$, 30, 100, $txt$[{"type": "rag", "ref": "gammes/volant-moteur.md", "field": "mechanical_rules"}, {"type": "rag", "ref": "gammes/volant-moteur.md", "field": "symptoms"}, {"type": "knowledge", "ref": "auto", "field": "selection_criteria"}]$txt$, $txt$content-gen-skill$txt$, $txt$2026-03-01T22:19:30.065953+00:00$txt$, NULL),
    ('413', '577', 'S4_DEPOSE',
     'd64c94dd44ff465cdeea5a17018e1f1f', 'd64c94dd44ff465cdeea5a17018e1f1f', '3b6f1ccd465c8561ec8cf8c7780d85fb',
     $txt$Démontage d'un volant moteur :$txt$, $txt$<p class="text-sm mb-3">📖 Avant de démonter, consultez la <a href="/reference-auto/volant-moteur">fiche technique Volant moteur</a> pour connaître les spécifications.</p>
- Débranchez la&nbsp;<b>batterie</b>.<br>- Levez et calez le véhicule.<br>- Vidangez la boîte de vitesses.<br>- Démontez la&nbsp;<b><a href="/pieces/tringle-de-vitesses-1650.html">tringle de vitesses</a></b>.<br>- Démontez la commande d'embrayage.<br>Note&nbsp;: la commande peut être mécanique par&nbsp;<b>câble d'embrayage</b>&nbsp;ou hydraulique suivant le niveau d'équipement du véhicule. Dans le montage hydraulique seulement le&nbsp;<b>récepteur d'embrayage</b>&nbsp;doit être démontez.<br>- Démontez le&nbsp;<b><a href="/pieces/demarreur-2.html">démarreur #LinkGamme_2#</a></b>.<br>- Démontez les&nbsp;<b><a href="/pieces/cardan #LinkGamme_13#-13.html">cardans</a></b>.<br>- Débranchez les capteurs de boîte de vitesse (capteur de feu de recule, capteur de vitesses, capteur point mort haut...).<br>- Soutenez le moteur avec crique ou un palan ou une chèvre ou barre de fer et un crochet avant de démontez les supports de la boîte de vitesses.<br>- Démontez les&nbsp;<b>supports de la boîte de vitesse</b>.<br>- Démontez les fixations de la boîte de vitesses.<br>- Immobilisez le&nbsp;<b>volant moteur</b>&nbsp;à l'aide d'un outil approprié.<br>- Démontez les vis de fixation du&nbsp;<b>kit d'embrayage</b>&nbsp;sur le&nbsp;<b>volant moteur</b>.<br>- Démontez le <b>mécanisme d'embrayage #LinkGamme_261#</b>&nbsp;et le <b>disque d'embrayage</b>.<br>- Démontez l'outil de fixation du <b>volant moteur</b>.<br>- Démontez le <b>volant moteur</b>.$txt$, 40, 85, $txt$[{"type":"rag","ref":"gammes/volant-moteur.md","field":"diagnostic.causes"}]$txt$, $txt$content-gen-skill$txt$, NULL, NULL),
    ('414', '577', 'S4_REPOSE',
     '905ce38a6fbfae6168e71f9b2b9749f0', 'a2d39f2e91863e39c90f1153fc63ca97', 'c4b76c93c088768c7d068f298db51b2a',
     $txt$Repose et remontage : volant moteur$txt$, $txt$<p>Le remontage du volant moteur conditionne directement le comportement de l'embrayage et l'absence de vibrations en fonctionnement. Deux points critiques doivent être observés sans compromis : l'utilisation de vis de fixation neuves (les écrous ou vis autobloquants existants ne doivent jamais être réutilisés) et la vérification préalable du joint spi de vilebrequin, dont le remplacement est fortement conseillé dès lors que le volant est déposé.</p>
<ol>
  <li>Vérifiez que le <b>volant moteur neuf</b> est strictement identique à celui déposé : type (rigide ou bimasse), nombre de dents de la couronne de démarrage, position du marquage PMH (Point Mort Haut) et géométrie des trous de fixation.</li>
  <li>Inspectez et remplacez si nécessaire le <b>joint spi de vilebrequin</b> arrière (côté volant) : c'est la seule occasion de le faire sans déposer à nouveau la boîte de vitesses. Un spi qui commence à suinter détruira l'embrayage par contamination d'huile.</li>
  <li>Vérifiez l'état du <b>kit d'embrayage</b> (disque, mécanisme, butée) et remplacez-le systématiquement si son kilométrage est supérieur à 100 000 km. Combiner un volant neuf avec un embrayage usé oblige une deuxième intervention coûteuse à court terme.</li>
  <li>Nettoyez le <b>flasque de vilebrequin</b> avec un solvant approprié. La surface de contact doit être parfaitement propre, sans trace d'huile, de griffe ou de corrosion.</li>
  <li>Positionnez le <b>volant moteur</b> sur le vilebrequin en alignant les repères de calage (trou de détrompeur ou marquage PMH) avec les repères correspondants sur le flasque. Sur un volant bimasse, vérifiez que l'amortisseur rotatif n'est pas bloqué avant la mise en place.</li>
  <li>Engagez les <b>vis de fixation neuves</b> à la main sans les serrer. Toutes les vis doivent entrer sans résistance : forcer une vis sur un filetage endommagé causera un desserrage en fonctionnement et une destruction du volant.</li>
  <li>Immobilisez le volant avec l'outil de blocage approprié (outil de calage vilebrequin ou pige de blocage en denture). Serrez les vis dans un ordre en étoile au <b>couple final prescrit</b> par la revue technique (généralement 60 à 90 Nm selon le moteur, avec parfois un angle complémentaire de 30 à 60°).</li>
  <li>Centrez le <b>disque d'embrayage</b> à l'aide d'un centreur d'embrayage avant de poser le mécanisme. Un disque mal centré rend impossible la rentrée de la boîte de vitesses et endommage les cannelures de l'arbre primaire.</li>
  <li>Serrez les vis du <b>mécanisme d'embrayage</b> progressivement et dans l'ordre diagonal prescrit, jusqu'au couple final (typiquement 18 à 25 Nm). Retirez le centreur d'embrayage uniquement après le serrage complet.</li>
  <li>Remontez la boîte de vitesses en la guidant sur l'arbre primaire sans forcer. Ne pas utiliser les vis de fixation pour tirer la boîte vers le moteur : l'arbre primaire doit entrer librement dans le disque d'embrayage.</li>
  <li>Remontez dans l'ordre : les fixations de la boîte au moteur au couple prescrit, les supports de boîte, les cardans, le démarreur, la commande d'embrayage (câble ou récepteur hydraulique).</li>
  <li>Faites l'appoint d'huile de boîte de vitesses avec le grade préconisé. Si le circuit d'embrayage est hydraulique, purgez-le jusqu'à obtenir une pédale ferme et sans jeu mort excessif.</li>
  <li>Rebranchez la batterie, démarrez le moteur. Contrôlez le passage des rapports à froid puis à température de fonctionnement. Vérifiez l'absence de vibration au ralenti et à l'accélération, caractéristique d'un défaut de centrage ou d'un balourd de volant.</li>
</ol>
$txt$, 45, 100, $txt$[{"type":"rag","ref":"gammes/volant-moteur.md","field":"diagnostic.symptoms+rendering.faq+selection.criteria"}]$txt$, $txt$conseil-batch-agent$txt$, $txt$2026-03-02T00:34:53.466832+00:00$txt$, NULL),
    ('conseil-577-S6', '577', 'S6',
     '6c5222028cbfaa52bacc04457713e766', '6c5222028cbfaa52bacc04457713e766', 'cfc1d4d09154401bbd908a25d950f05d',
     $txt$Vérifications après remplacement — Volant moteur$txt$, $txt$<p>Le remplacement d'un volant moteur (bi-masse ou monobloc) est une opération majeure qui intervient souvent en même temps que le kit d'embrayage. Les vérifications post-montage visent à confirmer la disparition des bruits, l'absence de vibrations résiduelles et le correct accouplement entre le volant et le disque d'embrayage.</p>
<ul>
<li><strong>Contrôle du couple de serrage des vis de fixation du volant</strong> : les vis fixant le volant moteur au vilebrequin ont des couples précis (typiquement 60 à 100 Nm selon le moteur, parfois avec angulaire supplémentaire de +45° à +90°). Vérifier que toutes les vis ont été serrées en étoile en au moins 2 passes et que le frein-filet constructeur a été appliqué si requis.</li>
<li><strong>Test de silence au ralenti moteur chaud</strong> : le bruit de claquement ou cognement au ralenti qui caractérisait le volant bi-masse usé doit avoir complètement disparu. Moteur à température normale (aiguille stabilisée) et ralenti entre 750 et 850 tr/min, écouter attentivement en conditions statiques fenêtres ouvertes.</li>
<li><strong>Test de vibrations au volant de direction</strong> : conduire à 50 et 80 km/h en terrain plat — les vibrations anormales transmises au volant de direction qui signalaient un déséquilibre du volant moteur doivent avoir disparu. Une vibration résiduelle peut indiquer que le nouveau volant n'a pas été rebalancé avec son kit d'embrayage.</li>
<li><strong>Contrôle de la douceur d'embrayage</strong> : effectuer une dizaine de démarrages en côte légère. La prise d'embrayage doit être progressive et sans accrochage ni vibration, confirmant que le disque d'embrayage s'engage correctement sur les tétons du volant neuf.</li>
<li><strong>Absence de craquement au démarrage ou à l'arrêt du moteur</strong> : écouter attentivement lors de la coupure moteur — un volant bi-masse neuf ne doit produire aucun craquement sec lors de la décélération du vilebrequin jusqu'à l'arrêt complet. Un craquement persistant révèle un mauvais positionnement ou un montage du disque d'embrayage à l'envers.</li>
<li><strong>Vérification de l'absence de fuite d'huile vilebrequin</strong> : après le premier trajet de 30 km, inspecter le carter embrayage par dessous. Toute trace d'huile neuve signale que le joint spi de vilebrequin (côté boîte) a été endommagé lors de la dépose du volant et doit être remplacé avant que l'huile ne contamine le disque d'embrayage neuf.</li>
<li><strong>Test du capteur d'impulsion (PMH)</strong> : si le volant remplacé porte la couronne dentée utilisée par le capteur de position vilebrequin, connecter un outil OBD et vérifier l'absence de code P0335 (signal capteur PMH) qui indiquerait un jeu excessif ou un mauvais positionnement de la roue phonique.</li>
</ul>$txt$, 65, 100, $txt$[{"type":"rag","ref":"gammes/volant-moteur.md","field":"maintenance.good_practices"}]$txt$, $txt$content-gen-skill$txt$, $txt$2026-03-01T17:44:32.769682+00:00$txt$, NULL),
    ('conseil-577-S7-1771509197693', '577', 'S7',
     'b41c59a826b90ec2b00127c5fd4e1414', 'b41c59a826b90ec2b00127c5fd4e1414', 'ea4d28f744f8c983f7ef05071bb3e624',
     $txt$Pièces à contrôler et à remplacer avec les volant moteur :$txt$, $txt$<div class="faq-section" itemscope itemtype="https://schema.org/FAQPage"><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Quel est le prix d'un volant moteur ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Le prix varie selon le véhicule et la marque. Utilisez notre sélecteur pour trouver le volant moteur compatible avec votre véhicule et comparer les tarifs des différents équipementiers.</p></div></div><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Comment savoir si mon volant moteur est à changer ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Les signes d'usure les plus courants sont détaillés dans la section diagnostic ci-dessus. En cas de doute, faites contrôler la pièce par un professionnel.</p></div></div><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Peut-on rouler avec un volant moteur défaillant ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Cela dépend de la gravité du dysfonctionnement et du rôle de la pièce dans la sécurité du véhicule. Consultez la section symptômes pour évaluer l'urgence du remplacement.</p></div></div></div><hr>- <b><a href="/pieces/butee-d-embrayage">butée d'embrayage</a></b><br>- <b><a href="/pieces/cable-d-embrayage">câble d'embrayage</a></b><br>- <b><a href="/pieces/capteur-impulsion">capteur impulsion #LinkGamme_4813#</a></b><br>- <b><a href="/pieces/demarreur">démarreur</a></b><br>- <b><a href="/pieces/emetteur-d-embrayage">émetteur d'embrayage</a></b><br>- <b><a href="/pieces/kit-d-embrayage">kit d'embrayage</a></b><br>- <b><a href="/pieces/recepteur-d-embrayage">récepteur d'embrayage</a></b>$txt$, 80, 100, $txt$[{"type":"rag","ref":"gammes/volant-moteur.md","field":"domain.related_parts"}]$txt$, $txt$content-gen-skill$txt$, NULL, NULL),
    ('conseil-577-S8-1771509197732', '577', 'S8',
     '0089d50cad586673c8ca3b38463325d4', '0089d50cad586673c8ca3b38463325d4', 'dfa45aee0932f67d827d119d352c3523',
     $txt$Questions fréquentes sur les volant moteur :$txt$, $txt$<details><summary><b>Comment choisir Volant moteur compatible avec mon véhicule ?</b></summary><p>Renseignez marque, modèle, type moteur et année, puis vérifiez la référence</p></details>
<details><summary><b>Quand remplacer Volant moteur ?</b></summary><p>En cas de bruit de claquement ou cognement au ralenti ou de dégradation</p></details>
<details><summary><b>Puis-je monter Volant moteur sans vérification atelier ?</b></summary><p>Le montage peut exiger contrôles de couple, alignement et références.</p></details>$txt$, 85, 100, $txt$[{"type":"rag","ref":"gammes/volant-moteur.md","field":"rendering.faq"}]$txt$, $txt$content-gen-skill$txt$, NULL, NULL)
    ) AS c(id, pg, section, initiale, normalisee, finale, v_title, v_content, v_order, v_quality_score, v_sources, v_enriched_by, v_enriched_at, v_pack_level)
    LOOP
      SELECT * INTO STRICT v_ligne FROM public.__seo_gamme_conseil
       WHERE sgc_pg_id = r.pg AND sgc_section_type = r.section;
      v_signature := md5(concat_ws(chr(31),
        coalesce(v_ligne.sgc_title::text, '<NULL>'),
        coalesce(v_ligne.sgc_content::text, '<NULL>'),
        coalesce(v_ligne.sgc_order::text, '<NULL>'),
        coalesce(v_ligne.sgc_quality_score::text, '<NULL>'),
        coalesce(v_ligne.sgc_sources::text, '<NULL>'),
        coalesce(v_ligne.sgc_enriched_by::text, '<NULL>'),
        coalesce(v_ligne.sgc_enriched_at::text, '<NULL>'),
        coalesce(v_ligne.sgc_pack_level::text, '<NULL>')));
      IF v_ligne.sgc_id IS DISTINCT FROM r.id OR
         (v_present AND v_signature <> r.finale) OR
         (NOT v_present AND v_signature NOT IN (r.initiale, r.normalisee)) THEN
        RAISE EXCEPTION 'R3 % % : version inattendue, vérifier les prérequis', r.pg, r.section;
      END IF;
      IF v_pass = 2 THEN
        UPDATE public.__seo_gamme_conseil
           SET sgc_title = r.v_title::text,
           sgc_content = r.v_content::text,
           sgc_order = r.v_order::integer,
           sgc_quality_score = r.v_quality_score::smallint,
           sgc_sources = r.v_sources::text,
           sgc_enriched_by = r.v_enriched_by::text,
           sgc_enriched_at = r.v_enriched_at::timestamptz,
           sgc_pack_level = r.v_pack_level::text
         WHERE sgc_id = r.id AND sgc_pg_id = r.pg AND sgc_section_type = r.section;
        IF NOT FOUND THEN RAISE EXCEPTION 'Section absente %', r.id; END IF;
      END IF;
    END LOOP;
    IF v_pass = 1 AND v_present <> v_retour THEN RETURN; END IF;
    IF v_pass = 2 THEN
      v_kit := CASE WHEN v_retour THEN v_kit_initial ELSE v_kit_final END;
      UPDATE public.__blog_advice
         SET ba_title = v_kit->>'ba_title',
             ba_h1 = v_kit->>'ba_h1',
             ba_descrip = v_kit->>'ba_descrip',
             ba_h2 = v_kit->>'ba_h2',
             ba_preview = v_kit->>'ba_preview',
             ba_content = v_kit->>'ba_content',
             ba_cta_anchor = v_kit->>'ba_cta_anchor'
       WHERE ba_id = '33' AND ba_pg_id = '479';
      IF NOT FOUND THEN RAISE EXCEPTION 'R3 479 : article absent'; END IF;
      UPDATE public.__seo_r3_keyword_plan
         SET skp_seo_brief = skp_seo_brief || (CASE WHEN v_retour THEN v_avant ELSE v_apres END)
       WHERE skp_id = 66 AND skp_pg_id = 577;
      DELETE FROM public.__blog_advice WHERE ba_id = '103' AND ba_pg_id = '577';
      IF NOT FOUND THEN RAISE EXCEPTION 'R3 577 : échec sur le billet'; END IF;
    END IF;
  END LOOP;
END;
$volant$;
