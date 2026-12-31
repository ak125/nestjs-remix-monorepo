-- =============================================================================
-- Migration : Disque de frein, page conseils R3, consignes dangereuses signalées par la lecture à l'aveugle
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 82, 3 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : frein électrique, purge, voyant de frein rouge, moteur tourné à la main, moteur mal soutenu, contact coupé en roulant, airbag, liquide de frein.
-- RETOUR : 20261231_seo_r3_disque_de_frein_lecture_aveugle.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_disque_de_frein_lecture_aveugle$
DECLARE
  v_total constant integer := 3;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_disque_de_frein_lecture_aveugle (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_disque_de_frein_lecture_aveugle (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('108', 'S4_DEPOSE', '2c20634730ca71f59df477f1363a0509', '182d61a7447799548a84dd852d999c8c', 1,
     $sec_txt$<li>Garez la voiture sur un sol plat$sec_txt$,
     $sec_txt$<li>Attendez que les roues et les freins soient froids.</li>
  <li>Garez la voiture sur un sol plat$sec_txt$),
    ('108', 'S4_DEPOSE', '2c20634730ca71f59df477f1363a0509', '182d61a7447799548a84dd852d999c8c', 2,
     $sec_txt$Si le frein de stationnement est électrique, mettez ensuite les étriers arrière en position de montage avec l'outil de diagnostic, selon la procédure prévue pour ce montage. Selon ATE, l'étrier peut être abîmé sans cela. Sans cet outil, ne touchez pas à l'étrier arrière.$sec_txt$,
     $sec_txt$Si le frein de stationnement est électrique : calez les roues avant toute commande pouvant desserrer le frein. Pour les étriers concernés, suivez la procédure exacte du constructeur pour la mise en mode entretien, la remise en service et le contrôle à l'arrêt. Si la procédure ou l'outil requis manque, confiez l'intervention à un atelier. Ne roulez pas si le fonctionnement n'est pas confirmé. Selon ATE, l'étrier peut être abîmé sans la mise en position de montage. Sans l'outil de diagnostic, ne touchez pas à l'étrier arrière.$sec_txt$),
    ('109', 'S4_REPOSE', '1787c07832fdf2dbe7ca48220a890737', '77baba29c84363509d21c2c7e10b6475', 1,
     $sec_txt$<li>Avant de démarrer le moteur, appuyez$sec_txt$,
     $sec_txt$<li>Si le réservoir a été ouvert, protégez-le de toute contamination, vérifiez le niveau et refermez-le selon la notice avant l'essai.</li>
  <li>Avant de démarrer le moteur, appuyez$sec_txt$),
    ('774', 'S6', 'a72ef5c027aa085b7c76e985d4155e48', '9a53ce77f69427e41959cba8f965c17b', 1,
     $sec_txt$terminez avec l'outil de diagnostic, par l'opération de serrage des freins.$sec_txt$,
     $sec_txt$suivez la procédure exacte du constructeur pour la remise en service et le contrôle à l'arrêt, avec l'outil requis. Ne roulez pas si le fonctionnement n'est pas confirmé.$sec_txt$),
    ('774', 'S6', 'a72ef5c027aa085b7c76e985d4155e48', '9a53ce77f69427e41959cba8f965c17b', 2,
     $sec_txt$un disque neuf qui chauffe trop s'abîme.$sec_txt$,
     $sec_txt$un disque neuf qui chauffe trop s'abîme. Évitez les freinages brusques inutiles. En urgence, freinez sans hésiter aussi fort que nécessaire.$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_disque_de_frein_lecture_aveugle) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '82' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_disque_de_frein_lecture_aveugle : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_disque_de_frein_lecture_aveugle : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_disque_de_frein_lecture_aveugle LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '82' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_disque_de_frein_lecture_aveugle WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_disque_de_frein_lecture_aveugle : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '82';
  END LOOP;
END
$sec_disque_de_frein_lecture_aveugle$;
