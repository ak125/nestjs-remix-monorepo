-- =============================================================================
-- Migration : Cardan, page conseils R3, symptômes, soufflet déchiré, deux questions
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 13, 8 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- L'ancienne attribution au joint côté boîte est retirée. Le bruit seul ne permet pas de localiser le défaut.
-- Deux questions posées sur google.fr manquaient ; le rôle et le choix disaient à tort de changer le cardan dès que le soufflet est déchiré.
-- Mêmes mots partout pour la bague d'étanchéité et les deux joints.
-- RETOUR : 20261231_seo_r3_cardan_symptomes_reponses.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_cardan_symptomes_reponses$
DECLARE
  v_total constant integer := 8;
  v_avant integer;
  v_apres integer;
  v_texte text;
  v_ecrit text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_cardan_symptomes_reponses (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_cardan_symptomes_reponses (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('45', 'S1', 'c01dde4e9b4448020afcb2795b304f6d', '630df64c6e5ef97708c220af94af0624', 1,
     $sec_txt$Un soufflet déchiré entraîne une contamination immédiate de la graisse par l'eau et la saleté, puis l'usure accélérée du joint — conduisant au remplacement du cardan complet.$sec_txt$,
     $sec_txt$Quand il se déchire, la graisse sort, l'eau et la saleté entrent, et le joint s'use vite. Si le joint est sain, le remplacement du soufflet avec la graisse et les fixations prévues peut suffire.$sec_txt$),
    ('45', 'S1', 'c01dde4e9b4448020afcb2795b304f6d', '630df64c6e5ef97708c220af94af0624', 2,
     $sec_txt$Il est présent sur les véhicules à traction avant (2 cardans par essieu) et les 4x4. Le <strong>cardan externe</strong> (côté roue)$sec_txt$,
     $sec_txt$Il est présent sur les tractions avant, les 4x4 et certaines propulsions. Le <strong>joint côté roue</strong>$sec_txt$),
    ('45', 'S1', 'c01dde4e9b4448020afcb2795b304f6d', '630df64c6e5ef97708c220af94af0624', 3,
     $sec_txt$Le <strong>cardan interne</strong> (côté boîte)$sec_txt$,
     $sec_txt$Le <strong>joint côté boîte</strong>$sec_txt$),
    ('48', 'S2', '53d023f86ff58dc5bf34e0c09640d9da', '082b74cc506549d3984b8fc8e7353b8c', 1,
     $sec_txt$Ne pas attendre la panne complète pour intervenir.<br><b>Symptômes d'usure :</b><br>- Claquement braquant accélérant marche arrière<br>- Vibrations ressenties vitesse constante<br>- Graisse noire visible jante passage<br>- Soufflet de cardan déchiré ou fendu visible<br>- Bruit roulement change selon angle<br>- Plus de 150 000 km sans vérification des soufflets
<p>Le claquement qui apparaît en braquant fort et accélérant en marche arrière est le symptôme classique d un joint homonetique interne use</p>
<p>De la graisse noire projetée sur la jante ou le passage de roue signifie que le soufflet est crevé — intervenir avant que le joint ne se détruise</p>
<p>Les vibrations à vitesse constante sur route droite évoquent plutôt un cardan externe ou un desequilibrage</p>$sec_txt$,
     $sec_txt$Un cardan usé se remarque au bruit, aux vibrations et à la graisse qui s'échappe.<br><b>Symptômes d'usure :</b><br>- Claquement répété en virage<br>- Claquement à l'accélération<br>- Vibrations<br>- Fuite de graisse au niveau du soufflet<br>- Soufflet de cardan déchiré ou fendu
<p>Un claquement répété en virage ou à l'accélération, des vibrations ou une fuite de graisse au niveau du soufflet peuvent alerter. L'atelier vérifie l'origine de ces signes avant de conclure.</p>
<p>D'autres pièces donnent des signes proches. Un jeu dans une rotule de direction peut provoquer un bruit en virage. Un support moteur usé provoque parfois des vibrations. Des vibrations du volant à certaines vitesses peuvent aussi venir d'un mauvais équilibrage des roues.</p>
<p>Faire contrôler sans attendre un soufflet déchiré, ses colliers et le joint.</p>$sec_txt$),
    ('f0441ddd-1232-4609-852e-6a57625db54f', 'S3', 'a96f9099a2ba1e8e611c203aff7d19d4', '61054f658b41ad69f78886b6a55925a1', 1,
     $sec_txt$un soufflet déchiré doit conduire au remplacement du cardan, la graisse répandue accélère l'usure interne$sec_txt$,
     $sec_txt$un soufflet déchiré demande un contrôle du joint : sain, on change le soufflet et la graisse ; abîmé, le joint ou le cardan complet$sec_txt$),
    ('f0441ddd-1232-4609-852e-6a57625db54f', 'S3', 'a96f9099a2ba1e8e611c203aff7d19d4', '61054f658b41ad69f78886b6a55925a1', 2,
     $sec_txt$Cardan complet ou arbre seul$sec_txt$,
     $sec_txt$Cardan complet ou soufflet seul$sec_txt$),
    ('5c0f24e1-b9ce-41a5-9898-f244738f8add', 'S8', '4864870cd7c33f7ba0befa82c5387d6e', 'c35c4532161a67d30a8e22c8996c6126', 1,
     $sec_txt$Claquement en braquant et accélérant (manœuvres), vibrations à vitesse constante, graisse visible sur la jante ou sous le passage de roue.</p></details>$sec_txt$,
     $sec_txt$Un claquement répété en virage ou à l'accélération, des vibrations ou une fuite de graisse au niveau du soufflet peuvent alerter. L'atelier vérifie l'origine de ces signes avant de conclure.</p></details>
<details><summary><b>Peut-on rouler avec un cardan usé ?</b></summary><p>Ne roulez pas avec un cardan qui claque ou provoque des vibrations. Si ces signes apparaissent en route, arrêtez-vous dès que vous pouvez le faire en sécurité et contactez l'assistance avant de repartir. Une rupture peut entraîner une perte de motricité. Même sans bruit, faites contrôler sans attendre tout soufflet déchiré, ses colliers et le joint.</p></details>
<details><summary><b>Faut-il changer les deux cardans en même temps ?</b></summary><p>Pas systématiquement. L'atelier contrôle les joints et les soufflets des deux côtés. Si un seul côté est défectueux et que la procédure du constructeur le permet, la réparation peut se limiter à ce côté.</p></details>$sec_txt$),
    ('5c0f24e1-b9ce-41a5-9898-f244738f8add', 'S8', '4864870cd7c33f7ba0befa82c5387d6e', 'c35c4532161a67d30a8e22c8996c6126', 2,
     $sec_txt$Pas de périodicité fixe. Un cardan avec soufflets intacts peut durer 200 000+ km. À remplacer dès qu'un joint claque ou vibre.$sec_txt$,
     $sec_txt$Le kilométrage seul ne suffit pas pour décider. L'atelier contrôle les soufflets, leurs colliers et les joints, puis détermine la réparation adaptée au véhicule selon les prescriptions du constructeur.$sec_txt$),
    ('c6dbb6a4-a627-4b23-b228-d9d1c9ab6683', 'S6', 'a3ac2821d5255ecb9574dff5633a3e34', '38903dfea5f1f2d7c5fa5aaf446298b2', 1,
     $sec_txt$Inspecter l'absence de fuite d'huile de boîte côté joint spy$sec_txt$,
     $sec_txt$Vérifier qu'il n'y a pas de fuite d'huile à la bague d'étanchéité, à la sortie de la boîte$sec_txt$),
    ('c6dbb6a4-a627-4b23-b228-d9d1c9ab6683', 'S6', 'a3ac2821d5255ecb9574dff5633a3e34', '38903dfea5f1f2d7c5fa5aaf446298b2', 2,
     $sec_txt$le cardan peut être défectueux (rare mais possible sur pièce remanufacturée).$sec_txt$,
     $sec_txt$le cardan peut être défectueux.$sec_txt$),
    ('71dbfd37-97ec-435d-8346-4a15b2b44c75', 'S7', '8141f0a32e85026c24a814a07b0a5375', 'e73c0c84125b1d27600dca3b9703041d', 1,
     $sec_txt$L'atelier la remplace si l'huile fuit ou si le constructeur le prescrit.$sec_txt$,
     $sec_txt$L'atelier contrôle la bague d'étanchéité et la remplace si elle est endommagée, si elle fuit ou si le constructeur le prescrit pour ce montage.$sec_txt$),
    ('conseil-13-S_GARAGE-1775229744721', 'S_GARAGE', 'bfd9065ee7c9d7c68617d51a7e963d90', 'b737dedf94ff965694bdd049b0542bd5', 1,
     $sec_txt$ de défaillance (3 identifiées)$sec_txt$,
     $sec_txt$ de défaillance$sec_txt$),
    ('50', 'S4_REPOSE', 'ba2d38d36d09afa5b015b527d44e4aea', 'bc8018c986c5d061285c9c6ac8dfb728', 1,
     $sec_txt$Remplacer la <b>bague d'étanchéité de cardan</b> côté boîte de vitesses et nettoyer son logement.$sec_txt$,
     $sec_txt$L'atelier contrôle la <b>bague d'étanchéité</b> et la remplace si elle est endommagée, si elle fuit ou si le constructeur le prescrit pour ce montage. Nettoyer son logement.$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_cardan_symptomes_reponses) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '13' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_cardan_symptomes_reponses : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_cardan_symptomes_reponses : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_cardan_symptomes_reponses LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '13' AND c.sgc_section_type::text = r.section AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_cardan_symptomes_reponses WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_cardan_symptomes_reponses : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte
      WHERE sgc_id::text = r.id AND sgc_pg_id::text = '13' AND sgc_section_type::text = r.section AND md5(sgc_content) = r.md5_avant
      RETURNING md5(sgc_content) INTO STRICT v_ecrit;
    IF v_ecrit IS DISTINCT FROM r.md5_apres THEN
      RAISE EXCEPTION 'sec_cardan_symptomes_reponses : texte relu après écriture différent du texte prévu pour la ligne % ; rien n''est écrit', r.id;
    END IF;
  END LOOP;
END
$sec_cardan_symptomes_reponses$;
