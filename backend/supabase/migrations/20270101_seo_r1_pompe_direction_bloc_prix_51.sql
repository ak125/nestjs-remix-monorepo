-- R1 pompe de direction (gamme 12) : retire le bloc de prix sans source.
-- Ce bloc était caché par le site à cause d'une consigne d'atelier ; la consigne corrigée, il s'est affiché.
-- Retour : fichier .down.sql, à lancer à la main.
DO $sec_r1_pompe_direction_bloc_prix_51$
DECLARE
  v_total constant integer := 1;
  v_avant integer;
  v_apres integer;
  v_texte text;
  v_ecrit text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_r1_pompe_direction_bloc_prix_51 (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_r1_pompe_direction_bloc_prix_51 (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('8', 'R1', 'cf1a55e6ac363e57d610e5171ea4fcb6', 'aea543ea0e49cf354d75658b24fc18e8', 1,
     $sec_txt$<h2>Pompe de direction prix : de 100 € à 467 €</h2>
<p>Pièce coûteuse. L'échange standard divise le prix par 2. Après remplacement, l'atelier purge et contrôle le circuit sur place avant de rouler. Contrôler les <a href="/pieces/soufflet-de-direction">soufflets</a> et la <a href="/pieces/cremailliere-de-direction">crémaillère</a>.</p>

<h2>Commander votre pompe de direction — en stock</h2>$sec_txt$,
     $sec_txt$<h2>Commander votre pompe de direction — en stock</h2>$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sg_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sg_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_r1_pompe_direction_bloc_prix_51) t
    JOIN public.__seo_gamme c ON c.sg_id::text = t.id AND c.sg_pg_id::text = '12';
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_r1_pompe_direction_bloc_prix_51 : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_r1_pompe_direction_bloc_prix_51 : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_r1_pompe_direction_bloc_prix_51 LOOP
    SELECT c.sg_content INTO STRICT v_texte FROM public.__seo_gamme c
      WHERE c.sg_id::text = r.id AND c.sg_pg_id::text = '12' AND md5(c.sg_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_r1_pompe_direction_bloc_prix_51 WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_r1_pompe_direction_bloc_prix_51 : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme SET sg_content = v_texte
      WHERE sg_id::text = r.id AND sg_pg_id::text = '12' AND md5(sg_content) = r.md5_avant
      RETURNING md5(sg_content) INTO STRICT v_ecrit;
    IF v_ecrit IS DISTINCT FROM r.md5_apres THEN
      RAISE EXCEPTION 'sec_r1_pompe_direction_bloc_prix_51 : texte relu après écriture différent du texte prévu pour la ligne % ; rien n''est écrit', r.id;
    END IF;
  END LOOP;
END
$sec_r1_pompe_direction_bloc_prix_51$;
