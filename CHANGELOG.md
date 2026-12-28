# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

-

### Changed

-

### Deprecated

-

### Removed

-

### Fixed

- Digitálne JKS 245: opravené tóny melódie v 2. takte (A namiesto H) a v 3. takte (H namiesto A)
- Digitálne JKS 352: opravené tóny melódie v 8. takte (G namiesto A) a v 17. takte (Es namiesto E, bez odrážky)
- Repozitáre bez internetu zobrazujú posledný známy počet položiek namiesto 0
- Dialóg na zadanie názvu sa dá zavrieť aj vtedy, keď klávesnica zakryje položku, z ktorej bol otvorený
- Pridanie nôt do playlistu, ktorý už neexistuje, skončí chybou bez zápisu do databázy
- Export playlistu do PDF nečaká 2 minúty na digitálne noty, keď systém pri nedostatku pamäte ukončí ich vykresľovanie
- Prihlásenie pri prerušenom spojení ohlási chybu pripojenia namiesto neznámej chyby

### Security

-

## [1.4.1] - 2026-11-23

### Added

- Nový repozitár „Nová tvorba“ – 297 nôt novej tvorby k Liturgickému spevníku zo stránky spevnik.sk

### Changed

- Aktualizované knižnice (Firebase, výber súborov, zdieľanie, PDF prehliadač, cache nôt, Sentry)
- Flutter 3.47, na iOS Firebase 13 cez Swift Package Manager (bez CocoaPods), Android Gradle Plugin 9.1
- Nová verzia knižnice OSMD 2.3.1 – rýchlejšia transpozícia a prekresľovanie digitálnych nôt, vzhľad zostáva rovnaký

### Deprecated

-

### Removed

-

### Fixed

- „Zdieľať aplikáciu“ na iPade už nepadá
- Zoznam stiahnutých nôt sa pri náhlom ukončení aplikácie už nepoškodí
- Výber príliš veľkého súboru pri nahrávaní nôt už nezhodí aplikáciu – veľkosť sa overí pred načítaním súboru
- Prihlásenie cez Google bez internetu zobrazí hlášku o chýbajúcom pripojení namiesto všeobecnej chyby
- Prihlásenie sa dokončí aj vtedy, keď je databáza hneď po prihlásení nedostupná
- Opustenie PDF nôt počas načítavania strany už nehlási chybu „Document already closed“
- Nedostupný súbor s notami (bez internetu, zablokovaná sieť, vymazaný súbor) sa už nehlási ako chyba aplikácie
- Pri výbere viacerých piesní v repozitári sa do playlistu pridajú aj piesne označené pri predchádzajúcom vyhľadávaní
- Digitálne JKS 238: opravený text 1. slohy („odprosuje za svoj blud“) a skrátené označenia častí (Glór., Eva., Kré.)

### Security

-

## [1.4.0] - 2026-10-29

### Added

- Po aktualizácii aplikácie sa raz zobrazí lišta „Čo je nové vo verzii …“ s odkazom na stránku Novinky
- Obrazovka „O aplikácii“ má samostatné odkazy na návod, časté otázky, novinky a zdroje nôt, tlačidlá „Ohodnotiť aplikáciu“ a „Zdieľať aplikáciu“ a klikateľný kontaktný e-mail
- Vyhľadávanie zoznamov skladieb podľa názvu a zoradenie podľa názvu, od najnovších alebo naposledy upravených
- Pri každom zozname skladieb sa zobrazuje, kedy bol naposledy upravený (dnes, včera, deň v týždni, inak dátum); pri zoradení od najnovších dátum vytvorenia
- Jeden účet môže mať najviac 75 zoznamov skladieb; existujúce zoznamy nad limitom zostávajú
- Duplikovanie zoznamu skladieb – dlhým podržaním zoznamu a voľbou „Duplikovať zoznam skladieb“ vznikne kópia so všetkými notami
- Digitálne JKS majú všetky slohy pod notami (vyše 1 100 slôh presunutých z textu pod piesňou) a pribudlo pretáčanie strán podobne ako pri viac-stranových PDF
- Ťuknutie na digitálne noty skryje tlačidlo ovládania, počítadlo strán a názov piesne, ďalšie ťuknutie ich zobrazí
- Samostatné digitálne noty pre JKS 44, 53, 178, 408b, 408c, 409b a 409c (doteraz súčasť inej piesne)

