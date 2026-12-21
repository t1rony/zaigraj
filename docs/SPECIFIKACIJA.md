# Zaigraj: funkcionalna specifikacija

| | |
|---|---|
| **Člani** | Aleksander Seliškar |
| **Repozitorij** | https://github.com/t1rony/zaigraj |
| **Platforma in orodja** | Android in iOS, Flutter, Firebase |
| **Različica dokumenta** | 0.9.6, 2026-12-21 |

---

## 1. Uvod

### 1.1 Namen

Zaigraj igralcem omogoča, da brez telefonskega klica preverijo proste termine in rezervirajo igrišče. Upravitelj spremlja zasedenost vseh terenov v dnevnem urniku.

### 1.2 Uporabniki

| Vloga | Opis |
|---|---|
| Igralec | rezervira teren in upravlja svoje rezervacije. |
| Upravitelj | spremlja urnik in imena igralcev. |
| Operater | zunaj aplikacije pripravi račun upravitelja, terene, urnike, zapore in cene. |

### 1.3 Obseg

**Aplikacija omogoča:**
- Različica za Android in iOS podpira en center. 
- Igralec se registrira, prijavi, izbere šport in dan ter rezervira prost termin. 
- Svoje rezervacije lahko pregleda in odpove najpozneje dve uri pred začetkom. Upravitelj po prijavi vidi sprotne spremembe urnika (US-01–US-07).

**Izven obsega** 
- spletna različica, prava plačila in vračila
- registracija upraviteljev, dodajanje centrov, več upraviteljev na center ter potrjevanje rezervacij in odpovedi brez povezave.

### 1.4 Slovar pojmov

| Pojem | Pomen |
|---|---|
| Teren | Igrišče za določen šport z urnikom in cenikom. |
| Termin | Ena ura na izbranem terenu in datumu. |
| Prost termin | Prihodnji termin znotraj urnika brez zapore ali rezervacije. |
| Zapora | Enkratna ali ponavljajoča se omejitev uporabe terena. |
| Zasedenost | Zapis, ki povezuje termin z aktivno rezervacijo brez imena igralca. |

## 2. Funkcionalne zahteve

