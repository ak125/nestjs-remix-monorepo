-- =============================================================================
-- Migration : Support moteur, page conseils R3, soutien du moteur, vis de vilebrequin, gaz d'échappement
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 247, 5 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : cric et cale de bois proposés sous le moteur ; moteur tourné au vilebrequin sans garantie
--    que le pignon soit maintenu ; essai moteur tournant sans mise en garde suffisante sur les gaz.
-- RETOUR : 20261231_seo_r3_support_moteur_securite_moteur.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_support_moteur_securite_moteur$
DECLARE
  v_total constant integer := 5;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_support_moteur_securite_moteur (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_support_moteur_securite_moteur (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('177', 'S2', '465f5fa7b8f2fa91bc19f00a9fe4160e', 'e52ae527478a3d2315a0cfc633247198', 1,
     $sec_txt$L'essai moteur tournant se fait à deux :$sec_txt$,
     $sec_txt$Faites l'essai moteur tournant à l'extérieur, loin des portes et des fenêtres. Ne le faites jamais dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer. L'essai moteur tournant se fait à deux :$sec_txt$),
    ('178', 'S4_DEPOSE', 'f4caec36a3cfc84b3a948307ef0330fd', '3389e772a3fb3c2e14927b1fa8ea491a', 1,
     $sec_txt$une barre de soutien du moteur ou un second cric avec une large cale en bois,$sec_txt$,
     $sec_txt$les outils de soutien du moteur prévus par le constructeur,$sec_txt$),
    ('178', 'S4_DEPOSE', 'f4caec36a3cfc84b3a948307ef0330fd', '3389e772a3fb3c2e14927b1fa8ea491a', 2,
     $sec_txt$Installez la barre de soutien, ou le second cric avec la cale en bois à plat entre le cric et le carter. Soulagez le poids du moteur sans le soulever. Faites-le avant de desserrer la moindre vis du support.$sec_txt$,
     $sec_txt$Avant de desserrer la moindre vis du support, faites soutenir le moteur avec les outils et aux points prévus par le constructeur. Soulagez son poids sans le soulever. Sans procédure adaptée, confiez l'intervention à un atelier.$sec_txt$),
    ('178', 'S4_DEPOSE', 'f4caec36a3cfc84b3a948307ef0330fd', '3389e772a3fb3c2e14927b1fa8ea491a', 3,
     $sec_txt$Ne vous glissez jamais sous un moteur tenu par un cric seul : gardez la barre ou un second appui.$sec_txt$,
     $sec_txt$Ne vous glissez jamais sous un moteur tenu par un cric.$sec_txt$),
    ('179', 'S4_REPOSE', '155f2cac80306e2bbffc46157de09f97', 'd3be272e5e66ef91b8b698067b0c66bf', 1,
     $sec_txt$Baissez le cric lentement, jusqu'à ce que le poids repose sur le support. Gardez les mains hors de l'espace qui se referme.$sec_txt$,
     $sec_txt$Transférez progressivement le poids du moteur sur ses supports selon la procédure du constructeur, avec le dispositif de soutien installé. Gardez les mains hors de l'espace qui se referme.$sec_txt$),
    ('179', 'S4_REPOSE', '155f2cac80306e2bbffc46157de09f97', 'd3be272e5e66ef91b8b698067b0c66bf', 2,
     $sec_txt$Enlevez la barre ou le second cric, puis remontez le cache sous le moteur avec toutes ses vis.$sec_txt$,
     $sec_txt$Retirez le dispositif de soutien du moteur au moment prévu par le constructeur, puis remontez le cache sous le moteur avec toutes ses vis.$sec_txt$),
    ('conseil-247-S5-1771439229697', 'S5', '57bcc4f9ce16f83d725b25a8b126d9fe', 'f07f6947269234036e54271c60ab84b5', 1,
     $sec_txt$posez la barre de soutien, ou le cric et sa cale en bois, avant tout desserrage$sec_txt$,
     $sec_txt$faites soutenir le moteur avec les outils et aux points prévus par le constructeur, avant tout desserrage$sec_txt$),
    ('conseil-247-S5-1771439229697', 'S5', '57bcc4f9ce16f83d725b25a8b126d9fe', 'f07f6947269234036e54271c60ab84b5', 2,
     $sec_txt$<strong>Appuyer le cric directement sur le carter</strong> — il peut se déformer ou se fendre → placez une large cale en bois à plat entre les deux$sec_txt$,
     $sec_txt$<strong>Appuyer un cric au hasard sous le carter, même avec une cale en bois</strong> — il peut se déformer ou se fendre → utilisez seulement les points de soutien prévus par le constructeur$sec_txt$),
    ('conseil-247-S6', 'S6', 'bc7ef90125ce6f8edd82649a28f8c0ee', '2578a396bd2e811df23f07a6c15e8a40', 1,
     $sec_txt$démarrez dehors ou dans un lieu bien aéré.$sec_txt$,
     $sec_txt$démarrez dehors, loin des portes et des fenêtres. Ne le faites jamais dans un garage, même porte ouverte : les gaz d'échappement peuvent tuer.$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_support_moteur_securite_moteur) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '247' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_support_moteur_securite_moteur : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_support_moteur_securite_moteur : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_support_moteur_securite_moteur LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '247' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_support_moteur_securite_moteur WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_support_moteur_securite_moteur : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '247';
  END LOOP;
END
$sec_support_moteur_securite_moteur$;