### Changed

- Aplikácia je asi o 6 MB menšia – odstránené nepoužívané knižnice a súbory
- Zoznam skladieb sa už nemaže potiahnutím doľava; premenovanie, duplikovanie aj vymazanie sú v ponuke po dlhom podržaní zoznamu
- Nastavenie „Nechať obrazovku zapnutú“ je predvolene zapnuté
- Nová verzia knižnice OSMD 2.2.1 na vykresľovanie digitálnych nôt
- V digitálnych JKS o 95 % menej prekrývajúceho sa textu; dve tretiny piesní sú bez prekryvov (predtým 3,5 %)
- Menšie okraje strany a menšie medzery pri dlhých slabikách – noty na telefóne asi o 5 % väčšie
- Čísla slôh („1.“, „1.-4.“) sú vľavo pred prvou slabikou každého riadku ako v tlačenom spevníku; názvy častí („Kyrie:“, „Glória:“) kurzívou pred číslom
- Tlačidlá „Rozšíriť/Zúžiť medzery v texte“ v digitálnych notách lepšie odstraňujú prekryvy textu na menších displejoch
- Digitálne noty už nezobrazujú údaj o tempe (napr. „♩. = 20“)
- Digitálne Ordinárium sv. omše: zachované repetície a volty a riadky zalomené ako v pôvodnom zápise
- Noty digitálnych JKS a Ordinária, ktoré už sú v zozname skladieb, zostávajú v pôvodnej podobe; novú verziu prinesie ich opätovné pridanie z repozitára
- Nižšia spotreba dát a batérie
- Počet nôt v repozitári sa načítava len raz namiesto pri každom prekreslení zoznamu repozitárov
- Zoznam skladieb sa už neprekresľuje dvakrát pri každej zmene (napr. pri presune nôt)
- Zlepšenie logovania
- Obrazovka pridania notového záznamu (pridanie, premenovanie) využíva pre náhľad nôt celú voľnú plochu namiesto tretiny obrazovky
- Počítadlo strán sa pri jednostranových notách nezobrazuje
- Názov nôt v spodnej časti obrazovky zaberá len toľko miesta, koľko potrebuje

### Deprecated

-

### Removed

-

### Fixed

- Nahrávanie nôt bez internetu už nezostane visieť 10 minút na „Načítanie…“ – bez pripojenia sa hneď zobrazí hláška
- Prihlásenie, registrácia či zmazanie účtu bez internetu zobrazí hlášku o chýbajúcom pripojení namiesto neznámej chyby
- Pridanie noty do zoznamu skladieb bez internetu už nezostane visieť na „Načítanie…“ – stiahnuté noty sa pridajú hneď, pri nestiahnutej sa zobrazí hláška
- Zmeny v zoznamoch skladieb urobené bez internetu sa zobrazia okamžite a odošlú sa po pripojení
- Neúspešný export zoznamu do PDF bez internetu vysvetlí, že sa dajú exportovať len už stiahnuté noty
- Nestiahnutá nota otvorená bez internetu zobrazí hlášku namiesto samotnej ikony chyby
- Zobrazenie prihlasovacej obrazovky pri zmene účtu (napr. po zmene hesla alebo zmazaní účtu na inom zariadení)
- Neúspešná zmena zoznamu skladieb (vytvorenie, premenovanie, vymazanie, pridanie, odstránenie či presun nôt) zobrazí chybovú hlášku namiesto tichého zlyhania
- Zrušenie prihlásenia cez Google alebo Apple už nezobrazuje chybu; skutočná chyba prihlásenia zobrazí svoj konkrétny popis
- Opravené odstránenie účtu – dáta sa vymažú úplne, a ak sa to nepodarí, účet zostane zachovaný a zobrazí sa chyba
- Opravená chyba pri odchode z PDF noty počas vykresľovania strany (Android)
- Menej falošných chýb hlásených na pozadí (výpadok siete, iOS, vymazaný zoznam skladieb)
- Skladateľ a autor textu digitálnych nôt sa už nezobrazujú mimo obrazovky
- Transpozícia digitálnych nôt nanovo prispôsobí zväčšenie oboma smermi – po transpozícii nahor a späť už noty neostávajú menšie
- Pri nahrávaní vlastného MusicXML súboru sa pred uložením zobrazí náhľad nôt namiesto chybného hlásenia „Súbor je poškodený“
- Na iOS sa dajú MusicXML súbory vybrať pri nahrávaní vlastných nôt (predtým boli v okne výberu súboru neaktívne)

