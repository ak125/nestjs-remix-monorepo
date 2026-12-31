-- =============================================================================
-- Migration : Cardan, page conseils R3, phrase du soufflet et contrôles faits par l'atelier
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 13, 3 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- Demande de Fafa du 31 déc. 2026 : confirmer « professionnel, en atelier ».
-- RETOUR : 20261231_seo_r3_cardan_methode_atelier_suite.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_cardan_methode_atelier_suite$
DECLARE
  v_total constant integer := 3;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_cardan_methode_atelier_suite (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_cardan_methode_atelier_suite (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('39b51805-341f-4494-9be7-014f28addba5', 'S5', '54d22ffa9c385f65aa7236777b934ee2', '87c93053a153de6c6f0bf11bea63bbf3', 1,
     $sec_txt$<li>Changer le soufflet seul si le joint n'est pas encore détruit — le cardan complet coûte 3 à 5 fois plus cher</li>$sec_txt$,
     $sec_txt$<li>Changer le soufflet sans contrôler le joint. Un soufflet déchiré laisse entrer l'eau et la boue. Si le joint est sain, l'atelier remplace le soufflet et la graisse. S'il est abîmé, il remplace le joint ou le cardan complet.</li>$sec_txt$),
    ('39b51805-341f-4494-9be7-014f28addba5', 'S5', '54d22ffa9c385f65aa7236777b934ee2', '87c93053a153de6c6f0bf11bea63bbf3', 2,
     $sec_txt$<li>Ne pas forcer le cardan pour le désengager de la boîte au risque d'abîmer le différentiel</li>$sec_txt$,
     $sec_txt$<li>Forcer sur le cardan pour le dégager de la boîte. Le différentiel peut être abîmé.</li>$sec_txt$),
    ('c6dbb6a4-a627-4b23-b228-d9d1c9ab6683', 'S6', '61ae0c780f7a742b720d426353686751', 'a3ac2821d5255ecb9574dff5633a3e34', 1,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer$sec_txt$,
     $sec_txt$<p>Ces contrôles sont à faire par l'atelier, avant de rendre la voiture.</p><p><strong>Gaz d'échappement :</strong> avant de démarrer$sec_txt$),
    ('c6dbb6a4-a627-4b23-b228-d9d1c9ab6683', 'S6', '61ae0c780f7a742b720d426353686751', 'a3ac2821d5255ecb9574dff5633a3e34', 2,
     $sec_txt$Faites vérifier en atelier la retenue du cardan$sec_txt$,
     $sec_txt$Vérifier la retenue du cardan$sec_txt$),
    ('c6dbb6a4-a627-4b23-b228-d9d1c9ab6683', 'S6', '61ae0c780f7a742b720d426353686751', 'a3ac2821d5255ecb9574dff5633a3e34', 3,
     $sec_txt$Ne vous glissez pas sous la voiture$sec_txt$,
     $sec_txt$Ne pas se glisser sous la voiture$sec_txt$),
    ('c6dbb6a4-a627-4b23-b228-d9d1c9ab6683', 'S6', '61ae0c780f7a742b720d426353686751', 'a3ac2821d5255ecb9574dff5633a3e34', 4,
     $sec_txt$Faites contrôler la fixation du moyeu$sec_txt$,
     $sec_txt$Contrôler la fixation du moyeu$sec_txt$),
    ('c6dbb6a4-a627-4b23-b228-d9d1c9ab6683', 'S6', '61ae0c780f7a742b720d426353686751', 'a3ac2821d5255ecb9574dff5633a3e34', 5,
     $sec_txt$l'écrou de votre véhicule. Faites vérifier le niveau de boîte$sec_txt$,
     $sec_txt$l'écrou du véhicule. Vérifier le niveau de boîte$sec_txt$),
    ('c6dbb6a4-a627-4b23-b228-d9d1c9ab6683', 'S6', '61ae0c780f7a742b720d426353686751', 'a3ac2821d5255ecb9574dff5633a3e34', 6,
     $sec_txt$ne roulez pas. Ne cherchez pas à déclencher$sec_txt$,
     $sec_txt$ne pas rouler. Ne pas chercher à déclencher$sec_txt$),
    ('c6dbb6a4-a627-4b23-b228-d9d1c9ab6683', 'S6', '61ae0c780f7a742b720d426353686751', 'a3ac2821d5255ecb9574dff5633a3e34', 7,
     $sec_txt$Tout claquement en virage après montage indique un problème de joint.$sec_txt$,
     $sec_txt$Un claquement après montage impose d'en rechercher la cause avant de reprendre la route.$sec_txt$),
    ('71dbfd37-97ec-435d-8346-4a15b2b44c75', 'S7', 'f11f147135715ac1ac5b4ab664242dfb', '8141f0a32e85026c24a814a07b0a5375', 1,
     $sec_txt$profitez-en pour contrôler ces pièces.$sec_txt$,
     $sec_txt$l'atelier en profite pour contrôler ces pièces.$sec_txt$),
    ('71dbfd37-97ec-435d-8346-4a15b2b44c75', 'S7', 'f11f147135715ac1ac5b4ab664242dfb', '8141f0a32e85026c24a814a07b0a5375', 2,
     $sec_txt$vérifiez-le avant le montage$sec_txt$,
     $sec_txt$l'atelier le vérifie avant le montage$sec_txt$),
    ('71dbfd37-97ec-435d-8346-4a15b2b44c75', 'S7', 'f11f147135715ac1ac5b4ab664242dfb', '8141f0a32e85026c24a814a07b0a5375', 3,
     $sec_txt$Roue levée et voiture bien calée, secouez la roue de haut en bas. S'il y a du jeu, faites contrôler le roulement.$sec_txt$,
     $sec_txt$L'atelier contrôle son jeu selon la méthode du constructeur. S'il est usé ou bruyant, il faut le remplacer.$sec_txt$),
    ('71dbfd37-97ec-435d-8346-4a15b2b44c75', 'S7', 'f11f147135715ac1ac5b4ab664242dfb', '8141f0a32e85026c24a814a07b0a5375', 4,
     $sec_txt$Ne le réutilisez pas : il peut se desserrer en roulant. Montez un écrou neuf et serrez-le au couple indiqué$sec_txt$,
     $sec_txt$Il ne se réutilise pas : il peut se desserrer en roulant. L'atelier monte un écrou neuf et le serre au couple indiqué$sec_txt$),
    ('71dbfd37-97ec-435d-8346-4a15b2b44c75', 'S7', 'f11f147135715ac1ac5b4ab664242dfb', '8141f0a32e85026c24a814a07b0a5375', 5,
     $sec_txt$Remplacez-la si l'huile fuit.$sec_txt$,
     $sec_txt$L'atelier la remplace si l'huile fuit ou si le constructeur le prescrit.$sec_txt$),
    ('71dbfd37-97ec-435d-8346-4a15b2b44c75', 'S7', 'f11f147135715ac1ac5b4ab664242dfb', '8141f0a32e85026c24a814a07b0a5375', 6,
     $sec_txt$Vérifiez son jeu avant de tout remonter.$sec_txt$,
     $sec_txt$L'atelier contrôle son jeu avant de tout remonter.$sec_txt$),
    ('71dbfd37-97ec-435d-8346-4a15b2b44c75', 'S7', 'f11f147135715ac1ac5b4ab664242dfb', '8141f0a32e85026c24a814a07b0a5375', 7,
     $sec_txt$Refaites le niveau avec l'huile$sec_txt$,
     $sec_txt$L'atelier refait le niveau avec l'huile$sec_txt$),
    ('71dbfd37-97ec-435d-8346-4a15b2b44c75', 'S7', 'f11f147135715ac1ac5b4ab664242dfb', '8141f0a32e85026c24a814a07b0a5375', 8,
     $sec_txt$De l'huile s'écoule quand on retire le cardan.$sec_txt$,
     $sec_txt$De l'huile peut s'écouler quand on retire le cardan.$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_cardan_methode_atelier_suite) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '13' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_cardan_methode_atelier_suite : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_cardan_methode_atelier_suite : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_cardan_methode_atelier_suite LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '13' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_cardan_methode_atelier_suite WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_cardan_methode_atelier_suite : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '13';
  END LOOP;
END
$sec_cardan_methode_atelier_suite$;
