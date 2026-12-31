-- =============================================================================
-- Retour arrière : 20261226_seo_r1_etrier_de_frein_texte_corrige_mandat_od.sql
--              À la main, jamais automatique.
-- =============================================================================
-- Remet l'ancien texte de la 78 avec les retours à 14 jours (ND7), jamais 30 jours, et l'ancien guide.
-- GARDE : seulement si le texte et le guide sont ceux du mandat OD ; sinon erreur, rien n'est écrit.
-- =============================================================================

DO $od_r1_retour$
DECLARE
  c_avant   constant text[] := ARRAY['8d40beafe87bba89c5ece1ee3784f761'];
  c_apres   constant text := '1e5846b8d69eb4f7d88c3153510b9482';
  c_guide_avant constant text := '53ad740a6022cd780cb5d57109ecbe27';
  c_guide_apres constant text := '49008e21725a0282c9961c562486b8cd';
  v_texte   text;
  v_guide   text;
  v_rows    integer;
  v_reste   jsonb;
  v_reste_guide jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))), to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = '18' AND g.sg_pg_id = '78' FOR UPDATE;
  SELECT md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2))), to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_updated_at' INTO v_guide, v_reste_guide
    FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '78' FOR UPDATE;

  IF v_texte = c_apres AND v_guide = c_guide_apres THEN
    RAISE NOTICE 'mandat OD etrier_de_frein R1 (retour) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS NULL OR v_guide IS NULL OR NOT (v_texte = ANY (c_avant)) OR v_guide <> c_guide_avant THEN
    RAISE EXCEPTION 'mandat OD etrier_de_frein R1 (retour) : texte (%) ou guide (%) inattendu ; rien n''est écrit', v_texte, v_guide;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_content = $od_txt$<h2>Étrier de frein voiture : rôle, types et références compatibles</h2>