### Security

-

## [1.3.2] - 2026-09-06

### Added

- Export playlistu do PDF teraz zahŕňa aj digitálne noty vo formáte MusicXML (vrátane uloženej transpozície)
- Možnosť premenovať notové záznamy vo vlastnom repozitári
- V nastaveniach sa zobrazuje e-mail prihláseného používateľa („Prihlásený ako“)
- Nová používateľská príručka na [xvlcekp.github.io/organista](https://xvlcekp.github.io/organista/)

## [1.3.1] - 2026-08-09

### Added

- Nová hlavná obrazovka so spodným navigačným panelom (playlisty / repozitáre)
- Zjednotená obrazovka repozitárov – prehliadanie aj správa vlastných nôt na jednom mieste
- Tlačidlo na pridávanie sa automaticky skrýva pri posúvaní zoznamu

### Changed

- Rýchlejšie zobrazovanie digitálnych nôt MusicXML a presnejšie prispôsobenie veľkosti obrazovke
- Zjednotené názvoslovie v slovenčine – „notový záznam“ namiesto „obrázok“

### Fixed

- Opravená chyba pri inicializácii Firebase, ktorá mohla spôsobiť pád aplikácie pri štarte
- Opravené uvoľňovanie pamäte po zatvorení PDF nôt
- Opravené delenie textu do riadkov pri spracovaní nôt z JKS

### Security

- Aktualizované knižnice, Gradle a Kotlin

## [1.3.0] - 2026-05-02

### Added

- Podpora digitálnych nôt vo formáte MusicXML
- Ovládanie transponovania nôt (nahor/nadol/reset)
- Ovládanie veľkosti nôt

## [1.2.1] - 2026-02-22

### Fixed

- Opravené prihlasovanie cez Google na Android

### Security

- Aktualizované knižnice

## [1.2.0] - 2026-02-04

### Added

- Zobrazenie nôt na celý displej bez navigáčného panela (Android)
- Pridaná podpora pre posúvanie nôt cez šípky na klávesnici / pedál

### Fixed

- Opravené mazanie offline nôt po týždni -> 365 dní
- Zobrazovanie názvvu piesne aj pri obrázkoch (v režime celej obrazovky)
- Opravené premenovanie piesne v offline režime
- Opravené chyby na pozadí

### Security

- Aktualizované knižnice na Firebase Functions, balíky knižníc

## [1.1.1] - 2026-01-04

### Added

- Pridané unit testy, widget testy, značné zlepšenie pokrytia
- Zlepšenie logovania
- Pridané Shorebird na zrýchlenie vývoja
- Pridané tlačidlo späť pri zobrazení nôt na celú obrazovku
- Jasnejšie inštrukcie pri prázdnom playliste / žiadnych playlistoch

### Fixed

- Opravený chýbajúce ID piesne v Firebase
- Opravená chyba s alokáciou pamäti pri zobrazovaní PDF
- Zobrazenie chyby pri prihlasovaní s prázdným menom/heslom
- Opravená chyba s PERMISSION_DENIED
- Oprava chýb vlastých repozitárov, keď je aplikácia offline
- Opravená chyba s odstránením užívateľa po kratšej a dlhšej dobe od prihlásenia
- Refaktoring

### Security

- Aktualizované knižnice na Firebase Functions, balíky knižníc

## [1.1.0] - 2025-12-22

### Added

- Pridaná obrazovka na mazanie nôt z úložiska
- Pridaná možnosť exportu playlistu do PDF
- Nahradené Crashlytics za Sentry na monitorovanie chýb
- Interné zmeny organizácie projektu
- Používanie CodeMagic na deploy

### Fixed

- Zlepšená obrazovka s nastaveniami
- Opravené mazanie nôt, keď aplikácia nebola dlhšie pripojená k internetu
- Počas nahrávania vlastného súboru bolo možno zrušiť proces tlačidlom späť, opravené
- Aktualizované knižnice na Firebase Functions, balíky knižníc

## [1.0.7] - 2025-11-28

### Added

- Pridaná podpora pre iOS
- Pridaná možnosť prihlásenia cez Apple ID

### Fixed

- Zrýchlenie aplikácie
- Zmeny na pozadí, upratovanie kódu

### Security

- Aktualizované knižnice na Firebase Functions

## [1.0.6] - 2025-10-04

### Added

- Pridávanie viacerých skladieb z repozitára naraz do playlistu
- Možnosť pridať vlastných repozitárov ako zložiek
- Zlepšenie chybových hlášok

### Fixed

- Opravená JKS 372 -> 371
- Opravené náhľady piesní pri pridávaní nových

### Security

- Aktualizované knižnice na Firebase Functions

## [1.0.5] - 2025-07-29

### Added

- Pridané noty s Mariánskou kyticou a ďalšie svadobné
- Automatizácia procesu vydávania aplikácie

### Fixed

- Oprava chyby - po odstránení konta sa prejde na prihlasovaciu stránku
- Pri viacerých skladbách sa nedala otvoriť posledná položka v zozname kvôli blokujúcemu elementu
- Systémový panel vo farbe témy a nie stále biely

### Security

- Aktualizované knižnice
- Aktualizácia Flutteru na novšiu verziu

## [1.0.4] - 2025-06-28

### Added

- Možnosť prihlásenia sa do aplikácie cez Google účet (Gmail)
- Výrazné zrýchlenie prepínania strán
- Pridané nastavenie, aby sa nezhasínala obrazovka
- Neviditeľné zlepšenia v kóde, aktualizácie balíkov a iné
- Pridaná CI/CD pipeline na automatické testy
- Pridaná podpora pre JPEG obrázky

### Fixed

- Preklad chybových hlášok pri prihlasovaní
- Pridané unit testy
- Opravené preklady
- Optimalizácia a zrýchlenie aplikácie

### Security

- Vylepšená bezpečnosť prístupu k repozitárom
- Iné bezpečnostné zlepšenia

## [1.0.3] - 2025-05-11

### Added

- Zlepšenie práce s aplikáciou v offline režime
- Zjednodušené prepínanie strán vrámci jednej skladby - kliknutím
- Neviditeľné zlepšenia v kóde, aktualizácie balíkov a iné

## [1.0.2] - 2025-04-24

### Added

- Pridaný textový vstup na zopakovanie hesla pri registrácii
- Optimalizovaná ikona
- Drobné úpravy

## [1.0.1] - 2025-04-22 [https://github.com/xvlcekp/organista/tree/release/1.0.1](https://github.com/xvlcekp/organista/tree/release/1.0.1)

### Added

- Slovak language as default language
- added FAQ to about
- added organ icon

## [1.0.0] - 2025-04-21

### Added

- Initial release
- Basic functionality

[1.0.0]: [https://github.com/username/repository/releases/tag/v1.0.0 ](https://github.com/xvlcekp/organista/tree/release/1.0.0)
