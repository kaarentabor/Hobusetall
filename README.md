# Hobusetall

Kaaren Tabor · TA-25A

Hobusetalli MySQL 8.4 andmebaas jälgib hobuste omandit, talli liikmesust, boksikohti ja terviseülevaatusi. Näidisandmetes on Kaaren Tabor ja Mari Tamm omanikena, kaks näidishobust, kaks boksi, kolm veterinaarvisiiti ning kolm terviseseisundi kirjeldust. Näidisisikukoodid ja kontaktandmed on väljamõeldud.

## Käivitamine

Käivita järgmised failid järjekorras andmebaasis, kus nimi `hobutall_oppe_A` on vaba. Kõik ärisündmuste kellaajad on UTC-s. MySQL Workbenchis käivita iga SQL-fail tervikuna. CSV-etapiks kasuta samas kaustas olevat MySQL-i käsureaklienti, sest failitee on kliendi töökausta suhtes.

| Järjekord | Fail | Otstarve |
| --- | --- | --- |
| 1 | [01_struktuur_25A.sql](01_struktuur_25A.sql) | Algne skeem ja vaated |
| 2 | [import.sql](import.sql) | Algne impordiskeem ja protseduur |
| 3 | [hobusetall.sql](hobusetall.sql) | Muudatused, uued tabelid, vaated, protseduurid ja triggerid |
| 4 | [03_import_csv.sql](03_import_csv.sql) ja [hobune_1.csv](hobune_1.csv) | Hobuste import koos vealogiga |
| 5 | [04_naidisandmed.sql](04_naidisandmed.sql) | Õppetöö näidised ja ajalugu |
| 6 | [05_testid.sql](05_testid.sql) | Positiivsed ja negatiivsed katsed koos oodatud tulemustega |

`03_import_csv.sql` vajab serveris sätet `local_infile=ON` ja kliendis lippu `--local-infile=1`. Vajadusel saab oma MySQL-i serveri administraator käivitada `SET GLOBAL local_infile = ON`.

```bash
mysql -u root -p --default-character-set=utf8mb4 < 01_struktuur_25A.sql
mysql -u root -p --default-character-set=utf8mb4 hobutall_oppe_A < import.sql
mysql -u root -p --default-character-set=utf8mb4 < hobusetall.sql
mysql -u root -p --default-character-set=utf8mb4 --local-infile=1 < 03_import_csv.sql
mysql -u root -p --default-character-set=utf8mb4 < 04_naidisandmed.sql
mysql -u root -p --default-character-set=utf8mb4 < 05_testid.sql
```

[06_loplik_dump.sql](06_loplik_dump.sql) taastab lõpliku skeemi ja näidisandmed. Taasta see MySQL 8.4 serveris, kus `hobutall_oppe_A` on vaba. Täismahus hobuste andmestiku ja impordilogi lisamiseks käivita pärast taastamist `03_import_csv.sql`.

```bash
mysql -u root -p --default-character-set=utf8mb4 < 06_loplik_dump.sql
mysql -u root -p --default-character-set=utf8mb4 < 05_testid.sql
```

## Seosed ja kordsus

Diagrammil näitab arvuvahemik, mitu selle otsa kirjet võib olla seotud vastasotsa ühe kirjega. `PK` tähistab primaarvõtit, `FK` välisvõtit ning `UQ` unikaalsuspiirangut.

| Seos | Kordsus ja kohustuslikkus | Diagramm |
| --- | --- | --- |
| Hobune ja omanik | Isikul võib olla 0 või rohkem osalust. Igal hobusel on vähemalt üks aktiivne osalus ja nende summa on 100%. Teadaolev osalus kuulub ühele isikule. Tuvastamata osa isikuviide on tühi. | [Hobune ja omanik](diagrammid/01_hobune_omanik.svg) |
| Hobune, tall ja boks | Iga boks kuulub ühte talli. Tallil võib olla mitu boksi. Iga aktiivne hobune on ühes boksis ja boksis saab korraga olla kuni üks hobune. Ühel liikmesusel võib olla mitu järjestikust boksikasutuse perioodi. | [Hobune, tall ja boks](diagrammid/02_hobune_tall_boks.svg) |
| Hobune ja veterinaar | Igal visiidil on täpselt üks hobune ja üks määramise ajal veterinaari rolliga isik. Hobusel ja veterinaaril võib olla 0 või rohkem visiiti. Visiidil võib olla mitu toimingut. | [Hobune ja veterinaar](diagrammid/03_hobune_arst.svg) |

## Nõuete täitmine

