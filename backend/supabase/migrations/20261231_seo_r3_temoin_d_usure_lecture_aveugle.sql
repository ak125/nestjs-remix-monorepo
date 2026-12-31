-- =============================================================================
-- Migration : Témoin d'usure, page conseils R3, consignes dangereuses signalées par la lecture à l'aveugle
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 407, 5 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : frein électrique, purge, voyant de frein rouge, moteur tourné à la main, moteur mal soutenu, contact coupé en roulant, airbag, liquide de frein.
-- RETOUR : 20261231_seo_r3_temoin_d_usure_lecture_aveugle.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_temoin_d_usure_lecture_aveugle$
DECLARE
  v_total constant integer := 5;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_temoin_d_usure_lecture_aveugle (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_temoin_d_usure_lecture_aveugle (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('300', 'S2', 'b23ebac0d8ae6c9eed83ef39da366799', '49236a19f5019f619a439275d6543491', 1,
     $sec_txt$Si le constructeur donne une autre limite, elle passe avant.$sec_txt$,
     $sec_txt$Si le constructeur donne une autre limite, elle passe avant. S'il demande un changement plus tôt, suivez sa limite, même au-dessus de 3 mm.$sec_txt$),
    ('301', 'S4_DEPOSE', 'f534dc9f7be3401eb3a4d7985738d0fe', 'd4515f1b2a7e08066bafb7fab07c9968', 1,
     $sec_txt$Si le frein de stationnement est électrique, mettez les étriers arrière en mode entretien avec l'outil de diagnostic. Sans cet outil, ne touchez pas aux plaquettes arrière.$sec_txt$,
     $sec_txt$Si le frein de stationnement est électrique : calez les roues avant toute commande pouvant desserrer le frein. Pour les étriers concernés, suivez la procédure exacte du constructeur pour la mise en mode entretien, la remise en service et le contrôle à l'arrêt. Si la procédure ou l'outil requis manque, confiez l'intervention à un atelier. Ne roulez pas si le fonctionnement n'est pas confirmé. Sans l'outil de diagnostic, ne touchez pas aux plaquettes arrière.$sec_txt$),
    ('302', 'S4_REPOSE', 'a480a2d09b06e20a62ddb16a3182a8d0', 'dfe49c659156ceb9670157065f6a2050', 1,
     $sec_txt$fissuré, profondément rayé ou plus mince que le minimum gravé dessus.$sec_txt$,
     $sec_txt$fissuré, profondément rayé, ou s'il a atteint le minimum gravé dessus.$sec_txt$),
    ('302', 'S4_REPOSE', 'a480a2d09b06e20a62ddb16a3182a8d0', 'dfe49c659156ceb9670157065f6a2050', 2,
     $sec_txt$remettez-le en service avec l'outil de diagnostic.$sec_txt$,
     $sec_txt$suivez la procédure exacte du constructeur pour la remise en service et le contrôle à l'arrêt, avec l'outil de diagnostic. Ne roulez pas si le fonctionnement n'est pas confirmé.$sec_txt$),
    ('conseil-407-S6', 'S6', '02b6c2ab3692f74c5de5d6947e7391b5', '3b6cc48674b39458d389cccea1e7666d', 1,
     $sec_txt$évitez les freinages brusques pendant les premiers trajets et gardez plus de distance.$sec_txt$,
     $sec_txt$gardez plus de distance pendant les premiers trajets. Évitez les freinages brusques inutiles. En urgence, freinez sans hésiter aussi fort que nécessaire.$sec_txt$),
    ('303', 'S7', '33b5a27e3d2548ade141332b5d7531ef', '19ff00b61bc1e59ee0fe8bf626000d27', 1,
     $sec_txt$S'il est fissuré, profondément rayé ou plus mince que le minimum gravé dessus, remplacez$sec_txt$,
     $sec_txt$S'il est fissuré, profondément rayé, ou s'il a atteint le minimum gravé dessus, remplacez$sec_txt$),
    ('303', 'S7', '33b5a27e3d2548ade141332b5d7531ef', '19ff00b61bc1e59ee0fe8bf626000d27', 2,
     $sec_txt$S'il est craquelé, gonflé ou abîmé, remplacez-le.$sec_txt$,
     $sec_txt$Un flexible abîmé ou qui fuit impose de ne pas rouler. Faites-le remplacer, puis faites purger et vérifier le circuit selon la procédure du constructeur avant toute remise en circulation. C'est aussi le cas s'il est craquelé ou gonflé.$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_temoin_d_usure_lecture_aveugle) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '407' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_temoin_d_usure_lecture_aveugle : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_temoin_d_usure_lecture_aveugle : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_temoin_d_usure_lecture_aveugle LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '407' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_temoin_d_usure_lecture_aveugle WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_temoin_d_usure_lecture_aveugle : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '407';
  END LOOP;
END
$sec_temoin_d_usure_lecture_aveugle$;