<p>L'<strong>étrier de frein</strong> est le composant hydraulique qui presse les plaquettes contre le disque pour freiner le véhicule. Fixé au porte-fusée, il reçoit la pression du liquide de frein via le maître-cylindre et la convertit en force de serrage mécanique. C'est une pièce de <strong>sécurité active critique</strong> : un étrier grippé, fuyant ou fissuré compromet directement l'efficacité du freinage et peut entraîner une usure asymétrique des plaquettes et du disque.</p>
<p>Chaque véhicule utilise des étriers spécifiques par essieu — les étriers avant sont plus volumineux (70 % de l'effort de freinage) que les étriers arrière. Sur AutoMecanik, nous proposons plus de <strong>116 000 références</strong> d'étriers de frein. Sélectionnez votre véhicule pour afficher uniquement les pièces 100 % compatibles.</p>

<h2>Étrier de frein : trouvez la référence compatible avec votre véhicule</h2>
<p>L'étrier de frein est une pièce aux <strong>dimensions et fixations spécifiques</strong> à chaque modèle et motorisation. Un même véhicule peut utiliser des étriers différents selon l'essieu, la taille du disque et le type de montage (fixe ou flottant). Voici les critères de sélection essentiels :</p>
<ul>
<li><strong>Essieu</strong> : avant (étrier plus gros, 1 ou 2 pistons) ou arrière (plus compact, souvent avec frein de parking intégré)</li>
<li><strong>Côté</strong> : gauche ou droit — les raccords hydrauliques et les fixations sont souvent asymétriques</li>
<li><strong>Type</strong> : flottant (le plus courant, coulisse sur des axes) ou fixe (performance, 2 à 6 pistons opposés)</li>
<li><strong>Nombre de pistons</strong> : 1 piston (standard), 2 pistons (SUV/utilitaires), 4 à 6 pistons (sport/performance)</li>
<li><strong>Frein de parking</strong> : certains étriers arrière intègrent un mécanisme de frein de stationnement mécanique ou électrique</li>
</ul>
<p>Notre sélecteur filtre parmi les 116 000+ références pour ne vous montrer que les étriers <strong>compatibles à 100 %</strong> avec votre montage.</p>

<h2>Marques d'étriers de frein : Brembo, ATE, TRW, Bosch</h2>
<p>L'étrier de frein est un composant de <strong>sécurité active</strong> — le choix de la marque ne doit pas se faire uniquement sur le prix. Un étrier de mauvaise qualité peut gripper, fuir ou se fissurer sous contrainte thermique.</p>
<ul>
<li><strong>Brembo</strong> — Référence mondiale en freinage haute performance. Étriers en aluminium, pistons traités anti-corrosion. Fournisseur OE de Ferrari, Porsche, BMW M, AMG.</li>
<li><strong>ATE</strong> — Spécialiste allemand du freinage OE (groupe Continental). Étriers rigoureusement testés en fatigue et corrosion. Idéal pour les véhicules allemands.</li>
<li><strong>TRW</strong> — Leader mondial du freinage OE. Gamme complète neuve et reconditionnée. Étriers testés à plus de 200 000 cycles de freinage.</li>
<li><strong>Bosch</strong> — Équipementier généraliste premium. Programme d'échange standard avec étriers reconditionnés aux normes OE — qualité contrôlée à prix réduit.</li>
<li><strong>Budweg / NK</strong> — Spécialiste danois du reconditionnement d'étriers. Chaque pièce est démontée, contrôlée, remplacée (joints, pistons) et testée avant expédition.</li>
</ul>
<p>Pour un usage quotidien, TRW ou un étrier reconditionné Bosch offrent un excellent rapport qualité-prix. Pour la conduite sportive, Brembo reste la référence. Consultez la <a href="/reference-auto/etrier-de-frein">fiche technique étrier de frein</a> pour plus de détails.</p>

<h2>Étrier de frein prix : fourchettes selon le type et la marque</h2>
<p>Le prix d'un étrier de frein varie de <strong>68 € à 262 € l'unité</strong> selon la marque, le type et le véhicule :</p>
<ul>
<li><strong>Étrier reconditionné (échange standard)</strong> : 68 à 120 € — étrier repris, contrôlé et retraité aux normes OE. La meilleure option qualité/prix pour un véhicule de plus de 5 ans.</li>
<li><strong>Étrier neuf équipementier</strong> : 120 à 200 € — TRW, ATE, Bosch. Qualité OE garantie, aucun historique d'usage.</li>
<li><strong>Étrier premium / performance</strong> : 200 à 262 € — Brembo, étriers fixes multi-pistons. Pour véhicules sportifs ou conduite exigeante.</li>
</ul>
<p>L'étrier se remplace rarement seul — profitez de l'intervention pour vérifier vos <a href="/pieces/plaquette-de-frein-402.html">plaquettes de frein</a>, <a href="/pieces/disque-de-frein-82.html">disques de frein</a> et <a href="/pieces/flexible-de-frein-83.html">flexibles de frein</a>. Un flexible vieilli peut provoquer un grippage de l'étrier neuf.</p>

<h2>Types d'étriers de frein : flottant, fixe et reconditionné</h2>
<p>L'architecture de l'étrier détermine sa performance et son coût :</p>
<ul>
<li><strong>Étrier flottant (coulissant)</strong> — Le plus courant. Un seul piston pousse la plaquette intérieure ; l'étrier coulisse sur des axes pour appliquer la plaquette extérieure. Simple, léger, économique. Présent sur 90 % des véhicules de tourisme.</li>
<li><strong>Étrier fixe</strong> — 2, 4 ou 6 pistons opposés qui serrent les deux plaquettes simultanément. Freinage plus puissant et plus homogène. Utilisé en sport et sur les véhicules haut de gamme (Brembo, AP Racing).</li>
<li><strong>Étrier avec frein de parking intégré</strong> — Étrier arrière équipé d'un mécanisme de stationnement mécanique (câble) ou électrique (moteur). Plus complexe à remplacer.</li>
<li><strong>Étrier reconditionné (échange standard)</strong> — Étrier d'occasion démonté, contrôlé, remis à neuf (joints, pistons, traitement anti-corrosion) et testé. Qualité OE vérifiée à 30-40 % moins cher que le neuf.</li>
</ul>
<p><strong>Attention :</strong> ne confondez pas l'étrier de frein (presse les plaquettes) avec le <a href="/pieces/maitre-cylindre-de-frein-258.html">maître-cylindre</a> (génère la pression hydraulique depuis la pédale) ni avec le <a href="/pieces/cylindre-de-roue-277.html">cylindre de roue</a> (équivalent de l'étrier dans un système à tambour). Consultez notre <a href="/blog-pieces-auto/guide-achat/etrier-de-frein">guide d'achat étrier de frein</a>.</p>

<h2>Commander votre étrier de frein en stock</h2>
<p>Les délais de livraison sont indiqués sur la <a href="/legal/shipping">page Livraison</a>. Retours sous 14 jours.</p>
<p>Pour les étriers en échange standard, vous recevez un étrier reconditionné et renvoyez votre ancien étrier (consigne remboursée). C'est la solution la plus économique et écologique.</p>
<p>Après remplacement d'un étrier, une <strong>purge du circuit de frein</strong> est obligatoire pour éliminer l'air. Vérifiez aussi l'état du <a href="/pieces/flexible-de-frein-83.html">flexible de frein</a> côté concerné. Notre <a href="/blog-pieces-auto/conseils/comment-changer-un-etrier-de-frein">guide conseils étrier de frein</a> détaille la procédure.</p>

