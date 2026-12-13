-- Hobusetall | Kaaren Tabor, TA-25A
-- Katsed kasutavad oma andmeid ja lõpetavad ROLLBACK-iga.
-- Käivita pärast muudatuste skripti. Vea korral tagastab katse SQL-vea.
USE hobutall_oppe_A;
SET time_zone = '+00:00';

DROP PROCEDURE IF EXISTS hobusetalli_testid;
DROP PROCEDURE IF EXISTS test_oota_keeldu;
DROP PROCEDURE IF EXISTS test_kontrolli;

DELIMITER //

CREATE PROCEDURE test_kontrolli(IN p_tingimus BOOLEAN, IN p_viga VARCHAR(128))
BEGIN
    IF p_tingimus IS NOT TRUE THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = p_viga;
    END IF;
END//

CREATE PROCEDURE test_oota_keeldu(IN p_sql TEXT, IN p_oodatud VARCHAR(100))
BEGIN
    DECLARE v_viga TEXT DEFAULT NULL;
    DECLARE v_teade VARCHAR(128);

    SET @test_lause = p_sql;
    PREPARE test_lause FROM @test_lause;
    BEGIN
        DECLARE CONTINUE HANDLER FOR SQLSTATE '45000'
            GET DIAGNOSTICS CONDITION 1 v_viga = MESSAGE_TEXT;
        EXECUTE test_lause;
    END;
    DEALLOCATE PREPARE test_lause;

    IF v_viga IS NULL OR LOCATE(p_oodatud, v_viga) = 0 THEN
        SET v_teade = LEFT(CONCAT('Oodati keeldu „', p_oodatud, '”. Tulemus: ',
                                 COALESCE(v_viga, 'päring õnnestus')), 128);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_teade;
    END IF;
END//

