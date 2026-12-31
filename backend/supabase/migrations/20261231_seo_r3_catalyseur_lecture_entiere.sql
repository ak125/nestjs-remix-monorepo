-- =============================================================================
-- Migration : Catalyseur, page conseils R3, gestes dangereux trouvés à la lecture entière des pages
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 429, 3 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : voiture non calée, essai sur route avant le contrôle de la pédale, roulement usé, poussière de frein, gaz d'échappement.
-- RETOUR : 20261231_seo_r3_catalyseur_lecture_entiere.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_catalyseur_lecture_entiere$
DECLARE
  v_total constant integer := 3;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_catalyseur_lecture_entiere (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_catalyseur_lecture_entiere (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('324', 'S4_DEPOSE', 'f643fec4bf23caaa71c36c610484b4de', '9c014671b7753b7d0b8b44a79c9870cc', 1,
     $sec_txt$- Levez et calez le véhicule.<br>$sec_txt$,
     $sec_txt$- Levez la voiture aux points de levage prévus, sur un sol plat et stable, et posez-la tout de suite sur des chandelles. Ne travaillez jamais dessous si elle tient avec le cric seul.<br>$sec_txt$),
    ('324', 'S4_DEPOSE', 'f643fec4bf23caaa71c36c610484b4de', '9c014671b7753b7d0b8b44a79c9870cc', 2,
     $sec_txt$- Effectuez des découpes si nécessaire en utilisant un dégrippant pour faciliter la tâche.<br>$sec_txt$,
     $sec_txt$- S'il faut découper l'échappement, confiez le travail à un atelier : les étincelles peuvent enflammer le carburant ou un produit inflammable. Pour des fixations grippées, employez un dégrippant sur une pièce froide. Le dégrippant est très inflammable : ne l'utilisez jamais sur une pièce chaude, ni près d'une flamme ou d'une étincelle.<br>$sec_txt$),
    ('325', 'S4_REPOSE', '70add75a4c2511cae7662cbafd037573', 'f2ad262a846ad119c3176308791d52de', 1,
     $sec_txt$puis contrôlez l'étanchéité à tous les joints — une fuite se détecte au bruit ou à la fumée blanche sur bride froide.$sec_txt$,
     $sec_txt$puis écoutez depuis le côté, sans vous glisser dessous et sans toucher l'échappement, qui brûle. Si vous entendez une fuite, coupez le moteur, laissez refroidir et faites contrôler les joints.$sec_txt$),
    ('conseil-429-S8-1771439239219', 'S8', 'd0af2595feb00c0f4961bce09c87ee15', '03fd2e5740cac234a51958a1cab4bfb8', 1,
     $sec_txt$Prévoir un chalumeau et du dégrippant.$sec_txt$,
     $sec_txt$N'utilisez jamais de chalumeau : le carburant ou le dégrippant peut prendre feu. Si une fixation reste bloquée ou s'il faut découper l'échappement, confiez le travail à un atelier.$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_catalyseur_lecture_entiere) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '429' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_catalyseur_lecture_entiere : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_catalyseur_lecture_entiere : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_catalyseur_lecture_entiere LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '429' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_catalyseur_lecture_entiere WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_catalyseur_lecture_entiere : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '429';
  END LOOP;
END
$sec_catalyseur_lecture_entiere$;
