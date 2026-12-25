-- Retour arrière du mandat NU, disque de frein (gamme 82) : remet les textes d'origine à l'octet près.
-- À passer à la main seulement. S'arrête sans rien écrire si la ligne a changé depuis.

DO $nu_disque_de_frein_retour$
DECLARE
  v_total  constant integer := 1;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  -- Empreinte : md5 des cinq textes, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  CREATE TEMP TABLE nu_disque_de_frein_retour (sg_id text, sg_pg_id text, md5_avant text, md5_apres text, sg_content text, sg_title text, sg_descrip text, sg_title_draft text, sg_descrip_draft text, PRIMARY KEY (sg_id, sg_pg_id)) ON COMMIT DROP;
  INSERT INTO nu_disque_de_frein_retour (sg_id, sg_pg_id, md5_avant, md5_apres, sg_content, sg_title, sg_descrip, sg_title_draft, sg_descrip_draft) VALUES
    ('19', '82', '387ab17a92cbe0c2b2ca6839837c45e8', 'b0d97e77019bded9f150cd61a6139dfe',
     $nu_txt$<h2>Disque de frein voiture : rôle, types et références compatibles</h2>
<p>Le <strong>disque de frein</strong> est le plateau métallique fixé au moyeu de roue contre lequel les plaquettes de frein exercent une pression pour ralentir le véhicule. En transformant l'énergie cinétique en chaleur par friction, il assure un freinage <strong>stable et répétable</strong> sur chaque essieu. Les disques avant absorbent environ 70 % de l'effort de freinage et chauffent bien davantage que les disques arrière — c'est pourquoi ils sont presque toujours ventilés, tandis que l'arrière peut être plein selon le modèle.</p>
<p>Un disque usé ou voilé allonge la distance de freinage, transmet des vibrations au volant et détruit prématurément les plaquettes neuves. Sa durée de vie moyenne est de <strong>60 000 à 80 000 km</strong> en usage mixte, mais peut varier selon le style de conduite et le poids du véhicule. Chez AutoMecanik, nous proposons plus de <strong>137 000 références</strong> de disques de frein — sélectionnez votre véhicule pour afficher uniquement les pièces 100 % compatibles.</p>

<h2>Disque de frein : trouvez la référence compatible avec votre véhicule</h2>
<p>Chaque véhicule utilise des disques de frein aux <strong>dimensions, épaisseur et type spécifiques</strong>. Un même modèle peut avoir des diamètres différents selon la motorisation, le millésime ou l'étrier installé en usine. C'est pourquoi il est indispensable de sélectionner votre marque, modèle et motorisation exacte avant de commander.</p>
<ul>
<li><strong>Essieu</strong> : avant (ventilé standard, 70 % de l'effort de freinage) ou arrière (plein ou ventilé selon le véhicule)</li>
<li><strong>Type</strong> : plein, ventilé, perforé (sport/circuit) ou rainuré (sport/utilitaire chargé)</li>
<li><strong>Diamètre et épaisseur</strong> : spécifiques au véhicule, imposés par le constructeur</li>
<li><strong>Bague ABS</strong> : certains véhicules nécessitent une bague ABS intégrée au disque — notre sélecteur le détecte automatiquement</li>
<li><strong>Traitement anti-corrosion</strong> : recommandé si le véhicule stationne souvent à l'extérieur (couche protectrice sur les surfaces non-frottantes)</li>
</ul>
<p>Toujours commander par <strong>paire</strong> sur le même essieu. Un disque neuf d'un côté et un disque usé de l'autre crée un déséquilibre de freinage dangereux qui fait tirer le véhicule d'un côté.</p>

<h2>Marques de disques de frein : Brembo, ATE, TRW, Bosch</h2>
<p>Le choix de la marque impacte directement la <strong>résistance thermique</strong>, la longévité et le confort de freinage. Toutes les références vendues sur AutoMecanik sont conformes à la norme <strong>ECE R90</strong>, garantissant des performances proches de l'équipement d'origine constructeur.</p>
<ul>
<li><strong>Brembo</strong> — Marque premium italienne, référence en compétition et première monte. Disques traités anti-corrosion UV, tolérances de fabrication serrées. Idéal pour les conducteurs exigeants.</li>
<li><strong>ATE</strong> — Équipementier OE allemand (groupe Continental). Spécialiste du disque ventilé haute performance. Fournisseur d'origine de nombreux constructeurs allemands (BMW, Mercedes, VW).</li>
<li><strong>TRW</strong> — Leader mondial du freinage OE. Gamme complète couvrant 98 % du parc européen. Disques robustes à prix compétitif.</li>
<li><strong>Bosch</strong> — Équipementier généraliste premium. Disques à couche anti-corrosion, bonne tenue dans le temps. 9 000+ références disponibles.</li>
<li><strong>Valeo</strong> — Équipementier français, bon rapport qualité-prix. Gamme étendue pour les véhicules français et européens.</li>
<li><strong>Ferodo</strong> — Inventeur historique de la garniture de frein. Disques et plaquettes conçus pour fonctionner ensemble.</li>
</ul>
<p>Pour un usage quotidien, les disques TRW ou Bosch offrent un excellent rapport qualité-prix. Pour la conduite sportive ou le remorquage, privilégiez Brembo ou ATE performance. En savoir plus sur les <a href="/reference-auto/disque-de-frein">spécifications techniques du disque de frein</a>.</p>

<h2>Disque de frein prix : fourchettes selon le type et la marque</h2>
<p>Le prix d'un disque de frein varie de <strong>31 € à 145 € l'unité</strong> selon la marque, le type et le véhicule. En comptant la paire (obligatoire), le budget se situe entre 62 € et 290 € par essieu :</p>
<ul>
<li><strong>Usage urbain / standard</strong> : 31 à 60 € l'unité — disques ventilés ou pleins de marques TRW, Valeo ou NK. Adaptés à la conduite quotidienne.</li>
<li><strong>Haute capacité / montagne</strong> : 60 à 100 € l'unité — disques renforcés ou traités anti-corrosion (Bosch, ATE). Pour véhicules lourds ou descentes prolongées.</li>
<li><strong>Sport / performance</strong> : 100 à 145 € l'unité — disques perforés ou rainurés haute température (Brembo, Ferodo). Pour conduite sportive ou circuit.</li>
</ul>
<p>Ajoutez 100 à 200 € de main-d'œuvre si vous passez par un garage. Pensez à vérifier vos <a href="/pieces/plaquette-de-frein-402.html">plaquettes de frein</a> au même moment : des disques neufs avec des plaquettes usées ne freinent pas correctement. Le remplacement conjoint est fortement recommandé.</p>

<h2>Types de disques de frein : plein, ventilé, perforé et rainuré</h2>
<p>Le type de disque est déterminé par le constructeur en fonction du poids du véhicule, de la puissance moteur et de la position (avant ou arrière). Voici les 4 types principaux :</p>
<ul>
<li><strong>Disque plein</strong> — Utilisé principalement à l'arrière ou sur les petits véhicules. Construction simple, moins cher. Suffisant pour un effort de freinage modéré.</li>
<li><strong>Disque ventilé</strong> — Le standard pour l'avant. Deux plateaux séparés par des ailettes internes qui évacuent la chaleur. Résistance au fading supérieure. Équipe la majorité des véhicules modernes.</li>
<li><strong>Disque perforé</strong> — Disque ventilé avec des trous traversants. Évacue les gaz de friction et l'eau. Utilisé en compétition ou conduite sportive. Plus cher et usure des plaquettes légèrement accélérée.</li>
<li><strong>Disque rainuré</strong> — Disque avec des rainures en surface qui évacuent les résidus de garniture. Utilisé sur les utilitaires chargés ou les véhicules sportifs. Combinable avec la ventilation.</li>
</ul>
<p><strong>Attention :</strong> ne confondez pas le disque de frein avec le <a href="/pieces/machoires-de-frein-70.html">tambour de frein</a> (système fermé avec mâchoires internes) ni avec la <a href="/pieces/plaquette-de-frein-402.html">plaquette de frein</a> (la garniture qui frotte contre le disque, pas le disque lui-même). Consultez notre <a href="/blog-pieces-auto/guide-achat/disque-de-frein">guide d'achat disques de frein</a> pour choisir le bon type.</p>

<h2>Commander vos disques de frein en stock — livraison rapide</h2>
<p>Toutes nos pièces sont expédiées depuis la France. Les commandes passées avant 15h sont expédiées le jour même pour une <strong>livraison sous 24 à 48h</strong>. Vous bénéficiez de 30 jours pour retourner une pièce non montée.</p>
<p>Le processus est simple : sélectionnez votre véhicule, choisissez l'essieu (avant ou arrière), comparez les marques et ajoutez au panier. Toujours commander par paire pour le même essieu. Notre <a href="/blog-pieces-auto/conseils/comment-changer-un-disque-de-frein">guide conseils disques de frein</a> vous accompagne pour le remplacement.</p>
<p>Si vous changez vos disques, vérifiez aussi l'état de l'<a href="/pieces/etrier-de-frein-78.html">étrier de frein</a> et du <a href="/pieces/flexible-de-frein-83.html">flexible de frein</a>. Un étrier grippé détruit un disque neuf en quelques milliers de kilomètres.</p>

<h2>Questions fréquentes sur les disques de frein</h2>
<details><summary>Faut-il changer les disques et les plaquettes ensemble ?</summary>
<p>Oui dans la plupart des cas. Des plaquettes neuves sur des disques usés ne freinent pas de manière optimale — le contact est irrégulier. Prévoyez le remplacement conjoint pour un freinage homogène dès le premier kilomètre.</p>
</details>
<details><summary>Disque plein ou ventilé : lequel choisir ?</summary>
<p>Pour l'avant, ventilé (standard sur la quasi-totalité des véhicules). Pour l'arrière, respectez le type d'origine de votre véhicule. Notre sélecteur indique automatiquement le bon type après sélection de votre motorisation.</p>
</details>
<details><summary>Combien de temps durent les disques de frein ?</summary>
<p>En moyenne 60 000 à 80 000 km en usage mixte. La durée de vie dépend du poids du véhicule, du style de conduite et de la qualité des plaquettes utilisées. Contrôle visuel recommandé tous les 15 000 km ou à chaque changement de plaquettes.</p>
</details>
<details><summary>Quelle différence entre un disque à 30 € et un à 100 € ?</summary>
<p>Le prix reflète la qualité des matériaux (fonte grise vs alliages), la précision de fabrication (tolérances, équilibrage) et les traitements de surface (anti-corrosion). Un disque de marque reconnue offre un freinage plus constant, moins de vibrations et une meilleure durée de vie.</p>
</details>
<details><summary>Peut-on changer ses disques de frein soi-même ?</summary>
<p>Le remplacement est accessible à un bricoleur équipé (cric, chandelles, clé dynamométrique, pied à coulisse). Comptez 1 à 2 heures par essieu. Le freinage est un élément de sécurité critique : en cas de doute, confiez le montage à un professionnel. Prévoyez 200 km de rodage avec freinages progressifs.</p>
</details>
<details><summary>Faut-il changer les 2 disques en même temps ?</summary>
<p>Oui, toujours par paire sur le même essieu. Un disque neuf d'un côté et un disque usé de l'autre crée un déséquilibre de freinage qui fait tirer le véhicule latéralement — dangereux en situation d'urgence.</p>
</details>$nu_txt$,
     'Disques de frein : sélectionnez votre véhicule | AutoMecanik',
     'Disques de frein : sélectionnez votre véhicule pour voir uniquement les références 100% compatibles. Ventilé ou plein, avant ou arrière. Livraison 24-48h.',
     'Disque de frein | Brembo, ATE, TRW, Bosch | AutoMecanik',
     'Disque de frein dès 31€. Brembo, ATE, TRW — 137 000+ références compatibles. Sélectionnez votre véhicule. En stock, livraison 24-48h.');

  PERFORM 1 FROM public.__seo_gamme g JOIN nu_disque_de_frein_retour t ON g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id FOR UPDATE OF g;

  SELECT count(*) FILTER (WHERE md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = t.md5_apres)
    INTO v_avant, v_apres
    FROM nu_disque_de_frein_retour t JOIN public.__seo_gamme g ON g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id;

  IF v_apres = v_total THEN
    RAISE NOTICE 'mandat NU disque_de_frein (retour) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat NU disque_de_frein (retour) : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  SELECT jsonb_object_agg(g.sg_id, to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft') INTO v_reste
    FROM public.__seo_gamme g JOIN nu_disque_de_frein_retour t ON g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id;

  UPDATE public.__seo_gamme g
     SET sg_content = t.sg_content, sg_title = t.sg_title, sg_descrip = t.sg_descrip, sg_title_draft = t.sg_title_draft, sg_descrip_draft = t.sg_descrip_draft
    FROM nu_disque_de_frein_retour t
   WHERE g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat NU disque_de_frein (retour) : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  SELECT count(*) INTO v_apres FROM nu_disque_de_frein_retour t JOIN public.__seo_gamme g ON g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id WHERE md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat NU disque_de_frein (retour) : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(g.sg_id, to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft') FROM public.__seo_gamme g JOIN nu_disque_de_frein_retour t ON g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id) THEN
    RAISE EXCEPTION 'mandat NU disque_de_frein (retour) : une autre colonne a changé';
  END IF;
END
$nu_disque_de_frein_retour$;
