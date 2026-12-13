-- Hobutalli õppeandmebaas. MySQL 8.0.16+ / 8.4, mitte MariaDB.
-- Käivita DBeaveris kogu skriptina (Alt+X). Ei sisalda DROP-käske.
-- Andmebaasi nimi peab olema vaba; korduv käivitamine annab vea.
-- Kõik DATETIME väärtused on kokkuleppeliselt UTC.
-- Kehtivusperioodid on [alates,kuni), NULL = lõpp määramata.
-- Timestampid ei ole täielik muutmislogi. Äriajalugu on perioodtabelites.
CREATE DATABASE hobutall_oppe_A CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE hobutall_oppe_A;
SET time_zone = '+00:00';
CREATE TABLE isik (
  isik_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY, isikukood VARCHAR(30) NOT NULL, koodi_riik CHAR(2) NOT NULL DEFAULT 'EE', eesnimi VARCHAR(100) NOT NULL, perenimi VARCHAR(100) NOT NULL, surnud_at DATETIME(6) NULL, UNIQUE(koodi_riik,isikukood),
  sisestatud_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  muudetud_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6)
) ENGINE=InnoDB COMMENT='Omanikud, töötajad, treenerid ja veterinaarid; sama inimene üks kord';

CREATE TABLE kontakt (
  kontakt_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY, isik_id BIGINT UNSIGNED NOT NULL, liik ENUM('telefon','epost','postiaadress') NOT NULL, vaartus VARCHAR(500) NOT NULL, kehtib_alates DATETIME(6) NOT NULL, kehtib_kuni DATETIME(6) NULL, CHECK(kehtib_kuni IS NULL OR kehtib_kuni>kehtib_alates), FOREIGN KEY (isik_id) REFERENCES isik(isik_id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  sisestatud_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  muudetud_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6)
) ENGINE=InnoDB COMMENT='Kontaktandmete ajalugu; vana väärtust ei kirjutata üle';

CREATE TABLE tootaja (
  tootaja_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY, isik_id BIGINT UNSIGNED NOT NULL UNIQUE, amet VARCHAR(100) NOT NULL, FOREIGN KEY (isik_id) REFERENCES isik(isik_id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  sisestatud_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  muudetud_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6)
) ENGINE=InnoDB COMMENT='Töötaja profiil';

CREATE TABLE kasutaja (
  kasutaja_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY, isik_id BIGINT UNSIGNED NOT NULL UNIQUE, kasutajanimi VARCHAR(100) NOT NULL UNIQUE, parooli_rasi VARCHAR(255) NOT NULL, aktiivne BOOLEAN NOT NULL DEFAULT TRUE, FOREIGN KEY (isik_id) REFERENCES isik(isik_id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  sisestatud_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  muudetud_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6)
) ENGINE=InnoDB COMMENT='Rakenduse konto; paroolist ainult Argon2id või bcrypt räsi';

CREATE TABLE roll (
  roll_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY, nimetus VARCHAR(60) NOT NULL UNIQUE,
  sisestatud_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  muudetud_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6)
) ENGINE=InnoDB COMMENT='Rakenduse roll';

CREATE TABLE kasutaja_roll (
  kasutaja_id BIGINT UNSIGNED NOT NULL, roll_id BIGINT UNSIGNED NOT NULL, PRIMARY KEY(kasutaja_id,roll_id), FOREIGN KEY (kasutaja_id) REFERENCES kasutaja(kasutaja_id) ON DELETE RESTRICT ON UPDATE RESTRICT, FOREIGN KEY (roll_id) REFERENCES roll(roll_id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  sisestatud_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  muudetud_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6)
) ENGINE=InnoDB COMMENT='Kontole määratud rollid';

CREATE TABLE oigus (
  oigus_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY, kood VARCHAR(100) NOT NULL UNIQUE,
  sisestatud_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  muudetud_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6)
) ENGINE=InnoDB COMMENT='Rakenduse toimingu õigus';

CREATE TABLE roll_oigus (
  roll_id BIGINT UNSIGNED NOT NULL, oigus_id BIGINT UNSIGNED NOT NULL, PRIMARY KEY(roll_id,oigus_id), FOREIGN KEY (roll_id) REFERENCES roll(roll_id) ON DELETE RESTRICT ON UPDATE RESTRICT, FOREIGN KEY (oigus_id) REFERENCES oigus(oigus_id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  sisestatud_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  muudetud_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6)
) ENGINE=InnoDB COMMENT='Rollile antud õigused; rakendus peab neid kontrollima';