| Nõue | Lahendus |
| --- | --- |
| Tall, boks ja lahkumine | Tall kannab aadressi. `hobuse_kuuluvus` hoiab liitumise, boksi ja võimaliku lahkumise aja ning põhjuse. Liitumine avab boksikasutuse. Boksi muutmine sulgeb vana ja avab uue kasutuse ühe lausega. Lahkumine sulgeb ka boksi. `hobuse_olek` eristab registris olevat, aktiivset ja lahkunud hobust. |
| Isik ja kontaktid | `isik_ajalugu` säilitab enne muutmist kehtinud isikukoodi, nime, surmaaja ja rollid. Vaates `isiku_versioonid` tähistab `on_praegune` praegust seisu. Kontaktimuutus sulgeb vana perioodi ja lisab uue `kontakt`-kirje. `suhtlus` säilitab kõne või teatise aja, kanali, teema ja kasutatud aadressi või numbri. Ajalookirjeid kaitsevad muutmis- ja kustutamistrigerid. |
| Terviseülevaatused ja rollid | Visiiti määratakse veterinaar, treeningusse treener ja vahetusse aktiivse töötajarolliga töötaja. Töötaja profiil jääb alles ka rolli lõppemisel. Triggerid kontrollivad uut määramist nii lisamisel kui ka vastutaja muutmisel. Varasemad visiidid, terviseülevaatused ja toimingud säilivad. |
| Omandi üleandmine | `omanditehing` vähendab üleandja ja suurendab saaja osa sama protsendipunktide arvu võrra. Uus jaotus peab alati olema 100%. Omaniku surm salvestatakse eraldi. Pärimise korral kantakse pärijale üle dokumenteeritud osa ning lõppenud osalus jääb ajalukku. |
| Tehingu parandus ja muud omanikuvahetused | Algne tehing ja iga osakaalu parandus on nähtavad vaates `omanditehingu_ajalugu`. Parandus 10%-lt 15%-le liigutab veel 5 protsendipunkti. Muul põhjusel saab kogu uue jaotuse koos selgitusega määrata protseduuriga `maara_omand`. Jaotus ja selle rakendamise aeg jäävad tabelisse `omandimuutus`. |
| Ajatemplid | Igal tabelil on vähemalt üks sisestamise, logimise või muutmise ajatempel. Äriline kehtivusaeg on ajatemplist eraldi. Perioodi lõpp on välistav ja `NULL` tähistab avatud perioodi. |
| CSV import | UELN on 15-märgiline, normaliseeritakse suurtähtedeks ja on põhitabelis unikaalne. Import kontrollib kohustuslikke välju, UELN-i, sugu ja kalendrikuupäeva. Vigased read koos algväljade ja veateatega lähevad tabelisse `hobune_import_viga`. Töötlemine jätkub järgmise reaga. |

Kaasasolev CSV sisaldab hobuste tunnuseid. Imporditud hobused on registrikirjed tuvastamata omandiosaga. Aktiivseks saab hobune liikmesuse ja boksi lisamisel. Esmasel täisimpordil läbis kontrolli 26 826 rida ning 1 132 rida logiti. Tulevikukuupäeva kontroll sõltub impordi päevast.

### Päringud ja toimingud

```sql
USE hobutall_oppe_A;

SELECT * FROM praegused_omanikud WHERE omanik_tuvastamata = 0;
SELECT * FROM praegused_boksid;
SELECT * FROM hobuse_olek WHERE olek = 'lahkunud';
SELECT * FROM omanditehingu_ajalugu ORDER BY rakendatud_at;
SELECT * FROM vigane_omandijaotus;
```

Viimane päring peab tagastama 0 rida. `omanditehingu_ajalugu` näitab algset protsenti ja paranduse vahet ning `omandiosalus` näitab iga jaotuse kehtimisaega. `joustus_at` on dokumendil märgitud jõustumisaeg. Osaluste andmebaasiajalugu näitab, millal jaotus või parandus tegelikult rakendati.

Boksi vahetamiseks muuda aktiivse `hobuse_kuuluvus` kirje `boks_id` ja `paigutatud_at`. Lahkumiseks täida sama kirje `lahkus_at` ja `lahkumise_pohjus`. Liikmesuse ja omandimuudatuste tehingud lukustavad hobuse rea, et sama hobuse samaaegsed muudatused ei saaks vastuoluliselt rakenduda. CSV import käivitatakse ühe tehinguna uue partii tunnusega. Sama faili uuesti sisestamisel logitakse olemasolevad UELN-id duplikaatidena.

`DELETE`-triggerid kaitsevad äriajalugu andmete tavakasutuses. Rakenduse kasutajakontole piisab tööks vajalikest andmeõigustest. Tabelite muutmine ja tühjendamine kuulub administraatori ülesannete hulka.

`05_testid.sql` loob oma katseandmed, kontrollib oodatud tulemusi ja lõpetab tehingu tagasipööramisega. Läbimisel kuvatakse viie katserühma tulemused.
