-- Retour arrière du mandat NU, filtre à huile (gamme 7) : remet les textes d'origine à l'octet près.
-- À passer à la main seulement. S'arrête sans rien écrire si la ligne a changé depuis.

DO $nu_filtre_a_huile_retour$
DECLARE
  v_total  constant integer := 1;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  -- Empreinte : md5 des cinq textes, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  CREATE TEMP TABLE nu_filtre_a_huile_retour (sg_id text, sg_pg_id text, md5_avant text, md5_apres text, sg_content text, sg_title text, sg_descrip text, sg_title_draft text, sg_descrip_draft text, PRIMARY KEY (sg_id, sg_pg_id)) ON COMMIT DROP;
  INSERT INTO nu_filtre_a_huile_retour (sg_id, sg_pg_id, md5_avant, md5_apres, sg_content, sg_title, sg_descrip, sg_title_draft, sg_descrip_draft) VALUES
    ('4', '7', '47e1220e8419bb7881fd9129234e0a22', '6316be6efe3df4d6109ccdba18155e55',
     $nu_txt$<h2>Filtre à huile voiture : rôle, types de montage et références</h2>
<p>Le <strong>filtre à huile</strong> est une pièce d'usure essentielle du circuit de lubrification de votre moteur. Sa fonction principale est de <strong>retenir les impuretés métalliques</strong>, les résidus de combustion et les microparticules qui circulent dans l'huile moteur. Sans filtration efficace, ces contaminants attaquent les surfaces internes — pistons, bielles, arbre à cames, coussinets — et provoquent une usure prématurée pouvant réduire la durée de vie du moteur de 30 à 50 %. Le <strong>filtre à huile moteur</strong> se remplace systématiquement à chaque vidange, soit entre 15 000 et 30 000 km selon les préconisations constructeur, ou au minimum une fois par an. <a href="/reference-auto/filtre-a-huile">En savoir plus sur le filtre à huile</a>.</p>
<p>Deux grandes familles de montage existent : le filtre <strong>vissable</strong> (spin-on), qui se visse directement sur le bloc moteur, et le filtre <strong>cartouche</strong> (élément filtrant), inséré dans un boîtier fixe. Le type de montage dépend du constructeur et de la motorisation. Les moteurs diesel modernes (1.5 dCi, 1.6 HDI, 2.0 TDI) utilisent majoritairement des filtres cartouche, tandis que les moteurs essence plus anciens conservent souvent le montage vissable. La <strong>pression différentielle</strong> supportée, le diamètre du filetage et la présence d'un clapet anti-retour varient d'une référence à l'autre — d'où l'importance de sélectionner la pièce exacte pour votre véhicule.</p>

<h2>Filtre à huile : trouvez la référence compatible avec votre véhicule</h2>
<p>Un même modèle de voiture peut nécessiter des filtres à huile différents selon la motorisation et l'année de fabrication. Par exemple, une Renault Clio équipée d'un 1.5 dCi n'utilise pas le même filtre qu'une version 1.2 essence. C'est pourquoi notre sélecteur de compatibilité est indispensable : saisissez votre <strong>marque</strong>, votre <strong>modèle</strong> et votre <strong>motorisation</strong> pour afficher uniquement les références 100 % compatibles. En cas de doute, le <strong>code moteur</strong> figure sur votre carte grise (case D.2).</p>
<ul>
<li>Un même modèle peut avoir jusqu'à 8 montages différents selon la motorisation (1.5 dCi, 1.6 HDI, 2.0 TDI, 1.2 PureTech…)</li>
<li>Le sélecteur affiche uniquement les <strong>filtres à huile</strong> vérifiés compatibles avec votre moteur</li>
<li>Plus de <strong>22 450 références</strong> disponibles couvrant plus de 5 200 motorisations</li>
<li>Compatibilité constructeur vérifiée : Renault, Peugeot, Citroën, Volkswagen, BMW, Audi, Fiat, Dacia et 50+ marques</li>
</ul>

<h2>Marques de filtre à huile : BOSCH, MANN FILTER, PURFLUX</h2>
<p>Les <strong>équipementiers de première monte</strong> (OE) fabriquent les filtres installés en usine par les constructeurs automobiles. Sur notre catalogue, vous retrouvez les marques de confiance qui fournissent directement les chaînes de production :</p>
<ul>
<li><strong>BOSCH</strong> (1 237 références) — équipementier OE pour Renault, Volkswagen, Mercedes. Technologie de filtration multi-couches, clapet anti-retour intégré, certifié ISO 4548-12</li>
<li><strong>MANN FILTER</strong> (1 913 références) — leader mondial de la filtration, fournisseur OE BMW, Audi, Porsche. Média filtrant haute efficacité, résistance pression jusqu'à 2 bars</li>
<li><strong>PURFLUX</strong> — spécialiste français, fournisseur OE Renault et PSA. Cartouches à élément filtrant avec joint torique pré-positionné</li>
<li><strong>KNECHT/MAHLE</strong> (505 références) — équipementier OE Mercedes, BMW. Double filtration brevetée</li>
<li><strong>WIX FILTERS</strong> (808 références) — alternative OES reconnue, bon rapport qualité-prix</li>
</ul>
<p>Tous les filtres proposés respectent les normes <strong>ISO 4548-12</strong> (efficacité de filtration multi-pass) et <strong>ISO 4548-1</strong> (résistance pression différentielle). Pour les moteurs avec spécification huile longlife (VW 502.00, BMW LL-01), vérifiez que le filtre est certifié compatible sur la fiche produit.</p>

<h2>Filtre à huile prix : fourchettes selon le type et la marque</h2>
<p>Le <strong>prix d'un filtre à huile</strong> varie de 5 € à 30 € selon la marque, le type de montage et le véhicule. Voici les fourchettes constatées :</p>
<ul>
<li><strong>Éco (4-9 €)</strong> — marques alternatives, filtration standard, convient pour un usage quotidien sans exigence longlife</li>
<li><strong>Standard OES (9-15 €)</strong> — BOSCH, MANN FILTER, PURFLUX : qualité équivalente première monte, rapport qualité-prix optimal</li>
<li><strong>Premium (15-30 €)</strong> — filtres haute performance, double filtration, compatibilité huile longlife, clapet anti-drain back renforcé</li>
<li><strong>OE/Spécial (30 €+)</strong> — référence constructeur exacte, concessions et ateliers agréés</li>
</ul>
<p>Le coût d'une <strong>vidange complète en atelier</strong> (huile + filtre + main d'œuvre) se situe entre 80 et 150 € selon le véhicule et la viscosité d'huile requise. <a href="/blog-pieces-auto/guide-achat/filtre-a-huile">Guide d'achat filtre à huile : critères, budget et marques recommandées</a>.</p>