Zgodbe Must so obvezne. Should in Could opisujejo možne razširitve po padajoči prioriteti. Izključitve (Won't) so navedene v § 1.3.

### US-01: Registracija igralca

**Kot** igralec **želim** ustvariti račun z e-pošto in geslom, **da** lahko rezerviram termine pod svojim imenom.

**Prioriteta:** Must

```gherkin
Scenario: Uspešna registracija
  Given uporabnik je na zaslonu »Registracija« in nima računa
  When vnese ime »Ana«, priimek »Novak«, e-pošto »ana@example.com« in geslo z vsaj 8 znaki ter pritisne »Ustvari račun«
  Then se odpre zaslon »Moje rezervacije« in v glavi je dostopen profil uporabnika

Scenario: E-pošta je že uporabljena
  Given račun z e-pošto »ana@example.com« že obstaja
  When uporabnik vnese isto e-pošto in pritisne »Ustvari račun«
  Then se pod poljem izpiše »Račun s tem e-naslovom že obstaja« in nov račun se ne ustvari

Scenario: Prekratko geslo
  Given uporabnik je na zaslonu »Registracija«
  When vnese geslo »abc123« in pritisne »Ustvari račun«
  Then se pod poljem izpiše »Geslo mora imeti vsaj 8 znakov«
```

### US-02: Prijava v aplikacijo

**Kot** igralec ali upravljalec igrišč **želim** se prijaviti s svojim računom, **da** vidim svoje rezervacije oziroma urnik svojega centra.

**Prioriteta:** Must

```gherkin
Scenario: Prijava igralca
  Given igralec ima račun »ana@example.com«
  When na zaslonu »Prijava« vnese pravilno e-pošto in geslo ter pritisne »Prijava«
  Then se odpre zaslon »Moje rezervacije«

Scenario: Prijava upravljalca
  Given upravljalec ima račun z vlogo upravitelj
  When se prijavi s pravilno e-pošto in geslom
  Then se odpre zaslon »Dnevni urnik« njegovega centra

Scenario: Napačno geslo
  Given igralec ima račun »ana@example.com«
  When vnese napačno geslo in pritisne »Prijava«
  Then se izpiše »Napačen e-poštni naslov ali geslo« in uporabnik ostane na zaslonu »Prijava«

Scenario: Ni povezave
  Given naprava nima internetne povezave
  When uporabnik pritisne »Prijava«
  Then se izpiše »Napaka omrežne povezave«
```

### US-03: Pregled prostih terminov

**Kot** igralec **želim** videti proste termine centra za izbrani dan in šport, **da** izberem uro, ki mi ustreza, brez klicanja centra.

**Prioriteta:** Must

```gherkin
Scenario: Prikaz prostih terminov
  Given center ima teren za tenis, ki je odprt od 16:00 do 22:00, in termin 18:00 je že rezerviran
  When igralec na zaslonu »Termini« izbere šport »tenis« in jutrišnji dan
  Then vidi 5 prostih terminov, termin 18:00 pa je označen kot »Rezerviran« in ga ni mogoče izbrati

Scenario: Vsi termini so zasedeni
  Given so vsi termini za izbrani dan rezervirani
  When igralec izbere ta dan
  Then se izpiše »Za ta dan ni prostih terminov«

Scenario: Pretekli termini
  Given je ura 17:30
  When igralec izbere današnji dan
  Then termine pred 18:00 ni mogoče izbrati
```

```gherkin
Scenario: Zapora terena
  Given je teren odprt od 8:00 do 22:00 in ima zaporo od 12:00 do 13:00
  When igralec izbere dan, za katerega velja zapora
  Then termina ob 12:00 ni mogoče rezervirati

Scenario: Vikend urnik
  Given je teren med tednom odprt od 8:00 do 22:00 in ob vikendih od 10:00 do 20:00
  When igralec izbere soboto
  Then so prikazani samo termini od 10:00 do 19:00
```

### US-04: Rezervacija termina

**Kot** igralec **želim** rezervirati prost termin, **da** imam zagotovljeno igrišče ob želeni uri.

**Prioriteta:** Must

```gherkin
Scenario: Uspešna rezervacija
  Given termin »Teren 1, jutri 18:00–19:00« je prost
  When igralec izbere termin in na zaslonu »Povzetek rezervacije« pritisne »Rezerviraj«
  Then se izpiše »Termin je rezerviran.« in termin se pojavi na zaslonu »Moje rezervacije«

Scenario: Termin je medtem rezerviral nekdo drug
  Given igralca A in B imata odprt isti prosti termin
  When igralec A rezervira termin in nato igralec B pritisne »Rezerviraj«
  Then se igralcu B izpiše »Izbrani termin ni več na voljo.« in njegova rezervacija se ne ustvari

Scenario: Prekrivanje igralčevih rezervacij
  Given ima igralec aktivno rezervacijo na enem terenu
  And je izbral prost termin na drugem terenu na isti dan ob isti uri
  When pritisne »Rezerviraj«
  Then se izpiše »V tem času že imate rezervacijo.«
  And nova rezervacija se ne ustvari

Scenario: Ponovna rezervacija po odpovedi
  Given je igralec odpovedal rezervacijo
  And je izbral prost termin na isti dan ob isti uri
  When pritisne »Rezerviraj«
  Then se nova rezervacija uspešno ustvari

Scenario: Ni povezave
  Given naprava nima internetne povezave
  When igralec pritisne »Rezerviraj«
  Then se izpiše »Ni povezave. Rezervacija ni bila oddana.«
```

### US-05: Pregled mojih rezervacij

**Kot** igralec **želim** pregledati svoje rezervacije, **da** vem, kdaj in na katerem igrišču igram.

**Prioriteta:** Must

```gherkin
Scenario: Seznam prihajajočih rezervacij
  Given ima igralec rezervaciji za jutri ob 18:00 in pojutrišnjem ob 20:00
  When odpre zaslon »Moje rezervacije«
  Then vidi obe rezervaciji, urejeni po datumu, z imenom terena, datumom in uro

Scenario: Igralec nima rezervacij
  Given igralec nima prihajajočih rezervacij
  When odpre zaslon »Moje rezervacije«
  Then se izpiše »Ni prihajajočih rezervacij« in na voljo je plavajoči gumb »Rezerviraj«
```

### US-06: Odpoved rezervacije

**Kot** igralec **želim** odpovedati rezervirani termin, **da** ga sprostim za druge igralce, ko ne morem priti.

**Prioriteta:** Must

```gherkin
Scenario: Pravočasna odpoved
  Given ima igralec rezervacijo jutri ob 18:00
  When na zaslonu »Moje rezervacije« pritisne »Odpovej« in potrdi »Da, odpovej«
  Then se rezervacija premakne v zavihek »Zgodovina« in termin je na zaslonu »Termini« spet prost

Scenario: Prepozna odpoved
  Given se rezervacija začne čez manj kot 2 uri
  When igralec odpre to rezervacijo
  Then gumb »Odpovej« ni na voljo in piše »Odpoved je mogoča najpozneje 2 uri pred terminom«
```

### US-07: Dnevni urnik zasedenosti

**Kot** upravljalec igrišč **želim** videti, kateri termini so v izbranem dnevu zasedeni in kdo jih je rezerviral, **da** vem, koga pričakujem.

**Prioriteta:** Must

```gherkin
Scenario: Prikaz urnika
  Given je igralka Ana rezervirala Teren 1 danes ob 18:00
  When upravljalec odpre zaslon »Dnevni urnik« za današnji dan
  Then vidi mrežo terminov po terenih, v kateri je termin Teren 1 ob 18:00 označen z imenom »Ana Novak«

Scenario: Nova rezervacija med pregledom
  Given ima upravljalec odprt »Dnevni urnik«
  When igralec rezervira prost termin za ta dan
  Then se termin v urniku označi kot zaseden brez ročnega osveževanja

Scenario: Ni rezervacij
  Given za izbrani dan ni rezervacij
  When upravljalec odpre ta dan
  Then so vsi termini označeni kot prosti
```

### US-08: Prikaz QR kode rezervacije

**Kot** igralec **želim** ob prihodu pokazati QR kodo rezervacije, **da** upravljalec hitro potrdi, da imam rezerviran termin.

**Prioriteta:** Should

```gherkin
Scenario: Prikaz QR kode
  Given ima igralec rezervacijo danes ob 18:00
  When jo odpre na zaslonu »Moje rezervacije«
  Then se prikaže QR koda rezervacije, pod njo pa teren, datum in ura

Scenario: Odpovedana rezervacija
  Given je igralec rezervacijo odpovedal
  When jo išče na zaslonu »Moje rezervacije«
  Then je rezervacija v zgodovini, njena QR koda pa ni več dostopna
```

### US-09: Potrditev prihoda s QR kodo

**Kot** upravljalec igrišč **želim** skenirati QR kodo igralca, **da** zabeležim prihod in vodim evidenco neprihodov.

**Prioriteta:** Should

```gherkin
Scenario: Veljavna QR koda
  Given ima igralec rezervacijo danes ob 18:00
  When upravljalec ob 17:55 skenira njegovo QR kodo
  Then se izpiše »Prihod potrjen: Ana, Teren 1, 18:00« in rezervacija dobi status »Prišel«

Scenario: QR koda za drug dan
  Given je rezervacija za jutri
  When upravljalec skenira njeno QR kodo danes
  Then se izpiše »Rezervacija ni za danes« in status se ne spremeni

Scenario: Zavrnjeno dovoljenje za kamero
  Given upravljalec aplikaciji ni dovolil uporabe kamere
  When odpre skener
  Then se izpiše »Za skeniranje dovolite dostop do kamere« z gumbom »Odpri nastavitve«

Scenario: Neprihod
  Given rezervacija ob 18:00 ni bila potrjena
  When je ura 18:15
  Then rezervacija dobi status »Ni prišel«
```

### US-10: Plačilo rezervacije (simulirano)

**Kot** igralec **želim** termin plačati v aplikaciji, **da** mi ni treba plačevati na recepciji.

**Prioriteta:** Should

```gherkin
Scenario: Uspešno plačilo
  Given igralec je na zaslonu »Povzetek rezervacije« za termin s ceno 20,00 €
  When pritisne »Plačaj 20,00 €« in potrdi plačilo
  Then rezervacija dobi status »Plačano«

Scenario: Plačilo prekinjeno
  Given igralec je na zaslonu za plačilo
  When pritisne »Prekliči«
  Then se rezervacija ne ustvari in termin ostane prost
```

### US-11: Povabilo soigralcev

**Kot** igralec **želim** soigralcem poslati povezavo do rezervacije, **da** vidijo termin in se mu pridružijo.

**Prioriteta:** Should

```gherkin
Scenario: Pridružitev prek povezave
  Given ima Ana rezervacijo in je delila njeno povezavo
  When Bor odpre povezavo in pritisne »Pridruži se«
  Then je Bor naveden med soigralci rezervacije in jo vidi na zaslonu »Moje rezervacije«

Scenario: Polna rezervacija
  Given rezervacija ima že 4 igralce, kar je največ za ta teren
  When nov igralec odpre povezavo
  Then se izpiše »Termin je že poln«
```

### US-12: Delitev cene med soigralce

**Kot** igralec **želim** ceno termina razdeliti med soigralce, **da** vsak plača svoj del in mi denarja ni treba zbirati.

**Prioriteta:** Should

```gherkin
Scenario: Enakomerna delitev
  Given termin stane 20,00 € in rezervacija ima 4 igralce
  When Ana izbere »Razdeli ceno«
  Then vsak igralec vidi znesek 5,00 € in status svojega plačila »Ni plačano«

Scenario: Neenakomerna delitev
  Given termin stane 20,00 € in rezervacija ima 3 igralce
  When Ana izbere »Razdeli ceno«
  Then ustvarjalec plača 6,68 €, ostala dva pa po 6,66 €
```

### US-13: Izbira športnega centra

**Kot** igralec **želim** izbrati športni center s seznama, **da** lahko rezerviram teren tudi v centru, ki mi je bližje ali ima proste termine.

**Prioriteta:** Should

```gherkin
Scenario: Izbira centra s seznama
  Given v aplikaciji sta centra »ŠC Bežigrad« in »ŠC Vič«
  When igralec na zaslonu »Domov« izbere »ŠC Vič«
  Then se odpre zaslon »Termini« s prostimi termini centra »ŠC Vič«

Scenario: Filter po športu nima zadetkov
  Given noben center nima terena za squash
  When igralec na zaslonu »Domov« izbere šport »squash«
  Then se izpiše »Za izbrani šport ni centrov«
```

### US-14: Urejanje terenov in delovnega časa

**Kot** upravljalec igrišč **želim** dodajati terene in nastaviti delovni čas, **da** igralci vidijo prave termine.

**Prioriteta:** Could

```gherkin
Scenario: Nov teren
  Given center ima Teren 1
  When upravljalec doda »Teren 2« za tenis z delovnim časom od 16:00 do 22:00
  Then igralci na zaslonu »Termini« vidijo tudi 6 terminov na Terenu 2

Scenario: Neveljaven delovni čas
  Given upravljalec ureja delovni čas terena
  When vnese začetek 22:00 in konec 16:00
  Then se izpiše »Konec mora biti po začetku« in sprememba se ne shrani
```

### US-15: Urejanje cenika

**Kot** upravljalec igrišč **želim** nastaviti ceno termina za posamezen teren, **da** igralci pred rezervacijo vidijo pravo ceno.

**Prioriteta:** Could

```gherkin
Scenario: Sprememba cene
  Given Teren 1 stane 20,00 € na uro
  When upravljalec nastavi ceno 24,00 €
  Then nove rezervacije stanejo 24,00 €, obstoječe pa ostanejo po 20,00 €

Scenario: Neveljavna cena
  Given upravljalec ureja ceno
  When vnese »-5«
  Then se izpiše »Cena mora biti večja od 0«
```

### US-16: Ročni vnos rezervacije

**Kot** upravljalec igrišč **želim** ročno vnesti rezervacijo, ki je prišla po telefonu, **da** termin ni dvakrat oddan.

**Prioriteta:** Could

```gherkin
Scenario: Ročni vnos
  Given termin danes ob 20:00 na Terenu 1 je prost
  When upravljalec v »Dnevnem urniku« izbere termin, vnese ime »Marko (telefon)« in pritisne »Shrani«
  Then je termin označen kot zaseden in ga igralci ne morejo rezervirati

Scenario: Termin je že zaseden
  Given termin je rezerviral igralec
  When ga upravljalec poskuša vnesti ročno
  Then se izpiše »Termin je že zaseden«
```

### US-17: Opomnik pred terminom

**Kot** igralec **želim** prejeti opomnik pred terminom, **da** ne pozabim priti.

**Prioriteta:** Could

```gherkin
Scenario: Opomnik
  Given ima igralec rezervacijo danes ob 18:00 in je dovolil obvestila
  When je ura 16:00
  Then prejme obvestilo »Čez 2 uri igraš na Terenu 1«

Scenario: Zavrnjeno dovoljenje za obvestila
  Given igralec ni dovolil obvestil
  When rezervira termin
  Then rezervacija se ustvari, opomnika pa ne prejme
```

### US-18: Statistika zasedenosti in prihodkov

**Kot** upravljalec igrišč **želim** videti zasedenost in prihodke po dnevih, **da** vem, kateri termini se slabo prodajajo.

**Prioriteta:** Could

```gherkin
Scenario: Tedenski pregled
  Given je bilo v tem tednu rezerviranih 30 od 60 terminov po 20,00 €
  When upravljalec odpre »Statistika« za ta teden
  Then vidi zasedenost 50 % in prihodek 600,00 €

Scenario: Ni podatkov
  Given v izbranem obdobju ni rezervacij
  When upravljalec odpre »Statistika«
  Then vidi zasedenost 0 % in prihodek 0,00 €
```

---

## 3. Nefunkcionalne zahteve


| Oznaka | Kategorija | Zahteva | Kako preverimo |
|---|---|---|---|
| NFR-01 | Zanesljivost | Brez povezave so zadnje naložene lastne rezervacije dostopne iz predpomnilnika. Novih rezervacij in odpovedi ni mogoče potrditi. | Letalski način po uspešnem nalaganju rezervacij. |
| NFR-02 | Varnost (MASVS-AUTH) | Igralec ne more spremeniti svoje vloge ali odpovedati tuje rezervacije. | Poskus nedovoljenega zapisa v Firestore Emulatorju. |
| NFR-03 | Varnost (MASVS-NETWORK) | Komunikacija s Firebase poteka prek TLS. | Pregled omrežnih povezav in konfiguracije SDK. |
| NFR-04 | Zasebnost (MASVS-PRIVACY) | Igralec vidi zasedenost, ne pa identitete drugih igralcev. | Poskus branja tuje rezervacije z računom igralca. |
| NFR-05 | Dostopnost | Dotikalne površine imajo najmanj 48 × 48 logičnih pik. | Pregled zaslonov v Flutter Inspectorju. |
| NFR-06 | Integriteta | Pri dveh sočasnih zahtevah za isti termin uspe največ ena. | Sočasna rezervacija z dvema računoma. |


### 3.1 Osebni podatki in dovoljenja


| Podatek ali dovoljenje | Namen | Kdaj | Hramba |
|---|---|---|---|
| Ime in priimek | Profil in identifikacija rezervacije | Registracija | Firestore |
| E-pošta | Prijava in profil | Registracija | Firebase Authentication in Firestore |
| Geslo | Avtentikacija | Registracija in prijava | Firebase Authentication |
| UID, rezervacije | Lastništvo in dnevni urnik | Rezervacija | Firestore |

Aplikacija za prijavo in sinhronizacijo potrebuje internet (Android, `android.permission.INTERNET`). V obveznem obsegu ne uporablja kamere ali obvestil.

---

## 4. Uporabniški vmesnik

### 4.1 Tok zaslonov

Ob zagonu aplikacija preveri shranjeno sejo in profil. Neprijavljen uporabnik vidi »Prijava«, igralec »Moje rezervacije«, upravitelj pa »Dnevni urnik«. Igralec odpre »Termini« s plavajočim gumbom »Rezerviraj«. Po uspešni rezervaciji se vrne na »Moje rezervacije«. Zavihek »Prihajajoče« prikazuje aktivne termine, ki se še niso končali, zavihek »Zgodovina« pa zaključene in odpovedane rezervacije. Odjava je dostopna prek menija profila. Obnašanje brez povezave je treba še preveriti.

```mermaid
flowchart LR
    S((Zagon))
    P[Prijava]
    R[Registracija]

    subgraph Igralec
        T[Termini]
        PR[Povzetek rezervacije]
        M[Moje rezervacije]
        O{Potrditev odpovedi}
    end

    subgraph Upravitelj
        U[Dnevni urnik]
    end

    S -->|ni prijavljen| P
    S -->|seja igralca| M
    S -->|seja upravljalca| U

    P -->|»Ustvari račun«| R
    R -->|uspešna registracija| M
    R -->|»Nazaj«| P
    P -->|prijava igralca| M
    P -->|prijava upravljalca| U

    M -->|»Rezerviraj«| T
    T -->|izbere prost termin| PR
    T -->|»Nazaj«| M
    PR -->|uspešna rezervacija| M
    PR -->|»Nazaj« ali termin zaseden| T

    M -->|»Prekliči rezervacijo«| O
    O -->|potrjena odpoved| M
    O -->|»Nazaj«| M

    U -->|izbere drug dan| U

    T -->|»Odjava«| P
    M -->|»Odjava«| P
    U -->|»Odjava«| P
```

### 4.2 Zasloni

#### Prijava (US-02)

Uporabnik vnese e-pošto in geslo ali odpre registracijo.

![Skica zaslona Prijava](img/prijava.svg)

#### Registracija (US-01)

Igralec vnese ime, priimek, e-pošto in geslo ter ustvari račun.

![Skica zaslona Registracija](img/registracija.svg)

#### Termini (US-03)

Igralec izbere šport in dan, nato se dotakne proste ure na želenem terenu.

![Skica zaslona Termini](img/termini.svg)

#### Povzetek rezervacije (US-04)

Igralec preveri teren, datum, uro in ceno ter potrdi rezervacijo.

![Skica zaslona Povzetek rezervacije](img/povzetek.svg)

#### Moje rezervacije (US-05, US-06)

Igralec preklaplja med prihajajočimi termini in zgodovino. Pravočasno odpoved potrdi v pogovornem oknu.

![Skica zaslona Moje rezervacije](img/moje-rezervacije.svg)

#### Dnevni urnik (US-07)

Upravitelj izbere šport in dan. V mreži poišče teren in uro ter prebere ime igralca ali razlog zapore.

![Skica zaslona Dnevni urnik](img/dnevni-urnik.svg)

---

## 5. Arhitektura

### 5.1 Kontekst (C4, raven 1)


```mermaid
flowchart LR
    I[Igralec] --> A[Zaigraj]
    U[Upravljalec] --> A
    A --> F[Firebase]
    O[Operater] --> F
```

### 5.2 Vsebniki (C4, raven 2)


```mermaid
flowchart LR
    A[Flutter aplikacija] -->|TLS| AUTH[Firebase Authentication]
    A -->|TLS| DB[(Cloud Firestore)]
    A --> C[(Lokalni predpomnilnik SDK)]

```

### 5.3 Plasti aplikacije


```mermaid
flowchart LR
    UI[Zasloni in stanje] --> AS[StoritevPrijave]
    UI --> CS[StoritevTerenov]
    UI --> RS[StoritevRezervacij]
    UI --> AV[StoritevRazpolozljivosti]
    AS --> F[Firebase SDK]
    CS --> F
    RS --> F
    AV --> RS
    AV --> CS
    AV --> M[Dart modeli]
```

GoRouter usmerja uporabnike po vlogah. Storitve upravljajo sejo, spremljajo terene in rezervacije ter računajo razpoložljivost. Zaslon »Moje rezervacije« poleg sprememb podatkov periodično osveži časovno odvisna stanja.

## 6. Podatkovni model

Zaigraj uporablja dokumentno bazo Cloud Firestore za en športni center. Aplikacija iz delovnega časa, zapor in zasedenosti izračuna razpoložljivost igrišč. Ob prikazu upošteva še trenutni čas. Center in prosti termini nimajo svojih dokumentov.

### 6.1 Zbirke in povezave

| Pot do dokumenta | Vsebina |
|---|---|
| `uporabniki/{uid}` | Profil uporabnika z identifikatorjem iz Firebase Authentication |
| `tereni/{terenId}` | Igrišče z vdelanim seznamom delovnih časov in cen |
| `tereni/{terenId}/zapore/{zaporaId}` | Posamezna zapora igrišča |
| `rezervacije/{rezervacijaId}` | Rezervacija igralca, ki se ohrani tudi po odpovedi |
| `zasedenost/{zasedenostId}` | Povezava med zasedenim terminom in aktivno rezervacijo |

```mermaid
erDiagram
    UPORABNIKI ||--o{ REZERVACIJE : "ustvarijo"
    TERENI ||--o{ REZERVACIJE : "imajo"
    TERENI ||--o{ ZAPORE : "imajo"
    TERENI ||--o{ ZASEDENOST : "imajo"
    REZERVACIJE ||--o| ZASEDENOST : "zasedejo termin"
```

ID dokumenta je del poti. Stolpec »Obvezen« označuje prisotnost polja, tudi kadar tip dopušča `null`.

### 6.2 Uporabnik

Profil igralca nastane ob registraciji. Profil upravitelja pripravi operater. Geslo obravnava Firebase Authentication. Aplikacija ga ne zapisuje v Firestore.

| Atribut | Tip | Obvezen | Opis |
|---|---|---|---|
| `ime` | string | da | Ime uporabnika, od 1 do 50 znakov |
| `priimek` | string | da | Priimek uporabnika, od 1 do 50 znakov |
| `email` | string | da | E-poštni naslov prijavnega računa |
| `vloga` | string | da | `igralec` ali `upravitelj` |
| `ustvarjeno` | timestamp | da | Čas nastanka profila |

### 6.3 Teren

| Atribut | Tip | Obvezen | Opis |
|---|---|---|---|
| `ime` | string | da | Prikazno ime igrišča |
| `sport` | string | da | Šport, npr. `tenis` ali `badminton` |
| `igralci` | int | da | Število igralcev, prikazano na kartici igrišča |
| `delovniCas` | seznam objektov | da | Urnik in cena glede na dan v tednu |

### 6.4 Delovni čas

Vsak element seznama `delovniCas` velja za enega ali več dni v tednu.

| Atribut | Tip | Obvezen | Opis |
|---|---|---|---|
| `dnevi` | seznam celih števil | da | Dnevi od 1 (ponedeljek) do 7 (nedelja) |
| `odpiranje` | int | da | Začetna ura prvega termina, od 0 do 23 |
| `zapiranje` | int | da | Končna ura zadnjega termina, od 1 do 24 |
| `cena` | int | da | Cena enournega termina v evrskih centih |

### 6.5 Zapora

| Atribut | Tip | Obvezen | Opis |
|---|---|---|---|
| `tip` | string | da | `enkratna` ali `ponavljajoca` |
| `datum` | string ali null | pogojno | Pri enkratni zapori je obvezen datum `YYYY-MM-DD`. Pri ponavljajoči se zapori je vrednost `null` ali pa polje manjka. |
| `dnevi` | seznam celih števil | da | Dnevi ponavljanja od 1 do 7. Pri enkratni zapori se zapiše prazen seznam. |
| `ure` | seznam celih števil | da | Začetne ure zaprtih terminov od 0 do 23 |
| `razlog` | string ali null | ne | Besedilo za prikaz razloga zapore |

Nova zapora ne odpove obstoječe rezervacije.

### 6.6 Rezervacija

Rezervacija ohrani ime igralca, ime terena in šport ob nastanku, tudi če se pozneje spremenijo.

| Atribut | Tip | Obvezen | Opis |
|---|---|---|---|
| `terenId` | string | da | ID terena |
| `terenIme` | string | da | Ime terena ob rezervaciji |
| `sport` | string | da | Šport iz dokumenta terena |
| `igralecId` | string | da | UID igralca, ki je ustvaril rezervacijo |
| `igralecIme` | string | da | Ime in priimek za prikaz na dnevnem urniku |
| `datum` | string | da | Izbrani datum v obliki `YYYY-MM-DD` |
| `ura` | int | da | Začetna ura termina od 0 do 23 |
| `zacetek` | timestamp | da | Časovni žig začetka termina |
| `cena` | int | da | Cena v evrskih centih. Pravila dovoljujejo tudi vrednost 0. |
| `status` | string | da | `aktivna` ali `odpovedana` |
| `ustvarjeno` | timestamp | da | Strežniški čas nastanka rezervacije |
| `odpovedano` | timestamp ali null | da | Ob nastanku `null`, po odpovedi strežniški čas odpovedi |
| `zasedenostId` | string | da | Ključ termina v obliki `{terenId}_{datum}_{ura}` |

Začetek se izračuna v časovnem pasu naprave. Če se razlikuje od časovnega pasu centra, lahko pride do zamika.

### 6.7 Zasedenost

Primer poti za termin ob 18.00 je `zasedenost/tenis_1_2026-12-23_18`.

| Atribut | Tip | Obvezen | Opis |
|---|---|---|---|
| `rezervacijaId` | string | da | ID rezervacije, ki trenutno zaseda termin |
| `terenId` | string | da | ID terena |
| `datum` | string | da | Datum v obliki `YYYY-MM-DD` |
| `ura` | int | da | Začetna ura termina od 0 do 23 |

```json
{
  "rezervacijaId": "r123",
  "terenId": "tenis_1",
  "datum": "2026-12-23",
  "ura": 18
}
```

Ob odpovedi se zasedenost izbriše. Ponovna rezervacija uporabi isti ključ in nov `rezervacijaId`. Iztek termina zasedenosti ne izbriše.

### 6.8 Hramba, poizvedbe in reševanje konfliktov

**Hramba.** Glavni vir je Cloud Firestore. Lokalni predpomnilnik lahko brez povezave prikazuje zastarele podatke. Osnutek in izračunani termini so v pomnilniku aplikacije.

| Zaslon ali operacija | Pridobivanje podatkov |
|---|---|
| Termini | Tereni so urejeni po `sport` in `ime`. Aplikacija jih združi po športu. Za vsak izbrani teren spremlja enkratne zapore v izbranem obdobju, ponavljajoče se zapore in zasedenost po terenu in datumskem intervalu. |
| Moje rezervacije | Rezervacije prijavljenega igralca po `igralecId`, urejene po `zacetek`. Odjemalec jih razdeli na prihajajoče in zgodovino. |
| Potrditev rezervacije | Odjemalec preveri aktivne rezervacije igralca za izbrani datum in primerja ure. V transakciji prebere dokument zasedenosti izbranega termina. |
| Dnevni urnik | Poleg razpoložljivosti terenov upravitelj spremlja rezervacije za izbrani `datum` s statusom `aktivna`. Ime igralca poišče po ID-ju rezervacije. |

**Konflikti.** Rezervacijo in odpoved mora potrditi strežnik. Ob sočasni rezervaciji istega termina Firestore po spremembi prebrane zasedenosti ponovi transakcijo. Če je termin že zaseden, druga rezervacija ne uspe.

### 6.9 Varnostna pravila in celovitost podatkov

Firebase Authentication določi identiteto uporabnika. Varnostna pravila Firestore preverijo njegovo vlogo v profilu in pogoje za posamezno operacijo.

| Zbirka | Igralec | Upravitelj |
|---|---|---|
| `uporabniki` | Ustvari svoj profil igralca, ga bere in spreminja ime ali priimek | Bere svoj profil in spreminja ime ali priimek |
| `tereni` in `zapore` | Branje | Branje |
| `rezervacije` | Branje, ustvarjanje in odpoved lastnih rezervacij | Branje vseh rezervacij |
| `zasedenost` | Branje ter ustvarjanje in brisanje v povezavi z lastno rezervacijo | Branje |

Pravila preverijo ime igralca, obstoj terena, njegovo ime in šport ter povezavo rezervacije z zasedenostjo po transakciji. Pri odpovedi aktivne rezervacije dovolijo le spremembo `status` in `odpovedano` ter zahtevajo sočasen izbris zasedenosti. Do shranjenega začetka morata po strežniški uri ostati vsaj dve uri.

| Poslovno pravilo | Kaj naredi odjemalec | Kaj preveri strežnik |
|---|---|---|
| En termin na igrišče ob isti uri | Pred zapisom preveri zasedenost v transakciji. | Preveri ključ in povezavo z rezervacijo. Prepis obstoječe zasedenosti je prepovedan. |
| Prekrivanje rezervacij istega igralca | Pred transakcijo preveri igralčeve aktivne rezervacije. | Ne preverja prekrivanja na različnih igriščih. Sočasni zahtevi lahko obe uspeta. |
| Delovni čas in zapore | Upošteva jih pri prikazu in izbiri terminov. | Ob zapisu ne preverja urnika ali zapor. |
| Cena | Prevzame jo iz izbranega delovnega časa. | Preveri celo število in vrednost vsaj 0. Ujemanja s cenikom ne preverja. |
| Datum, ura in začetek | Iz datuma in ure sestavi časovni žig. | Preveri obliko datuma, razpon ure in prihodnji čas začetka. Medsebojne skladnosti teh vrednosti ne preverja. |

---

## 7. Zunanji vmesniki

Aplikacija uporablja Firebase SDK brez lastnega strežnika, zato nima specifikacije OpenAPI. Primeri prikazujejo klice SDK in uporabljeni del rezultata.

### 7.1 Firebase Authentication

[Prijava z e-pošto in geslom](https://firebase.google.com/docs/auth/flutter/password-auth) vrne identiteto uporabnika. Vlogo aplikacija prebere posebej iz profila.

```dart
final rezultat = await FirebaseAuth.instance.signInWithEmailAndPassword(
  email: email, password: geslo,
);
final uid = rezultat.user?.uid; // npr. "u123"
```

Ob napačnih poverilnicah ali nedosegljivi storitvi aplikacija prikaže napako. Brez veljavnega profila ne more določiti uporabnikove vloge.

### 7.2 Cloud Firestore

[Poslušalci sprememb](https://firebase.google.com/docs/firestore/query-data/listen) osvežujejo prikaz. Dostop določa prijavljena identiteta po pravilih iz § 6.9. Primer branja zasedenosti vrne dokument iz § 6.7.

```dart
final tok = FirebaseFirestore.instance
    .doc('zasedenost/tenis_1_2026-12-23_18').snapshots();
// Primer vrednosti snapshot.data()?['rezervacijaId'] je 'r123'.
```

[Transakcije](https://firebase.google.com/docs/firestore/manage-data/transactions) zahtevajo povezavo. Ob zavrnjenem dostopu ali nedosegljivem strežniku aplikacija sporoči napako in ne potrdi uspeha.

### 7.3 Vmesniki naprave

Aplikacija uporablja omrežje (3.1) in lokalno uro za izračun začetka termina. Posebnih senzorjev ne potrebuje.

## 8. Dinamika

### 8.1 Prijava

```mermaid
sequenceDiagram
    actor U as Uporabnik
    participant A as Flutter
    participant F as Firebase Auth
    participant D as Firestore
    U->>A: E-pošta in geslo
    A->>F: Prijava
    alt Veljavne poverilnice
        F-->>A: UID
        A->>D: Preberi profil UID
        alt Veljaven profil
            D-->>A: Profil in vloga
            A-->>U: Ustrezen zaslon
        else Manjkajoč profil ali napaka
            A-->>U: Napaka profila
        end
    else Napaka prijave
        A-->>U: Sporočilo o napaki
    end
```

### 8.2 Rezervacija

```mermaid
sequenceDiagram
    actor I as Igralec
    participant A as Flutter
    participant R as StoritevRezervacij
    participant D as Firestore
    I->>A: Potrdi termin
    A->>R: rezervirajTermin(osnutek)
    R->>D: Transakcija: preberi zasedenost
    alt Dokument ne obstaja
        R->>D: Ustvari rezervacijo in zasedenost
        alt Uspešna potrditev in varnostna pravila
            D-->>R: Potrditev transakcije
            R-->>A: Uspeh
            A-->>I: Moje rezervacije
        else Napaka ali ni povezave
            D-->>R: Napaka
            A-->>I: Sporočilo o napaki
        end
    else Termin zaseden
        R-->>A: Neuspeh z izjemo IzjemaRezervacije
        A-->>I: Termin ni več na voljo
    end
```

### 8.3 Stanja rezervacije

```mermaid
stateDiagram-v2
    [*] --> aktivna: uspešna rezervacija
    aktivna --> odpovedana: pravočasna odpoved
    odpovedana --> [*]
```

Po potrditvi odpovedi se rezervacija premakne v zgodovino. Nova rezervacija istega termina ustvari nov dokument. Zaključeno in V teku sta izračunani prikazni stanji, ne dodatna statusa v Firestore.

### 8.4 Algoritem izračuna prostih terminov

**Vhod** so teden, urnik s cenami, zapore in zasedenost terena. **Izhod** je dnevni seznam enournih terminov s ceno, razpoložljivostjo, razlogom in ID-jem rezervacije, kadar obstaja.

1. Za dan v tednu `d` storitev preveri bit `d − 1` (ponedeljek 0). Uporabi prvi veljavni interval. Brez njega je teren zaprt.
2. Ustvari proste termine od odprtja do zaprtja brez končne ure. Indeks je `ura − odpiranje`.
3. Najprej označi ponavljajoče se, nato enkratne zapore. Uri `h` ustreza bit `h` v maski zapore.
4. Rezervacije označi samo na še prostih urah. Ob spremembi ponovno izračuna termine prizadetega terena.
5. Zaslon »Termini« ob prikazu in dotiku izloči že začete termine. Dnevni urnik jih ohrani.

**Primer.** Pri urniku od 8.00 do 14.00, rezervaciji ob 10.00 in zapori ob 12.00 so za prihodnji dan proste ure 8, 9, 11 in 13. Po odpovedi se sprosti še 10. ura.

Obravnava prehoda med poletnim in zimskim časom še ni preverjena.

## 9. Sledljivost

Preverjanje poteka ročno po scenarijih iz poglavja 2. Oznaka »Narejeno« pomeni, da so bili preverjeni vsi scenariji.

| Zgodba | Prioriteta | Zasloni | Preverjanje | Stanje |
|---|---|---|---|---|
| US-01 | Must | Registracija | Ročno po US-01 | Narejeno |
| US-02 | Must | Prijava | Ročno po US-02 | Narejeno |
| US-03 | Must | Termini | Ročno po US-03 | Narejeno |
| US-04 | Must | Povzetek rezervacije | Ročno po US-04 | Narejeno |
| US-05 | Must | Moje rezervacije | Ročno po US-05 | Narejeno |
| US-06 | Must | Moje rezervacije | Ročno po US-06 | Narejeno |
| US-07 | Must | Dnevni urnik | Ročno po US-07 | Narejeno |
| US-08 | Should | Moje rezervacije | Ročno po US-08 | Načrtovano |
| US-09 | Should | Potrditev prihoda | Ročno po US-09 | Načrtovano |
| US-10 | Should | Plačilo | Ročno po US-10 | Načrtovano |
| US-11 | Should | Povabilo | Ročno po US-11 | Načrtovano |
| US-12 | Should | Delitev cene | Ročno po US-12 | Načrtovano |
| US-13 | Should | Izbira centra | Ročno po US-13 | Načrtovano |
| US-14 | Could | Urejanje terenov | Ročno po US-14 | Načrtovano |
| US-15 | Could | Cenik | Ročno po US-15 | Načrtovano |
| US-16 | Could | Ročna rezervacija | Ročno po US-16 | Načrtovano |
| US-17 | Could | Opomniki | Ročno po US-17 | Načrtovano |
| US-18 | Could | Statistika | Ročno po US-18 | Načrtovano |

**Odprta preverjanja**

- **US-03 in US-04** — popolnoma zaseden dan, potrditev uspeha in sočasna izbira istega termina.
- **US-06** — za termin ob 18.00 preveriti dovoljeno odpoved ob 16.00 in zavrnitev ob 16.01.
- **US-07** — dopolniti prikaz »Ni rezervacij« in na dveh napravah preveriti osvežitev po rezervaciji in odpovedi.

## 10. Zgodovina sprememb

| Različica | Datum | Spremembe |
|---|---|---|
| 0.1 | 2026-11-21 | Uvod in vloge |
| 0.2 | 2026-12-08 | Zgodbe in scenariji |
| 0.3 | 2026-12-08 | Slovar in prve nefunkcionalne zahteve |
| 0.4 | 2026-12-10 | Zbirke za en center |
| 0.5 | 2026-12-12 | Prijava in usmerjanje po vlogah |
| 0.6 | 2026-12-12 | Podatkovni model |
| 0.7 | 2026-12-12 | Urniki, zapore in arhitektura |
| 0.8 | 2026-12-14 | Razpoložljivost in rezervacije |
| 0.9 | 2026-12-15 | Odpoved in dnevni urnik |
| 0.9.1 | 2026-12-16 | Izračun terminov |
| 0.9.2 | 2026-12-16 | Skice zaslonov |
| 0.9.3 | 2026-12-16 | Preverjene US-01, US-02 in US-05 |
| 0.9.4 | 2026-12-21 | Slovenska imena v kodi |
| 0.9.5 | 2026-12-21 | Hramba in poslovna pravila |
| 0.9.6 | 2026-12-21 | Krajši opis, zunanji vmesniki, sledljivost in readme. Preverjene US-06, US-07. |