-- Retour arrière du mandat NU, filtre à air (gamme 8) : remet les textes d'origine. Seule différence :
-- « aspire » devient « aspiré », car le déclencheur d'accents de la table réécrit ce mot à chaque écriture.
-- À passer à la main seulement. S'arrête sans rien écrire si la ligne a changé depuis. Après ce retour,
-- la migration aller s'arrête aussi (texte différent de l'origine) : il en faudrait une nouvelle.

DO $nu_filtre_a_air_retour$
DECLARE
  v_total  constant integer := 1;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  -- Empreinte : md5 des cinq textes, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  CREATE TEMP TABLE nu_filtre_a_air_retour (sg_id text, sg_pg_id text, md5_avant text, md5_apres text, sg_content text, sg_title text, sg_descrip text, sg_title_draft text, sg_descrip_draft text, PRIMARY KEY (sg_id, sg_pg_id)) ON COMMIT DROP;
  INSERT INTO nu_filtre_a_air_retour (sg_id, sg_pg_id, md5_avant, md5_apres, sg_content, sg_title, sg_descrip, sg_title_draft, sg_descrip_draft) VALUES
    ('5', '8', 'f48883b5a546f3efc8aa58f1252cae4f', 'f250af4febbebba87f499b59be36d2b1',
     $nu_txt$<h2>Filtre à air voiture : prix, types et références compatibles</h2>
<p>Le <strong>filtre à air voiture</strong> est un consommable essentiel du circuit d'admission. Il retient les poussières, pollens, insectes et particules fines avant qu'ils n'atteignent la chambre de combustion. Un filtre à air encrassé réduit le débit d'air, augmente la consommation de carburant de 5 à 10 % et dégrade les performances du moteur. Le remplacement est recommandé tous les 20 000 à 40 000 km selon les conditions de conduite (davantage en milieu poussiéreux).</p>
<p>Deux familles de montage coexistent selon les constructeurs :</p>
<ul>
<li><strong>Filtre à air panneau plat</strong> (ou cartouche filtrante) : média filtrant rectangulaire ou ovale inséré dans un boîtier en plastique. Montage le plus répandu sur les moteurs modernes (1.5 dCi, 1.6 HDI, 1.2 PureTech, 1.4 TSI). Se remplace sans outillage en déclipsant le boîtier.</li>
<li><strong>Filtre à air cylindrique</strong> : forme ronde, courant sur les véhicules utilitaires et certains moteurs plus anciens. Nécessite de retirer le couvercle de la boîte à air.</li>
<li><strong>Filtre à air sport</strong> : filtre lavable et réutilisable (BMC, K&N), offre un débit d'air supérieur. Réservé aux préparations moteur — ne convient pas à tous les véhicules.</li>
</ul>
<p>Les dimensions (longueur, largeur, hauteur), la surface filtrante et le type de média varient d'une motorisation à l'autre. C'est pourquoi il est indispensable de sélectionner votre véhicule exact dans notre sélecteur pour n'afficher que les références 100 % compatibles. <a href="/reference-auto/filtre-a-air">En savoir plus sur le fonctionnement du filtre à air</a>.</p>

<h2>Filtre à air : trouvez la référence compatible avec votre véhicule</h2>
<p>Notre catalogue couvre plus de 5 000 motorisations avec des <strong>filtres à air</strong> certifiés par les équipementiers d'origine. Un même modèle de voiture peut nécessiter des filtres différents selon la version moteur :</p>
<ul>
<li><strong>Renault Clio</strong> : filtre panneau sur les 1.2 essence et 1.5 dCi, dimensions différentes selon la génération</li>
<li><strong>Peugeot 208 / 308</strong> : cartouche spécifique sur les 1.6 HDI et 1.2 PureTech, attention à la forme exacte</li>
<li><strong>Volkswagen Golf</strong> : filtre certifié selon les normes constructeur sur les 1.4 TSI et 2.0 TDI</li>
<li><strong>Dacia Sandero</strong> : filtre panneau sur les 1.0 SCe et 1.5 dCi, vérifier la référence OEM</li>
<li><strong>Citroën C3</strong> : cartouche sur les 1.2 PureTech, dimensions compactes spécifiques</li>
</ul>
<p>Le sélecteur filtre automatiquement les références par numéro OEM constructeur. En cas de doute, le code moteur figure sur votre carte grise (case D.2) — notre équipe technique peut vérifier la compatibilité avant expédition.</p>

<h2>Marques de filtre à air : Bosch, Mann Filter, WIX</h2>
<p>Nous référençons uniquement des équipementiers reconnus en première monte (OE) et équivalent OE :</p>
<ul>
<li><strong>Bosch</strong> — leader mondial, technologie de filtration multi-couches, large couverture véhicules européens et asiatiques</li>
<li><strong>Mann Filter</strong> — spécialiste allemand de la filtration, certification ISO 16890, filtres à air de haute efficacité pour moteurs diesel et essence</li>
<li><strong>WIX</strong> — excellent rapport qualité-prix, gamme complète couvrant plus de 95 % du parc automobile français</li>
<li><strong>Magneti Marelli</strong> — équipementier OE Fiat/Alfa Romeo, filtres adaptés aux motorisations italiennes</li>
<li><strong>Blue Print</strong> — spécialiste véhicules asiatiques (Toyota, Hyundai, Kia), filtres de qualité équivalente OE</li>
</ul>
<p>Un <strong>filtre à air</strong> OE ou équivalent OE garantit une capacité de rétention conforme aux spécifications constructeur (99,5 % des particules > 3 µm) et une durée de vie identique à l'intervalle préconisé.</p>

<h2>Filtre à air prix : fourchettes et budget</h2>
<p>Le <strong>prix d'un filtre à air</strong> varie de 8 à 35 euros selon le type de filtre et la marque :</p>
<ul>
<li><strong>Entrée de gamme (8-15 €)</strong> : filtres adaptables, qualité correcte pour usage courant, remplacement annuel recommandé</li>
<li><strong>Standard OES (15-25 €)</strong> : équivalent qualité première monte (Bosch, Mann Filter, WIX), meilleur compromis durabilité-prix</li>
<li><strong>Premium / Sport (25-60 €)</strong> : filtres haute performance (BMC, K&N) ou filtres OE spécifiques pour moteurs récents</li>
</ul>
<p>Le remplacement en atelier coûte entre 30 et 60 euros (filtre + main d'œuvre). <strong>Acheter votre filtre à air en ligne</strong> et le fournir à votre garagiste permet d'économiser 30 à 50 % sur la pièce. Le filtre à air fait partie des pièces les plus simples à remplacer soi-même : il suffit d'ouvrir la boîte à air, retirer l'ancien filtre et insérer le neuf.</p>

<h2>Filtre à air diesel ou essence : quelle différence ?</h2>
<p>La motorisation (diesel ou essence) influence directement le type de <strong>filtre à air</strong> nécessaire :</p>
<ul>
<li><strong>Filtre à air voiture diesel</strong> : souvent plus grand (le diesel aspiré plus d'air à bas régime), média filtrant renforcé pour retenir les suies. Les motorisations 1.5 dCi, 1.6 HDI et 2.0 TDI utilisent des filtres spécifiques incompatibles entre eux.</li>
<li><strong>Filtre à air voiture essence</strong> : dimensions plus compactes sur les petits moteurs (1.2 PureTech, 1.4 TSI), débit d'air optimisé pour les hauts régimes. Les filtres sport sont principalement conçus pour les moteurs essence.</li>
</ul>
<p>Dans tous les cas, ne jamais monter un filtre diesel sur un moteur essence (ou inversement) — les dimensions et le débit sont incompatibles.</p>

<h2>Commander votre filtre à air en stock — livraison rapide</h2>
<p>Sélectionnez marque, modèle et motorisation dans notre sélecteur. Tous nos <strong>filtres à air</strong> sont neufs, certifiés OE et expédiés sous 24-48h. Paiement sécurisé, retour 30 jours satisfait ou remboursé.</p>
<p>Pensez à remplacer votre filtre à air en même temps que votre <a href="/pieces/filtre-a-huile-7.html">filtre à huile</a> et votre <a href="/pieces/filtre-a-carburant-9.html">filtre à carburant</a> lors de la vidange pour un entretien complet du circuit de filtration.</p>

<h2>Questions fréquentes sur le filtre à air</h2>
<details><summary>Combien coûte un filtre à air voiture ?</summary><p>Entre 8 et 35 € selon le type (panneau, cylindrique, sport) et la marque. Les filtres standard OE coûtent entre 15 et 25 €.</p></details>
<details><summary>Quel est le prix d'un filtre à air ?</summary><p>Le prix dépend de votre véhicule. Un filtre panneau pour Clio ou 208 coûte 12-18 €, tandis qu'un filtre pour Golf TDI coûte 18-28 €.</p></details>
<details><summary>Où acheter un filtre à air voiture ?</summary><p>Directement sur notre site : sélectionnez votre véhicule, le filtre compatible s'affiche. Livraison 24-48h partout en France.</p></details>
<details><summary>Livraison filtre à air combien de temps ?</summary><p>Expédition le jour même pour toute commande avant 15h. Réception sous 24 à 48h en France métropolitaine.</p></details>

<p class="mt-3 text-sm"><a href="/blog-pieces-auto/guide-achat/filtre-a-air">Guide d'achat filtre à air : critères de choix et marques recommandées</a></p>
<p><a href="/blog-pieces-auto/conseils/comment-changer-un-filtre-a-air">Conseils pratiques : changer un filtre à air étape par étape</a></p>$nu_txt$,
     'Filtre à air : sélectionnez votre véhicule | AutoMecanik',
     'Filtre à air : sélectionnez votre véhicule pour voir uniquement les références 100% compatibles. Livraison 24-48h.',
     'Filtre à air voiture | Prix, références compatibles | AutoMecanik',
     'Filtre à air voiture dès 8€. Sélectionnez votre véhicule pour voir les références compatibles. Bosch, Mann Filter, WIX. Livraison 24-48h.');

  PERFORM 1 FROM public.__seo_gamme g JOIN nu_filtre_a_air_retour t ON g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id FOR UPDATE OF g;

  SELECT count(*) FILTER (WHERE md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = t.md5_apres)
    INTO v_avant, v_apres
    FROM nu_filtre_a_air_retour t JOIN public.__seo_gamme g ON g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id;

  IF v_apres = v_total THEN
    RAISE NOTICE 'mandat NU filtre_a_air (retour) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat NU filtre_a_air (retour) : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  SELECT jsonb_object_agg(g.sg_id, to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft') INTO v_reste
    FROM public.__seo_gamme g JOIN nu_filtre_a_air_retour t ON g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id;

  UPDATE public.__seo_gamme g
     SET sg_content = t.sg_content, sg_title = t.sg_title, sg_descrip = t.sg_descrip, sg_title_draft = t.sg_title_draft, sg_descrip_draft = t.sg_descrip_draft
    FROM nu_filtre_a_air_retour t
   WHERE g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat NU filtre_a_air (retour) : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  SELECT count(*) INTO v_apres FROM nu_filtre_a_air_retour t JOIN public.__seo_gamme g ON g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id WHERE md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat NU filtre_a_air (retour) : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(g.sg_id, to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft') FROM public.__seo_gamme g JOIN nu_filtre_a_air_retour t ON g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id) THEN
    RAISE EXCEPTION 'mandat NU filtre_a_air (retour) : une autre colonne a changé';
  END IF;
END
$nu_filtre_a_air_retour$;
