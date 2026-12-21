# Zaigraj: funkcionalna specifikacija

| | |
|---|---|
| **Člani** | Aleksander Seliškar |
| **Repozitorij** | https://github.com/t1rony/zaigraj |
| **Platforma in orodja** | Android in iOS, Flutter, Firebase |
| **Različica dokumenta** | 0.9.4, 2026-12-21 |

---

## 1. Uvod

### 1.1 Namen

Aplikacija Zaigraj rešuje problem manjših športnih centrov, kjer rezervacije potekajo preko klica ali sporočila. Igralec ne ve, kateri termini so prosti, center pa ima težave, z rezervacijami na katere nihče ne pride. Pri igri v skupini en igralec plača celoten termin nato pa denar zbira od ostalih.

### 1.2 Uporabniki

| Vloga | Opis |
|---|---|
| igralec | stranka športnega centra, ki želi najeti športno igrišče |
| upravljalec igrišč | upravlja z igrišči v športnem centru, ki želi zapolniti termine in preveriti prisotnost |
| operater | skrbnik sistema, ki zunaj aplikacije doda nov center in ustvari račun upravljalca; v aplikaciji nima svojega vmesnika |

### 1.3 Obseg

**Aplikacija omogoča:**

- registracijo igralca in prijavo igralca ali upravljalca igrišč (US-01, US-02),
- pregled prostih terminov centra po športu in dnevu (US-03),
- rezervacijo prostega termina, pri kateri isti termin ne more biti rezerviran dvakrat (US-04),
- pregled in odpoved lastnih rezervacij najpozneje 2 uri pred terminom (US-05, US-06),
- dnevni urnik zasedenosti terenov za upravljalca, ki se osveži ob vsaki novi rezervaciji (US-07),
- če ostane čas: QR kodo rezervacije in potrditev prihoda, simulirano plačilo, povabilo soigralcev z delitvijo cene in izbiro med več centri (US-08–US-13).

**Izven obsega** (v tej različici aplikacija tega ne dela):

- plačila s pravo kartico in vračila denarja; plačilo je le simulirano,
- registracije upravljalcev in dodajanja centrov v aplikaciji; račun upravljalca in podatke centra (tereni, delovni čas, cene) pripravimo vnaprej v bazi,
- več upravljalcev za en center,
- delovanja brez internetne povezave; brez povezave rezervacije ni mogoče oddati,
- spletne različice aplikacije; aplikacija teče samo na Androidu in iOS.

### 1.4 Slovar pojmov

| Pojem | Pomen v tej aplikaciji |
|---|---|
| center | športni center z enim ali več tereni in enim upravljalcem igrišč |
| teren | posamezno igrišče v centru za en šport (npr. »Teren 1, tenis«), z delovnim časom in ceno na uro |
| termin | 1 ura na določenem terenu na določen dan, npr. Teren 1, 15. 12. 2026, 18:00–19:00 |
| prost termin | termin znotraj delovnega časa aktivnega terena, ki ni rezerviran, zaprt zaradi zapore in se še ni začel |
| rezervacija | termin, ki ga je igralec zasedel v aplikaciji; ima stanje (aktivna, odpovedana, prišel, ni prišel) |
| odpoved | preklic rezervacije s strani igralca, mogoč najpozneje 2 uri pred začetkom termina |
| neprihod | rezervacija, pri kateri igralec 15 minut po začetku termina ni potrdil prihoda |
| dnevni urnik | pregled vseh terminov centra za en dan po terenih, z označenimi rezervacijami |
| soigralec | igralec, ki se rezervaciji pridruži prek povezave, ki jo deli ustvarjalec rezervacije |
| ustvarjalec rezervacije | igralec, ki je termin rezerviral in je zanj odgovoren |

---

## 2. Funkcionalne zahteve

