CREATE TABLE hobune_import (
    import_kutse_id BIGINT UNSIGNED NOT NULL
        COMMENT 'Ühe impordikäivituse tunnus',
    rida_nr INT UNSIGNED NOT NULL
        COMMENT 'Rea number impordipartiis',
    ueln_raw VARCHAR(100) DEFAULT NULL,
    nimi_raw VARCHAR(255) DEFAULT NULL,
    toug_raw VARCHAR(255) DEFAULT NULL,
    sugu_raw VARCHAR(50) DEFAULT NULL,
    sunniaeg_raw VARCHAR(50) DEFAULT NULL,

    PRIMARY KEY (import_kutse_id, rida_nr)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4
  COMMENT = 'CSV-failist laaditud töötlemata hobuseandmed';
  
  
CREATE TABLE hobune_import_viga (
    viga_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    import_kutse_id BIGINT UNSIGNED NOT NULL
        COMMENT 'Impordikäivituse tunnus',
    rida_nr INT UNSIGNED NOT NULL
        COMMENT 'Vigase rea number algses impordipartiis',
    ueln_raw VARCHAR(100) DEFAULT NULL,
    nimi_raw VARCHAR(255) DEFAULT NULL,
    toug_raw VARCHAR(255) DEFAULT NULL,
    sugu_raw VARCHAR(50) DEFAULT NULL,
    sunniaeg_raw VARCHAR(50) DEFAULT NULL,
    veateade TEXT NOT NULL,
    logitud_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),

    PRIMARY KEY (viga_id),
    KEY idx_hobune_import_viga_kutse_rida
        (import_kutse_id, rida_nr)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4
  COMMENT = 'Hobuste impordil tagasi lükatud read ja nende veateated';

DELIMITER //

CREATE PROCEDURE impordi_hobused(
    IN p_import_kutse_id BIGINT UNSIGNED
)
BEGIN
    DECLARE v_lopp BOOLEAN DEFAULT FALSE;

    DECLARE v_rida_nr INT UNSIGNED;
    DECLARE v_ueln VARCHAR(100);
    DECLARE v_nimi VARCHAR(255);
    DECLARE v_toug VARCHAR(255);
    DECLARE v_sugu VARCHAR(50);
    DECLARE v_sunniaeg_txt VARCHAR(50);

    DECLARE v_sunniaeg DATE;
    DECLARE v_viga TEXT;
    DECLARE v_kogus INT DEFAULT 0;
    DECLARE v_lisatud INT DEFAULT 0;
    DECLARE v_vigaseid INT DEFAULT 0;

    DECLARE c_import CURSOR FOR
        SELECT rida_nr, ueln_raw, nimi_raw, toug_raw, sugu_raw, sunniaeg_raw
        FROM hobune_import
        WHERE import_kutse_id = p_import_kutse_id
        ORDER BY rida_nr;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_lopp = TRUE;

    OPEN c_import;

    lugemise_tsükkel: LOOP
        FETCH c_import
        INTO v_rida_nr, v_ueln, v_nimi, v_toug, v_sugu, v_sunniaeg_txt;

        IF v_lopp THEN
            LEAVE lugemise_tsükkel;
        END IF;

        SET v_viga = NULL;
        SET v_sunniaeg =
            STR_TO_DATE(NULLIF(TRIM(v_sunniaeg_txt), ''), '%d.%m.%Y');

        /*
          Selle ploki handler püüab kinni ka andmebaasi vead,
          näiteks unikaalsuspiirangu rikkumise.
        */
        rea_tootlemine: BEGIN
            DECLARE v_sqlstate CHAR(5);
            DECLARE v_errno INT;
            DECLARE v_sql_viga TEXT;

            DECLARE EXIT HANDLER FOR SQLEXCEPTION
            BEGIN
                GET DIAGNOSTICS CONDITION 1
                    v_sqlstate = RETURNED_SQLSTATE,
                    v_errno = MYSQL_ERRNO,
                    v_sql_viga = MESSAGE_TEXT;

                INSERT INTO hobune_import_viga (
                    import_kutse_id, rida_nr,
                    ueln_raw, nimi_raw, toug_raw,
                    sugu_raw, sunniaeg_raw, veateade
                )
                VALUES (
                    p_import_kutse_id, v_rida_nr,
                    v_ueln, v_nimi, v_toug,
                    v_sugu, v_sunniaeg_txt,
                    CONCAT('Andmebaasi viga ', v_errno,
                           ' (', v_sqlstate, '): ', v_sql_viga)
                );

                SET v_vigaseid = v_vigaseid + 1;
            END;

            IF v_ueln IS NULL OR TRIM(v_ueln) = '' THEN
                SET v_viga = CONCAT_WS('; ', v_viga, 'UELN puudub');
            ELSEIF CHAR_LENGTH(TRIM(v_ueln)) <> 15 THEN
                SET v_viga = CONCAT_WS('; ', v_viga, 'UELN peab olema 15 märki');
            END IF;

            IF v_nimi IS NULL OR TRIM(v_nimi) = '' THEN
                SET v_viga = CONCAT_WS('; ', v_viga, 'Hobuse nimi puudub');
            END IF;

            IF v_sugu IS NULL
               OR LOWER(TRIM(v_sugu)) NOT IN ('mara', 'takk', 'ruun') THEN
                SET v_viga = CONCAT_WS('; ', v_viga, 'Sugu ei sobi');
            END IF;

            IF v_sunniaeg IS NULL
               OR DATE_FORMAT(v_sunniaeg, '%d.%m.%Y')
                    <> TRIM(v_sunniaeg_txt) THEN
                SET v_viga = CONCAT_WS(
                    '; ', v_viga, 'Sünniaeg peab olema kujul PP.KK.AAAA'
                );
            ELSEIF v_sunniaeg > CURRENT_DATE() THEN
                SET v_viga = CONCAT_WS(
                    '; ', v_viga, 'Sünniaeg ei saa olla tulevikus'
                );
            END IF;

            IF v_viga IS NULL THEN
                SELECT COUNT(*)
                INTO v_kogus
                FROM hobune
                WHERE ueln = TRIM(v_ueln);

                IF v_kogus > 0 THEN
                    SET v_viga = 'Sama UELN-iga hobune on juba olemas';
                END IF;
            END IF;

            IF v_viga IS NOT NULL THEN
                INSERT INTO hobune_import_viga (
                    import_kutse_id, rida_nr,
                    ueln_raw, nimi_raw, toug_raw,
                    sugu_raw, sunniaeg_raw, veateade
                )
                VALUES (
                    p_import_kutse_id, v_rida_nr,
                    v_ueln, v_nimi, v_toug,
                    v_sugu, v_sunniaeg_txt, v_viga
                );

                SET v_vigaseid = v_vigaseid + 1;
            ELSE
                INSERT INTO hobune (
                    ueln, nimi, toug, sugu, sunniaeg
                )
                VALUES (
                    TRIM(v_ueln),
                    TRIM(v_nimi),
                    NULLIF(TRIM(v_toug), ''),
                    LOWER(TRIM(v_sugu)),
                    v_sunniaeg
                );

                SET v_lisatud = v_lisatud + 1;
            END IF;
        END rea_tootlemine;
    END LOOP;

    CLOSE c_import;

    SELECT
        v_lisatud AS lisatud_ridu,
        v_vigaseid AS vigaseid_ridu;

    SELECT
        rida_nr,
        ueln_raw,
        nimi_raw,
        veateade
    FROM hobune_import_viga
    WHERE import_kutse_id = p_import_kutse_id
    ORDER BY rida_nr;
END//

DELIMITER ;