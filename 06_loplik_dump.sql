-- Hobusetall | Kaaren Tabor, TA-25A

CREATE DATABASE hobutall_oppe_A CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE hobutall_oppe_A;

CREATE TABLE `hobune` (
  `hobune_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `ueln` char(15) NOT NULL,
  `nimi` varchar(120) NOT NULL,
  `toug` varchar(120) DEFAULT NULL,
  `sugu` enum('mara','takk','ruun') NOT NULL,
  `sunniaeg` date NOT NULL,
  `surmaaeg` date DEFAULT NULL,
  `sisestatud_at` timestamp(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `muudetud_at` timestamp(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`hobune_id`),
  UNIQUE KEY `ueln` (`ueln`),
  CONSTRAINT `hobune_chk_1` CHECK (((`surmaaeg` is null) or (`surmaaeg` >= `sunniaeg`)))
) ENGINE=InnoDB COMMENT='Hobuse püsivad andmed; vanus arvutatakse sünniajast';

CREATE TABLE `hobune_import_kutse` (
  `import_kutse_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `failinimi` varchar(255) NOT NULL,
  `toodeldud_at` datetime(6) DEFAULT NULL,
  `lisatud_ridu` int unsigned NOT NULL DEFAULT '0',
  `vigaseid_ridu` int unsigned NOT NULL DEFAULT '0',
  `sisestatud_at` timestamp(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `muudetud_at` timestamp(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`import_kutse_id`)
) ENGINE=InnoDB;

CREATE TABLE `isik` (
  `isik_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `isikukood` varchar(30) NOT NULL,
  `koodi_riik` char(2) NOT NULL DEFAULT 'EE',
  `eesnimi` varchar(100) NOT NULL,
  `perenimi` varchar(100) NOT NULL,
  `surnud_at` datetime(6) DEFAULT NULL,
  `sisestatud_at` timestamp(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `muudetud_at` timestamp(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  `on_veterinaar` tinyint(1) NOT NULL DEFAULT '0',
  `on_treener` tinyint(1) NOT NULL DEFAULT '0',
  `on_tootaja` tinyint(1) NOT NULL DEFAULT '0',
  `kehtib_alates` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`isik_id`),
  UNIQUE KEY `koodi_riik` (`koodi_riik`,`isikukood`),
  CONSTRAINT `ck_isiku_rollid` CHECK (((`on_veterinaar` in (0,1)) and (`on_treener` in (0,1)) and (`on_tootaja` in (0,1))))
) ENGINE=InnoDB COMMENT='Omanikud, töötajad, treenerid ja veterinaarid; sama inimene üks kord';

CREATE TABLE `oigus` (
  `oigus_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `kood` varchar(100) NOT NULL,
  `sisestatud_at` timestamp(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `muudetud_at` timestamp(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`oigus_id`),
  UNIQUE KEY `kood` (`kood`)
) ENGINE=InnoDB COMMENT='Rakenduse toimingu õigus';

CREATE TABLE `roll` (
  `roll_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `nimetus` varchar(60) NOT NULL,
  `sisestatud_at` timestamp(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `muudetud_at` timestamp(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`roll_id`),
  UNIQUE KEY `nimetus` (`nimetus`)
) ENGINE=InnoDB COMMENT='Rakenduse roll';

CREATE TABLE `tall` (
  `tall_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `nimi` varchar(120) NOT NULL,
  `aadress` varchar(500) NOT NULL,
  `sisestatud_at` timestamp(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `muudetud_at` timestamp(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`tall_id`)
) ENGINE=InnoDB COMMENT='Tall on ehitis; aadress asub siin';

CREATE TABLE `boks` (
  `boks_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `tall_id` bigint unsigned NOT NULL,
  `number` varchar(20) NOT NULL,
  `sisestatud_at` timestamp(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `muudetud_at` timestamp(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`boks_id`),
  UNIQUE KEY `tall_id` (`tall_id`,`number`),
  CONSTRAINT `boks_ibfk_1` FOREIGN KEY (`tall_id`) REFERENCES `tall` (`tall_id`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB COMMENT='Boksi number on unikaalne ühe talli piires';

CREATE TABLE `hobune_import` (
  `import_kutse_id` bigint unsigned NOT NULL COMMENT 'Ühe impordikäivituse tunnus',
  `rida_nr` int unsigned NOT NULL COMMENT 'Rea number impordipartiis',
  `ueln_raw` mediumtext,
  `nimi_raw` mediumtext,
  `toug_raw` mediumtext,
  `sugu_raw` mediumtext,
  `sunniaeg_raw` mediumtext,
  `sisestatud_at` timestamp(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`import_kutse_id`,`rida_nr`),
  CONSTRAINT `fk_hobune_import_kutse` FOREIGN KEY (`import_kutse_id`) REFERENCES `hobune_import_kutse` (`import_kutse_id`)
) ENGINE=InnoDB COMMENT='CSV-failist laaditud töötlemata hobuseandmed';

CREATE TABLE `hobuse_hindamine` (
  `hindamine_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `hobune_id` bigint unsigned NOT NULL,
  `hinnatud_at` datetime(6) NOT NULL,
  `vaartus` decimal(14,2) NOT NULL,
  `valuuta` char(3) NOT NULL DEFAULT 'EUR',
  `selgitus` text,
  `sisestatud_at` timestamp(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `muudetud_at` timestamp(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`hindamine_id`),
  KEY `hobune_id` (`hobune_id`),
  CONSTRAINT `hobuse_hindamine_ibfk_1` FOREIGN KEY (`hobune_id`) REFERENCES `hobune` (`hobune_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `hobuse_hindamine_chk_1` CHECK ((`vaartus` >= 0))
) ENGINE=InnoDB COMMENT='Kogu hobuse hinnangulise väärtuse ajalugu; erineb tehinguhinnast';

CREATE TABLE `inventar` (
  `inventar_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `tall_id` bigint unsigned NOT NULL,
  `inventarinumber` varchar(60) NOT NULL,
  `nimetus` varchar(200) NOT NULL,
  `soetatud` date DEFAULT NULL,
  `soetusmaksumus` decimal(14,2) DEFAULT NULL,
  `hinnanguline_vaartus` decimal(14,2) NOT NULL,
  `vaartuse_kuupaev` date NOT NULL,
  `valuuta` char(3) NOT NULL DEFAULT 'EUR',
  `mahakantud` date DEFAULT NULL,
  `sisestatud_at` timestamp(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `muudetud_at` timestamp(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`inventar_id`),
  UNIQUE KEY `inventarinumber` (`inventarinumber`),
  KEY `tall_id` (`tall_id`),
  CONSTRAINT `inventar_ibfk_1` FOREIGN KEY (`tall_id`) REFERENCES `tall` (`tall_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `inventar_chk_1` CHECK (((`soetusmaksumus` is null) or (`soetusmaksumus` >= 0))),
  CONSTRAINT `inventar_chk_2` CHECK ((`hinnanguline_vaartus` >= 0))
) ENGINE=InnoDB COMMENT='Iga ese eraldi; siin säilitatakse viimane hinnanguline väärtus';

CREATE TABLE `isik_ajalugu` (
  `versioon_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `isik_id` bigint unsigned NOT NULL,
  `isikukood` varchar(30) NOT NULL,
  `koodi_riik` char(2) NOT NULL,
  `eesnimi` varchar(100) NOT NULL,
  `perenimi` varchar(100) NOT NULL,
  `surnud_at` datetime(6) DEFAULT NULL,
  `on_veterinaar` tinyint(1) NOT NULL,
  `on_treener` tinyint(1) NOT NULL,
  `on_tootaja` tinyint(1) NOT NULL,
  `kehtib_alates` datetime(6) NOT NULL,
  `kehtib_kuni` datetime(6) NOT NULL,
  `sisestatud_at` timestamp(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`versioon_id`),
  UNIQUE KEY `uk_isiku_versioon` (`isik_id`,`kehtib_alates`),
  CONSTRAINT `isik_ajalugu_ibfk_1` FOREIGN KEY (`isik_id`) REFERENCES `isik` (`isik_id`),
  CONSTRAINT `isik_ajalugu_chk_1` CHECK ((`kehtib_kuni` > `kehtib_alates`))
) ENGINE=InnoDB;

CREATE TABLE `kasutaja` (
  `kasutaja_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `isik_id` bigint unsigned NOT NULL,
  `kasutajanimi` varchar(100) NOT NULL,
  `parooli_rasi` varchar(255) NOT NULL,
  `aktiivne` tinyint(1) NOT NULL DEFAULT '1',
  `sisestatud_at` timestamp(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `muudetud_at` timestamp(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`kasutaja_id`),
  UNIQUE KEY `isik_id` (`isik_id`),
  UNIQUE KEY `kasutajanimi` (`kasutajanimi`),
  CONSTRAINT `kasutaja_ibfk_1` FOREIGN KEY (`isik_id`) REFERENCES `isik` (`isik_id`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB COMMENT='Rakenduse konto; paroolist ainult Argon2id või bcrypt räsi';

CREATE TABLE `kontakt` (
  `kontakt_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `isik_id` bigint unsigned NOT NULL,
  `liik` enum('telefon','epost','postiaadress') NOT NULL,
  `vaartus` varchar(500) NOT NULL,
  `kehtib_alates` datetime(6) NOT NULL,
  `kehtib_kuni` datetime(6) DEFAULT NULL,
  `sisestatud_at` timestamp(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `muudetud_at` timestamp(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  `aktiivne_liik` varchar(12) GENERATED ALWAYS AS (if((`kehtib_kuni` is null),`liik`,NULL)) STORED,
  PRIMARY KEY (`kontakt_id`),
  UNIQUE KEY `uk_kontakt_aktiivne` (`isik_id`,`aktiivne_liik`),
  KEY `ix_kontakt_periood` (`isik_id`,`liik`,`kehtib_alates`,`kehtib_kuni`),
  CONSTRAINT `kontakt_ibfk_1` FOREIGN KEY (`isik_id`) REFERENCES `isik` (`isik_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `kontakt_chk_1` CHECK (((`kehtib_kuni` is null) or (`kehtib_kuni` > `kehtib_alates`)))
) ENGINE=InnoDB COMMENT='Kontaktandmete ajalugu; vana väärtust ei kirjutata üle';

CREATE TABLE `omanditehing` (
  `tehing_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `hobune_id` bigint unsigned NOT NULL,
  `muuja_id` bigint unsigned NOT NULL,
  `ostja_id` bigint unsigned NOT NULL,
  `joustus_at` datetime(6) NOT NULL,
  `osakaal_protsent` decimal(5,2) NOT NULL,
  `liik` enum('ost','kingitus','parimine','muu') NOT NULL,
  `summa` decimal(14,2) DEFAULT NULL,
  `valuuta` char(3) DEFAULT NULL,
  `sisestatud_at` timestamp(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `muudetud_at` timestamp(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`tehing_id`),
  KEY `hobune_id` (`hobune_id`),
  KEY `muuja_id` (`muuja_id`),
  KEY `ostja_id` (`ostja_id`),
  CONSTRAINT `omanditehing_ibfk_1` FOREIGN KEY (`hobune_id`) REFERENCES `hobune` (`hobune_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `omanditehing_ibfk_2` FOREIGN KEY (`muuja_id`) REFERENCES `isik` (`isik_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `omanditehing_ibfk_3` FOREIGN KEY (`ostja_id`) REFERENCES `isik` (`isik_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `omanditehing_chk_1` CHECK ((`muuja_id` <> `ostja_id`)),
  CONSTRAINT `omanditehing_chk_2` CHECK (((`osakaal_protsent` > 0) and (`osakaal_protsent` <= 100))),
  CONSTRAINT `omanditehing_chk_3` CHECK (((`summa` is null) or (`summa` >= 0))),
  CONSTRAINT `omanditehing_chk_4` CHECK ((((`summa` is null) and (`valuuta` is null)) or ((`summa` is not null) and (`valuuta` is not null))))
) ENGINE=InnoDB COMMENT='Üks üleandja ja saaja; pärimisel ei pea olema hinda';

CREATE TABLE `roll_oigus` (
  `roll_id` bigint unsigned NOT NULL,
  `oigus_id` bigint unsigned NOT NULL,
  `sisestatud_at` timestamp(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `muudetud_at` timestamp(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`roll_id`,`oigus_id`),
  KEY `oigus_id` (`oigus_id`),
  CONSTRAINT `roll_oigus_ibfk_1` FOREIGN KEY (`roll_id`) REFERENCES `roll` (`roll_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `roll_oigus_ibfk_2` FOREIGN KEY (`oigus_id`) REFERENCES `oigus` (`oigus_id`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB COMMENT='Rollile antud õigused; rakendus peab neid kontrollima';

CREATE TABLE `terviseseisund` (
  `seisund_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `hobune_id` bigint unsigned NOT NULL,
  `hinnatud_at` datetime(6) NOT NULL,
  `kirjeldus` text NOT NULL,
  `hindaja_id` bigint unsigned DEFAULT NULL,
  `sisestatud_at` timestamp(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `muudetud_at` timestamp(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`seisund_id`),
  KEY `hobune_id` (`hobune_id`),
  KEY `hindaja_id` (`hindaja_id`),
  CONSTRAINT `terviseseisund_ibfk_1` FOREIGN KEY (`hobune_id`) REFERENCES `hobune` (`hobune_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `terviseseisund_ibfk_2` FOREIGN KEY (`hindaja_id`) REFERENCES `isik` (`isik_id`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB COMMENT='Tervise hinnangud ajas; viimane hinnang ei ole automaatne diagnoos';

CREATE TABLE `tootaja` (
  `tootaja_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `isik_id` bigint unsigned NOT NULL,
  `amet` varchar(100) NOT NULL,
  `sisestatud_at` timestamp(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `muudetud_at` timestamp(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`tootaja_id`),
  UNIQUE KEY `isik_id` (`isik_id`),
  CONSTRAINT `tootaja_ibfk_1` FOREIGN KEY (`isik_id`) REFERENCES `isik` (`isik_id`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB COMMENT='Töötaja profiil';

CREATE TABLE `treening` (
  `treening_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `hobune_id` bigint unsigned NOT NULL,
  `treener_id` bigint unsigned NOT NULL,
  `planeeritud_algus` datetime(6) NOT NULL,
  `planeeritud_lopp` datetime(6) NOT NULL,
  `staatus` enum('kavandatud','toimunud','tuhistatud') NOT NULL DEFAULT 'kavandatud',
  `tegelik_algus` datetime(6) DEFAULT NULL,
  `tegelik_lopp` datetime(6) DEFAULT NULL,
  `tuhistatud_at` datetime(6) DEFAULT NULL,
  `tuhistamise_pohjus` text,
  `markused` text,
  `sisestatud_at` timestamp(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `muudetud_at` timestamp(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`treening_id`),
  KEY `hobune_id` (`hobune_id`),
  KEY `treener_id` (`treener_id`),
  CONSTRAINT `treening_ibfk_1` FOREIGN KEY (`hobune_id`) REFERENCES `hobune` (`hobune_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `treening_ibfk_2` FOREIGN KEY (`treener_id`) REFERENCES `isik` (`isik_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `treening_chk_1` CHECK ((`planeeritud_lopp` > `planeeritud_algus`)),
  CONSTRAINT `treening_chk_2` CHECK (((`tegelik_lopp` is null) or ((`tegelik_algus` is not null) and (`tegelik_lopp` > `tegelik_algus`)))),
  CONSTRAINT `treening_chk_3` CHECK (((`staatus` <> _utf8mb4'tuhistatud') or ((`tuhistatud_at` is not null) and (`tuhistamise_pohjus` is not null))))
) ENGINE=InnoDB COMMENT='Üks hobune ja treener treeningul; tühistamisel kirje säilib';

CREATE TABLE `veterinaarvisiit` (
  `visiit_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `hobune_id` bigint unsigned NOT NULL,
  `veterinaar_id` bigint unsigned NOT NULL,
  `toimus_at` datetime(6) NOT NULL,
  `pohjus` text,
  `sisestatud_at` timestamp(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `muudetud_at` timestamp(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`visiit_id`),
  KEY `hobune_id` (`hobune_id`),
  KEY `veterinaar_id` (`veterinaar_id`),
  CONSTRAINT `veterinaarvisiit_ibfk_1` FOREIGN KEY (`hobune_id`) REFERENCES `hobune` (`hobune_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `veterinaarvisiit_ibfk_2` FOREIGN KEY (`veterinaar_id`) REFERENCES `isik` (`isik_id`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB COMMENT='Ühe hobuse visiit; veterinaar ei pea olema talli töötaja';

CREATE TABLE `hobune_import_viga` (
  `viga_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `import_kutse_id` bigint unsigned NOT NULL COMMENT 'Impordikäivituse tunnus',
  `rida_nr` int unsigned NOT NULL COMMENT 'Vigase rea number algses impordipartiis',
  `ueln_raw` mediumtext,
  `nimi_raw` mediumtext,
  `toug_raw` mediumtext,
  `sugu_raw` mediumtext,
  `sunniaeg_raw` mediumtext,
  `veateade` text NOT NULL,
  `logitud_at` timestamp(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`viga_id`),
  UNIQUE KEY `uk_hobune_import_viga_rida` (`import_kutse_id`,`rida_nr`),
  CONSTRAINT `fk_hobune_import_viga_rida` FOREIGN KEY (`import_kutse_id`, `rida_nr`) REFERENCES `hobune_import` (`import_kutse_id`, `rida_nr`)
) ENGINE=InnoDB COMMENT='Hobuste impordil tagasi lükatud read ja nende veateated';

CREATE TABLE `hobuse_kuuluvus` (
  `kuuluvus_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `hobune_id` bigint unsigned NOT NULL,
  `boks_id` bigint unsigned NOT NULL,
  `liitus_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `paigutatud_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `lahkus_at` datetime(6) DEFAULT NULL,
  `lahkumise_pohjus` enum('surm','valismaale','teine_tall','muu') DEFAULT NULL,
  `lahkumise_selgitus` varchar(500) DEFAULT NULL,
  `aktiivne_hobune` bigint unsigned GENERATED ALWAYS AS (if((`lahkus_at` is null),`hobune_id`,NULL)) STORED,
  `sisestatud_at` timestamp(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `muudetud_at` timestamp(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`kuuluvus_id`),
  UNIQUE KEY `uk_kuuluvus_hobune` (`kuuluvus_id`,`hobune_id`),
  UNIQUE KEY `uk_kuuluvus_aktiivne` (`aktiivne_hobune`),
  KEY `ix_kuuluvus_periood` (`hobune_id`,`liitus_at`,`lahkus_at`),
  KEY `boks_id` (`boks_id`),
  CONSTRAINT `hobuse_kuuluvus_ibfk_1` FOREIGN KEY (`hobune_id`) REFERENCES `hobune` (`hobune_id`),
  CONSTRAINT `hobuse_kuuluvus_ibfk_2` FOREIGN KEY (`boks_id`) REFERENCES `boks` (`boks_id`),
  CONSTRAINT `hobuse_kuuluvus_chk_1` CHECK ((`paigutatud_at` >= `liitus_at`)),
  CONSTRAINT `hobuse_kuuluvus_chk_2` CHECK (((`lahkus_at` is null) or (`lahkus_at` > `liitus_at`))),
  CONSTRAINT `hobuse_kuuluvus_chk_3` CHECK ((((`lahkus_at` is null) and (`lahkumise_pohjus` is null) and (`lahkumise_selgitus` is null)) or ((`lahkus_at` is not null) and (`lahkumise_pohjus` is not null)))),
  CONSTRAINT `hobuse_kuuluvus_chk_4` CHECK (((`lahkumise_pohjus` <> _utf8mb4'muu') or (nullif(trim(`lahkumise_selgitus`),_utf8mb4'') is not null)))
) ENGINE=InnoDB;

CREATE TABLE `kasutaja_roll` (
  `kasutaja_id` bigint unsigned NOT NULL,
  `roll_id` bigint unsigned NOT NULL,
  `sisestatud_at` timestamp(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `muudetud_at` timestamp(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`kasutaja_id`,`roll_id`),
  KEY `roll_id` (`roll_id`),
  CONSTRAINT `kasutaja_roll_ibfk_1` FOREIGN KEY (`kasutaja_id`) REFERENCES `kasutaja` (`kasutaja_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `kasutaja_roll_ibfk_2` FOREIGN KEY (`roll_id`) REFERENCES `roll` (`roll_id`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB COMMENT='Kontole määratud rollid';

CREATE TABLE `omandimuutus` (
  `muutus_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `hobune_id` bigint unsigned NOT NULL,
  `tehing_id` bigint unsigned DEFAULT NULL,
  `liik` enum('algseis','maaramine','tehing','parandus') NOT NULL,
  `pohjus` varchar(500) NOT NULL,
  `vana_protsent` decimal(5,2) DEFAULT NULL,
  `uus_protsent` decimal(5,2) DEFAULT NULL,
  `rakendatud_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `jaotus` json NOT NULL,
  `sisestatud_at` timestamp(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`muutus_id`),
  UNIQUE KEY `uk_omandimuutuse_aeg` (`hobune_id`,`rakendatud_at`),
  UNIQUE KEY `uk_omandimuutuse_seos` (`muutus_id`,`hobune_id`,`rakendatud_at`),
  KEY `tehing_id` (`tehing_id`),
  CONSTRAINT `omandimuutus_ibfk_1` FOREIGN KEY (`hobune_id`) REFERENCES `hobune` (`hobune_id`),
  CONSTRAINT `omandimuutus_ibfk_2` FOREIGN KEY (`tehing_id`) REFERENCES `omanditehing` (`tehing_id`),
  CONSTRAINT `omandimuutus_chk_1` CHECK ((char_length(trim(`pohjus`)) > 0)),
  CONSTRAINT `omandimuutus_chk_2` CHECK ((((`liik` in (_utf8mb4'algseis',_utf8mb4'maaramine')) and (`tehing_id` is null) and (`vana_protsent` is null) and (`uus_protsent` is null)) or ((`liik` = _utf8mb4'tehing') and (`tehing_id` is not null) and (`vana_protsent` is null) and (`uus_protsent` is not null) and (`uus_protsent` > 0)) or ((`liik` = _utf8mb4'parandus') and (`tehing_id` is not null) and (`vana_protsent` is not null) and (`uus_protsent` is not null) and (`vana_protsent` <> `uus_protsent`) and (`vana_protsent` > 0) and (`uus_protsent` > 0))))
) ENGINE=InnoDB;

CREATE TABLE `suhtlus` (
  `suhtlus_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `saaja_id` bigint unsigned NOT NULL,
  `saatja_id` bigint unsigned NOT NULL,
  `kanal` enum('telefon','epost','post','muu') NOT NULL,
  `kasutatud_kontakt` varchar(500) NOT NULL,
  `toimus_at` datetime(6) NOT NULL,
  `teema` varchar(200) NOT NULL,
  `sisu` text,
  `tulemus` varchar(200) DEFAULT NULL,
  `sisestatud_at` timestamp(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `muudetud_at` timestamp(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  `kontakt_id` bigint unsigned DEFAULT NULL,
  PRIMARY KEY (`suhtlus_id`),
  KEY `saaja_id` (`saaja_id`),
  KEY `saatja_id` (`saatja_id`),
  KEY `fk_suhtlus_kontakt` (`kontakt_id`),
  CONSTRAINT `fk_suhtlus_kontakt` FOREIGN KEY (`kontakt_id`) REFERENCES `kontakt` (`kontakt_id`),
  CONSTRAINT `suhtlus_ibfk_1` FOREIGN KEY (`saaja_id`) REFERENCES `isik` (`isik_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `suhtlus_ibfk_2` FOREIGN KEY (`saatja_id`) REFERENCES `isik` (`isik_id`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB COMMENT='Kontaktväärtuse koopia hoiab alles tegeliku sihtnumbri või aadressi';

CREATE TABLE `toovahetus` (
  `vahetus_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `tootaja_id` bigint unsigned NOT NULL,
  `tall_id` bigint unsigned NOT NULL,
  `algus` datetime(6) NOT NULL,
  `lopp` datetime(6) NOT NULL,
  `staatus` enum('kavandatud','toimunud','tuhistatud') NOT NULL DEFAULT 'kavandatud',
  `sisestatud_at` timestamp(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `muudetud_at` timestamp(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`vahetus_id`),
  KEY `tootaja_id` (`tootaja_id`),
  KEY `tall_id` (`tall_id`),
  CONSTRAINT `toovahetus_ibfk_1` FOREIGN KEY (`tootaja_id`) REFERENCES `tootaja` (`tootaja_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `toovahetus_ibfk_2` FOREIGN KEY (`tall_id`) REFERENCES `tall` (`tall_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `toovahetus_chk_1` CHECK ((`lopp` > `algus`))
) ENGINE=InnoDB COMMENT='Üks töötaja ühes vahetuses; sama vahetuse aeg võib korduda eri töötajatel';

CREATE TABLE `veterinaartoiming` (
  `toiming_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `visiit_id` bigint unsigned NOT NULL,
  `liik` enum('vaktsineerimine','uuring','ravi','muu') NOT NULL,
  `kirjeldus` text NOT NULL,
  `sisestatud_at` timestamp(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `muudetud_at` timestamp(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`toiming_id`),
  KEY `visiit_id` (`visiit_id`),
  CONSTRAINT `veterinaartoiming_ibfk_1` FOREIGN KEY (`visiit_id`) REFERENCES `veterinaarvisiit` (`visiit_id`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB COMMENT='Ühel visiidil mitu toimingut';

CREATE TABLE `boksikasutus` (
  `kasutus_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `hobune_id` bigint unsigned NOT NULL,
  `boks_id` bigint unsigned NOT NULL,
  `kehtib_alates` datetime(6) NOT NULL,
  `kehtib_kuni` datetime(6) DEFAULT NULL,
  `lopu_pohjus` enum('kolimine','lahkumine','surm','muu') DEFAULT NULL,
  `sisestatud_at` timestamp(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `muudetud_at` timestamp(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  `kuuluvus_id` bigint unsigned NOT NULL,
  `aktiivne_hobune` bigint unsigned GENERATED ALWAYS AS (if((`kehtib_kuni` is null),`hobune_id`,NULL)) STORED,
  `aktiivne_boks` bigint unsigned GENERATED ALWAYS AS (if((`kehtib_kuni` is null),`boks_id`,NULL)) STORED,
  PRIMARY KEY (`kasutus_id`),
  UNIQUE KEY `uk_boksikasutus_hobune` (`aktiivne_hobune`),
  UNIQUE KEY `uk_boksikasutus_boks` (`aktiivne_boks`),
  KEY `hobune_id` (`hobune_id`,`kehtib_alates`,`kehtib_kuni`),
  KEY `boks_id` (`boks_id`,`kehtib_alates`,`kehtib_kuni`),
  KEY `fk_boksikasutus_kuuluvus` (`kuuluvus_id`,`hobune_id`),
  CONSTRAINT `boksikasutus_ibfk_1` FOREIGN KEY (`hobune_id`) REFERENCES `hobune` (`hobune_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `boksikasutus_ibfk_2` FOREIGN KEY (`boks_id`) REFERENCES `boks` (`boks_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_boksikasutus_kuuluvus` FOREIGN KEY (`kuuluvus_id`, `hobune_id`) REFERENCES `hobuse_kuuluvus` (`kuuluvus_id`, `hobune_id`),
  CONSTRAINT `boksikasutus_chk_1` CHECK (((`kehtib_kuni` is null) or (`kehtib_kuni` > `kehtib_alates`))),
  CONSTRAINT `ck_boksikasutus_lopp` CHECK ((((`kehtib_kuni` is null) and (`lopu_pohjus` is null)) or ((`kehtib_kuni` is not null) and (`lopu_pohjus` is not null))))
) ENGINE=InnoDB COMMENT='Boksi kasutamise ajalugu; lahkunud hobust ei kustutata';

CREATE TABLE `omandiosalus` (
  `osalus_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `hobune_id` bigint unsigned NOT NULL,
  `omanik_id` bigint unsigned DEFAULT NULL,
  `osakaal_protsent` decimal(5,2) NOT NULL,
  `kehtib_alates` datetime(6) NOT NULL,
  `kehtib_kuni` datetime(6) DEFAULT NULL,
  `sisestatud_at` timestamp(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `muudetud_at` timestamp(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  `muutus_id` bigint unsigned NOT NULL,
  `sulgemise_muutus_id` bigint unsigned DEFAULT NULL,
  `omaniku_voti` bigint unsigned GENERATED ALWAYS AS (coalesce(`omanik_id`,0)) STORED,
  `aktiivne_omanik` bigint unsigned GENERATED ALWAYS AS (if((`kehtib_kuni` is null),coalesce(`omanik_id`,0),NULL)) STORED,
  PRIMARY KEY (`osalus_id`),
  UNIQUE KEY `uk_osaluse_aktiivne_omanik` (`hobune_id`,`aktiivne_omanik`),
  UNIQUE KEY `uk_osaluse_versioon` (`muutus_id`,`omaniku_voti`),
  KEY `hobune_id` (`hobune_id`,`kehtib_alates`,`kehtib_kuni`),
  KEY `omanik_id` (`omanik_id`),
  KEY `fk_osalus_avanes` (`muutus_id`,`hobune_id`,`kehtib_alates`),
  KEY `fk_osalus_sulgus` (`sulgemise_muutus_id`,`hobune_id`,`kehtib_kuni`),
  CONSTRAINT `fk_osalus_avanes` FOREIGN KEY (`muutus_id`, `hobune_id`, `kehtib_alates`) REFERENCES `omandimuutus` (`muutus_id`, `hobune_id`, `rakendatud_at`),
  CONSTRAINT `fk_osalus_sulgus` FOREIGN KEY (`sulgemise_muutus_id`, `hobune_id`, `kehtib_kuni`) REFERENCES `omandimuutus` (`muutus_id`, `hobune_id`, `rakendatud_at`),
  CONSTRAINT `omandiosalus_ibfk_1` FOREIGN KEY (`hobune_id`) REFERENCES `hobune` (`hobune_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `omandiosalus_ibfk_2` FOREIGN KEY (`omanik_id`) REFERENCES `isik` (`isik_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `ck_osaluse_sulgemine` CHECK (((`kehtib_kuni` is null) = (`sulgemise_muutus_id` is null))),
  CONSTRAINT `omandiosalus_chk_1` CHECK (((`osakaal_protsent` > 0) and (`osakaal_protsent` <= 100))),
  CONSTRAINT `omandiosalus_chk_2` CHECK (((`kehtib_kuni` is null) or (`kehtib_kuni` > `kehtib_alates`)))
) ENGINE=InnoDB COMMENT='Omandi ajalugu; periood [algus,lõpp)';

CREATE TABLE `ravikuur` (
  `ravikuur_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `toiming_id` bigint unsigned NOT NULL,
  `algus` date NOT NULL,
  `lopp` date DEFAULT NULL,
  `ravim` varchar(200) NOT NULL,
  `annustamisjuhis` text NOT NULL,
  `sisestatud_at` timestamp(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `muudetud_at` timestamp(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`ravikuur_id`),
  KEY `toiming_id` (`toiming_id`),
  CONSTRAINT `ravikuur_ibfk_1` FOREIGN KEY (`toiming_id`) REFERENCES `veterinaartoiming` (`toiming_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `ravikuur_chk_1` CHECK (((`lopp` is null) or (`lopp` >= `algus`)))
) ENGINE=InnoDB COMMENT='Ravikuuri juhis; tegelikke manustamisi siin ei registreerita';

-- Näidisandmed

INSERT INTO `hobune` (`hobune_id`, `ueln`, `nimi`, `toug`, `sugu`, `sunniaeg`, `surmaaeg`, `sisestatud_at`, `muudetud_at`) VALUES
    (1, '999DEMO00000001', 'Tuulekiir', 'Eesti hobune', 'mara', '2014-06-03', NULL, '2026-12-13 19:18:15.550856+00:00', '2026-12-13 19:18:15.550856+00:00'),
    (2, '999DEMO00000002', 'Hommikutäht', 'Tori hobune', 'ruun', '2016-05-22', NULL, '2026-12-13 19:18:15.557049+00:00', '2026-12-13 19:18:15.557049+00:00');

INSERT INTO `isik` (`isik_id`, `isikukood`, `koodi_riik`, `eesnimi`, `perenimi`, `surnud_at`, `sisestatud_at`, `muudetud_at`, `on_veterinaar`, `on_treener`, `on_tootaja`, `kehtib_alates`) VALUES
    (1, 'DEMO-KAAREN-TA25A', 'EE', 'Kaaren', 'Tabor', NULL, '2026-12-13 19:18:15.545467+00:00', '2026-12-13 19:18:15.545467+00:00', 0, 0, 0, '2026-12-13 19:18:15.545467'),
    (2, 'DEMO-OMANIK-02', 'EE', 'Mari', 'Tamm', NULL, '2026-12-13 19:18:15.546846+00:00', '2026-12-13 19:18:15.546846+00:00', 0, 0, 0, '2026-12-13 19:18:15.546846'),
    (3, 'DEMO-VET-01', 'EE', 'Liisa', 'Kuusk', NULL, '2026-12-13 19:18:15.546999+00:00', '2026-12-13 19:18:15.546999+00:00', 1, 0, 0, '2026-12-13 19:18:15.546999'),
    (4, 'DEMO-TÖÖTAJA-01', 'EE', 'Karl', 'Mets', NULL, '2026-12-13 19:18:15.547079+00:00', '2026-12-13 19:18:15.547079+00:00', 0, 1, 1, '2026-12-13 19:18:15.547079');

INSERT INTO `tall` (`tall_id`, `nimi`, `aadress`, `sisestatud_at`, `muudetud_at`) VALUES
    (1, 'Näidistall', 'Näidismaa tee 1, Tartu vald', '2026-12-13 19:18:15.550503+00:00', '2026-12-13 19:18:15.550503+00:00');

INSERT INTO `boks` (`boks_id`, `tall_id`, `number`, `sisestatud_at`, `muudetud_at`) VALUES
    (1, 1, 'A-01', '2026-12-13 19:18:15.550607+00:00', '2026-12-13 19:18:15.550607+00:00'),
    (2, 1, 'A-02', '2026-12-13 19:18:15.550771+00:00', '2026-12-13 19:18:15.550771+00:00');

INSERT INTO `kontakt` (`kontakt_id`, `isik_id`, `liik`, `vaartus`, `kehtib_alates`, `kehtib_kuni`, `sisestatud_at`, `muudetud_at`) VALUES
    (1, 1, 'epost', 'kaaren.vana@example.test', '2024-01-01 09:00:00.000000', '2024-02-01 09:00:00.000000', '2026-12-13 19:18:15.547739+00:00', '2026-12-13 19:18:15.549579+00:00'),
    (2, 1, 'epost', 'kaaren@example.test', '2024-02-01 09:00:00.000000', NULL, '2026-12-13 19:18:15.549834+00:00', '2026-12-13 19:18:15.549834+00:00'),
    (3, 2, 'epost', 'mari@example.test', '2024-01-01 09:00:00.000000', NULL, '2026-12-13 19:18:15.549834+00:00', '2026-12-13 19:18:15.549834+00:00'),
    (4, 2, 'telefon', 'DEMO-TELEFON-02', '2024-01-01 09:00:00.000000', NULL, '2026-12-13 19:18:15.550136+00:00', '2026-12-13 19:18:15.550136+00:00');

INSERT INTO `omanditehing` (`tehing_id`, `hobune_id`, `muuja_id`, `ostja_id`, `joustus_at`, `osakaal_protsent`, `liik`, `summa`, `valuuta`, `sisestatud_at`, `muudetud_at`) VALUES
    (1, 1, 1, 2, '2026-12-13 19:18:15.558972', 15.00, 'kingitus', NULL, NULL, '2026-12-13 19:18:15.558972+00:00', '2026-12-13 19:18:15.560581+00:00');

INSERT INTO `terviseseisund` (`seisund_id`, `hobune_id`, `hinnatud_at`, `kirjeldus`, `hindaja_id`, `sisestatud_at`, `muudetud_at`) VALUES
    (1, 1, '2024-03-01 10:00:00.000000', 'Näidisülevaatus lõpetatud.', 3, '2026-12-13 19:18:15.567210+00:00', '2026-12-13 19:18:15.567210+00:00'),
    (2, 1, '2024-09-10 10:00:00.000000', 'Näidisülevaatus lõpetatud.', 3, '2026-12-13 19:18:15.567210+00:00', '2026-12-13 19:18:15.567210+00:00'),
    (3, 2, '2024-03-01 11:00:00.000000', 'Näidisülevaatus lõpetatud.', 3, '2026-12-13 19:18:15.567210+00:00', '2026-12-13 19:18:15.567210+00:00');

INSERT INTO `tootaja` (`tootaja_id`, `isik_id`, `amet`, `sisestatud_at`, `muudetud_at`) VALUES
    (1, 4, 'Tallihooldaja ja treener', '2026-12-13 19:18:15.547184+00:00', '2026-12-13 19:18:15.547184+00:00');

INSERT INTO `treening` (`treening_id`, `hobune_id`, `treener_id`, `planeeritud_algus`, `planeeritud_lopp`, `staatus`, `tegelik_algus`, `tegelik_lopp`, `tuhistatud_at`, `tuhistamise_pohjus`, `markused`, `sisestatud_at`, `muudetud_at`) VALUES
    (1, 1, 4, '2024-04-04 10:00:00.000000', '2024-04-04 11:00:00.000000', 'toimunud', NULL, NULL, NULL, NULL, NULL, '2026-12-13 19:18:15.567871+00:00', '2026-12-13 19:18:15.567871+00:00');

INSERT INTO `veterinaarvisiit` (`visiit_id`, `hobune_id`, `veterinaar_id`, `toimus_at`, `pohjus`, `sisestatud_at`, `muudetud_at`) VALUES
    (1, 1, 3, '2024-03-01 10:00:00.000000', 'Korraline terviseülevaatus', '2026-12-13 19:18:15.565702+00:00', '2026-12-13 19:18:15.565702+00:00'),
    (2, 1, 3, '2024-09-10 10:00:00.000000', 'Sügisene kordusülevaatus', '2026-12-13 19:18:15.565702+00:00', '2026-12-13 19:18:15.565702+00:00'),
    (3, 2, 3, '2024-03-01 11:00:00.000000', 'Korraline terviseülevaatus', '2026-12-13 19:18:15.565702+00:00', '2026-12-13 19:18:15.565702+00:00');

INSERT INTO `hobuse_kuuluvus` (`kuuluvus_id`, `hobune_id`, `boks_id`, `liitus_at`, `paigutatud_at`, `lahkus_at`, `lahkumise_pohjus`, `lahkumise_selgitus`, `sisestatud_at`, `muudetud_at`) VALUES
    (1, 1, 2, '2024-01-01 08:00:00.000000', '2024-02-01 08:00:00.000000', NULL, NULL, NULL, '2026-12-13 19:18:15.561409+00:00', '2026-12-13 19:18:15.564190+00:00'),
    (2, 2, 1, '2024-02-01 08:00:00.000000', '2024-02-01 08:00:00.000000', NULL, NULL, NULL, '2026-12-13 19:18:15.565291+00:00', '2026-12-13 19:18:15.565291+00:00');

INSERT INTO `omandimuutus` (`muutus_id`, `hobune_id`, `tehing_id`, `liik`, `pohjus`, `vana_protsent`, `uus_protsent`, `rakendatud_at`, `jaotus`, `sisestatud_at`) VALUES
    (1, 1, NULL, 'algseis', 'Registrikirje loomisel on omanik tuvastamata.', NULL, NULL, '2026-12-13 19:18:15.550856', '[{"osakaal": 100.00, "omanik_id": null}]', '2026-12-13 19:18:15.550856+00:00'),
    (2, 2, NULL, 'algseis', 'Registrikirje loomisel on omanik tuvastamata.', NULL, NULL, '2026-12-13 19:18:15.557049', '[{"osakaal": 100.00, "omanik_id": null}]', '2026-12-13 19:18:15.557049+00:00'),
    (3, 1, NULL, 'maaramine', 'Näidishobuse omaniku määramine.', NULL, NULL, '2026-12-13 19:18:15.557910', '[{"osakaal": 100.00, "omanik_id": 1}]', '2026-12-13 19:18:15.557910+00:00'),
    (4, 2, NULL, 'maaramine', 'Näidishobuse omaniku määramine.', NULL, NULL, '2026-12-13 19:18:15.558519', '[{"osakaal": 100.00, "omanik_id": 1}]', '2026-12-13 19:18:15.558519+00:00'),
    (5, 1, 1, 'tehing', 'Omandiosa üleandmine.', NULL, 10.00, '2026-12-13 19:18:15.558972', '[{"osakaal": 90.00, "omanik_id": 1}, {"osakaal": 10.00, "omanik_id": 2}]', '2026-12-13 19:18:15.558972+00:00'),
    (6, 1, 1, 'parandus', 'Tehingu osakaalu parandus.', 10.00, 15.00, '2026-12-13 19:18:15.560581', '[{"osakaal": 85.00, "omanik_id": 1}, {"osakaal": 15.00, "omanik_id": 2}]', '2026-12-13 19:18:15.560581+00:00');

INSERT INTO `suhtlus` (`suhtlus_id`, `saaja_id`, `saatja_id`, `kanal`, `kasutatud_kontakt`, `toimus_at`, `teema`, `sisu`, `tulemus`, `sisestatud_at`, `muudetud_at`, `kontakt_id`) VALUES
    (1, 1, 4, 'epost', 'kaaren.vana@example.test', '2024-01-15 09:00:00.000000', 'Teade boksi kohta', NULL, NULL, '2026-12-13 19:18:15.548834+00:00', '2026-12-13 19:18:15.548834+00:00', 1),
    (2, 2, 4, 'telefon', 'DEMO-TELEFON-02', '2024-02-15 09:00:00.000000', 'Kõne ülevaatuse aja kohta', NULL, 'Aeg kokku lepitud', '2026-12-13 19:18:15.550346+00:00', '2026-12-13 19:18:15.550346+00:00', 4);

INSERT INTO `toovahetus` (`vahetus_id`, `tootaja_id`, `tall_id`, `algus`, `lopp`, `staatus`, `sisestatud_at`, `muudetud_at`) VALUES
    (1, 1, 1, '2024-04-04 08:00:00.000000', '2024-04-04 16:00:00.000000', 'toimunud', '2026-12-13 19:18:15.568567+00:00', '2026-12-13 19:18:15.568567+00:00');

INSERT INTO `veterinaartoiming` (`toiming_id`, `visiit_id`, `liik`, `kirjeldus`, `sisestatud_at`, `muudetud_at`) VALUES
    (1, 1, 'uuring', 'Näidisülevaatuse tähelepanekud on dokumenteeritud.', '2026-12-13 19:18:15.566454+00:00', '2026-12-13 19:18:15.566454+00:00'),
    (2, 2, 'uuring', 'Näidisülevaatuse tähelepanekud on dokumenteeritud.', '2026-12-13 19:18:15.566454+00:00', '2026-12-13 19:18:15.566454+00:00'),
    (3, 3, 'uuring', 'Näidisülevaatuse tähelepanekud on dokumenteeritud.', '2026-12-13 19:18:15.566454+00:00', '2026-12-13 19:18:15.566454+00:00');

INSERT INTO `boksikasutus` (`kasutus_id`, `hobune_id`, `boks_id`, `kehtib_alates`, `kehtib_kuni`, `lopu_pohjus`, `sisestatud_at`, `muudetud_at`, `kuuluvus_id`) VALUES
    (1, 1, 1, '2024-01-01 08:00:00.000000', '2024-02-01 08:00:00.000000', 'kolimine', '2026-12-13 19:18:15.561409+00:00', '2026-12-13 19:18:15.564190+00:00', 1),
    (2, 1, 2, '2024-02-01 08:00:00.000000', NULL, NULL, '2026-12-13 19:18:15.564190+00:00', '2026-12-13 19:18:15.564190+00:00', 1),
    (3, 2, 1, '2024-02-01 08:00:00.000000', NULL, NULL, '2026-12-13 19:18:15.565291+00:00', '2026-12-13 19:18:15.565291+00:00', 2);

INSERT INTO `omandiosalus` (`osalus_id`, `hobune_id`, `omanik_id`, `osakaal_protsent`, `kehtib_alates`, `kehtib_kuni`, `sisestatud_at`, `muudetud_at`, `muutus_id`, `sulgemise_muutus_id`) VALUES
    (1, 1, NULL, 100.00, '2026-12-13 19:18:15.550856', '2026-12-13 19:18:15.557910', '2026-12-13 19:18:15.550856+00:00', '2026-12-13 19:18:15.557910+00:00', 1, 3),
    (2, 2, NULL, 100.00, '2026-12-13 19:18:15.557049', '2026-12-13 19:18:15.558519', '2026-12-13 19:18:15.557049+00:00', '2026-12-13 19:18:15.558519+00:00', 2, 4),
    (3, 1, 1, 100.00, '2026-12-13 19:18:15.557910', '2026-12-13 19:18:15.558972', '2026-12-13 19:18:15.557910+00:00', '2026-12-13 19:18:15.558972+00:00', 3, 5),
    (4, 2, 1, 100.00, '2026-12-13 19:18:15.558519', NULL, '2026-12-13 19:18:15.558519+00:00', '2026-12-13 19:18:15.558519+00:00', 4, NULL),
    (5, 1, 1, 90.00, '2026-12-13 19:18:15.558972', '2026-12-13 19:18:15.560581', '2026-12-13 19:18:15.558972+00:00', '2026-12-13 19:18:15.560581+00:00', 5, 6),
    (6, 1, 2, 10.00, '2026-12-13 19:18:15.558972', '2026-12-13 19:18:15.560581', '2026-12-13 19:18:15.558972+00:00', '2026-12-13 19:18:15.560581+00:00', 5, 6),
    (8, 1, 1, 85.00, '2026-12-13 19:18:15.560581', NULL, '2026-12-13 19:18:15.560581+00:00', '2026-12-13 19:18:15.560581+00:00', 6, NULL),
    (9, 1, 2, 15.00, '2026-12-13 19:18:15.560581', NULL, '2026-12-13 19:18:15.560581+00:00', '2026-12-13 19:18:15.560581+00:00', 6, NULL);

-- Vaated

CREATE VIEW praegused_omanikud AS
SELECT h.hobune_id, h.nimi AS hobune, i.isik_id, i.eesnimi, i.perenimi,
       o.osakaal_protsent, o.omanik_id IS NULL AS omanik_tuvastamata
FROM omandiosalus AS o
JOIN hobune AS h ON h.hobune_id = o.hobune_id
LEFT JOIN isik AS i ON i.isik_id = o.omanik_id
WHERE o.kehtib_kuni IS NULL;

CREATE VIEW praegused_boksid AS
SELECT h.hobune_id,h.nimi,b.boks_id,b.number,t.nimi AS tall,t.aadress
FROM boksikasutus k JOIN hobune h ON h.hobune_id=k.hobune_id
JOIN boks b ON b.boks_id=k.boks_id JOIN tall t ON t.tall_id=b.tall_id
WHERE k.kehtib_alates<=UTC_TIMESTAMP(6) AND (k.kehtib_kuni IS NULL OR k.kehtib_kuni>UTC_TIMESTAMP(6));

CREATE VIEW isiku_versioonid AS
SELECT isik_id, isikukood, koodi_riik, eesnimi, perenimi, surnud_at,
       on_veterinaar, on_treener, on_tootaja, kehtib_alates, kehtib_kuni, 0 AS on_praegune
FROM isik_ajalugu
UNION ALL
SELECT isik_id, isikukood, koodi_riik, eesnimi, perenimi, surnud_at,
       on_veterinaar, on_treener, on_tootaja, kehtib_alates, NULL, 1
FROM isik;

CREATE VIEW praegused_kontaktid AS
SELECT kontakt_id, isik_id, liik, vaartus, kehtib_alates, sisestatud_at, muudetud_at
FROM kontakt
WHERE kehtib_kuni IS NULL;

CREATE VIEW hobuse_olek AS
SELECT h.hobune_id, h.ueln, h.nimi,
       CASE
         WHEN k.kuuluvus_id IS NULL THEN 'registris'
         WHEN k.lahkus_at IS NULL THEN 'aktiivne'
         ELSE 'lahkunud'
       END AS olek,
       COALESCE(k.kuuluvus_id IS NOT NULL AND k.lahkus_at IS NULL, 0) AS on_aktiivne,
       k.liitus_at, k.lahkus_at, k.lahkumise_pohjus, k.lahkumise_selgitus
FROM hobune AS h
LEFT JOIN hobuse_kuuluvus AS k ON k.kuuluvus_id = (
    SELECT k2.kuuluvus_id
    FROM hobuse_kuuluvus AS k2
    WHERE k2.hobune_id = h.hobune_id
    ORDER BY k2.liitus_at DESC, k2.kuuluvus_id DESC LIMIT 1
);

CREATE VIEW omanditehingu_ajalugu AS
SELECT muutus_id, hobune_id, tehing_id, liik, vana_protsent, uus_protsent,
       uus_protsent - COALESCE(vana_protsent, 0) AS muutus_protsendipunktides,
       rakendatud_at, pohjus
FROM omandimuutus
WHERE tehing_id IS NOT NULL;

CREATE VIEW vigane_omandijaotus AS
SELECT h.hobune_id, COALESCE(SUM(o.osakaal_protsent), 0) AS aktiivne_osalus_kokku
FROM hobune AS h
LEFT JOIN omandiosalus AS o ON o.hobune_id = h.hobune_id AND o.kehtib_kuni IS NULL
GROUP BY h.hobune_id
HAVING COALESCE(SUM(o.osakaal_protsent), 0) <> 100;

-- Protseduurid ja triggerid
DELIMITER //

CREATE PROCEDURE `impordi_hobused`(IN p_kutse BIGINT UNSIGNED)
BEGIN
    DECLARE v_lopp BOOLEAN DEFAULT FALSE;
    DECLARE v_kutse BIGINT UNSIGNED DEFAULT NULL;
    DECLARE v_toodeldud DATETIME(6);
    DECLARE v_rida INT UNSIGNED;
    DECLARE v_ueln_raw, v_nimi_raw, v_toug_raw, v_sugu_raw, v_synn_raw MEDIUMTEXT;
    DECLARE v_ueln, v_nimi, v_toug, v_synn MEDIUMTEXT;
    DECLARE v_sugu VARCHAR(4);
    DECLARE v_paev, v_kuu, v_aasta INT;
    DECLARE v_kuupaev DATE;
    DECLARE v_viga TEXT;
    DECLARE v_lisatud, v_vigaseid INT DEFAULT 0;

    DECLARE read_csv CURSOR FOR
        SELECT rida_nr, ueln_raw, nimi_raw, toug_raw, sugu_raw, sunniaeg_raw
        FROM hobune_import WHERE import_kutse_id = p_kutse ORDER BY rida_nr;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_lopp = TRUE;

    SELECT import_kutse_id, toodeldud_at INTO v_kutse, v_toodeldud
    FROM hobune_import_kutse WHERE import_kutse_id = p_kutse FOR UPDATE;
    IF v_kutse IS NULL OR v_toodeldud IS NOT NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Vali olemasolev töötlemata impordipartii.';
    END IF;

    OPEN read_csv;
    read_jargemooda: LOOP
        FETCH read_csv INTO v_rida, v_ueln_raw, v_nimi_raw, v_toug_raw, v_sugu_raw, v_synn_raw;
        IF v_lopp THEN
            LEAVE read_jargemooda;
        END IF;

        SET v_viga = NULL;
        SET v_ueln = UPPER(TRIM(v_ueln_raw));
        SET v_nimi = TRIM(v_nimi_raw);
        SET v_toug = TRIM(v_toug_raw);
        SET v_synn = TRIM(v_synn_raw);
        SET v_sugu = CASE LOWER(TRIM(v_sugu_raw)) COLLATE utf8mb4_0900_as_cs
            WHEN 'mära' THEN 'mara' WHEN 'mara' THEN 'mara'
            WHEN 'täkk' THEN 'takk' WHEN 'takk' THEN 'takk'
            WHEN 'ruun' THEN 'ruun'
            ELSE NULL END;
        SET v_kuupaev = NULL;

        IF v_ueln IS NULL OR NOT REGEXP_LIKE(v_ueln, '^[A-Z0-9]{15}$', 'c') THEN
            SET v_viga = CONCAT_WS('; ', v_viga, 'UELN peab koosnema 15 tähest või numbrist');
        END IF;
        IF v_nimi IS NULL OR CHAR_LENGTH(v_nimi) NOT BETWEEN 1 AND 120 THEN
            SET v_viga = CONCAT_WS('; ', v_viga, 'Nimi puudub või ületab 120 märki');
        END IF;
        IF v_toug IS NULL OR CHAR_LENGTH(v_toug) NOT BETWEEN 1 AND 120 THEN
            SET v_viga = CONCAT_WS('; ', v_viga, 'Tõug puudub või ületab 120 märki');
        END IF;
        IF v_sugu IS NULL THEN
            SET v_viga = CONCAT_WS('; ', v_viga, 'Sugu peab olema mära, täkk või ruun');
        END IF;

        IF REGEXP_LIKE(v_synn, '^[0-9]{2}[.][0-9]{2}[.][0-9]{4}$', 'c') THEN
            SET v_paev = CAST(SUBSTRING(v_synn, 1, 2) AS UNSIGNED);
            SET v_kuu = CAST(SUBSTRING(v_synn, 4, 2) AS UNSIGNED);
            SET v_aasta = CAST(SUBSTRING(v_synn, 7, 4) AS UNSIGNED);
            IF v_aasta BETWEEN 1000 AND 9999 AND v_kuu BETWEEN 1 AND 12
                AND v_paev BETWEEN 1 AND DAY(LAST_DAY(CONCAT(SUBSTRING(v_synn, 7, 4), '-',
                                                             SUBSTRING(v_synn, 4, 2), '-01'))) THEN
                SET v_kuupaev = STR_TO_DATE(v_synn, '%d.%m.%Y');
            END IF;
        END IF;
        IF v_kuupaev IS NULL OR v_kuupaev > UTC_DATE() THEN
            SET v_viga = CONCAT_WS('; ', v_viga, 'Sünniaeg peab olema kehtiv kuupäev kujul PP.KK.AAAA kuni tänaseni');
        END IF;

        IF v_viga IS NULL THEN
            BEGIN
                DECLARE CONTINUE HANDLER FOR 1062 SET v_viga = 'Sama UELN-iga hobune on juba olemas';
                INSERT INTO hobune (ueln, nimi, toug, sugu, sunniaeg)
                VALUES (v_ueln, v_nimi, v_toug, v_sugu, v_kuupaev);
            END;
        END IF;

        IF v_viga IS NULL THEN
            SET v_lisatud = v_lisatud + 1;
        ELSE
            INSERT INTO hobune_import_viga (
                import_kutse_id, rida_nr, ueln_raw, nimi_raw, toug_raw, sugu_raw, sunniaeg_raw, veateade
            ) VALUES (
                p_kutse, v_rida, v_ueln_raw, v_nimi_raw, v_toug_raw, v_sugu_raw, v_synn_raw, v_viga
            );
            SET v_vigaseid = v_vigaseid + 1;
        END IF;
    END LOOP;
    CLOSE read_csv;

    UPDATE hobune_import_kutse
    SET toodeldud_at = UTC_TIMESTAMP(6), lisatud_ridu = v_lisatud, vigaseid_ridu = v_vigaseid
    WHERE import_kutse_id = p_kutse;
    SELECT p_kutse AS import_kutse_id, v_lisatud AS lisatud_ridu, v_vigaseid AS vigaseid_ridu;
END//

CREATE PROCEDURE `kontrolli_rolli`(IN p_isik BIGINT UNSIGNED, IN p_roll VARCHAR(15))
BEGIN
    DECLARE v_sobib BOOLEAN DEFAULT FALSE;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_sobib = FALSE;

    SELECT CASE p_roll
               WHEN 'veterinaar' THEN on_veterinaar
               WHEN 'treener' THEN on_treener
               WHEN 'tootaja' THEN on_tootaja
           END INTO v_sobib
    FROM isik WHERE isik_id = p_isik FOR SHARE;

    IF v_sobib IS NOT TRUE THEN
        IF p_roll = 'veterinaar' THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Visiit vajab veterinaari rolliga isikut.';
        ELSEIF p_roll = 'treener' THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Treening vajab treeneri rolliga isikut.';
        ELSE
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Vahetus vajab töötaja rolliga isikut.';
        END IF;
    END IF;
END//

CREATE PROCEDURE `kontrolli_vahetuse_tootajat`(IN p_tootaja BIGINT UNSIGNED)
BEGIN
    DECLARE v_isik BIGINT UNSIGNED DEFAULT NULL;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_isik = NULL;

    SELECT isik_id INTO v_isik FROM tootaja WHERE tootaja_id = p_tootaja FOR SHARE;
    CALL kontrolli_rolli(v_isik, 'tootaja');
END//

CREATE PROCEDURE `lukusta_hobune`(IN p_hobune BIGINT UNSIGNED)
BEGIN
    DECLARE v_hobune BIGINT UNSIGNED DEFAULT NULL;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_hobune = NULL;

    SELECT hobune_id INTO v_hobune
    FROM hobune WHERE hobune_id = p_hobune FOR UPDATE;
    IF v_hobune IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Hobust ei leitud.';
    END IF;
END//

CREATE PROCEDURE `maara_omand`(
    IN p_hobune BIGINT UNSIGNED, IN p_jaotus JSON, IN p_pohjus VARCHAR(500)
)
BEGIN
    INSERT INTO omandimuutus (hobune_id, liik, pohjus, jaotus)
    VALUES (p_hobune, 'maaramine', p_pohjus, p_jaotus);
END//

CREATE PROCEDURE `nihuta_omand`(
    IN p_tehing BIGINT UNSIGNED, IN p_hobune BIGINT UNSIGNED,
    IN p_muuja BIGINT UNSIGNED, IN p_ostja BIGINT UNSIGNED,
    IN p_vana DECIMAL(5,2), IN p_uus DECIMAL(5,2)
)
BEGIN
    DECLARE v_muuja DECIMAL(5,2);
    DECLARE v_ostja DECIMAL(5,2);
    DECLARE v_vahe DECIMAL(6,2);
    DECLARE v_kokku DECIMAL(10,2);
    DECLARE v_jaotus JSON;
    DECLARE v_uus_jaotus JSON;

    CALL lukusta_hobune(p_hobune);
    SELECT COALESCE(MAX(IF(omanik_id = p_muuja, osakaal_protsent, NULL)), 0),
           COALESCE(MAX(IF(omanik_id = p_ostja, osakaal_protsent, NULL)), 0),
           COALESCE(SUM(osakaal_protsent), 0),
           JSON_ARRAYAGG(JSON_OBJECT('omanik_id', omanik_id, 'osakaal', osakaal_protsent))
    INTO v_muuja, v_ostja, v_kokku, v_jaotus
    FROM omandiosalus WHERE hobune_id = p_hobune AND kehtib_kuni IS NULL FOR SHARE;

    SET v_vahe = p_uus - COALESCE(p_vana, 0);
    IF v_kokku <> 100 OR p_muuja = p_ostja
        OR v_muuja - v_vahe NOT BETWEEN 0 AND 100
        OR v_ostja + v_vahe NOT BETWEEN 0 AND 100 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Tehing ületab vaba omandiosa või lubatud 100% piiri.';
    END IF;

    SELECT JSON_ARRAYAGG(JSON_OBJECT('omanik_id', u.omanik_id, 'osakaal', u.osakaal))
    INTO v_uus_jaotus
    FROM (
        SELECT j.omanik_id, j.osakaal
        FROM JSON_TABLE(v_jaotus, '$[*]' COLUMNS (
            omanik_id BIGINT UNSIGNED PATH '$.omanik_id',
            osakaal DECIMAL(5,2) PATH '$.osakaal'
        )) AS j
        WHERE j.omanik_id IS NULL OR j.omanik_id NOT IN (p_muuja, p_ostja)
        UNION ALL SELECT p_muuja, v_muuja - v_vahe WHERE v_muuja - v_vahe > 0
        UNION ALL SELECT p_ostja, v_ostja + v_vahe WHERE v_ostja + v_vahe > 0
    ) AS u;

    INSERT INTO omandimuutus (hobune_id, tehing_id, liik, pohjus, vana_protsent, uus_protsent, jaotus)
    VALUES (p_hobune, p_tehing, IF(p_vana IS NULL, 'tehing', 'parandus'),
            IF(p_vana IS NULL, 'Omandiosa üleandmine.', 'Tehingu osakaalu parandus.'), p_vana, p_uus, v_uus_jaotus);
END//

CREATE TRIGGER `boksikasutus_bi` BEFORE INSERT ON `boksikasutus` FOR EACH ROW BEGIN
    DECLARE v_boks BIGINT UNSIGNED;
    DECLARE v_kuulub INT;
    DECLARE v_kattub INT;
    CALL lukusta_hobune(NEW.hobune_id);
    SELECT boks_id INTO v_boks FROM boks WHERE boks_id = NEW.boks_id FOR UPDATE;

    SELECT COUNT(*) INTO v_kuulub FROM hobuse_kuuluvus
    WHERE kuuluvus_id = NEW.kuuluvus_id AND hobune_id = NEW.hobune_id
      AND lahkus_at IS NULL AND boks_id = NEW.boks_id AND paigutatud_at = NEW.kehtib_alates FOR SHARE;
    IF v_kuulub <> 1 OR NEW.kehtib_kuni IS NOT NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Ava boksikasutus liikmesuse lisamise või boksi muutmise kaudu.';
    END IF;

    SELECT COUNT(*) INTO v_kattub FROM boksikasutus
    WHERE (hobune_id = NEW.hobune_id OR boks_id = NEW.boks_id)
      AND (kehtib_kuni IS NULL OR kehtib_kuni > NEW.kehtib_alates) FOR SHARE;
    IF v_kattub > 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Hobuse või boksi kasutusperioodid kattuvad.';
    END IF;
END//

CREATE TRIGGER `boksikasutus_bu` BEFORE UPDATE ON `boksikasutus` FOR EACH ROW BEGIN
    DECLARE v_boks BIGINT UNSIGNED;
    DECLARE v_liikmesuse_boks BIGINT UNSIGNED;
    DECLARE v_lahkus DATETIME(6);
    DECLARE v_paigutatud DATETIME(6);
    DECLARE v_lahkumise_pohjus VARCHAR(12);
    CALL lukusta_hobune(OLD.hobune_id);
    SELECT boks_id INTO v_boks FROM boks WHERE boks_id = OLD.boks_id FOR UPDATE;
    SELECT boks_id, lahkus_at, paigutatud_at, lahkumise_pohjus
    INTO v_liikmesuse_boks, v_lahkus, v_paigutatud, v_lahkumise_pohjus
    FROM hobuse_kuuluvus WHERE kuuluvus_id = OLD.kuuluvus_id FOR SHARE;

    IF OLD.kehtib_kuni IS NOT NULL OR NEW.kehtib_kuni IS NULL
        OR NEW.kehtib_kuni > UTC_TIMESTAMP(6)
        OR NEW.kasutus_id <> OLD.kasutus_id OR NEW.hobune_id <> OLD.hobune_id
        OR NEW.boks_id <> OLD.boks_id OR NEW.kuuluvus_id <> OLD.kuuluvus_id
        OR NEW.kehtib_alates <> OLD.kehtib_alates
        OR (v_lahkus IS NULL AND (v_liikmesuse_boks = OLD.boks_id
            OR NEW.kehtib_kuni <> v_paigutatud OR NOT (NEW.lopu_pohjus <=> 'kolimine')))
        OR (v_lahkus IS NOT NULL AND (NEW.kehtib_kuni <> v_lahkus
            OR NOT (NEW.lopu_pohjus <=> IF(v_lahkumise_pohjus = 'surm', 'surm', 'lahkumine')))) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Sulge boksikasutus boksi muutmise või liikmesuse lõpetamise kaudu.';
    END IF;
    SET NEW.sisestatud_at = OLD.sisestatud_at;
END//

CREATE TRIGGER `boksikasutus_bd` BEFORE DELETE ON `boksikasutus` FOR EACH ROW SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Boksikasutuse ajalookirje peab säilima.'//

CREATE TRIGGER `hobune_bi_ueln` BEFORE INSERT ON `hobune` FOR EACH ROW BEGIN
    SET NEW.ueln = UPPER(TRIM(NEW.ueln));
    IF NOT REGEXP_LIKE(NEW.ueln, '^[A-Z0-9]{15}$', 'c') OR CHAR_LENGTH(TRIM(NEW.nimi)) = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Hobusel peab olema nimi ja 15-kohaline tähtnumbriline UELN.';
    END IF;
END//

CREATE TRIGGER `hobune_bu` BEFORE UPDATE ON `hobune` FOR EACH ROW BEGIN
    DECLARE v_aktiivne INT;
    SET NEW.ueln = UPPER(TRIM(NEW.ueln));
    IF NOT REGEXP_LIKE(NEW.ueln, '^[A-Z0-9]{15}$', 'c') OR CHAR_LENGTH(TRIM(NEW.nimi)) = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Hobusel peab olema nimi ja 15-kohaline tähtnumbriline UELN.';
    END IF;
    IF NEW.surmaaeg IS NOT NULL AND NOT (NEW.surmaaeg <=> OLD.surmaaeg) THEN
        SELECT COUNT(*) INTO v_aktiivne
        FROM hobuse_kuuluvus WHERE aktiivne_hobune = OLD.hobune_id FOR SHARE;
        IF v_aktiivne > 0 THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Registreeri aktiivse hobuse surm liikmesuse lõpetamisega.';
        END IF;
    END IF;
END//

CREATE TRIGGER `hobune_bd` BEFORE DELETE ON `hobune` FOR EACH ROW SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Hobune säilib registris ka pärast lahkumist.'//

CREATE TRIGGER `hobune_ai_omand` AFTER INSERT ON `hobune` FOR EACH ROW BEGIN
    INSERT INTO omandimuutus (hobune_id, liik, pohjus, jaotus)
    VALUES (NEW.hobune_id, 'algseis', 'Registrikirje loomisel on omanik tuvastamata.',
            JSON_ARRAY(JSON_OBJECT('omanik_id', NULL, 'osakaal', 100.00)));
END//

CREATE TRIGGER `hobuse_kuuluvus_bi` BEFORE INSERT ON `hobuse_kuuluvus` FOR EACH ROW BEGIN
    DECLARE v_kattub INT;
    DECLARE v_surm DATE;
    DECLARE v_sund DATE;
    CALL lukusta_hobune(NEW.hobune_id);
    SELECT surmaaeg, sunniaeg INTO v_surm, v_sund
    FROM hobune WHERE hobune_id = NEW.hobune_id FOR SHARE;
    SELECT COUNT(*) INTO v_kattub FROM hobuse_kuuluvus
    WHERE hobune_id = NEW.hobune_id
      AND (lahkus_at IS NULL OR lahkus_at > NEW.liitus_at)
    FOR SHARE;

    IF v_surm IS NOT NULL OR NEW.liitus_at > UTC_TIMESTAMP(6) OR DATE(NEW.liitus_at) < v_sund
        OR NEW.lahkus_at IS NOT NULL OR v_kattub > 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Lisa elusale hobusele uus kattumatu liikmesus.';
    END IF;
    SET NEW.paigutatud_at = NEW.liitus_at;
END//

CREATE TRIGGER `hobuse_kuuluvus_bu` BEFORE UPDATE ON `hobuse_kuuluvus` FOR EACH ROW BEGIN
    CALL lukusta_hobune(OLD.hobune_id);

    IF OLD.lahkus_at IS NOT NULL
        OR NEW.kuuluvus_id <> OLD.kuuluvus_id OR NEW.hobune_id <> OLD.hobune_id
        OR NEW.liitus_at <> OLD.liitus_at THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Muuta saab ainult aktiivse liikmesuse boksi või lahkumise andmeid.';
    END IF;

    IF NEW.lahkus_at IS NULL THEN
        IF NEW.boks_id = OLD.boks_id OR NEW.paigutatud_at <= OLD.paigutatud_at
            OR NEW.paigutatud_at > UTC_TIMESTAMP(6) THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Boksivahetus vajab uut boksi ja hilisemat vahetuse aega.';
        END IF;
    ELSEIF NEW.boks_id <> OLD.boks_id OR NEW.paigutatud_at <> OLD.paigutatud_at
        OR NEW.lahkus_at <= OLD.paigutatud_at OR NEW.lahkus_at > UTC_TIMESTAMP(6) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Lahkumise aeg peab sobima boksikasutuse ajalooga.';
    END IF;
    SET NEW.sisestatud_at = OLD.sisestatud_at;
END//

CREATE TRIGGER `hobuse_kuuluvus_bd` BEFORE DELETE ON `hobuse_kuuluvus` FOR EACH ROW SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Hobuse liikmesuse ajalugu peab säilima.'//

CREATE TRIGGER `hobuse_kuuluvus_ai` AFTER INSERT ON `hobuse_kuuluvus` FOR EACH ROW BEGIN
    INSERT INTO boksikasutus (hobune_id, boks_id, kuuluvus_id, kehtib_alates)
    VALUES (NEW.hobune_id, NEW.boks_id, NEW.kuuluvus_id, NEW.paigutatud_at);
END//

CREATE TRIGGER `hobuse_kuuluvus_au` AFTER UPDATE ON `hobuse_kuuluvus` FOR EACH ROW BEGIN
    IF NEW.lahkus_at IS NULL THEN
        UPDATE boksikasutus SET kehtib_kuni = NEW.paigutatud_at, lopu_pohjus = 'kolimine'
        WHERE kuuluvus_id = NEW.kuuluvus_id AND kehtib_kuni IS NULL;

        INSERT INTO boksikasutus (hobune_id, boks_id, kuuluvus_id, kehtib_alates)
        VALUES (NEW.hobune_id, NEW.boks_id, NEW.kuuluvus_id, NEW.paigutatud_at);
    ELSE
        UPDATE boksikasutus
        SET kehtib_kuni = NEW.lahkus_at,
            lopu_pohjus = IF(NEW.lahkumise_pohjus = 'surm', 'surm', 'lahkumine')
        WHERE kuuluvus_id = NEW.kuuluvus_id AND kehtib_kuni IS NULL;

        IF NEW.lahkumise_pohjus = 'surm' THEN
            UPDATE hobune SET surmaaeg = DATE(NEW.lahkus_at) WHERE hobune_id = NEW.hobune_id;
        END IF;
    END IF;
END//

CREATE TRIGGER `isik_bi` BEFORE INSERT ON `isik` FOR EACH ROW SET NEW.kehtib_alates = UTC_TIMESTAMP(6)//

CREATE TRIGGER `isik_bu_ajalugu` BEFORE UPDATE ON `isik` FOR EACH ROW BEGIN
    IF NEW.isik_id <> OLD.isik_id THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Isiku püsitunnust ei saa muuta.';
    END IF;

    SET NEW.sisestatud_at = OLD.sisestatud_at;
    SET NEW.kehtib_alates = OLD.kehtib_alates;

    IF CAST(NEW.isikukood AS BINARY) <> CAST(OLD.isikukood AS BINARY)
        OR CAST(NEW.koodi_riik AS BINARY) <> CAST(OLD.koodi_riik AS BINARY)
        OR CAST(NEW.eesnimi AS BINARY) <> CAST(OLD.eesnimi AS BINARY)
        OR CAST(NEW.perenimi AS BINARY) <> CAST(OLD.perenimi AS BINARY)
        OR NOT (NEW.surnud_at <=> OLD.surnud_at)
        OR NEW.on_veterinaar <> OLD.on_veterinaar
        OR NEW.on_treener <> OLD.on_treener
        OR NEW.on_tootaja <> OLD.on_tootaja THEN

        SET NEW.kehtib_alates = GREATEST(UTC_TIMESTAMP(6), OLD.kehtib_alates + INTERVAL 1 MICROSECOND);
        INSERT INTO isik_ajalugu (
            isik_id, isikukood, koodi_riik, eesnimi, perenimi, surnud_at,
            on_veterinaar, on_treener, on_tootaja, kehtib_alates, kehtib_kuni
        ) VALUES (
            OLD.isik_id, OLD.isikukood, OLD.koodi_riik, OLD.eesnimi, OLD.perenimi, OLD.surnud_at,
            OLD.on_veterinaar, OLD.on_treener, OLD.on_tootaja, OLD.kehtib_alates, NEW.kehtib_alates
        );
    END IF;
END//

CREATE TRIGGER `isik_bd` BEFORE DELETE ON `isik` FOR EACH ROW SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Isiku kirje tuleb säilitada.'//

CREATE TRIGGER `isik_ajalugu_bu` BEFORE UPDATE ON `isik_ajalugu` FOR EACH ROW SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Isiku ajalookirjet ei saa muuta.'//

CREATE TRIGGER `isik_ajalugu_bd` BEFORE DELETE ON `isik_ajalugu` FOR EACH ROW SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Isiku ajalookirjet ei saa kustutada.'//

CREATE TRIGGER `kontakt_bi` BEFORE INSERT ON `kontakt` FOR EACH ROW BEGIN
    DECLARE v_isik BIGINT UNSIGNED;
    DECLARE v_kattub INT;
    SELECT isik_id INTO v_isik FROM isik WHERE isik_id = NEW.isik_id FOR UPDATE;
    IF NULLIF(TRIM(NEW.vaartus), '') IS NULL OR NEW.kehtib_alates > UTC_TIMESTAMP(6)
        OR NEW.kehtib_kuni IS NOT NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Lisa avatud kontaktiperiood koos kontaktväärtusega.';
    END IF;

    SELECT COUNT(*) INTO v_kattub FROM kontakt
    WHERE isik_id = NEW.isik_id AND liik = NEW.liik
      AND (kehtib_kuni IS NULL OR kehtib_kuni > NEW.kehtib_alates)
    FOR SHARE;
    IF v_kattub > 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Sama liiki kontaktiperioodid kattuvad.';
    END IF;
END//

CREATE TRIGGER `kontakt_bu` BEFORE UPDATE ON `kontakt` FOR EACH ROW BEGIN
    DECLARE v_isik BIGINT UNSIGNED;
    SELECT isik_id INTO v_isik FROM isik WHERE isik_id = OLD.isik_id FOR UPDATE;
    IF OLD.kehtib_kuni IS NOT NULL OR NEW.kehtib_kuni IS NULL
        OR NEW.kehtib_kuni > UTC_TIMESTAMP(6)
        OR NEW.kontakt_id <> OLD.kontakt_id OR NEW.isik_id <> OLD.isik_id
        OR NEW.liik <> OLD.liik OR CAST(NEW.vaartus AS BINARY) <> CAST(OLD.vaartus AS BINARY)
        OR NEW.kehtib_alates <> OLD.kehtib_alates THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Sulge vana kontaktiperiood ja lisa uus kirje.';
    END IF;
    SET NEW.sisestatud_at = OLD.sisestatud_at;
END//

CREATE TRIGGER `kontakt_bd` BEFORE DELETE ON `kontakt` FOR EACH ROW SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Kontaktandmete ajalookirje peab säilima.'//

CREATE TRIGGER `omandimuutus_bi` BEFORE INSERT ON `omandimuutus` FOR EACH ROW BEGIN
    DECLARE v_viimane DATETIME(6);
    DECLARE v_arv INT;
    DECLARE v_unikaalseid INT;
    DECLARE v_summa DECIMAL(24,6);
    DECLARE v_vigaseid INT;
    DECLARE v_tehingu_protsent DECIMAL(5,2);
    DECLARE v_eelmine_protsent DECIMAL(5,2);

    -- Hobuse lisamisel lukustab rea juba hobune INSERT.
    IF NEW.liik <> 'algseis' THEN
        CALL lukusta_hobune(NEW.hobune_id);
    END IF;
    SELECT MAX(kehtib_alates) INTO v_viimane
    FROM omandiosalus WHERE hobune_id = NEW.hobune_id AND kehtib_kuni IS NULL FOR SHARE;

    IF NEW.tehing_id IS NOT NULL THEN
        SELECT MAX(osakaal_protsent) INTO v_tehingu_protsent
        FROM omanditehing WHERE tehing_id = NEW.tehing_id AND hobune_id = NEW.hobune_id FOR SHARE;
        SET v_eelmine_protsent = (
            SELECT uus_protsent
            FROM omandimuutus WHERE tehing_id = NEW.tehing_id
            ORDER BY muutus_id DESC LIMIT 1 FOR SHARE
        );
        IF v_tehingu_protsent IS NULL OR NOT (v_tehingu_protsent <=> NEW.uus_protsent)
            OR NOT (v_eelmine_protsent <=> NEW.vana_protsent) THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Omandimuutus peab vastama tehingu tegelikule parandusele.';
        END IF;
    END IF;

    IF NEW.jaotus IS NULL OR JSON_TYPE(NEW.jaotus) <> 'ARRAY' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Omandijaotus peab olema JSON-loend.';
    END IF;

    SELECT COUNT(*), COUNT(DISTINCT COALESCE(j.omanik_id, 0)), SUM(j.osakaal),
           SUM(j.osakaal IS NULL OR j.osakaal <= 0 OR j.osakaal > 100
               OR j.osakaal <> ROUND(j.osakaal, 2) OR COALESCE(j.omanik_id = 0, 0)
               OR (NEW.liik = 'algseis' AND j.omanik_id IS NOT NULL))
    INTO v_arv, v_unikaalseid, v_summa, v_vigaseid
    FROM JSON_TABLE(NEW.jaotus, '$[*]' COLUMNS (
        omanik_id BIGINT UNSIGNED PATH '$.omanik_id' ERROR ON EMPTY ERROR ON ERROR,
        osakaal DECIMAL(20,6) PATH '$.osakaal' ERROR ON EMPTY ERROR ON ERROR
    )) AS j;

    IF v_arv = 0 OR v_arv <> v_unikaalseid OR v_vigaseid > 0 OR v_summa <> 100
        OR (NEW.liik = 'algseis' AND v_viimane IS NOT NULL)
        OR (NEW.liik <> 'algseis' AND v_viimane IS NULL) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Omandijaotus vajab kordumatuid positiivseid osalusi ja summat 100%.';
    END IF;

    SET NEW.rakendatud_at = GREATEST(UTC_TIMESTAMP(6),
        COALESCE(v_viimane + INTERVAL 1 MICROSECOND, UTC_TIMESTAMP(6)));
END//

CREATE TRIGGER `omandimuutus_bu` BEFORE UPDATE ON `omandimuutus` FOR EACH ROW SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Omandimuutuse ajalookirjet ei saa muuta.'//

CREATE TRIGGER `omandimuutus_bd` BEFORE DELETE ON `omandimuutus` FOR EACH ROW SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Omandimuutuse ajalookirjet ei saa kustutada.'//

CREATE TRIGGER `omandimuutus_ai` AFTER INSERT ON `omandimuutus` FOR EACH ROW BEGIN
    UPDATE omandiosalus
    SET kehtib_kuni = NEW.rakendatud_at, sulgemise_muutus_id = NEW.muutus_id
    WHERE hobune_id = NEW.hobune_id AND kehtib_kuni IS NULL;

    INSERT INTO omandiosalus (hobune_id, omanik_id, osakaal_protsent, kehtib_alates, muutus_id)
    SELECT NEW.hobune_id, j.omanik_id, j.osakaal, NEW.rakendatud_at, NEW.muutus_id
    FROM JSON_TABLE(NEW.jaotus, '$[*]' COLUMNS (
        omanik_id BIGINT UNSIGNED PATH '$.omanik_id',
        osakaal DECIMAL(5,2) PATH '$.osakaal'
    )) AS j;
END//

CREATE TRIGGER `omandiosalus_bi` BEFORE INSERT ON `omandiosalus` FOR EACH ROW BEGIN
    DECLARE v_sobib INT;
    SELECT COUNT(*) INTO v_sobib
    FROM omandimuutus AS m
    JOIN JSON_TABLE(m.jaotus, '$[*]' COLUMNS (
        omanik_id BIGINT UNSIGNED PATH '$.omanik_id',
        osakaal DECIMAL(5,2) PATH '$.osakaal'
    )) AS j ON j.omanik_id <=> NEW.omanik_id
    WHERE m.muutus_id = NEW.muutus_id AND m.hobune_id = NEW.hobune_id
        AND m.rakendatud_at = NEW.kehtib_alates AND j.osakaal = NEW.osakaal_protsent
    FOR SHARE OF m;
    IF v_sobib <> 1 OR NEW.kehtib_kuni IS NOT NULL OR NEW.sulgemise_muutus_id IS NOT NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Lisa osalus omandimuutuse kaudu.';
    END IF;
END//

CREATE TRIGGER `omandiosalus_bu` BEFORE UPDATE ON `omandiosalus` FOR EACH ROW BEGIN
    IF OLD.kehtib_kuni IS NOT NULL OR NEW.kehtib_kuni IS NULL OR NEW.sulgemise_muutus_id IS NULL
        OR NEW.osalus_id <> OLD.osalus_id OR NEW.hobune_id <> OLD.hobune_id
        OR NOT (NEW.omanik_id <=> OLD.omanik_id) OR NEW.osakaal_protsent <> OLD.osakaal_protsent
        OR NEW.kehtib_alates <> OLD.kehtib_alates OR NEW.muutus_id <> OLD.muutus_id THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Osaluse ajalugu saab sulgeda ainult järgmise omandimuutusega.';
    END IF;
    SET NEW.sisestatud_at = OLD.sisestatud_at;
END//

CREATE TRIGGER `omandiosalus_bd` BEFORE DELETE ON `omandiosalus` FOR EACH ROW SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Omandiosaluse ajalookirje peab säilima.'//

CREATE TRIGGER `omanditehing_bi` BEFORE INSERT ON `omanditehing` FOR EACH ROW BEGIN
    CALL lukusta_hobune(NEW.hobune_id);
    IF NEW.joustus_at > UTC_TIMESTAMP(6) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Tehingu jõustumise aeg ei tohi olla tulevikus.';
    END IF;
END//

CREATE TRIGGER `omanditehing_bu` BEFORE UPDATE ON `omanditehing` FOR EACH ROW BEGIN
    IF NEW.tehing_id <> OLD.tehing_id OR NEW.hobune_id <> OLD.hobune_id
        OR NEW.muuja_id <> OLD.muuja_id OR NEW.ostja_id <> OLD.ostja_id
        OR NEW.joustus_at <> OLD.joustus_at OR NEW.liik <> OLD.liik
        OR NOT (NEW.summa <=> OLD.summa) OR NOT (NEW.valuuta <=> OLD.valuuta) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Olemasoleval tehingul saab parandada ainult osakaalu.';
    END IF;
    SET NEW.sisestatud_at = OLD.sisestatud_at;
END//

CREATE TRIGGER `omanditehing_bd` BEFORE DELETE ON `omanditehing` FOR EACH ROW SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Omanditehingut ei saa kustutada. Paranda vajadusel osakaalu.'//

CREATE TRIGGER `omanditehing_ai` AFTER INSERT ON `omanditehing` FOR EACH ROW BEGIN
    CALL nihuta_omand(NEW.tehing_id, NEW.hobune_id, NEW.muuja_id, NEW.ostja_id, NULL, NEW.osakaal_protsent);
END//

CREATE TRIGGER `omanditehing_au` AFTER UPDATE ON `omanditehing` FOR EACH ROW BEGIN
    IF NEW.osakaal_protsent <> OLD.osakaal_protsent THEN
        CALL nihuta_omand(NEW.tehing_id, NEW.hobune_id, NEW.muuja_id, NEW.ostja_id,
                          OLD.osakaal_protsent, NEW.osakaal_protsent);
    END IF;
END//

CREATE TRIGGER `suhtlus_bi` BEFORE INSERT ON `suhtlus` FOR EACH ROW BEGIN
    DECLARE v_kontakt VARCHAR(500) DEFAULT NULL;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_kontakt = NULL;

    IF NEW.kontakt_id IS NOT NULL THEN
        SELECT vaartus INTO v_kontakt FROM kontakt
        WHERE kontakt_id = NEW.kontakt_id AND isik_id = NEW.saaja_id
            AND liik = CASE NEW.kanal WHEN 'post' THEN 'postiaadress' ELSE NEW.kanal END
            AND kehtib_alates <= NEW.toimus_at
            AND (kehtib_kuni IS NULL OR NEW.toimus_at < kehtib_kuni)
        FOR SHARE;
        IF v_kontakt IS NULL THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Kontakt peab vastama saajale, kanalile ja suhtluse ajale.';
        END IF;
        SET NEW.kasutatud_kontakt = v_kontakt;
    END IF;
    IF NULLIF(TRIM(NEW.kasutatud_kontakt), '') IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Salvesta suhtluses kasutatud number või aadress.';
    END IF;
END//

CREATE TRIGGER `suhtlus_bu` BEFORE UPDATE ON `suhtlus` FOR EACH ROW SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Salvestatud suhtluskirjet ei kirjutata üle.'//

CREATE TRIGGER `suhtlus_bd` BEFORE DELETE ON `suhtlus` FOR EACH ROW SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Suhtluskirje peab säilima.'//

CREATE TRIGGER `terviseseisund_bd` BEFORE DELETE ON `terviseseisund` FOR EACH ROW SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Terviseülevaatuse kirje peab säilima.'//

CREATE TRIGGER `toovahetus_bi_roll` BEFORE INSERT ON `toovahetus` FOR EACH ROW BEGIN
    CALL kontrolli_vahetuse_tootajat(NEW.tootaja_id);
END//

CREATE TRIGGER `toovahetus_bu_roll` BEFORE UPDATE ON `toovahetus` FOR EACH ROW BEGIN
    IF NEW.tootaja_id <> OLD.tootaja_id THEN
        CALL kontrolli_vahetuse_tootajat(NEW.tootaja_id);
    END IF;
END//

CREATE TRIGGER `treening_bi_roll` BEFORE INSERT ON `treening` FOR EACH ROW BEGIN
    CALL kontrolli_rolli(NEW.treener_id, 'treener');
END//

CREATE TRIGGER `treening_bu_roll` BEFORE UPDATE ON `treening` FOR EACH ROW BEGIN
    IF NEW.treener_id <> OLD.treener_id THEN
        CALL kontrolli_rolli(NEW.treener_id, 'treener');
    END IF;
END//

CREATE TRIGGER `veterinaartoiming_bd` BEFORE DELETE ON `veterinaartoiming` FOR EACH ROW SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Veterinaartoimingu kirje peab säilima.'//

CREATE TRIGGER `veterinaarvisiit_bi_roll` BEFORE INSERT ON `veterinaarvisiit` FOR EACH ROW BEGIN
    CALL kontrolli_rolli(NEW.veterinaar_id, 'veterinaar');
END//

CREATE TRIGGER `veterinaarvisiit_bu_roll` BEFORE UPDATE ON `veterinaarvisiit` FOR EACH ROW BEGIN
    IF NEW.veterinaar_id <> OLD.veterinaar_id THEN
        CALL kontrolli_rolli(NEW.veterinaar_id, 'veterinaar');
    END IF;
END//

CREATE TRIGGER `veterinaarvisiit_bd` BEFORE DELETE ON `veterinaarvisiit` FOR EACH ROW SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Veterinaarvisiidi kirje peab säilima.'//

DELIMITER ;
