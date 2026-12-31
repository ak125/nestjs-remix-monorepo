-- =============================================================================
-- Migration : Kit d'embrayage, page conseils R3, gestes dangereux trouvés à la lecture entière des pages
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 479, 4 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : voiture non calée, essai sur route avant le contrôle de la pédale, roulement usé, poussière de frein, gaz d'échappement.
-- RETOUR : 20261231_seo_r3_kit_d_embrayage_lecture_entiere.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_kit_d_embrayage_lecture_entiere$
DECLARE
  v_total constant integer := 4;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_kit_d_embrayage_lecture_entiere (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_kit_d_embrayage_lecture_entiere (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('390', 'S1', '114ea9c633363f85d54d780289581702', 'b606c20bb7093485e5ee4a7042fa7c4d', 1,
     $sec_txt$Cric de boîte de vitesses ou cric hydraulique rouleur$sec_txt$,
     $sec_txt$Vérin ou support prévu pour porter une boîte de vitesses$sec_txt$),
    ('391', 'S2', 'f1b3438dcd0246ce7413949c0a0748c9', 'd98aeb663a3b58a1e382002f791d6e0f', 1,
     $sec_txt$essayer de passer en 1re à l'arrêt avec le moteur tournant ; si la boîte résiste, c'est la confirmation d'un dégagement incomplet$sec_txt$,
     $sec_txt$si l'embrayage accroche, si la voiture avance pédale enfoncée ou si un rapport résiste, ne forcez pas et faites contrôler l'embrayage en atelier$sec_txt$),
    ('391', 'S2', 'f1b3438dcd0246ce7413949c0a0748c9', 'd98aeb663a3b58a1e382002f791d6e0f', 2,
     $sec_txt$tester le démarrage en 1re vitesse sur sol plat sans accélération ; des vibrations à ce moment signalent un disque à remplacer$sec_txt$,
     $sec_txt$ne cherchez pas à reproduire le défaut. Faites contrôler l'embrayage en atelier$sec_txt$),
    ('391', 'S2', 'f1b3438dcd0246ce7413949c0a0748c9', 'd98aeb663a3b58a1e382002f791d6e0f', 3,
     $sec_txt$tester en 4e ou 5e vitesse en accélération progressive sur route dégagée ; si le régime monté sans que la voiture suive, l'embrayage doit être remplacé sans délai pour éviter la casse du mécanisme$sec_txt$,
     $sec_txt$ne cherchez pas à reproduire le patinage sur la route. Faites contrôler l'embrayage en atelier sans délai, pour éviter la casse du mécanisme$sec_txt$),
    ('393', 'S4_DEPOSE', 'cdc36039f6f7fe14b9ea519317f7ec28', '0c264e9f61356b9bbb7c14954b998314', 1,
     $sec_txt$- Levez et calez le véhicule.<br>$sec_txt$,
     $sec_txt$- Levez la voiture aux points de levage prévus, sur un sol plat et stable, et posez-la tout de suite sur des chandelles. Ne travaillez jamais dessous si elle tient avec le cric seul.<br>$sec_txt$),
    ('393', 'S4_DEPOSE', 'cdc36039f6f7fe14b9ea519317f7ec28', '0c264e9f61356b9bbb7c14954b998314', 2,
     $sec_txt$- Soutenez le moteur avec crique ou un palan ou une chèvre ou barre de fer et un crochet avant de démontez les supports de la boîte de vitesses.<br>$sec_txt$,
     $sec_txt$- Faites soutenir le moteur avec les outils et aux points prévus par le constructeur, avant de démonter un support. N'appuyez jamais un cric au hasard sous le carter. Sans procédure adaptée, confiez l'intervention à un atelier.<br>- Faites porter la boîte de vitesses par un vérin ou un support prévu pour elle, avant de retirer ses supports et ses fixations. Elle est lourde : ne la retenez jamais à la main et ne restez jamais dessous.<br>$sec_txt$),
    ('393', 'S4_DEPOSE', 'cdc36039f6f7fe14b9ea519317f7ec28', '0c264e9f61356b9bbb7c14954b998314', 3,
     $sec_txt$- Immobilisez le <b>volant moteur</b>$sec_txt$,
     $sec_txt$- Ne soufflez pas et ne balayez pas à sec la poussière de l'embrayage : elle est dangereuse à respirer. Portez un masque FFP3 et essuyez avec un chiffon humide.<br>- Immobilisez le <b>volant moteur</b>$sec_txt$),
    ('394', 'S4_REPOSE', '183fed7b75aa1df8e42547a6df9858d9', '0bf524a7a78dc054d7cdf0896889ac1e', 1,
     $sec_txt$- Remontez la boîte de vitesses.<br>$sec_txt$,
     $sec_txt$- Remontez la boîte de vitesses, portée par un vérin ou un support prévu pour elle, moteur toujours soutenu. Ne retirez ces soutiens qu'une fois la boîte et ses supports fixés selon la notice.<br>$sec_txt$),
    ('394', 'S4_REPOSE', '183fed7b75aa1df8e42547a6df9858d9', '0bf524a7a78dc054d7cdf0896889ac1e', 2,
     $sec_txt$- Contrôlez le passage des rapports de vitesses en appuyant sur la <b>pédale d'embrayage</b>.<br>- Démarrez le moteur.<br>$sec_txt$,
     $sec_txt$- Moteur arrêté, contrôlez le passage des rapports de vitesses en appuyant sur la <b>pédale d'embrayage</b>, puis revenez au point mort.<br>- Faites vérifier le remontage et le retrait de l'outil de blocage du volant moteur. Voiture sur ses roues, immobilisée dehors, boîte au point mort et frein de stationnement serré, dégagez les abords avant tout démarrage.<br>- Démarrez le moteur.<br>$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_kit_d_embrayage_lecture_entiere) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '479' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_kit_d_embrayage_lecture_entiere : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_kit_d_embrayage_lecture_entiere : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_kit_d_embrayage_lecture_entiere LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '479' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_kit_d_embrayage_lecture_entiere WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_kit_d_embrayage_lecture_entiere : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '479';
  END LOOP;
END
$sec_kit_d_embrayage_lecture_entiere$;