<h2>Types de filtre à huile : vissable, cartouche et centrifuge</h2>
<p>Le choix du type de filtre dépend de votre moteur. Ne confondez pas les trois familles principales :</p>
<ul>
<li><strong>Filtre vissable (spin-on)</strong> — boîtier métallique intégral qui se visse sur le bloc moteur. Remplacement simple : dévisser l'ancien, graisser le joint du neuf, visser jusqu'au contact du joint, puis serrer selon l'indication du filtre ou de son emballage. Courant sur les moteurs essence et diesel anciens</li>
<li><strong>Filtre cartouche (élément filtrant)</strong> — média filtrant remplaçable dans un boîtier plastique ou alu fixe. Nécessite l'ouverture du couvercle et le remplacement du joint torique. Moteurs diesel modernes (HDI, dCi, TDI, JTDM) et essence récents (PureTech, TSI)</li>
<li><strong>Filtre centrifuge</strong> — utilisé en complément sur certains moteurs industriels ou poids lourds, rare en automobile légère</li>
</ul>
<p>Attention à ne pas confondre le <strong>filtre à huile moteur</strong> avec le <a href="/pieces/filtre-a-air">filtre à air</a> (circuit admission), le <a href="/pieces/filtre-a-carburant">filtre à carburant</a> (circuit essence/diesel) ou le <a href="/pieces/filtre-de-boite-auto">filtre à huile de boîte automatique</a> (transmission). Ce sont des pièces distinctes avec des références différentes.</p>

<h2>Commander votre filtre à huile en stock — livraison rapide</h2>
<p>Sélectionnez votre <strong>marque → modèle → motorisation</strong> dans le sélecteur ci-dessus. Le sélecteur affiche instantanément les filtres à huile compatibles avec votre véhicule, avec le prix, la disponibilité et la marque. Votre <strong>filtre à huile neuf</strong> est expédié le jour même pour toute commande passée avant 15h, avec livraison sous 24 à 48h partout en France.</p>
<p>Pensez à commander en même temps les pièces associées pour votre vidange complète : <a href="/pieces/bouchon-de-vidange">bouchon de vidange</a>, <a href="/pieces/filtre-a-air">filtre à air</a> et huile moteur adaptée à votre spécification constructeur. <a href="/blog-pieces-auto/conseils/comment-changer-un-filtre-a-huile">Conseils : changer un filtre à huile étape par étape</a>.</p>