**Prioritete (MoSCoW):** **Must**: brez tega aplikacija nima smisla, mora delovati na zagovoru. **Should**: pomembno, naredite, če je le mogoče. **Could**: dobrodošlo, če ostane čas. **Won't**: zavestno izpuščeno. Zgodbe Must so obvezni obseg in morajo delovati na zagovoru. Pri oceni upoštevamo tudi kakovost izvedbe, obravnavo napak in skladnost specifikacije z aplikacijo.

V prvi različici aplikacija deluje z enim športnim centrom. Tereni, delovni čas in cene so vneseni vnaprej. Termin traja 1 uro.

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

Scenario: Igralec ima rezerviran termin na isti dan ob isti uri
  Given igralec ima odprt prost termin in ima rezervacijo za drug termin na isti dan in uro
  When igralec pritisne »Rezerviraj«
  Then se igralcu izpiše »V tem času že imate rezervacijo.«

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

### Won't (zavestno izpuščeno)

- Plačilo s pravo kartico: zahteva ponudnika plačil in skladnost s standardom PCI DSS, kar presega obseg seminarske naloge. Plačilo je simulirano (US-10).
- Vračilo denarja ob odpovedi: brez pravih plačil ni česa vračati.
- Registracija upravljalcev in dodajanje centrov v aplikaciji: račun upravljalca in podatke centra pripravimo vnaprej v bazi, ker mora biti vsak center preverjen.
- Več upravljalcev za en center: v prvi različici ima vsak center enega upravljalca.

---

## 3. Nefunkcionalne zahteve


| Oznaka | Kategorija | Zahteva | Kako preverimo |
|---|---|---|---|
| NFR-01 | Zanesljivost | Brez povezave so zadnje naložene lastne rezervacije dostopne iz predpomnilnika; novih rezervacij in odpovedi ni mogoče potrditi. | Letalski način po uspešnem nalaganju rezervacij. |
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
| Geslo | Avtentikacija | Registracija in prijava | Firebase Authentication; ne v Firestore |
| UID, rezervacije | Lastništvo in dnevni urnik | Rezervacija | Firestore |

Kamera in obvestila niso potrebni za obseg Must. Dovoljenja se dodajo le ob implementaciji ustreznih dodatnih zgodb.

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
    end

    subgraph Upravljalec
        U[Dnevni urnik]
    end

    S -->|ni prijavljen| P
    S -->|seja igralca| M
    S -->|seja upravljalca| U
    P -->|»Ustvari račun«| R
    R -->|uspešna registracija| M
    R -->|»Nazaj«| P
    P -->|prijava, vloga igralec| M
    P -->|prijava, vloga upravljalec| U
    T -->|izbere prost termin| PR
    PR -->|»Rezerviraj«| M
    PR -->|»Nazaj« ali termin zaseden| T
    T -->|Nazaj| M
    M -->|plavajoči gumb »Rezerviraj«| T
    M -->|»Odpovej« in potrditev| M
    U -->|izbere drug dan| U
    T -->|»Odjava«| P
    M -->|»Odjava«| P
    U -->|»Odjava«| P
