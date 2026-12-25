-- R3 Amortisseur (854) : ajouts ressort et butée (S3), contrôles au remontage (S4_REPOSE et S5).
-- Après 20261226_seo_r3_guide_achat_sans_lien_mandat_oc. Le retour conserve son retrait du renvoi sans lien.
-- Les trois modifications sont solidaires. Refuser toute version inconnue avant de la remplacer.
SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '15s';

DO $guide$
DECLARE
  v_edit record;
  v_content text;
  v_result text;
  v_next text;
BEGIN
  FOR v_edit IN
    SELECT * FROM (VALUES
      ('9d9f1f22-ab03-4b09-982f-de0448e93629', 'S3',
       'd69eaf0e538e23fd7143864c8158b7b2', '8dbea5a79f5e258d7360c8f3f597fae5',
       $html$Comparer les cotes et le type de fixation haute et basse.</p>$html$,
       $html$Comparer les cotes et le type de fixation haute et basse.</p><h3>Ressort de suspension ou amortisseur, que faut-il contrôler ?</h3><p>Si la voiture penche d’un côté à l’arrêt sur un sol plat, faites contrôler le <strong>ressort de suspension</strong> du côté le plus bas. Il supporte le poids du véhicule et peut s’affaisser.</p><p>Si la voiture continue de rebondir après une bosse, faites aussi vérifier l’amortisseur. Il freine les oscillations du ressort. Ces indices orientent le contrôle sans suffire à désigner la pièce à remplacer.</p><h3>À quoi sert la butée élastique d’amortisseur ?</h3><p>Quand la suspension se comprime fortement, la <strong>butée élastique</strong> adoucit la fin de course. La <strong>coupelle</strong>, elle, fixe le haut de l’amortisseur à la carrosserie.</p><p>Vous avez repéré un kit de protection ? Vérifiez que la liste des pièces mentionne la butée en plus du soufflet. Si seul le soufflet est indiqué, faites confirmer le contenu du kit avant de commander.</p>$html$),
      ('518', 'S4_REPOSE',
       'db0b92ddb84081d78c6923e22ea5baa2', 'd01cc7708922f65ba65f093c330848e2',
       $html$<li>Contrôler et remplacer si nécessaire : <a href="/pieces/butee-elastique-d-amortisseur-1182.html"><strong>butée élastique d'amortisseur</strong></a>, coupelle supérieure à roulement et soufflet de protection de tige. Ces pièces s'usent au même rythme.</li>
<li>Insérer l'amortisseur dans son logement supérieur, <strong>tige chromée vers le haut</strong> (un amortisseur monotube tête en bas provoque une fuite immédiate).</li>$html$,
       $html$<li>Contrôler l’état de la <a href="/pieces/butee-elastique-d-amortisseur-1182.html"><strong>butée élastique d'amortisseur</strong></a>, de la coupelle supérieure et du soufflet de protection de la tige. Remplacer les pièces endommagées et suivre les préconisations du constructeur.</li>
<li>Respecter le sens de montage indiqué par le fabricant pour la référence installée. Insérer l’amortisseur dans son logement supérieur.</li>$html$),
      ('59d65fd1-c755-408b-9457-9f6d72907720', 'S5',
       '86280ec066c9d695f8b1f7f8fdef57eb', '8ed4b74c1183735f1efa75354859fa57',
       $html$<li><strong>Oublier coupelle, butée et soufflet lors du remplacement</strong> — La coupelle supérieure (palier de pivot avant), la butée de suspension et le soufflet de protection de la tige s'usent au même rythme que l'amortisseur. Remonter un amortisseur neuf avec une butée fissurée ou une coupelle à roulement grippé recréera des bruits de claquement à froid dans les 6 mois. Ces pièces sont vendues en kit et représentent un faible surcoût pour une intervention durable.</li>$html$,
       $html$<li><strong>Négliger la coupelle, la butée et le soufflet</strong> — Avant le remontage, recherchez les fissures sur la butée et les déchirures sur le soufflet. Faites aussi contrôler la coupelle et son roulement si elle en est équipée. Remplacez toute pièce endommagée.</li>$html$)
    ) AS edits(id, section_type, before_hash, after_hash, old_html, new_html)
    ORDER BY section_type
  LOOP
    SELECT sgc_content INTO STRICT v_content
      FROM public.__seo_gamme_conseil
     WHERE sgc_id = v_edit.id AND sgc_pg_id = '854'
       AND sgc_section_type = v_edit.section_type
       FOR UPDATE;
    CONTINUE WHEN md5(v_content) = v_edit.after_hash;
    IF md5(v_content) IS DISTINCT FROM v_edit.before_hash THEN
      RAISE EXCEPTION 'R3 amortisseur 854 % : contenu inattendu', v_edit.section_type;
    END IF;

    v_next := replace(v_content, v_edit.old_html, v_edit.new_html);
    IF v_edit.section_type = 'S5' THEN
      v_next := replace(v_next,
        $html$<li><strong>Monter l'amortisseur tête en bas</strong> — La tige chromée doit toujours pointer vers le haut. Un amortisseur monotube inversé provoque une fuite d'huile immédiate (la chambre à gaz se retrouve en bas). Vérifier l'orientation avant montage : la tige polie (chromée ou dorée) = partie haute, le corps plus large = partie basse.</li>$html$,
        $html$<li><strong>Se fier à la forme de l’amortisseur pour l’orienter</strong> — Avant de le mettre en place, vérifiez le sens de montage dans la notice du fabricant pour la référence choisie.</li>$html$);
    END IF;

    UPDATE public.__seo_gamme_conseil
       SET sgc_content = v_next
     WHERE sgc_id = v_edit.id AND sgc_pg_id = '854'
       AND sgc_section_type = v_edit.section_type AND sgc_content = v_content
    RETURNING sgc_content INTO STRICT v_result;
    IF md5(v_result) IS DISTINCT FROM v_edit.after_hash THEN
      RAISE EXCEPTION 'R3 amortisseur 854 % : résultat inattendu', v_edit.section_type;
    END IF;
  END LOOP;
END
$guide$;
