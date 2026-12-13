-- Käivita MySQL-i klient kaustas, kus asub hobune_1.csv, valikuga --local-infile=1.
-- Serveris peab local_infile olema lubatud. Pakutud CSV sisaldab päist ja seitset veergu.
USE hobutall_oppe_A;
SET time_zone = '+00:00';

START TRANSACTION;
INSERT INTO hobune_import_kutse (failinimi) VALUES ('hobune_1.csv');
SET @import_kutse = LAST_INSERT_ID(), @csv_rida = 1;

LOAD DATA LOCAL INFILE 'hobune_1.csv'
INTO TABLE hobune_import
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ';' OPTIONALLY ENCLOSED BY '"' ESCAPED BY ''
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(@id1, @id2, @ueln, @nimi, @toug, @sugu, @sunniaeg)
SET import_kutse_id = @import_kutse, rida_nr = (@csv_rida := @csv_rida + 1),
    ueln_raw = @ueln, nimi_raw = @nimi, toug_raw = @toug, sugu_raw = @sugu,
    sunniaeg_raw = TRIM(TRAILING CHAR(13) FROM @sunniaeg);

CALL impordi_hobused(@import_kutse);
COMMIT;

SELECT rida_nr AS csv_rida, ueln_raw, nimi_raw, toug_raw, sugu_raw, sunniaeg_raw, veateade
FROM hobune_import_viga
WHERE import_kutse_id = @import_kutse
ORDER BY rida_nr;