```

### 4.2 Zasloni

Skice prikazujejo razporeditev elementov na šestih zaslonih. Podatki so ponazoritveni. Vijolična polja v dnevnem urniku označujejo rezervacije.

| Zaslon | Elementi | Pokriva |
|---|---|---|
| Prijava | E-pošta, geslo, prijava, povezava do registracije | US-02 |
| Registracija | Ime, priimek, e-pošta, geslo, ustvarjanje računa | US-01 |
| Termini | Izbira športa in datuma, kartice terenov, ure in statusi | US-03 |
| Povzetek rezervacije | Teren, datum, ura, cena, potrditev | US-04 |
| Moje rezervacije | Zavihka Prihajajoče in Zgodovina, kartice rezervacij, gumb »Rezerviraj« in potrditveno okno za preklic | US-05, US-06 |
| Dnevni urnik | Izbira športa in dneva, mreža terenov in ur, imena igralcev ter razlogi za zapore | US-07 |

### 4.3 Prijava (US-02)

![Skica zaslona Prijava](img/prijava.svg)

### 4.4 Registracija (US-01)

![Skica zaslona Registracija](img/registracija.svg)

### 4.5 Termini (US-03)

![Skica zaslona Termini](img/termini.svg)

### 4.6 Povzetek rezervacije (US-04)

![Skica zaslona Povzetek rezervacije](img/povzetek.svg)

### 4.7 Moje rezervacije (US-05, US-06)

![Skica zaslona Moje rezervacije](img/moje-rezervacije.svg)

### 4.8 Dnevni urnik (US-07)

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

### 5.2 Vsebniki (C4, raven 2) (če velja)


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

Flutter in GoRouter skrbita za prikaz in navigacijo. StoritevPrijave upravlja sejo in profil. StoritevTerenov bere terene in zapore, StoritevRezervacij upravlja rezervacije, StoritevRazpolozljivosti spremlja podatke o razpoložljivosti in izračuna termine. StoritevRezervacij ustvarja rezervacije s transakcijo Firestore ter izpostavlja tok lastnih rezervacij. Zaslon Moje rezervacije uporablja StreamBuilder in periodično osveževanje časovno odvisnih stanj. Lastnega strežnika ali Cloud Function trenutno ni; dodatno avtoritativno preverjanje poslovnih pravil še ni izvedeno.

---

## 6. Podatkovni model (popravljeni osnutek)

Cloud Firestore hrani podatke enega športnega centra. Centra in prostih terminov ne hranimo kot samostojnih dokumentov; proste termine izračunamo iz delovnega časa, zapor, zasedenosti in trenutnega časa v časovnem pasu `Europe/Ljubljana` (ob upoštevanju prehoda med poletnim in zimskim časom). Cena je celo število v evrskih centih (`int > 0`). ID dokumenta ni podvojen kot polje znotraj dokumenta (v tabelah je `PK` oziroma ID dokumenta naveden samo kot referenca na ID dokumenta).

Rezervacije in zasedenost sta ločeni zaradi zasebnosti. Odjemalec v transakciji Firestore prebere dokument zasedenosti (`zasedenost/{terenId}_{datum}_{ura}`) in, če ne obstaja, ustvari oba dokumenta (`rezervacije/{rezervacijaId}` in pripadajoči dokument v `zasedenost`). Varnostna pravila preverjajo lastništvo, vlogo in skladnost povezanih zapisov. Ob odpovedi transakcija spremeni `status` v `odpovedana`, zapiše strežniški čas v `odpovedano` in izbriše pripadajoči dokument zasedenosti. Izračun `zacetek` naj temelji na `datum` (`YYYY-MM-DD`) in `ura` v časovnem pasu `Europe/Ljubljana`, avtoritativno preverjanje cene, urnika, zapor in skladnosti časa pa je predvideno na strežniški strani oziroma ob dokončanju validacije. Podatki o urnikih in zaporah spodaj predstavljajo usklajeni dokumentirani model; serializacijo v aplikaciji (`fromFirestore` / `toFirestore`) je treba uskladiti s tem zapisom.

```mermaid
erDiagram
    TEREN ||--o{ DELOVNI_CAS : ima
    TEREN ||--o{ ZAPORA : ima
    TEREN ||--o{ REZERVACIJA : vsebuje
    UPORABNIK ||--o{ REZERVACIJA : ustvari
    REZERVACIJA ||--o| ZASEDENOST : zasede
    UPORABNIK {
        string ime
        string priimek
        string email
        string vloga
        timestamp ustvarjeno
    }
    TEREN {
        string ime
        string sport
        int maxIgralcev
        boolean aktiven
        array delovniCas
        timestamp ustvarjeno
    }
    DELOVNI_CAS {
        int_array dnevi
        int odpiranje
        int zapiranje
        int cena
    }
    ZAPORA {
        string tip
        string datum
        int_array dnevi
        int_array ure
        string razlog
    }
    REZERVACIJA {
        string terenId FK
        string igralecId FK
        string terenIme
        string igralecIme
        string sport
        string datum
        int ura
        timestamp zacetek
        int cena
        string status
        timestamp ustvarjeno
        timestamp odpovedano
        string zasedenostId FK
    }
    ZASEDENOST {
        string rezervacijaId FK
        string terenId FK
        string datum
        int ura
    }
```

### Uporabnik (`uporabniki/{uid}`)

ID dokumenta (`uid`) je enak Firebase Authentication UID in ni podvojen kot polje v dokumentu.

| Atribut | Tip | Opis |
|---|---|---|
| ime | string | Ime uporabnika |
| priimek | string | Priimek uporabnika |
| email | string | E-pošta računa |
| vloga | string | `igralec` ali `upravitelj` |
| ustvarjeno | timestamp | Čas registracije |

Profil `igralca` nastane ob registraciji; profil `upravljalca` pripravi `operater`. Manjkajoč profil ne dovoljuje dostopa do zaščitenih podatkov. Uporabnik ne more spremeniti svoje vloge.

### Teren (`tereni/{terenId}`)

ID dokumenta (`terenId`, npr. `tenis_1`) ni podvojen kot polje v dokumentu.

| Atribut | Tip | Opis |
|---|---|---|
| ime | string | Prikazno ime |
| sport | string | `tenis`, `padel`, `squash`, `badminton` |
| maxIgralcev | int | Največje število igralcev (`> 0`) |
| aktiven | bool | Ali je teren v ponudbi |
| delovniCas | array of maps | Tedenski urnik (`DELOVNI_CAS`) |
| ustvarjeno | timestamp | Čas nastanka |

### Delovni čas (vdelan v teren kot `delovniCas`)

| Atribut | Tip | Opis |
|---|---|---|
| dnevi | array of int | Dnevi `1–7`, ponedeljek–nedelja |
| odpiranje | int | Začetna ura prvega termina, `0–23` |
| zapiranje | int | Konec zadnjega termina, `1–24` |
| cena | int | Cena enournega termina v centih, večja od `0` |

Vsak dan (`1–7`) nastopa največ enkrat v celotnem seznamu `delovniCas` za posamezen teren. Če dan manjka, je teren zaprt. Velja `odpiranje < zapiranje`.

```json
[
  {"dnevi":[1,2,3,4,5],"odpiranje":8,"zapiranje":22,"cena":1500},
  {"dnevi":[6,7],"odpiranje":10,"zapiranje":20,"cena":2000}
]
```

### Zapora (`tereni/{terenId}/zapore/{zaporaId}`)

ID dokumenta (`zaporaId`, npr. `2026-12-25_vzdrzevanje` ali `ponavljajoca_odmor`) ni podvojen kot polje v dokumentu.

| Atribut | Tip | Opis |
|---|---|---|
| tip | string | `enkratna` ali `ponavljajoca` |
| datum | string ali null | `YYYY-MM-DD` pri `tip == 'enkratna'`; `null` pri `tip == 'ponavljajoca'` |
| dnevi | array of int | Dnevi ponavljanja (`1–7`) pri `tip == 'ponavljajoca'`; prazen seznam `[]` pri `tip == 'enkratna'` |
| ure | array of int | Neprazen seznam začetnih ur blokiranih terminov (`0–23`) |
| razlog | string ali null | Opis zapore |

Več zapor na isti dan se združi z unijo ur (`ure`). Opisni ID mora biti unikaten znotraj terena; ob konfliktu se doda pripona. ID ni vir datuma ali urnika. Zapora ne sme samodejno izbrisati obstoječih rezervacij; operater mora pred spremembo preveriti konflikte.

### Rezervacija (`rezervacije/{rezervacijaId}`)

| Atribut | Tip | Opis |
|---|---|---|
| terenId | string | ID dokumenta terena (`tereni/{terenId}`) |
| igralecId | string | UID lastnika (`uporabniki/{uid}`) |
| terenIme | string | Kopija prikaznega imena terena ob rezervaciji |
| sport | string | Kopija športa terena ob rezervaciji |
| igralecIme | string | Prikazno ime igralca za upravljalca |
| datum | string | Lokalni datum centra `YYYY-MM-DD` (`Europe/Ljubljana`) |
| ura | int | Lokalna začetna ura (`0–23`, `Europe/Ljubljana`) |
| zacetek | timestamp | Čas začetka termina, usklajen z `datum`, `ura` in `Europe/Ljubljana` |
| cena | int | Cena ob rezervaciji v centih (`> 0`) |
| status | string | `aktivna` ali `odpovedana` |
| ustvarjeno | timestamp | Strežniški čas nastanka rezervacije |
| odpovedano | timestamp ali null | `null` pri `aktivna`; strežniški čas odpovedi pri `odpovedana` |
| zasedenostId | string | Deterministični ID dokumenta zasedenosti (`${terenId}_${datum}_${ura}`) |

### Zasedenost (`zasedenost/{terenId}_{datum}_{ura}`)

Deterministični ID dokumenta (`${terenId}_${datum}_${ura}`) ni podvojen kot polje v dokumentu.

| Atribut | Tip | Opis |
|---|---|---|
| rezervacijaId | string | ID povezane rezervacije (`rezervacije/{rezervacijaId}`) |
| terenId | string | ID dokumenta terena |
| datum | string | Lokalni datum centra `YYYY-MM-DD` (`Europe/Ljubljana`) |
| ura | int | Lokalna začetna ura (`0–23`, `Europe/Ljubljana`) |

Dokument obstaja samo za aktivno rezervacijo in ne vsebuje osebnih podatkov. Igralci berejo zasedenost in svoje rezervacije, upravljalec vse rezervacije. Transakcija ustvari rezervacijo in zasedenost skupaj; odpoved spremeni `status` v `odpovedana`, zapiše `odpovedano` in odstrani dokument zasedenosti. Ponovna rezervacija ustvari nov ID dokumenta v `rezervacije`, zato se odpovedani zapis ohrani v zgodovini.

### Poizvedbe

| Zaslon | Poizvedba |
|---|---|
| Termini | `tereni` po `sport` in `aktiven`; `zapore` posameznega terena; `zasedenost` po `datum` (in po potrebi `terenId`) |
| Moje rezervacije | `rezervacije` po `igralecId`, urejeno po `zacetek`; razvrstitev v zavihka na odjemalcu |
| Dnevni urnik | `rezervacije` po `datum` in `status`, `snapshots()` |

Za sestavljene poizvedbe se pripravijo potrebni indeksi v Firestore. Lokalni predpomnilnik odjemalca ni avtoritativen vir razpoložljivosti. Ustvarjanje in odpoved rezervacije zahtevata uspešno potrditev transakcije v Firestore (ter kasneje strežniško/varnostno validacijo).

---

## 7. Zunanji vmesniki (če velja)


### 7.1 ‹Ime API-ja›

| | |
|---|---|
| **Namen** | ‹…› |
| **Dokumentacija** | ‹povezava› |
| **Avtentikacija** | ‹brez / API ključ / OAuth 2.0› |
| **Omejitve** | ‹npr. največ N zahtev na minuto› |

**Zahteva:**

```http
GET ‹https://…›
```

**Odgovor** (samo polja, ki jih uporabljamo):

```json
{
  "‹polje›": "‹vrednost›"
}
```

**Napake:** ‹kaj aplikacija stori ob napaki 4xx / 5xx, prekoračenem času ali brez povezave›

### API-ji naprave

| API | Dovoljenje | Za kaj |
|---|---|---|
| ‹kamera› | ‹CAMERA› | ‹…› |

---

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

Ob sočasnem zapisu Firestore ponovno izvede transakcijo; deterministični ID zasedenosti preprečuje dve aktivni rezervaciji istega termina. Dodatno preverjanje cene, urnika in zapor še ni dokončano.

### 8.3 Stanja rezervacije

```mermaid
stateDiagram-v2
    [*] --> aktivna: uspešna rezervacija
    aktivna --> odpovedana: pravočasna odpoved
    odpovedana --> [*]
```

Po potrditvi odpovedi se rezervacija premakne v zgodovino. Nova rezervacija istega termina ustvari nov dokument. Zaključeno in V teku sta izračunani prikazni stanji, ne dodatna statusa v Firestore.

### 8.4 Algoritem izračuna prostih terminov

Storitev `StoritevRazpolozljivosti` za vsak teren izbranega športa izračuna razpoložljivost za izbrani teden. Ko prejme spremembo zapor ali zasedenosti, ponovno izračuna razpoložljivost za prizadeti teren.

**Vhodni podatki** so obdobje, delovni čas terena s ceno, enkratne in ponavljajoče se zapore ter zasedenost po dnevih.

**Rezultat** za vsak dan z veljavnim delovnim časom je zapis `DnevnaRazpolozljivost`. Vsebuje uro odprtja, uro zaprtja, ceno in seznam enournih terminov. Vsak termin ima polja `prost`, `razlog` in `id`.

#### Predstavitev podatkov

| Podatek | Predstavitev v aplikaciji |
|---|---|
| Dnevi delovnega časa in ponavljajočih se zapor | Bitna maska. Dnevu `d` pripada bit `d − 1`. Ponedeljek je na mestu 0, nedelja na mestu 6. Maska delovnikov je 31, maska vikenda 96. |
| Ure posamezne zapore | Bitna maska. Uri `h` pripada bit `h` od 0 do 23. |
| Delovni čas | Interval od odprtja do zaprtja. Ob uri zaprtja se nov termin ne začne. |
| Zasedenost | Seznam parov `(ura, rezervacijaId)` za posamezen teren in datum. Identifikator omogoča prikaz imena igralca v dnevnem urniku. |

Aplikacija ob branju dokumentov iz Firestore pretvori sezname dni in ure zapor v bitne maske. Za preverjanje dneva uporabi izraz `(dneviMaska & (1 << (d − 1))) != 0`, za preverjanje ure zapore pa `(maska & (1 << h)) != 0`.

#### Izračun za posamezen dan

1. Storitev izbere prvi zapis delovnega časa, ki velja za izbrani dan v tednu. Če ustreznega zapisa ni ali je interval neveljaven, za ta dan ne ustvari seznama terminov.
2. Za vsako uro od odprtja do zaprtja ustvari prost termin. Indeks termina izračuna kot `ura − odpiranje`.
3. Najprej upošteva ponavljajoče se zapore, ki veljajo za ta dan v tednu, nato enkratne zapore za izbrani datum. Pri vsaki zaprti uri nastavi `prost` na `false` in shrani razlog zapore.
4. Za vsako rezervacijo znotraj delovnega časa preveri, ali je termin še prost. Če je, nastavi `prost` na `false`, razlog na »Rezervirano« in `id` na identifikator rezervacije. Če je termin že zaprt, obdrži oznako zapore.

```mermaid
flowchart TD
    A[Izberi teren in dan] --> B{Veljaven delovni čas?}
    B -->|Ne| C[Dan brez terminov]
    B -->|Da| D[Ustvari proste termine]
    D --> E[Uporabi ponavljajoče se zapore]
    E --> F[Uporabi enkratne zapore]
    F --> G[Označi rezervacije na še prostih terminih]
    G --> H[Shrani dnevno razpoložljivost]
```

#### Izbira termina na zaslonu »Termini«

Zaslon primerja začetek termina s trenutnim časom naprave. Igralec lahko izbere termin samo, če je prost in se še ni začel. Zaslon čas ponovno preveri ob dotiku. Tako lahko dnevni urnik še vedno prikazuje že začete rezervacije.

**Primer za prihodnji dan.** Teren je odprt od 8.00 do 14.00. Ob 10.00 je rezerviran, ob 12.00 pa zaprt zaradi vzdrževanja.

| Začetek | 8.00 | 9.00 | 10.00 | 11.00 | 12.00 | 13.00 |
|---|---|---|---|---|---|---|
| Indeks | 0 | 1 | 2 | 3 | 4 | 5 |
| Stanje | Prosto | Prosto | Rezervirano | Prosto | Zaprto | Prosto |

Če igralec odpove rezervacijo ob 10.00, se po odstranitvi zapisa zasedenosti termin sprosti, če zanj ne velja zapora.

**Omejitve.** Pri prekrivanju delovnih časov storitev uporabi prvi ustrezni zapis. Posebna obravnava sprememb časovnega pasu naprave in prehodov med poletnim in zimskim časom ni potrjena. Ob rezervaciji transakcija preveri zasedenost. Strežniško preverjanje vseh pogojev, vključno s ceno, delovnim časom in zaporami, še ni dokončano.

## 9. Sledljivost


| Zgodba | Prioriteta | Zasloni | Preverjanje | Stanje |
|---|---|---|---|---|
| US-01 |	Must | Registracija | Ročni  test po scenarijih |	Narejeno |
| US-02	| Must | Prijava | Ročni test po scenarijih | Narejeno |
| US-03	| Must | Termini | Ročni test po scenarijih | Narejeno;  |
| US-04 | Must | Povzetek rezervacije | Ročni test po scenarijih | Narejeno; |
| US-05 | Must | Moje rezervacije | Ročni test po scenarijih | Narejeno |
| US-06	| Must | Moje rezervacije | Ročni test po scenarijih | Delno implementirano |
| US-07	| Must | Dnevni urnik | Ročni test po scenarijih | Delno implementirano |

---

### Status client-server side razkorak



## 10. Zgodovina sprememb

| Različica | Datum | Spremembe |
|---|---|---|
| 0.1 | 2026-11-21 | Prva različica: glava, namen in uporabniki |
| 0.2 | 2026-12-08 | Obseg, uporabniške zgodbe US-01–US-18 s prioritetami in scenariji |
| 0.3 | 2026-12-08 | Slovar pojmov, platforma samo Android, prva nefunkcionalna zahteva |
| 0.4 | 2026-12-10 | Podatkovni model za zgodbe Must in en center: zbirke uporabniki, tereni, rezervacije |
| 0.5 | 2026-12-12 | Implementacija registracije in prijave, uporabniških vlog, upravljanja seje ter navigacije glede na vlogo uporabnika. |
| 0.6 | 2026-12-12 | Posodobitev podatkovnega modela. |
| 0.7 | 2026-12-12 | Ciljni model urnikov in zapor, ločena zasedenost, načrt strežniškega preverjanja, arhitektura in algoritmi. |
| 0.8 | 2026-12-14 | Izračun razpoložljivosti, transakcijsko ustvarjanje rezervacij, povezani dokumenti zasedenosti, pregled rezervacij in zgodovine, nova navigacija ter posodobitev arhitekture. |
| 0.9 | 2026-12-15 | Odpoved rezervacije s sprostitvijo termina, posodobljena pravila Firestore in dnevni urnik s sprotnim prikazom imen igralcev. |
| 0.9.1 | 2026-12-16 | Uskladitev opisa izračuna prostih terminov z izvedbo v storitvi AvailabilityService in na zaslonu Termini. |
| 0.9.2 | 2026-12-16 | Dodane skice šestih zaslonov in povezave z uporabniškimi zgodbami. |
| 0.9.3 | 2026-12-16 | Preverjeno stanje. Narejeno US-01, US-02, US-05 |
| 0.9.4 | 2026-12-21 | Slovenska imena storitev in podatkovnih modelov, posodobitev diagrama odvisnosti. Implementirane in testirane vse funkcionalne zahteve must. |
---