CREATE TABLE tall (
  tall_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY, nimi VARCHAR(120) NOT NULL, aadress VARCHAR(500) NOT NULL,
  sisestatud_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  muudetud_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6)
) ENGINE=InnoDB COMMENT='Tall on ehitis; aadress asub siin';

CREATE TABLE boks (
  boks_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY, tall_id BIGINT UNSIGNED NOT NULL, number VARCHAR(20) NOT NULL, UNIQUE(tall_id,number), FOREIGN KEY (tall_id) REFERENCES tall(tall_id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  sisestatud_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  muudetud_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6)
) ENGINE=InnoDB COMMENT='Boksi number on unikaalne ühe talli piires';

CREATE TABLE hobune (
  hobune_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY, ueln CHAR(15) NOT NULL UNIQUE, nimi VARCHAR(120) NOT NULL, toug VARCHAR(120), sugu ENUM('mara','takk','ruun') NOT NULL, sunniaeg DATE NOT NULL, surmaaeg DATE NULL, CHECK(surmaaeg IS NULL OR surmaaeg>=sunniaeg),
  sisestatud_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  muudetud_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6)
) ENGINE=InnoDB COMMENT='Hobuse püsivad andmed; vanus arvutatakse sünniajast';

CREATE TABLE omandiosalus (
  osalus_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY, hobune_id BIGINT UNSIGNED NOT NULL, omanik_id BIGINT UNSIGNED NOT NULL, osakaal_protsent DECIMAL(5,2) NOT NULL, kehtib_alates DATETIME(6) NOT NULL, kehtib_kuni DATETIME(6) NULL, CHECK(osakaal_protsent>0 AND osakaal_protsent<=100), CHECK(kehtib_kuni IS NULL OR kehtib_kuni>kehtib_alates), INDEX(hobune_id,kehtib_alates,kehtib_kuni), FOREIGN KEY (hobune_id) REFERENCES hobune(hobune_id) ON DELETE RESTRICT ON UPDATE RESTRICT, FOREIGN KEY (omanik_id) REFERENCES isik(isik_id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  sisestatud_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  muudetud_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6)
) ENGINE=InnoDB COMMENT='Omandi ajalugu; periood [algus,lõpp)';

CREATE TABLE omanditehing (
  tehing_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY, hobune_id BIGINT UNSIGNED NOT NULL, muuja_id BIGINT UNSIGNED NOT NULL, ostja_id BIGINT UNSIGNED NOT NULL, joustus_at DATETIME(6) NOT NULL, osakaal_protsent DECIMAL(5,2) NOT NULL, liik ENUM('ost','kingitus','parimine','muu') NOT NULL, summa DECIMAL(14,2) NULL, valuuta CHAR(3) NULL, CHECK(muuja_id<>ostja_id), CHECK(osakaal_protsent>0 AND osakaal_protsent<=100), CHECK(summa IS NULL OR summa>=0), CHECK((summa IS NULL AND valuuta IS NULL) OR (summa IS NOT NULL AND valuuta IS NOT NULL)), FOREIGN KEY (hobune_id) REFERENCES hobune(hobune_id) ON DELETE RESTRICT ON UPDATE RESTRICT, FOREIGN KEY (muuja_id) REFERENCES isik(isik_id) ON DELETE RESTRICT ON UPDATE RESTRICT, FOREIGN KEY (ostja_id) REFERENCES isik(isik_id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  sisestatud_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  muudetud_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6)
) ENGINE=InnoDB COMMENT='Üks üleandja ja saaja; pärimisel ei pea olema hinda';

CREATE TABLE hobuse_hindamine (
  hindamine_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY, hobune_id BIGINT UNSIGNED NOT NULL, hinnatud_at DATETIME(6) NOT NULL, vaartus DECIMAL(14,2) NOT NULL, valuuta CHAR(3) NOT NULL DEFAULT 'EUR', selgitus TEXT, CHECK(vaartus>=0), FOREIGN KEY (hobune_id) REFERENCES hobune(hobune_id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  sisestatud_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  muudetud_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6)
) ENGINE=InnoDB COMMENT='Kogu hobuse hinnangulise väärtuse ajalugu; erineb tehinguhinnast';

