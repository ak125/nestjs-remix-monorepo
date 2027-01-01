-- R1 poulie d'arbre à cames : trois questions déjà rangées dans r1s_faq, ajoutées au texte pour s'afficher.
-- Portée : public.__seo_gamme, gamme 1067, ligne 91, colonne sg_content seule. Déjà fait : rien à écrire. Autre texte : erreur, rien n'est écrit.
SET LOCAL lock_timeout = '5s';
DO $mig$
DECLARE v text; cible text; relu text; n integer; aj constant text := $aj$
<h3>La vis de fixation est-elle fournie avec la poulie d'arbre à cames ?</h3>
<p>Pas toujours : regardez la fiche du produit avant de commander. Si la notice de votre voiture demande une vis neuve et qu'elle n'est pas fournie, commandez-la à part.</p>
<h3>Poulie simple ou déphaseur : comment choisir ?</h3>
<p>Reprenez le type monté sur votre moteur. La poulie simple entraîne seulement l'arbre à cames. Le déphaseur peut aussi le décaler, grâce à la pression d'huile. L'un ne remplace pas l'autre.</p>
<h3>Qu'est-ce qui fait varier le prix d'une poulie d'arbre à cames ?</h3>
<p>Le véhicule, le type de poulie et la marque font varier le prix. La courroie, les galets et la main-d'œuvre d'un garage s'y ajoutent.</p>$aj$;
BEGIN
  SELECT sg_content INTO STRICT v FROM public.__seo_gamme WHERE sg_pg_id::text = '1067' AND sg_id::text = '91' FOR UPDATE;
  IF v IS NULL THEN RAISE EXCEPTION 'gamme 1067 : texte absent, rien ecrit'; END IF;
  IF right(v, length(aj)) = aj AND md5(left(v, length(v) - length(aj))) = '639842e60e83ff7f195bb8422dc4f8a5' THEN RETURN; END IF;
  IF NOT (md5(v) = '639842e60e83ff7f195bb8422dc4f8a5') THEN RAISE EXCEPTION 'gamme 1067 : texte de depart inattendu, rien ecrit'; END IF;
  cible := v || aj;
  UPDATE public.__seo_gamme SET sg_content = cible WHERE sg_pg_id::text = '1067' AND sg_id::text = '91';
  GET DIAGNOSTICS n = ROW_COUNT;
  IF n <> 1 THEN RAISE EXCEPTION 'gamme 1067 : % lignes modifiees au lieu d''une', n; END IF;
  SELECT sg_content INTO STRICT relu FROM public.__seo_gamme WHERE sg_pg_id::text = '1067' AND sg_id::text = '91';
  IF relu IS DISTINCT FROM cible THEN RAISE EXCEPTION 'gamme 1067 : texte final inattendu'; END IF;
END $mig$;