<h2>Questions fréquentes sur l'étrier de frein</h2>
<details><summary>Quand faut-il remplacer un étrier de frein ?</summary>
<p>L'étrier n'a pas de périodicité fixe. Remplacez-le en cas de fuite de liquide, de grippage (usure asymétrique des plaquettes), de fissure ou si le piston ne rentre plus. En moyenne, un étrier dure 150 000 à 200 000 km.</p>
</details>
<details><summary>Étrier neuf ou reconditionné : que choisir ?</summary>
<p>Un étrier reconditionné par un spécialiste (Bosch, Budweg) offre une qualité OE vérifiée à 30-40 % moins cher. Idéal pour les véhicules de plus de 5 ans. Pour un véhicule récent sous garantie, privilégiez le neuf.</p>
</details>
<details><summary>Peut-on changer un étrier de frein soi-même ?</summary>
<p>Possible pour un bricoleur expérimenté, mais le freinage est un élément de sécurité critique. La purge du circuit est obligatoire après remplacement. En cas de doute, confiez l'intervention à un professionnel.</p>
</details>
<details><summary>Pourquoi mon étrier de frein grippe-t-il ?</summary>
<p>Causes fréquentes : corrosion des axes de coulissement (défaut de graissage), joint de piston dégradé (perte d'étanchéité), flexible de frein écrasé (ne relâche pas la pression). Un étrier grippé chauffe en permanence et détruit le disque et les plaquettes.</p>
</details>
<details><summary>Faut-il changer les 2 étriers en même temps ?</summary>
<p>Pas obligatoire si un seul est défaillant. Mais si l'un grippe, vérifiez l'autre — ils ont le même kilométrage. Sur un véhicule de plus de 150 000 km, le remplacement par paire est recommandé pour un freinage symétrique.</p>
</details>$od_txt$,
    sg_title = 'Étrier de frein : sélectionnez votre véhicule | AutoMecanik',
    sg_descrip = 'Étrier de frein : sélectionnez votre véhicule pour voir uniquement les références 100% compatibles.',
    sg_title_draft = 'Étrier de frein | Brembo, ATE, TRW | AutoMecanik',
    sg_descrip_draft = 'Étrier de frein dès 68€. Brembo, ATE, TRW — 116 000+ références compatibles. Neuf ou reconditionné.'
   WHERE g.sg_id = '18' AND g.sg_pg_id = '78';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat OD etrier_de_frein R1 (retour) : % ligne(s) de texte écrite(s) au lieu de 1', v_rows;
  END IF;

  UPDATE public.__seo_r1_gamme_slots s SET
    r1s_hero_subtitle = 'Trouvez votre Étrier de frein au meilleur prix',
    r1s_safe_table_rows = $od_txt$[{"element": "Compatibilité Étrier de frein avec votre véhicule", "howToCheck": "Sélectionner marque, modèle et motorisation pour obtenir la référence constructeur"}, {"element": "Équipementiers", "howToCheck": "Brembo et ATE en premium"}, {"element": "Pièces associées recommandées", "howToCheck": "Vérifier également : disque-de-frein et plaquette-de-frein (usure souvent simultanée)"}, {"element": "Distinction avec piece de freinage voisine", "howToCheck": "Verifier la reference exacte : les pieces de freinage se ressemblent mais ne sont pas interchangeables entre essieux ou types de montage."}]$od_txt$::jsonb,
    r1s_family_cross_sell_intro = ''
   WHERE s.r1s_pg_id = '78';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat OD etrier_de_frein R1 (retour) : % ligne(s) de guide écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '18' AND g.sg_pg_id = '78' AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = c_apres)
     OR NOT EXISTS (SELECT 1 FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '78' AND md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2))) = c_guide_apres) THEN
    RAISE EXCEPTION 'mandat OD etrier_de_frein R1 (retour) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' FROM public.__seo_gamme g WHERE g.sg_id = '18' AND g.sg_pg_id = '78')
     OR v_reste_guide IS DISTINCT FROM (SELECT to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '78') THEN
    RAISE EXCEPTION 'mandat OD etrier_de_frein R1 (retour) : une autre colonne a changé';
  END IF;
END
$od_r1_retour$;