CREATE TABLE boksikasutus (
  kasutus_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY, hobune_id BIGINT UNSIGNED NOT NULL, boks_id BIGINT UNSIGNED NOT NULL, kehtib_alates DATETIME(6) NOT NULL, kehtib_kuni DATETIME(6) NULL, lopu_pohjus ENUM('kolimine','lahkumine','surm','muu') NULL, CHECK(kehtib_kuni IS NULL OR kehtib_kuni>kehtib_alates), INDEX(hobune_id,kehtib_alates,kehtib_kuni), INDEX(boks_id,kehtib_alates,kehtib_kuni), FOREIGN KEY (hobune_id) REFERENCES hobune(hobune_id) ON DELETE RESTRICT ON UPDATE RESTRICT, FOREIGN KEY (boks_id) REFERENCES boks(boks_id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  sisestatud_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  muudetud_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6)
) ENGINE=InnoDB COMMENT='Boksi kasutamise ajalugu; lahkunud hobust ei kustutata';

CREATE TABLE terviseseisund (
  seisund_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY, hobune_id BIGINT UNSIGNED NOT NULL, hinnatud_at DATETIME(6) NOT NULL, kirjeldus TEXT NOT NULL, hindaja_id BIGINT UNSIGNED NULL, FOREIGN KEY (hobune_id) REFERENCES hobune(hobune_id) ON DELETE RESTRICT ON UPDATE RESTRICT, FOREIGN KEY (hindaja_id) REFERENCES isik(isik_id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  sisestatud_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  muudetud_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6)
) ENGINE=InnoDB COMMENT='Tervise hinnangud ajas; viimane hinnang ei ole automaatne diagnoos';

CREATE TABLE veterinaarvisiit (
  visiit_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY, hobune_id BIGINT UNSIGNED NOT NULL, veterinaar_id BIGINT UNSIGNED NOT NULL, toimus_at DATETIME(6) NOT NULL, pohjus TEXT, FOREIGN KEY (hobune_id) REFERENCES hobune(hobune_id) ON DELETE RESTRICT ON UPDATE RESTRICT, FOREIGN KEY (veterinaar_id) REFERENCES isik(isik_id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  sisestatud_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  muudetud_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6)
) ENGINE=InnoDB COMMENT='Ühe hobuse visiit; veterinaar ei pea olema talli töötaja';

CREATE TABLE veterinaartoiming (
  toiming_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY, visiit_id BIGINT UNSIGNED NOT NULL, liik ENUM('vaktsineerimine','uuring','ravi','muu') NOT NULL, kirjeldus TEXT NOT NULL, FOREIGN KEY (visiit_id) REFERENCES veterinaarvisiit(visiit_id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  sisestatud_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  muudetud_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6)
) ENGINE=InnoDB COMMENT='Ühel visiidil mitu toimingut';

CREATE TABLE ravikuur (
  ravikuur_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY, toiming_id BIGINT UNSIGNED NOT NULL, algus DATE NOT NULL, lopp DATE NULL, ravim VARCHAR(200) NOT NULL, annustamisjuhis TEXT NOT NULL, CHECK(lopp IS NULL OR lopp>=algus), FOREIGN KEY (toiming_id) REFERENCES veterinaartoiming(toiming_id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  sisestatud_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  muudetud_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6)
) ENGINE=InnoDB COMMENT='Ravikuuri juhis; tegelikke manustamisi siin ei registreerita';

CREATE TABLE treening (
  treening_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY, hobune_id BIGINT UNSIGNED NOT NULL, treener_id BIGINT UNSIGNED NOT NULL, planeeritud_algus DATETIME(6) NOT NULL, planeeritud_lopp DATETIME(6) NOT NULL, staatus ENUM('kavandatud','toimunud','tuhistatud') NOT NULL DEFAULT 'kavandatud', tegelik_algus DATETIME(6) NULL, tegelik_lopp DATETIME(6) NULL, tuhistatud_at DATETIME(6) NULL, tuhistamise_pohjus TEXT, markused TEXT, CHECK(planeeritud_lopp>planeeritud_algus), CHECK(tegelik_lopp IS NULL OR (tegelik_algus IS NOT NULL AND tegelik_lopp>tegelik_algus)), CHECK(staatus<>'tuhistatud' OR (tuhistatud_at IS NOT NULL AND tuhistamise_pohjus IS NOT NULL)), FOREIGN KEY (hobune_id) REFERENCES hobune(hobune_id) ON DELETE RESTRICT ON UPDATE RESTRICT, FOREIGN KEY (treener_id) REFERENCES isik(isik_id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  sisestatud_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  muudetud_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6)
) ENGINE=InnoDB COMMENT='Üks hobune ja treener treeningul; tühistamisel kirje säilib';

