-- =============================================================================
-- Retour arrière : 20261226_seo_r1_plaquette_de_frein_texte_corrige_mandat_nx.sql
--              À la main, jamais automatique.
-- =============================================================================
-- Remet le texte de la 402 tel que le lot transversal NU l'a laissé, et l'ancien guide.
-- Si ce lot n'était pas passé avant, la 402 garde donc ses seules corrections (livraison, « fading »).
-- GARDE : seulement si le texte et le guide sont ceux du mandat NX ; sinon erreur, rien n'est écrit.
-- =============================================================================

DO $nx_r1_retour$
DECLARE
  c_avant   constant text[] := ARRAY['932939b5ed1bcd1f6bd8da56260e0eed'];
  c_apres   constant text := '56a1ac437cec00cd203d5ef9824b995c';
  c_guide_avant constant text := 'b7dd679b606a9c48624f0d2be2a5510d';
  c_guide_apres constant text := '8222794f63e8cc54d3526741d31262cd';
  v_texte   text;
  v_guide   text;
  v_rows    integer;
  v_reste   jsonb;
  v_reste_guide jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))), to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = '52' AND g.sg_pg_id = '402' FOR UPDATE;
  SELECT md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2))), to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_updated_at' INTO v_guide, v_reste_guide
    FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '402' FOR UPDATE;

  IF v_texte = c_apres AND v_guide = c_guide_apres THEN
    RAISE NOTICE 'mandat NX plaquette_de_frein R1 (retour) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS NULL OR v_guide IS NULL OR NOT (v_texte = ANY (c_avant)) OR v_guide <> c_guide_avant THEN
    RAISE EXCEPTION 'mandat NX plaquette_de_frein R1 (retour) : texte (%) ou guide (%) inattendu ; rien n''est écrit', v_texte, v_guide;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_content = $nx_txt$<h2>Plaquette de frein voiture : rôle, types et références compatibles</h2>
<p>La <strong>plaquette de frein</strong> est la garniture de friction pressée contre le disque par l'étrier hydraulique pour ralentir le véhicule de manière progressive et répétable. C'est un élément de <strong>sécurité critique</strong> : lorsqu'elle est usée, la distance de freinage s'allonge dangereusement et le disque de frein peut être endommagé de manière irréversible. Sur votre véhicule, les plaquettes avant absorbent environ 70 % de l'effort de freinage, tandis que les plaquettes arrière assurent la stabilité directionnelle. Elles se vendent par jeu de 4 — soit un essieu complet — et doivent être remplacées entre <strong>30 000 et 50 000 km</strong> selon le style de conduite et le type de garniture.</p>
<p>Chez AutoMecanik, nous proposons plus de <strong>148 000 références</strong> de plaquettes de frein issues des meilleurs équipementiers : <strong>BOSCH</strong>, <strong>TRW</strong>, <strong>BREMBO</strong>, ATE, Ferodo, Textar. Sélectionnez votre véhicule dans le sélecteur ci-dessus pour afficher uniquement les plaquettes 100 % compatibles avec votre montage.</p>