<h2>Questions fréquentes sur le filtre à huile</h2>
<details><summary>Combien coûte un filtre à huile ?</summary>
<p>Entre 5 € et 30 € selon la marque et le type (vissable ou cartouche). Un filtre OES (BOSCH, MANN FILTER) coûte en moyenne 9 à 15 €. La vidange complète en atelier (huile + filtre + main d'œuvre) revient entre 80 et 150 €.</p>
</details>
<details><summary>Quel est le prix d'un filtre à huile ?</summary>
<p>Le prix dépend de la marque et du véhicule. Comptez 4-9 € en éco, 9-15 € en standard OES, 15-30 € en premium. Les filtres cartouche sont généralement plus chers que les vissables.</p>
</details>
<details><summary>Quel filtre à huile pour ma voiture ?</summary>
<p>Utilisez le sélecteur en haut de page : saisissez marque, modèle et motorisation. Le sélecteur affiche uniquement les références 100 % compatibles avec votre moteur. En cas de doute, le code moteur est indiqué case D.2 de votre carte grise.</p>
</details>
<details><summary>Où acheter un filtre à huile ?</summary>
<p>Directement sur AutoMecanik.com : plus de 22 450 références en stock, prix dégressifs, livraison 24-48h. Sélectionnez votre véhicule pour voir les filtres compatibles.</p>
</details>
<details><summary>Combien de temps pour la livraison d'un filtre à huile ?</summary>
<p>Expédition le jour même avant 15h, livraison sous 24 à 48h en France métropolitaine. Suivi de colis inclus.</p>
</details>
<details><summary>Quel est le prix d'un filtre à huile diesel ?</summary>
<p>Les filtres diesel (cartouche) coûtent en moyenne 10 à 20 €. Les motorisations 1.5 dCi, 1.6 HDI ou 2.0 TDI nécessitent souvent un filtre cartouche plus large que les versions essence.</p>
</details>
<p class="mt-3 text-sm"><a href="/diagnostic-auto/filtre-a-huile">Diagnostic filtre à huile : symptômes et causes de défaillance</a></p>$nu_txt$,
     'Filtre à huile | BOSCH, MANN FILTER, PURFLUX | AutoMecanik',
     'Filtre à huile voiture pas cher dès 5€. Sélectionnez votre véhicule pour voir les références compatibles. En stock, livraison 24-48h.',
     'Filtre à huile | Trouvez la référence compatible | AutoMecanik',
     'Filtre à huile voiture pas cher dès 5€. Sélectionnez votre véhicule pour voir les références compatibles. En stock, livraison 24-48h.');

  PERFORM 1 FROM public.__seo_gamme g JOIN nu_filtre_a_huile_retour t ON g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id FOR UPDATE OF g;

  SELECT count(*) FILTER (WHERE md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = t.md5_apres)
    INTO v_avant, v_apres
    FROM nu_filtre_a_huile_retour t JOIN public.__seo_gamme g ON g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id;

  IF v_apres = v_total THEN
    RAISE NOTICE 'mandat NU filtre_a_huile (retour) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat NU filtre_a_huile (retour) : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  SELECT jsonb_object_agg(g.sg_id, to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft') INTO v_reste
    FROM public.__seo_gamme g JOIN nu_filtre_a_huile_retour t ON g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id;

  UPDATE public.__seo_gamme g
     SET sg_content = t.sg_content, sg_title = t.sg_title, sg_descrip = t.sg_descrip, sg_title_draft = t.sg_title_draft, sg_descrip_draft = t.sg_descrip_draft
    FROM nu_filtre_a_huile_retour t
   WHERE g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat NU filtre_a_huile (retour) : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  SELECT count(*) INTO v_apres FROM nu_filtre_a_huile_retour t JOIN public.__seo_gamme g ON g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id WHERE md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat NU filtre_a_huile (retour) : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(g.sg_id, to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft') FROM public.__seo_gamme g JOIN nu_filtre_a_huile_retour t ON g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id) THEN
    RAISE EXCEPTION 'mandat NU filtre_a_huile (retour) : une autre colonne a changé';
  END IF;
END
$nu_filtre_a_huile_retour$;