CREATE TABLE toovahetus (
  vahetus_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY, tootaja_id BIGINT UNSIGNED NOT NULL, tall_id BIGINT UNSIGNED NOT NULL, algus DATETIME(6) NOT NULL, lopp DATETIME(6) NOT NULL, staatus ENUM('kavandatud','toimunud','tuhistatud') NOT NULL DEFAULT 'kavandatud', CHECK(lopp>algus), FOREIGN KEY (tootaja_id) REFERENCES tootaja(tootaja_id) ON DELETE RESTRICT ON UPDATE RESTRICT, FOREIGN KEY (tall_id) REFERENCES tall(tall_id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  sisestatud_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  muudetud_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6)
) ENGINE=InnoDB COMMENT='Üks töötaja ühes vahetuses; sama vahetuse aeg võib korduda eri töötajatel';

CREATE TABLE inventar (
  inventar_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY, tall_id BIGINT UNSIGNED NOT NULL, inventarinumber VARCHAR(60) NOT NULL UNIQUE, nimetus VARCHAR(200) NOT NULL, soetatud DATE NULL, soetusmaksumus DECIMAL(14,2) NULL, hinnanguline_vaartus DECIMAL(14,2) NOT NULL, vaartuse_kuupaev DATE NOT NULL, valuuta CHAR(3) NOT NULL DEFAULT 'EUR', mahakantud DATE NULL, CHECK(soetusmaksumus IS NULL OR soetusmaksumus>=0), CHECK(hinnanguline_vaartus>=0), FOREIGN KEY (tall_id) REFERENCES tall(tall_id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  sisestatud_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  muudetud_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6)
) ENGINE=InnoDB COMMENT='Iga ese eraldi; siin säilitatakse viimane hinnanguline väärtus';

CREATE TABLE suhtlus (
  suhtlus_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY, saaja_id BIGINT UNSIGNED NOT NULL, saatja_id BIGINT UNSIGNED NOT NULL, kanal ENUM('telefon','epost','post','muu') NOT NULL, kasutatud_kontakt VARCHAR(500) NOT NULL, toimus_at DATETIME(6) NOT NULL, teema VARCHAR(200) NOT NULL, sisu TEXT, tulemus VARCHAR(200), FOREIGN KEY (saaja_id) REFERENCES isik(isik_id) ON DELETE RESTRICT ON UPDATE RESTRICT, FOREIGN KEY (saatja_id) REFERENCES isik(isik_id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  sisestatud_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  muudetud_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6)
) ENGINE=InnoDB COMMENT='Kontaktväärtuse koopia hoiab alles tegeliku sihtnumbri või aadressi';

CREATE VIEW praegused_omanikud AS
SELECT h.hobune_id,h.nimi AS hobune,i.isik_id,i.eesnimi,i.perenimi,o.osakaal_protsent
FROM omandiosalus o JOIN hobune h ON h.hobune_id=o.hobune_id
JOIN isik i ON i.isik_id=o.omanik_id
WHERE o.kehtib_alates<=UTC_TIMESTAMP(6) AND (o.kehtib_kuni IS NULL OR o.kehtib_kuni>UTC_TIMESTAMP(6));
CREATE VIEW praegused_boksid AS
SELECT h.hobune_id,h.nimi,b.boks_id,b.number,t.nimi AS tall,t.aadress
FROM boksikasutus k JOIN hobune h ON h.hobune_id=k.hobune_id
JOIN boks b ON b.boks_id=k.boks_id JOIN tall t ON t.tall_id=b.tall_id
WHERE k.kehtib_alates<=UTC_TIMESTAMP(6) AND (k.kehtib_kuni IS NULL OR k.kehtib_kuni>UTC_TIMESTAMP(6));