<h2>Plaquette de frein : trouvez la référence compatible avec votre véhicule</h2>
<p>Chaque véhicule utilise des plaquettes de frein aux <strong>dimensions et spécifications spécifiques</strong>. Un même modèle — par exemple une Peugeot 308 ou une Renault Clio 4 — peut avoir plusieurs montages différents selon la motorisation, l'année de production et le type d'étrier installé en usine. C'est pourquoi il est indispensable de sélectionner votre marque, modèle et motorisation exacte avant de commander.</p>
<ul>
<li><strong>Essieu concerné</strong> : avant (supporte 70 % de l'effort de freinage) ou arrière (stabilité)</li>
<li><strong>Dimensions et référence OE</strong> : propres au véhicule et à l'étrier de frein</li>
<li><strong>Matériau de garniture</strong> : semi-métallique (polyvalent), céramique (silencieux, peu de poussière) ou organique (souple, confort)</li>
<li><strong>Présence d'un capteur d'usure</strong> : certains véhicules sont équipés d'un témoin électronique intégré à la plaquette</li>
</ul>
<p>Notre sélecteur filtre automatiquement parmi les 148 000+ références pour ne vous montrer que les plaquettes <strong>compatibles à 100 %</strong> avec votre véhicule. Vous commandez en toute confiance.</p>

<h2>Marques de plaquettes de frein : BOSCH, TRW, BREMBO</h2>
<p>Le choix de la marque impacte directement la <strong>performance de freinage</strong>, la longévité et le confort. Toutes les plaquettes vendues sur AutoMecanik sont conformes à la norme <strong>ECE R90</strong>, qui garantit des performances de freinage proches de l'équipement d'origine constructeur.</p>
<ul>
<li><strong>BOSCH</strong> — 9 325 références disponibles. Équipementier première monte pour de nombreux constructeurs européens. Garnitures polyvalentes, bon compromis silence et performance.</li>
<li><strong>TRW</strong> — 7 437 références. Spécialiste du freinage OE, fournisseur historique de constructeurs allemands. Plaquettes robustes, faible usure des disques.</li>
<li><strong>BREMBO</strong> — 5 159 références. Marque premium italienne, référence en compétition automobile. Performance maximale, résistance aux hautes températures.</li>
<li><strong>ATE</strong> — Équipementier OE allemand (groupe Continental). Plaquettes céramiques silencieuses, idéales pour la conduite urbaine.</li>
<li><strong>Ferodo</strong> — Inventeur historique de la garniture de frein. Gamme étendue couvrant du standard au sport.</li>
<li><strong>Textar</strong> — Premier fabricant mondial de plaquettes OE. Qualité identique à la pièce d'origine.</li>
</ul>
<p>Pour un usage quotidien en ville, les plaquettes BOSCH ou TRW offrent un excellent rapport qualité-prix. Pour la conduite sportive ou le remorquage, privilégiez BREMBO ou Ferodo haute capacité. En savoir plus sur les <a href="/reference-auto/plaquette-de-frein">spécifications techniques des plaquettes de frein</a>.</p>

<h2>Plaquette de frein prix : fourchettes selon le type et la marque</h2>
<p>Le prix d'un jeu de plaquettes de frein (4 plaquettes, 1 essieu) varie de <strong>20 € à 120 €</strong> selon la marque, le matériau et le véhicule :</p>
<ul>
<li><strong>Usage urbain / standard</strong> : 20 à 50 € le jeu — plaquettes semi-métalliques ou organiques de marques comme BOSCH, Valeo ou Ridex</li>
<li><strong>Haute capacité / montagne</strong> : 50 à 80 € le jeu — garnitures renforcées pour véhicules lourds ou conduite en descente prolongée (TRW, ATE)</li>
<li><strong>Sport / performance</strong> : 80 à 120 € le jeu — matériaux haute température, résistance à la perte d'efficacité à chaud (BREMBO, Ferodo Racing)</li>
</ul>
<p>Un jeu de plaquettes avant coûte généralement plus cher que l'arrière, car les dimensions sont plus grandes et les sollicitations plus intenses. Pensez à vérifier l'état de vos <a href="/pieces/disque-de-frein-82.html">disques de frein</a> au même moment : des plaquettes neuves sur des disques usés ne freinent pas correctement.</p>

<h2>Types de plaquettes de frein : semi-métallique, céramique et organique</h2>
<p>Il existe principalement trois types de garnitures, chacune adaptée à un usage spécifique :</p>
<ul>
<li><strong>Plaquettes semi-métalliques</strong> — Les plus polyvalentes. Composées de fibres métalliques et de résine, elles offrent un bon freinage à toutes les températures. Idéales pour un usage mixte (ville + route). Légèrement bruyantes à froid.</li>
<li><strong>Plaquettes céramiques</strong> — Silencieuses et peu génératrices de poussière sur les jantes. Performantes en conduite urbaine. Prix plus élevé, mais durée de vie supérieure. Moins efficaces sous très haute température.</li>
<li><strong>Plaquettes organiques</strong> — Composées de fibres naturelles (kevlar, verre, carbone). Freinage souple et progressif, idéal pour le confort. Usure plus rapide que les semi-métalliques.</li>
</ul>
<p><strong>Attention :</strong> ne confondez pas la plaquette de frein avec le <a href="/pieces/disque-de-frein-82.html">disque de frein</a> (le plateau métallique fixé au moyeu) ni avec la <a href="/pieces/machoires-de-frein-70.html">mâchoire de frein</a> (spécifique au système à tambour, pas au système à disque). Consultez notre <a href="/blog-pieces-auto/guide-achat/plaquette-de-frein">guide d'achat plaquettes de frein</a> pour approfondir.</p>

<h2>Commander vos plaquettes de frein en stock</h2>
<p>Les délais de livraison sont indiqués sur la <a href="/legal/shipping">page Livraison</a>. Vous bénéficiez de 30 jours pour retourner une pièce non montée.</p>
<p>Le processus est simple : sélectionnez votre véhicule, choisissez l'essieu (avant ou arrière), comparez les marques disponibles et ajoutez au panier. Si vous avez un doute sur la référence, notre <a href="/blog-pieces-auto/conseils/comment-changer-un-plaquette-de-frein">guide conseils plaquettes de frein</a> vous accompagne pas à pas.</p>
<p>Nous recommandons de toujours commander un jeu complet par essieu (4 plaquettes). Mélanger des garnitures de matériaux différents sur un même essieu déséquilibre le freinage et peut provoquer un tirage latéral dangereux.</p>

<h2>Questions fréquentes sur les plaquettes de frein</h2>
<details><summary>Faut-il changer les 4 plaquettes en même temps ?</summary>
<p>On remplace les plaquettes par essieu (les 4 d'un même essieu). Il n'est pas nécessaire de changer avant et arrière simultanément, sauf si les deux sont usés. Contrôlez toujours l'épaisseur des deux côtés avant de commander.</p>
</details>
<details><summary>Plaquettes céramiques ou semi-métalliques : que choisir ?</summary>
<p>Les céramiques sont plus silencieuses et génèrent moins de poussière sur les jantes. Les semi-métalliques offrent un meilleur freinage à haute température (descentes, autoroute). Pour un usage urbain standard, les deux conviennent. Privilégiez le céramique si le bruit vous gêne.</p>
</details>
<details><summary>Combien de temps durent les plaquettes de frein ?</summary>
<p>Entre 30 000 et 50 000 km en usage mixte. La durée de vie dépend du style de conduite, du poids du véhicule et du type de garniture. En conduite urbaine intensive avec freinages fréquents, l'usure peut être 30 % plus rapide.</p>
</details>
<details><summary>Peut-on changer ses plaquettes de frein soi-même ?</summary>
<p>Le remplacement est accessible à un bricoleur équipé (cric, chandelles, clé dynamométrique). Comptez 30 minutes à 1 heure par essieu. Cependant, le freinage est un élément de sécurité critique : en cas de doute, confiez le montage à un professionnel.</p>
</details>
<details><summary>Quel est le prix d'un changement de plaquettes de frein ?</summary>
<p>Le jeu de plaquettes coûte entre 20 et 120 € selon la marque et le type. Ajoutez 40 à 80 € de main-d'œuvre en garage. Soit un budget total de 60 à 200 € par essieu, pièces et pose comprises.</p>
</details>$nx_txt$,
    sg_title = 'Plaquette de frein : sélectionnez votre véhicule | AutoMecanik',
    sg_descrip = 'Plaquette de frein : sélectionnez votre véhicule pour voir uniquement les références 100% compatibles.',
    sg_title_draft = 'Plaquette de frein | BOSCH, TRW, BREMBO | AutoMecanik',
    sg_descrip_draft = 'Plaquette de frein dès 20€ le jeu. BOSCH, TRW, BREMBO — 148 000+ références compatibles. Sélectionnez votre véhicule. En stock.'
   WHERE g.sg_id = '52' AND g.sg_pg_id = '402';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat NX plaquette_de_frein R1 (retour) : % ligne(s) de texte écrite(s) au lieu de 1', v_rows;
  END IF;

  UPDATE public.__seo_r1_gamme_slots s SET
    r1s_hero_subtitle = 'Trouvez votre Plaquette de frein au meilleur prix',
    r1s_safe_table_rows = $nx_txt$[{"element": "Essieu concerné", "howToCheck": "Avant (supporte 70% de l'effort de freinage) ou arrière — vérifier l'essieu exact via le sélecteur véhicule avant commande"}, {"element": "Matériau de la garniture", "howToCheck": "Semi-métallique (polyvalent), céramique (silencieux, peu de poussière) ou organique (confort) — le sélecteur indique les options disponibles pour votre véhicule"}, {"element": "Homologation ECE R90", "howToCheck": "Vérifier que les plaquettes portent l'homologation ECE R90 — performances de freinage proches de l'équipement d'origine garanties"}, {"element": "Commander par jeu de 4", "howToCheck": "Toujours commander 1 jeu complet de 4 plaquettes (1 essieu) — ne pas remplacer les plaquettes d'un seul côté"}, {"element": "Équipementier", "howToCheck": "Brembo, ATE et Ferodo en premium, TRW et Bosch couvrent l'ensemble du parc européen"}]$nx_txt$::jsonb,
    r1s_family_cross_sell_intro = ''
   WHERE s.r1s_pg_id = '402';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat NX plaquette_de_frein R1 (retour) : % ligne(s) de guide écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '52' AND g.sg_pg_id = '402' AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = c_apres)
     OR NOT EXISTS (SELECT 1 FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '402' AND md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2))) = c_guide_apres) THEN
    RAISE EXCEPTION 'mandat NX plaquette_de_frein R1 (retour) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' FROM public.__seo_gamme g WHERE g.sg_id = '52' AND g.sg_pg_id = '402')
     OR v_reste_guide IS DISTINCT FROM (SELECT to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '402') THEN
    RAISE EXCEPTION 'mandat NX plaquette_de_frein R1 (retour) : une autre colonne a changé';
  END IF;
END
$nx_r1_retour$;
