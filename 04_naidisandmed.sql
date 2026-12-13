-- Kaaren Tabor, TA-25A. Isikukoodid ja kontaktid on väljamõeldud näidisväärtused.
USE hobutall_oppe_A;
SET time_zone = '+00:00';

START TRANSACTION;

INSERT INTO isik (isikukood, eesnimi, perenimi) VALUES ('DEMO-KAAREN-TA25A', 'Kaaren', 'Tabor');
SET @kaaren = LAST_INSERT_ID();
INSERT INTO isik (isikukood, eesnimi, perenimi) VALUES ('DEMO-OMANIK-02', 'Mari', 'Tamm');
SET @mari = LAST_INSERT_ID();
INSERT INTO isik (isikukood, eesnimi, perenimi, on_veterinaar)
VALUES ('DEMO-VET-01', 'Liisa', 'Kuusk', TRUE);
SET @loomaarst = LAST_INSERT_ID();
INSERT INTO isik (isikukood, eesnimi, perenimi, on_treener, on_tootaja)
VALUES ('DEMO-TÖÖTAJA-01', 'Karl', 'Mets', TRUE, TRUE);
SET @treener = LAST_INSERT_ID();
INSERT INTO tootaja (isik_id, amet) VALUES (@treener, 'Tallihooldaja ja treener');
SET @tootaja = LAST_INSERT_ID();

INSERT INTO kontakt (isik_id, liik, vaartus, kehtib_alates) VALUES
(@kaaren, 'epost', 'kaaren.vana@example.test', '2024-01-01 09:00:00');
SET @vana_kontakt = LAST_INSERT_ID();
INSERT INTO suhtlus (saaja_id, saatja_id, kanal, kontakt_id, kasutatud_kontakt, toimus_at, teema)
VALUES (@kaaren, @treener, 'epost', @vana_kontakt, '', '2024-01-15 09:00:00', 'Teade boksi kohta');
UPDATE kontakt SET kehtib_kuni = '2024-02-01 09:00:00' WHERE kontakt_id = @vana_kontakt;
INSERT INTO kontakt (isik_id, liik, vaartus, kehtib_alates) VALUES
(@kaaren, 'epost', 'kaaren@example.test', '2024-02-01 09:00:00'),
(@mari, 'epost', 'mari@example.test', '2024-01-01 09:00:00');
INSERT INTO kontakt (isik_id, liik, vaartus, kehtib_alates) VALUES
(@mari, 'telefon', 'DEMO-TELEFON-02', '2024-01-01 09:00:00');
SET @mari_telefon = LAST_INSERT_ID();
INSERT INTO suhtlus (saaja_id, saatja_id, kanal, kontakt_id, kasutatud_kontakt, toimus_at, teema, tulemus)
VALUES (@mari, @treener, 'telefon', @mari_telefon, '', '2024-02-15 09:00:00',
        'Kõne ülevaatuse aja kohta', 'Aeg kokku lepitud');

INSERT INTO tall (nimi, aadress) VALUES ('Näidistall', 'Näidismaa tee 1, Tartu vald');
SET @tall = LAST_INSERT_ID();
INSERT INTO boks (tall_id, number) VALUES (@tall, 'A-01');
SET @boks1 = LAST_INSERT_ID();
INSERT INTO boks (tall_id, number) VALUES (@tall, 'A-02');
SET @boks2 = LAST_INSERT_ID();

INSERT INTO hobune (ueln, nimi, toug, sugu, sunniaeg)
VALUES ('999DEMO00000001', 'Tuulekiir', 'Eesti hobune', 'mara', '2014-06-03');
SET @tuulekiir = LAST_INSERT_ID();
INSERT INTO hobune (ueln, nimi, toug, sugu, sunniaeg)
VALUES ('999DEMO00000002', 'Hommikutäht', 'Tori hobune', 'ruun', '2016-05-22');
SET @hommikutaht = LAST_INSERT_ID();

CALL maara_omand(@tuulekiir,
    JSON_ARRAY(JSON_OBJECT('omanik_id', @kaaren, 'osakaal', 100.00)), 'Näidishobuse omaniku määramine.');
CALL maara_omand(@hommikutaht,
    JSON_ARRAY(JSON_OBJECT('omanik_id', @kaaren, 'osakaal', 100.00)), 'Näidishobuse omaniku määramine.');
INSERT INTO omanditehing (hobune_id, muuja_id, ostja_id, joustus_at, osakaal_protsent, liik)
VALUES (@tuulekiir, @kaaren, @mari, UTC_TIMESTAMP(6), 10.00, 'kingitus');
SET @naidistehing = LAST_INSERT_ID();
UPDATE omanditehing SET osakaal_protsent = 15.00 WHERE tehing_id = @naidistehing;

INSERT INTO hobuse_kuuluvus (hobune_id, boks_id, liitus_at)
VALUES (@tuulekiir, @boks1, '2024-01-01 08:00:00');
SET @tuulekiire_kuuluvus = LAST_INSERT_ID();
UPDATE hobuse_kuuluvus SET boks_id = @boks2, paigutatud_at = '2024-02-01 08:00:00'
WHERE kuuluvus_id = @tuulekiire_kuuluvus;
INSERT INTO hobuse_kuuluvus (hobune_id, boks_id, liitus_at)
VALUES (@hommikutaht, @boks1, '2024-02-01 08:00:00');

INSERT INTO veterinaarvisiit (hobune_id, veterinaar_id, toimus_at, pohjus)
VALUES
(@tuulekiir, @loomaarst, '2024-03-01 10:00:00', 'Korraline terviseülevaatus'),
(@tuulekiir, @loomaarst, '2024-09-10 10:00:00', 'Sügisene kordusülevaatus'),
(@hommikutaht, @loomaarst, '2024-03-01 11:00:00', 'Korraline terviseülevaatus');

INSERT INTO veterinaartoiming (visiit_id, liik, kirjeldus)
SELECT v.visiit_id, 'uuring', 'Näidisülevaatuse tähelepanekud on dokumenteeritud.'
FROM veterinaarvisiit AS v
WHERE v.hobune_id IN (@tuulekiir, @hommikutaht);

INSERT INTO terviseseisund (hobune_id, hinnatud_at, kirjeldus, hindaja_id)
SELECT hobune_id, toimus_at, 'Näidisülevaatus lõpetatud.', veterinaar_id
FROM veterinaarvisiit
WHERE hobune_id IN (@tuulekiir, @hommikutaht);

INSERT INTO treening (hobune_id, treener_id, planeeritud_algus, planeeritud_lopp, staatus)
VALUES (@tuulekiir, @treener, '2024-04-04 10:00:00', '2024-04-04 11:00:00', 'toimunud');
INSERT INTO toovahetus (tootaja_id, tall_id, algus, lopp, staatus)
VALUES (@tootaja, @tall, '2024-04-04 08:00:00', '2024-04-04 16:00:00', 'toimunud');

COMMIT;