CREATE PROCEDURE hobusetalli_testid()
BEGIN
    DECLARE v_csv_esimene, v_csv_teine BIGINT UNSIGNED;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    INSERT INTO isik (isikukood, eesnimi, perenimi)
    VALUES ('TEST-OMANIK-01','Andres','Kask');
    SET @test_a = LAST_INSERT_ID();
    INSERT INTO isik (isikukood, eesnimi, perenimi)
    VALUES ('TEST-OMANIK-02','Anne','Tamm');
    SET @test_b = LAST_INSERT_ID();
    INSERT INTO isik (isikukood, eesnimi, perenimi, on_veterinaar, on_treener, on_tootaja)
    VALUES ('TEST-ROLL-01', 'Aili','Mets', TRUE, TRUE, TRUE);
    SET @test_roll1 = LAST_INSERT_ID();
    INSERT INTO isik (isikukood, eesnimi, perenimi, on_veterinaar, on_treener, on_tootaja)
    VALUES ('TEST-ROLL-02', 'Olev','Pihl', TRUE, TRUE, TRUE);
    SET @test_roll2 = LAST_INSERT_ID();

    INSERT INTO tootaja (isik_id, amet) VALUES (@test_roll1, 'Tallihooldaja');
    SET @test_tootaja1 = LAST_INSERT_ID();
    INSERT INTO tootaja (isik_id, amet) VALUES (@test_roll2, 'Tallihooldaja');
    SET @test_tootaja2 = LAST_INSERT_ID();
    INSERT INTO tootaja (isik_id, amet) VALUES (@test_a, 'Endine töötaja');
    SET @test_tootaja_aktiivsuseta = LAST_INSERT_ID();
    INSERT INTO tall (nimi, aadress) VALUES ('Katsetall', 'Katsetee 1');
    SET @test_tall = LAST_INSERT_ID();
    INSERT INTO boks (tall_id, number) VALUES (@test_tall, 'K01');
    SET @test_boks1 = LAST_INSERT_ID();
    INSERT INTO boks (tall_id, number) VALUES (@test_tall, 'K02');
    SET @test_boks2 = LAST_INSERT_ID();
    INSERT INTO hobune (ueln, nimi, toug, sugu, sunniaeg)
    VALUES ('999TEST00000001','Katsehobune','Tori hobune','takk','2010-03-12');
    SET @test_hobune = LAST_INSERT_ID();
    INSERT INTO hobune (ueln, nimi, toug, sugu, sunniaeg)
    VALUES ('999TEST00000002','Teine katsehobune','Eesti hobune','mara','2012-01-21');
    SET @test_hobune2 = LAST_INSERT_ID();

    -- 1. Rollid. Sobiva isikuga INSERT ja vastutaja muutmine õnnestuvad.
    -- Omanikul puuduvad vajalikud rollid. Tema määramine peab andma SQLSTATE 45000.
    INSERT INTO veterinaarvisiit (hobune_id, veterinaar_id, toimus_at, pohjus)
    VALUES (@test_hobune, @test_roll1, '2024-01-03 10:00:00', 'Katseülevaatus');
    SET @test_visiit = LAST_INSERT_ID();
    UPDATE veterinaarvisiit SET veterinaar_id = @test_roll2 WHERE visiit_id = @test_visiit;
    CALL test_oota_keeldu(
        'INSERT INTO veterinaarvisiit (hobune_id, veterinaar_id, toimus_at)
         VALUES (@test_hobune, @test_a, UTC_TIMESTAMP(6))', 'Visiit vajab veterinaari');
    CALL test_oota_keeldu(
        'UPDATE veterinaarvisiit SET veterinaar_id = @test_a WHERE visiit_id = @test_visiit',
        'Visiit vajab veterinaari');
    CALL test_oota_keeldu('DELETE FROM veterinaarvisiit WHERE visiit_id = @test_visiit', 'kirje peab säilima');

    INSERT INTO treening (hobune_id, treener_id, planeeritud_algus, planeeritud_lopp)
    VALUES (@test_hobune, @test_roll1, '2024-01-10 10:00:00', '2024-01-10 11:00:00');
    SET @test_treening = LAST_INSERT_ID();
    UPDATE treening SET treener_id = @test_roll2 WHERE treening_id = @test_treening;
    CALL test_oota_keeldu(
        'INSERT INTO treening (hobune_id, treener_id, planeeritud_algus, planeeritud_lopp)
         VALUES (@test_hobune, @test_a, ''2024-01-10 10:00:00'', ''2024-01-10 11:00:00'')',
        'Treening vajab treeneri');
    CALL test_oota_keeldu('UPDATE treening SET treener_id = @test_a WHERE treening_id = @test_treening',
                          'Treening vajab treeneri');

    INSERT INTO toovahetus (tootaja_id, tall_id, algus, lopp)
    VALUES (@test_tootaja1, @test_tall, '2024-01-10 08:00:00', '2024-01-10 16:00:00');
    SET @test_vahetus = LAST_INSERT_ID();
    UPDATE toovahetus SET tootaja_id = @test_tootaja2 WHERE vahetus_id = @test_vahetus;
    CALL test_oota_keeldu(
        'INSERT INTO toovahetus (tootaja_id, tall_id, algus, lopp)
         VALUES (@test_tootaja_aktiivsuseta, @test_tall, ''2024-01-10 08:00:00'', ''2024-01-10 16:00:00'')',
        'Vahetus vajab töötaja');
    CALL test_oota_keeldu(
        'UPDATE toovahetus SET tootaja_id = @test_tootaja_aktiivsuseta WHERE vahetus_id = @test_vahetus',
        'Vahetus vajab töötaja');

    CALL test_kontrolli(
        (SELECT veterinaar_id = @test_roll2 FROM veterinaarvisiit WHERE visiit_id = @test_visiit)
        AND (SELECT treener_id = @test_roll2 FROM treening WHERE treening_id = @test_treening)
        AND (SELECT tootaja_id = @test_tootaja2 FROM toovahetus WHERE vahetus_id = @test_vahetus),
        'Sobivad vastutajad peavad pärast keeldusid säilima.');
    SELECT '1. Rollidega lisamine ja muutmine ning ülevaatuse säilitamine – korras' AS tulemus;

    -- 2. Isiku ajalugu. Tõstutundlik nimemuutus, koodimuutus ja rollimuutus annavad kolm versiooni.
    -- Muutumatu UPDATE ei lisa versiooni. Mineviku seisu ei saa muuta ega kustutada.
    UPDATE isik SET eesnimi = 'ANDRES' WHERE isik_id = @test_a;
    UPDATE isik SET isikukood = 'TEST-OMANIK-UUS' WHERE isik_id = @test_a;
    UPDATE isik SET on_treener = TRUE WHERE isik_id = @test_a;
    UPDATE isik SET eesnimi = 'ANDRES' WHERE isik_id = @test_a;
    CALL test_kontrolli((SELECT COUNT(*) = 3 FROM isik_ajalugu WHERE isik_id = @test_a),
                        'Oodati kolme ajaloolist isikuversiooni.');
    CALL test_kontrolli((SELECT COUNT(*) = 1 FROM isiku_versioonid
        WHERE isik_id = @test_a AND on_praegune = 1 AND kehtib_kuni IS NULL
          AND CAST(eesnimi AS BINARY) = 'ANDRES' AND isikukood = 'TEST-OMANIK-UUS' AND on_treener = 1),
        'Praeguses isikuversioonis peavad olema uued väärtused.');
    CALL test_kontrolli((SELECT COUNT(*) = 1 FROM isiku_versioonid
        WHERE isik_id = @test_a AND on_praegune = 0 AND kehtib_kuni > kehtib_alates
          AND CAST(eesnimi AS BINARY) = 'Andres' AND isikukood = 'TEST-OMANIK-01' AND on_treener = 0),
        'Algne nimi, kood ja roll peavad ajaloos säilima.');
    CALL test_oota_keeldu('UPDATE isik_ajalugu SET eesnimi = ''Muudetud'' WHERE isik_id = @test_a',
                          'ajalookirjet ei saa muuta');
    CALL test_oota_keeldu('DELETE FROM isik_ajalugu WHERE isik_id = @test_a',
                          'ajalookirjet ei saa kustutada');

    -- Oodatud tulemus. Vana aadress ja sellele saadetud teade jäävad alles pärast kontaktivahetust.
    INSERT INTO kontakt (isik_id, liik, vaartus, kehtib_alates)
    VALUES (@test_a, 'epost', 'vana@example.test', '2024-01-01');
    SET @test_kontakt = LAST_INSERT_ID();
    INSERT INTO suhtlus (saaja_id, saatja_id, kanal, kontakt_id, kasutatud_kontakt, toimus_at, teema)
    VALUES (@test_a, @test_roll1, 'epost', @test_kontakt, '', '2024-01-02', 'Katsesõnum');
    SET @test_suhtlus = LAST_INSERT_ID();
    CALL test_oota_keeldu(
        'INSERT INTO kontakt (isik_id, liik, vaartus, kehtib_alates)
         VALUES (@test_a, ''epost'', ''kattuv@example.test'', ''2024-01-03'')',
        'kontaktiperioodid kattuvad');
    UPDATE kontakt SET kehtib_kuni = '2024-02-01' WHERE kontakt_id = @test_kontakt;
    INSERT INTO kontakt (isik_id, liik, vaartus, kehtib_alates)
    VALUES (@test_a, 'epost', 'uus@example.test', '2024-02-01');
    CALL test_kontrolli((SELECT COUNT(*) = 2 FROM kontakt WHERE isik_id = @test_a)
        AND (SELECT vaartus = 'uus@example.test' FROM praegused_kontaktid WHERE isik_id = @test_a)
        AND (SELECT kasutatud_kontakt = 'vana@example.test' FROM suhtlus WHERE suhtlus_id = @test_suhtlus),
        'Kontaktivahetus peab säilitama vana kontakti ja teate sihtaadressi.');
    CALL test_oota_keeldu('DELETE FROM kontakt WHERE kontakt_id = @test_kontakt', 'ajalookirje peab säilima');
    CALL test_oota_keeldu('DELETE FROM suhtlus WHERE suhtlus_id = @test_suhtlus', 'Suhtluskirje peab säilima');
    SELECT '2. Isiku-, kontakti- ja suhtlusajalugu – korras' AS tulemus;

    -- 3. Boksivahetus säilitab liikmesuse ja vaba boksi saab kasutada teine hobune.
    -- Sama hobune ega boks ei saa olla korraga kahes aktiivses kasutuses.
    INSERT INTO hobuse_kuuluvus (hobune_id, boks_id, liitus_at)
    VALUES (@test_hobune, @test_boks1, '2024-01-01');
    SET @test_kuuluvus1 = LAST_INSERT_ID();
    CALL test_oota_keeldu(
        'INSERT INTO hobuse_kuuluvus (hobune_id, boks_id, liitus_at)
         VALUES (@test_hobune2, @test_boks1, ''2024-01-02'')',
        'kasutusperioodid kattuvad');
    CALL test_oota_keeldu(
        'INSERT INTO boksikasutus (hobune_id, boks_id, kuuluvus_id, kehtib_alates)
         VALUES (@test_hobune, @test_boks2, @test_kuuluvus1, ''2024-01-02'')',
        'Ava boksikasutus liikmesuse');
    CALL test_oota_keeldu(
        'UPDATE boksikasutus SET kehtib_kuni = ''2024-02-01'', lopu_pohjus = ''kolimine''
         WHERE aktiivne_hobune = @test_hobune', 'Sulge boksikasutus boksi muutmise');
    UPDATE hobuse_kuuluvus SET boks_id = @test_boks2, paigutatud_at = '2024-02-01'
    WHERE kuuluvus_id = @test_kuuluvus1;
    INSERT INTO hobuse_kuuluvus (hobune_id, boks_id, liitus_at)
    VALUES (@test_hobune2, @test_boks1, '2024-02-01');
    SET @test_kuuluvus2 = LAST_INSERT_ID();
    CALL test_oota_keeldu(
        'UPDATE hobuse_kuuluvus SET boks_id = @test_boks1, paigutatud_at = ''2024-02-02''
         WHERE kuuluvus_id = @test_kuuluvus1',
        'kasutusperioodid kattuvad');

    CALL test_kontrolli(
        (SELECT COUNT(*) = 2 FROM boksikasutus WHERE hobune_id = @test_hobune)
        AND (SELECT boks_id = @test_boks2 FROM praegused_boksid WHERE hobune_id = @test_hobune)
        AND (SELECT on_aktiivne AND lahkus_at IS NULL FROM hobuse_olek WHERE hobune_id = @test_hobune),
        'Boksivahetus peab säilitama vana boksi ja aktiivse liikmesuse.');

    -- Välismaale lahkumine vabastab boksi, säilitab hobuse ning visiidi ja võimaldab naasmist.
    CALL test_oota_keeldu(
        'UPDATE hobuse_kuuluvus SET lahkus_at = ''2024-01-20'', lahkumise_pohjus = ''valismaale''
         WHERE kuuluvus_id = @test_kuuluvus1', 'Lahkumise aeg peab sobima');
    UPDATE hobuse_kuuluvus SET lahkus_at = '2024-03-01', lahkumise_pohjus = 'valismaale',
                              lahkumise_selgitus = 'Näiteks Soome kolimine'
    WHERE kuuluvus_id = @test_kuuluvus1;
    CALL test_kontrolli(
        (SELECT olek = 'lahkunud' AND NOT on_aktiivne AND lahkus_at = '2024-03-01'
                AND lahkumise_pohjus = 'valismaale' FROM hobuse_olek WHERE hobune_id = @test_hobune)
        AND (SELECT COUNT(*) = 1 FROM veterinaarvisiit WHERE visiit_id = @test_visiit)
        AND (SELECT COUNT(*) = 1 FROM boksikasutus WHERE hobune_id = @test_hobune
                   AND kehtib_kuni = '2024-03-01' AND lopu_pohjus = 'lahkumine')
        AND (SELECT COUNT(*) = 0 FROM praegused_boksid WHERE hobune_id = @test_hobune),
        'Lahkumine peab säilitama hobuse ja sulgema boksi.');
    INSERT INTO hobuse_kuuluvus (hobune_id, boks_id, liitus_at)
    VALUES (@test_hobune, @test_boks2, '2024-05-01');
    CALL test_kontrolli((SELECT on_aktiivne FROM hobuse_olek WHERE hobune_id = @test_hobune)
        AND (SELECT COUNT(*) = 2 FROM hobuse_kuuluvus WHERE hobune_id = @test_hobune),
        'Naasmisel peab varasem liikmesus alles jääma.');

    -- Surm lõpetab liikmesuse ja boksi ning kuupäev kantakse hobuse kirjele.
    UPDATE hobuse_kuuluvus SET lahkus_at = '2024-06-01', lahkumise_pohjus = 'surm'
    WHERE kuuluvus_id = @test_kuuluvus2;
    CALL test_kontrolli((SELECT surmaaeg = '2024-06-01' FROM hobune WHERE hobune_id = @test_hobune2)
        AND (SELECT lahkumise_pohjus = 'surm' AND NOT on_aktiivne
             FROM hobuse_olek WHERE hobune_id = @test_hobune2)
        AND (SELECT COUNT(*) = 1 FROM boksikasutus WHERE hobune_id = @test_hobune2
                   AND kehtib_kuni = '2024-06-01' AND lopu_pohjus = 'surm'),
        'Surm peab kajastuma registris, liikmesuses ja boksikasutuses.');
    CALL test_oota_keeldu(
        'INSERT INTO hobuse_kuuluvus (hobune_id, boks_id, liitus_at)
         VALUES (@test_hobune2, @test_boks1, ''2024-07-01'')',
        'Lisa elusale hobusele');
    CALL test_oota_keeldu('DELETE FROM hobune WHERE hobune_id = @test_hobune2', 'Hobune säilib registris');
    CALL test_oota_keeldu('DELETE FROM boksikasutus WHERE hobune_id = @test_hobune2',
                          'Boksikasutuse ajalookirje peab säilima');
    SELECT '3. Boksivahetus, lahkumine, naasmine ja surm – korras' AS tulemus;

    -- 4. Algseis 60/40. 10% annab 50/50, parandamine 15%-ks annab 45/55.
    -- Parandamine 12%-ks pöörab 3 protsendipunkti tagasi. Igal sammul on summa 100%.
    CALL test_kontrolli((SELECT COUNT(*) = 1 FROM praegused_omanikud
        WHERE hobune_id = @test_hobune AND omanik_tuvastamata AND osakaal_protsent = 100),
        'Hobuse algne omandiosa peab olema 100% tuvastamata.');
    CALL maara_omand(@test_hobune,
        JSON_ARRAY(JSON_OBJECT('omanik_id', @test_a, 'osakaal', 60),
                   JSON_OBJECT('omanik_id', @test_b, 'osakaal', 40)), 'Omamise tõendatud algseis.');
    CALL test_oota_keeldu(
        'CALL maara_omand(@test_hobune, JSON_ARRAY(JSON_OBJECT(''omanik_id'', @test_a, ''osakaal'', 99)), ''Puudulik jaotus'')',
        'summat 100%');
    CALL test_oota_keeldu(
        'CALL maara_omand(@test_hobune, JSON_ARRAY(JSON_OBJECT(''omanik_id'', @test_a, ''osakaal'', 50),
         JSON_OBJECT(''omanik_id'', @test_a, ''osakaal'', 50)), ''Korduv omanik'')',
        'kordumatuid positiivseid osalusi');
    CALL test_oota_keeldu(
        'INSERT INTO omanditehing (hobune_id, muuja_id, ostja_id, joustus_at, osakaal_protsent, liik)
         VALUES (@test_hobune, @test_a, @test_b, UTC_TIMESTAMP(6), 70, ''kingitus'')',
        'lubatud 100% piiri');
    INSERT INTO omanditehing (hobune_id, muuja_id, ostja_id, joustus_at, osakaal_protsent, liik)
    VALUES (@test_hobune, @test_a, @test_b, UTC_TIMESTAMP(6), 10, 'kingitus');
    SET @test_tehing = LAST_INSERT_ID();
    CALL test_kontrolli((SELECT COUNT(*) = 2 AND SUM(osakaal_protsent) = 100
        FROM praegused_omanikud WHERE hobune_id = @test_hobune AND osakaal_protsent = 50),
        '10% tehingu järel peab jaotus olema 50/50.');

    UPDATE omanditehing SET osakaal_protsent = 15 WHERE tehing_id = @test_tehing;
    CALL test_kontrolli((SELECT COUNT(*) = 2 AND SUM(osakaal_protsent) = 100
        FROM praegused_omanikud WHERE hobune_id = @test_hobune
          AND ((isik_id = @test_a AND osakaal_protsent = 45) OR (isik_id = @test_b AND osakaal_protsent = 55))),
        '10% parandamine 15%-ks peab andma 45/55.');

    CALL test_oota_keeldu('UPDATE omanditehing SET osakaal_protsent = 75 WHERE tehing_id = @test_tehing',
                          'lubatud 100% piiri');
    CALL test_kontrolli((SELECT osakaal_protsent = 15 FROM omanditehing WHERE tehing_id = @test_tehing)
        AND (SELECT COUNT(*) = 2 FROM omanditehingu_ajalugu WHERE tehing_id = @test_tehing),
        'Keelatud parandus ei tohi tehingut ega ajalugu muuta.');

    UPDATE omanditehing SET osakaal_protsent = 12 WHERE tehing_id = @test_tehing;
    CALL test_kontrolli((SELECT COUNT(*) = 2 AND SUM(osakaal_protsent) = 100
        FROM praegused_omanikud WHERE hobune_id = @test_hobune
          AND ((isik_id = @test_a AND osakaal_protsent = 48) OR (isik_id = @test_b AND osakaal_protsent = 52))),
        '15% parandamine 12%-ks peab andma 48/52.');
    CALL test_kontrolli((SELECT COUNT(*) = 3 FROM omanditehingu_ajalugu WHERE tehing_id = @test_tehing)
        AND (SELECT COUNT(*) = 1 FROM omanditehingu_ajalugu WHERE tehing_id = @test_tehing
                    AND vana_protsent = 10 AND uus_protsent = 15 AND muutus_protsendipunktides = 5)
        AND (SELECT COUNT(*) = 1 FROM omanditehingu_ajalugu WHERE tehing_id = @test_tehing
                    AND vana_protsent = 15 AND uus_protsent = 12 AND muutus_protsendipunktides = -3),
        'Algne tehing ning +5 ja -3 protsendipunkti parandused peavad olema jälgitavad.');

    CALL test_oota_keeldu('DELETE FROM omanditehing WHERE tehing_id = @test_tehing', 'Omanditehingut ei saa kustutada');
    CALL test_oota_keeldu('DELETE FROM omandimuutus WHERE tehing_id = @test_tehing', 'ajalookirjet ei saa kustutada');
    CALL test_oota_keeldu('DELETE FROM omandiosalus WHERE hobune_id = @test_hobune', 'ajalookirje peab säilima');
    CALL test_oota_keeldu('UPDATE omandiosalus SET osakaal_protsent = 1 WHERE hobune_id = @test_hobune',
                          'Osaluse ajalugu saab sulgeda');

    -- Surma registreerimine jätab osaluse kehtima kuni dokumenteeritud pärimiseni.
    UPDATE isik SET surnud_at = UTC_TIMESTAMP(6) WHERE isik_id = @test_a;
    CALL test_kontrolli((SELECT COUNT(*) = 1 FROM praegused_omanikud
        WHERE hobune_id = @test_hobune AND isik_id = @test_a AND osakaal_protsent = 48),
        'Surm üksi ei tohi omaniku osalust kustutada.');
    INSERT INTO omanditehing (hobune_id, muuja_id, ostja_id, joustus_at, osakaal_protsent, liik)
    VALUES (@test_hobune, @test_a, @test_b, UTC_TIMESTAMP(6), 48, 'parimine');
    CALL test_kontrolli(
        (SELECT COUNT(*) = 1 FROM praegused_omanikud
         WHERE hobune_id = @test_hobune AND isik_id = @test_b AND osakaal_protsent = 100)
        AND (SELECT COUNT(*) = 0 FROM praegused_omanikud WHERE hobune_id = @test_hobune AND isik_id = @test_a)
        AND (SELECT COUNT(*) = 1 FROM omandiosalus WHERE hobune_id = @test_hobune AND omanik_id = @test_a
              AND osakaal_protsent = 48 AND kehtib_kuni IS NOT NULL AND sulgemise_muutus_id IS NOT NULL)
        AND (SELECT COUNT(*) = 4 FROM isik_ajalugu WHERE isik_id = @test_a)
        AND (SELECT COUNT(*) = 0 FROM vigane_omandijaotus),
        'Pärimine peab lõpetama 48% osaluse, andma pärijale 100% ja jätma ajaloo alles.');
    SELECT '4. Omandi üleandmine, parandamine, pärimine ja 100% kontroll – korras' AS tulemus;

    -- 5. Kaks sobivat ja neli vigast rida. Duplikaat ning puudulik kuupäev lähevad logisse.
    -- Rea 7 kehtiv liigaasta kuupäev peab läbima impordi pärast eelnevaid vigu.
    INSERT INTO hobune_import_kutse (failinimi) VALUES ('test.csv');
    SET v_csv_esimene = LAST_INSERT_ID();
    INSERT INTO hobune_import (
        import_kutse_id, rida_nr, ueln_raw, nimi_raw, toug_raw, sugu_raw, sunniaeg_raw
    ) VALUES
    (v_csv_esimene, 2, '999TESTIMP00001', 'Impordi katse 1', 'Tori hobune', 'Mära', '15.02.2020'),
    (v_csv_esimene, 3, '999testimp00001', 'Korduv UELN', 'Tori hobune', 'Täkk', '14.02.2020'),
    (v_csv_esimene, 4, '999TESTIMP00002', 'Vigane kuupäev', 'Tori hobune', 'Täkk', '31.02.2020'),
    (v_csv_esimene, 5, '999TESTIMP00003', ' ', 'Tori hobune', 'Mära', '15.02.2020'),
    (v_csv_esimene, 6, 'vigane', 'Vigane tunnus ja sugu', ' ', 'Jura', '15.02.2020'),
    (v_csv_esimene, 7, '999TESTIMP00004', 'Impordi katse 2', 'Tori hobune', 'Ruun', '29.02.2020');
    CALL impordi_hobused(v_csv_esimene);
    CALL test_kontrolli(
        (SELECT lisatud_ridu = 2 AND vigaseid_ridu = 4
         FROM hobune_import_kutse WHERE import_kutse_id = v_csv_esimene)
        AND (SELECT COUNT(*) = 1 FROM hobune_import_viga WHERE import_kutse_id = v_csv_esimene
             AND rida_nr = 3 AND veateade LIKE '%juba olemas%')
        AND (SELECT COUNT(*) = 1 FROM hobune_import_viga WHERE import_kutse_id = v_csv_esimene
             AND rida_nr = 4 AND sunniaeg_raw = '31.02.2020' AND veateade LIKE '%Sünniaeg%')
        AND (SELECT COUNT(*) = 0 FROM hobune WHERE ueln IN ('999TESTIMP00002', '999TESTIMP00003'))
        AND (SELECT COUNT(*) = 1 FROM hobune WHERE ueln = '999TESTIMP00004' AND sunniaeg = '2020-02-29')
        AND (SELECT COUNT(*) = 0 FROM vigane_omandijaotus),
        'CSV vigased read peavad jõudma logisse ja sobivad read põhitabelisse.');

    -- Sama sisend uues partiis. Oodatud tulemus on 0 lisatud ning kõik 6 põhjust logitud.
    INSERT INTO hobune_import_kutse (failinimi) VALUES ('test.csv');
    SET v_csv_teine = LAST_INSERT_ID();
    INSERT INTO hobune_import (import_kutse_id, rida_nr, ueln_raw, nimi_raw, toug_raw, sugu_raw, sunniaeg_raw)
    SELECT v_csv_teine, rida_nr, ueln_raw, nimi_raw, toug_raw, sugu_raw, sunniaeg_raw
    FROM hobune_import WHERE import_kutse_id = v_csv_esimene;
    CALL impordi_hobused(v_csv_teine);
    CALL test_kontrolli((SELECT lisatud_ridu = 0 AND vigaseid_ridu = 6
        FROM hobune_import_kutse WHERE import_kutse_id = v_csv_teine),
        'Kordusimport ei tohi lisada ühtegi hobust.');
    SELECT '5. CSV import, vealogi ja kordusimport – korras' AS tulemus;

    ROLLBACK;
END//

DELIMITER ;

CALL hobusetalli_testid();
DROP PROCEDURE hobusetalli_testid;
DROP PROCEDURE test_oota_keeldu;
DROP PROCEDURE test_kontrolli;
