-- R1 arbre à cames : trois questions déjà rangées dans r1s_faq, ajoutées au texte pour s'afficher.
-- Portée : public.__seo_gamme, gamme 566, ligne 73, colonne sg_content seule. Déjà fait : rien à écrire. Autre texte : erreur, rien n'est écrit.
SET LOCAL lock_timeout = '5s';
DO $mig$
DECLARE v text; cible text; relu text; n integer; aj constant text := $aj$
<h3>Les poussoirs sont-ils fournis avec l'arbre à cames ?</h3>
<p>Pas toujours : regardez la fiche du produit avant de commander. S'ils ne sont pas fournis, ajoutez à votre panier les poussoirs prévus pour votre moteur.</p>
<h3>Arbre à cames d'admission ou d'échappement : comment choisir ?</h3>
<p>Reprenez le côté de l'arbre à changer. L'arbre d'admission est du côté où l'air entre dans le moteur, l'arbre d'échappement du côté où sortent les gaz brûlés.</p>
<h3>Qu'est-ce qui fait varier le prix d'un arbre à cames ?</h3>
<p>Le véhicule, le type d'arbre et la marque font varier le prix. Les poussoirs, les joints, l'huile, le filtre et la main-d'œuvre d'un garage s'y ajoutent.</p>$aj$;
BEGIN
  SELECT sg_content INTO STRICT v FROM public.__seo_gamme WHERE sg_pg_id::text = '566' AND sg_id::text = '73' FOR UPDATE;
  IF v IS NULL THEN RAISE EXCEPTION 'gamme 566 : texte absent, rien ecrit'; END IF;
  IF right(v, length(aj)) = aj AND md5(left(v, length(v) - length(aj))) = 'a52bc8f27bb443f5c40cd2e3270d1c4c' THEN RETURN; END IF;
  IF NOT (md5(v) = 'a52bc8f27bb443f5c40cd2e3270d1c4c') THEN RAISE EXCEPTION 'gamme 566 : texte de depart inattendu, rien ecrit'; END IF;
  cible := v || aj;
  UPDATE public.__seo_gamme SET sg_content = cible WHERE sg_pg_id::text = '566' AND sg_id::text = '73';
  GET DIAGNOSTICS n = ROW_COUNT;
  IF n <> 1 THEN RAISE EXCEPTION 'gamme 566 : % lignes modifiees au lieu d''une', n; END IF;
  SELECT sg_content INTO STRICT relu FROM public.__seo_gamme WHERE sg_pg_id::text = '566' AND sg_id::text = '73';
  IF relu IS DISTINCT FROM cible THEN RAISE EXCEPTION 'gamme 566 : texte final inattendu'; END IF;
END $mig$;
