# Zaigraj: funkcionalna specifikacija

> **Kako uporabiti predlogo** (ta okvir pred oddajo pobrišite)
>
> - Datoteko skopirajte v svoj repozitorij kot **`docs/SPECIFIKACIJA.md`**, slike zaslonov pa v mapo **`docs/img/`**. V `README.md` dodajte povezavo nanjo.
> - Vse besedilo v znakih ‹ › zamenjajte s svojim. Diagrame pišete v Mermaidu, GitHub jih sam nariše. Urejevalnik v brskalniku: mermaid.live.
> - Dokument dopolnjujete sproti. **Rok za oddajo: dan pred vašim zagovorom.** V e-učilnico oddate PDF (npr. VS Code z razširitvijo *Markdown PDF*) in povezavo na repozitorij.
> - Opisujte **svojo** aplikacijo. Besedila, ki bi ga lahko prilepili v katerokoli specifikacijo, naj ne bo.
> - Besede, kot so *hitro, enostavno, intuitivno, uporabniku prijazno, po potrebi, itd.*, zamenjajte s številko ali primerom. Zahteva, ki je ni mogoče preveriti, ni zahteva.
> - Dokumentacija naj opisuje vašo dejansko aplikacijo. Razdelki, označeni s **(če velja)**, so obvezni le, če jih vaša aplikacija ima. Če ga nima, napišite en stavek, zakaj ne.
>
> | Razdelek | Obvezen |
> |---|---|
> | 1 Uvod, 2 Funkcionalne zahteve, 3 Nefunkcionalne zahteve, 4 Uporabniški vmesnik | da |
> | 5.1 Kontekst, 5.3 Plasti aplikacije | da |
> | 5.2 Vsebniki | če velja: aplikacija ima strežnik ali zunanje storitve |
> | 6 Podatkovni model | da, za vse podatke, ki jih aplikacija hrani |
> | 7 Zunanji vmesniki | če velja: aplikacija uporablja zunanji API ali API naprave |
> | 8.1 Sekvenčni diagram | da, vsaj en; z oddaljenimi podatki vsaj dva |
> | 8.3 Stanja, 8.4 Algoritem | če velja |
> | 9 Sledljivost, 10 Zgodovina sprememb | da |

| | |
|---|---|
| **Člani** | Aleksander Seliškar |
| **Repozitorij** | https://github.com/t1rony/zaigraj |
| **Platforma in orodja** | Android in iOS, Flutter, Firebase |
| **Različica dokumenta** | 0.6, 2026-12-10 |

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
| prost termin | termin znotraj delovnega časa terena, ki ni rezerviran in se še ni začel |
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
  When vnese ime »Ana«, e-pošto »ana@primer.si« in geslo z vsaj 8 znaki ter pritisne »Ustvari račun«
  Then se odpre zaslon »Termini« in v glavi piše »Pozdravljena, Ana«

Scenario: E-pošta je že uporabljena
  Given račun z e-pošto »ana@primer.si« že obstaja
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
  Given igralec ima račun »ana@primer.si«
  When na zaslonu »Prijava« vnese pravilno e-pošto in geslo ter pritisne »Prijava«
  Then se odpre zaslon »Termini«

Scenario: Prijava upravljalca
  Given upravljalec ima račun z vlogo upravljalec
  When se prijavi s pravilno e-pošto in geslom
  Then se odpre zaslon »Dnevni urnik« njegovega centra

Scenario: Napačno geslo
  Given igralec ima račun »ana@primer.si«
  When vnese napačno geslo in pritisne »Prijava«
  Then se izpiše »Napačna e-pošta ali geslo« in uporabnik ostane na zaslonu »Prijava«

Scenario: Ni povezave
  Given naprava nima internetne povezave
  When uporabnik pritisne »Prijava«
  Then se izpiše »Ni povezave. Poskusite znova.«
```

### US-03: Pregled prostih terminov

**Kot** igralec **želim** videti proste termine centra za izbrani dan in šport, **da** izberem uro, ki mi ustreza, brez klicanja centra.

**Prioriteta:** Must

```gherkin
Scenario: Prikaz prostih terminov
  Given center ima teren za tenis, ki je odprt od 16:00 do 22:00, in termin 18:00 je že rezerviran
  When igralec na zaslonu »Termini« izbere šport »tenis« in jutrišnji dan
  Then vidi 5 prostih terminov, termin 18:00 pa je označen kot »Zaseden« in ga ni mogoče izbrati

Scenario: Vsi termini so zasedeni
  Given so vsi termini za izbrani dan rezervirani
  When igralec izbere ta dan
  Then se izpiše »Za ta dan ni prostih terminov«

Scenario: Pretekli termini
  Given je ura 17:30
  When igralec izbere današnji dan
  Then termini pred 18:00 niso prikazani
```

### US-04: Rezervacija termina

**Kot** igralec **želim** rezervirati prost termin, **da** imam zagotovljeno igrišče ob želeni uri.

**Prioriteta:** Must

```gherkin
Scenario: Uspešna rezervacija
  Given termin »Teren 1, jutri 18:00–19:00« je prost
  When igralec izbere termin in na zaslonu »Povzetek rezervacije« pritisne »Rezerviraj«
  Then se izpiše »Termin je rezerviran« in termin se pojavi na zaslonu »Moje rezervacije«

Scenario: Termin je medtem rezerviral nekdo drug
  Given igralca A in B imata odprt isti prosti termin
  When igralec A rezervira termin in nato igralec B pritisne »Rezerviraj«
  Then se igralcu B izpiše »Termin je žal že zaseden« in njegova rezervacija se ne ustvari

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
  Then se izpiše »Nimate prihajajočih rezervacij« in gumb »Poišči termin«
```

### US-06: Odpoved rezervacije

**Kot** igralec **želim** odpovedati rezervirani termin, **da** ga sprostim za druge igralce, ko ne morem priti.

**Prioriteta:** Must

```gherkin
Scenario: Pravočasna odpoved
  Given ima igralec rezervacijo jutri ob 18:00
  When na zaslonu »Moje rezervacije« pritisne »Odpovej« in potrdi »Da, odpovej«
  Then rezervacija izgine s seznama in termin je na zaslonu »Termini« spet prost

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
  Then vidi mrežo terminov po terenih, v kateri je termin Teren 1 ob 18:00 označen z imenom »Ana«

Scenario: Nova rezervacija med pregledom
  Given ima upravljalec odprt »Dnevni urnik«
  When igralec rezervira prost termin za ta dan
  Then se termin v urniku označi kot zaseden brez ročnega osveževanja

Scenario: Ni rezervacij
  Given za izbrani dan ni rezervacij
  When upravljalec odpre ta dan
  Then so vsi termini označeni kot prosti in piše »Ni rezervacij«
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
  Then rezervacije in njene QR kode ni več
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

‹Kategorije po ISO/IEC 25010, izberite tiste, ki so za vašo aplikacijo pomembne. Vsaka zahteva mora biti merljiva. Ne »aplikacija je hitra«, ampak »seznam 100 elementov se prikaže v manj kot 1 s na emulatorju Pixel 8«: pri zmogljivosti vedno navedite napravo in pogoje merjenja. Varnost opišite s kategorijami OWASP MASVS (STORAGE, NETWORK, AUTH, PRIVACY …), ki veljajo za vašo aplikacijo. Če aplikacija uporablja oddaljene podatke, zapišite, kaj se zgodi brez omrežja.›

| Oznaka | Kategorija | Zahteva | Kako preverimo |
|---|---|---|---|
| NFR-01 | ‹Zmogljivost› | ‹…› | ‹…› |
| NFR-02 | ‹Varnost (MASVS-NETWORK)› | ‹npr. vsa komunikacija s strežnikom poteka prek HTTPS› | ‹…› |
| NFR-03 | ‹Dostopnost› | ‹npr. vse dotikalne površine so velike vsaj 48 × 48 dp (Android) oziroma 44 × 44 pt (iOS)› | ‹…› |
| NFR-04 | ‹Združljivost› | ‹najnižja različica Androida / iOS› | ‹…› |
| NFR-05 | ‹Zanesljivost› | ‹npr. brez povezave aplikacija prikaže zadnje naložene podatke in sporočilo »Ni povezave«› | ‹…› |
| NFR-01 | Zanesljivost | Brez povezave aplikacija prikaže zadnje naložene rezervacije igralca in sporočilo »Ni povezave«. Rezervacije ni mogoče oddati ali odpovedati. | Prijavljen igralec vklopi letalski način in zažene aplikacijo. V 3 sekundah vidi »Moje rezervacije« s sporočilom »Ni povezave«. |


### 3.1 Osebni podatki in dovoljenja

‹Vsi osebni podatki, ki jih aplikacija zbira (lokacija, fotografije, e-pošta …), in vsa dovoljenja. Dovoljenje zahtevajte takrat, ko ga uporabnik potrebuje, ne ob prvem zagonu. Kaj se zgodi, če ga uporabnik zavrne, zapišite kot robni scenarij pri zgodbi.›

| Podatek ali dovoljenje | Zakaj ga potrebujemo | Kdaj ga zahtevamo | Kje je shranjen |
|---|---|---|---|
| ‹npr. lokacija› | ‹…› | ‹…› | ‹…› |

---

## 4. Uporabniški vmesnik

### 4.1 Tok zaslonov

Ob zagonu aplikacija preveri shranjeno sejo. Če uporabnik ni prijavljen, odpre »Prijava«, sicer glede na vlogo odpre igralski ali upravljalski del. Če igralec ob zagonu nima povezave, aplikacija odpre »Moje rezervacije«, ker prosti termini brez povezave niso zanesljivi (NFR-01). Igralec med zaslonoma »Termini« in »Moje rezervacije« preklaplja z vrstico za navigacijo na dnu.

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
    S -->|seja igralca, povezava| T
    S -->|seja igralca, ni povezave| M
    S -->|seja upravljalca| U
    P -->|»Ustvari račun«| R
    R -->|uspešna registracija| T
    R -->|»Nazaj«| P
    P -->|prijava, vloga igralec| T
    P -->|prijava, vloga upravljalec| U
    T -->|izbere prost termin| PR
    PR -->|»Rezerviraj«| M
    PR -->|»Nazaj« ali termin zaseden| T
    T -->|zavihek »Moje rezervacije«| M
    M -->|zavihek »Termini«| T
    M -->|»Odpovej« in potrditev| M
    U -->|izbere drug dan| U
    T -->|»Odjava«| P
    M -->|»Odjava«| P
    U -->|»Odjava«| P
```

### 4.2 Zasloni

‹Za vsak zaslon en podrazdelek s skico (wireframe). Ni treba, da je lepa, jasno pa mora biti, kateri elementi so na zaslonu. Orodja: Figma, Excalidraw, Penpot ali papir in fotografija. Upoštevajte Material Design (Android) oziroma Human Interface Guidelines (iOS).›

#### ‹Ime zaslona›

‹Skico shranite v `docs/img/` in to vrstico zamenjajte z: `![Ime zaslona](img/ime-datoteke.png)`›

‹Kaj uporabnik tu počne.› **Pokriva:** ‹US-01, US-02›

#### Prijava

‹Skico shranite v `docs/img/` in to vrstico zamenjajte z: `![Prijava](img/ime-datoteke.png)`›

‹Kaj uporabnik tu počne.› **Pokriva:** US-02

#### Registracija
›
‹Skico shranite v `docs/img/` in to vrstico zamenjajte z: `![Registracija](img/ime-datoteke.png)`›

‹Kaj uporabnik tu počne.› **Pokriva:** US-01

#### Termini

‹Skico shranite v `docs/img/` in to vrstico zamenjajte z: `![Termini](img/ime-datoteke.png)`›

‹Kaj uporabnik tu počne.› **Pokriva:** US-03

#### Povzetek rezervacije

‹Skico shranite v `docs/img/` in to vrstico zamenjajte z: `![Ime zaslona](img/ime-datoteke.png)`›

‹Kaj uporabnik tu počne.› **Pokriva:** US-04

#### Moje rezervacije

‹Skico shranite v `docs/img/` in to vrstico zamenjajte z: `![Ime zaslona](img/ime-datoteke.png)`›

‹Kaj uporabnik tu počne.› **Pokriva:** US-05 US-06

#### Dnevni urnik

‹Skico shranite v `docs/img/` in to vrstico zamenjajte z: `![Ime zaslona](img/ime-datoteke.png)`›

‹Kaj uporabnik tu počne.› **Pokriva:** US-07

---

## 5. Arhitektura

### 5.1 Kontekst (C4, raven 1)

‹Vaša aplikacija kot ena škatla, okrog nje uporabniki in zunanji sistemi.›

```mermaid
flowchart TB
    U([‹Vloga›]) -->|‹kaj počne›| APP[‹Ime aplikacije›<br/>mobilna aplikacija]
    APP -->|‹HTTPS / JSON›| EXT[‹Zunanji sistem, npr. Firebase ali API›]
```

### 5.2 Vsebniki (C4, raven 2) (če velja)

‹Iz česa je sistem sestavljen: mobilna aplikacija, strežnik, baza, zunanje storitve, in kako se povezujejo. Notranjost aplikacije sodi v 5.3. Če nimate strežnika, to napišite.›

```mermaid
flowchart LR
    APP[‹Ime aplikacije›<br/>‹Flutter / Compose›] -->|‹HTTPS / JSON›| SRV[‹Strežnik ali storitev›]
    SRV --> DB[(‹Baza›)]
    APP --> LDB[(‹Lokalna shramba na napravi›)]
    APP -->|‹HTTPS›| EXT[‹Zunanji API›]
```

### 5.3 Plasti aplikacije

‹Kako je razdeljena koda. Google priporoča: uporabniški vmesnik → ViewModel (stanje zaslona) → repozitorij → viri podatkov. Enako velja za Flutter, le imena so drugačna. V enem odstavku napišite, katere knjižnice uporabljate za posamezno plast.›

```mermaid
flowchart LR
    UI[‹Zasloni›] --> VM[‹ViewModel / stanje›]
    VM --> R[‹Repozitorij›]
    R --> L[(‹Lokalni vir, npr. Room / shared_preferences›)]
    R --> N[‹Oddaljeni vir, npr. Firestore / http›]
```

---

## 6. Podatkovni model

Podatki so v dokumentni bazi Cloud Firestore v treh zbirkah na najvišji ravni: `uporabniki`, `tereni` in `rezervacije`. Aplikacija deluje z enim športnim centrom (glej 2), zato centra baza ne hrani kot zbirko: ime centra je zapisano v aplikaciji, vsi tereni in rezervacije pa pripadajo temu centru. Prostih terminov baza ne hrani: aplikacija jih izračuna iz delovnega časa terena in rezervacij za izbrani dan (glej 8.4). Model vsebuje samo podatke, ki jih potrebujejo zgodbe s prioriteto Must (US-01–US-07). Polja za zgodbe Should in Could (npr. cena, soigralci, plačilo, potrditev prihoda) se dodajo, ko se zgodba izdela; Firestore za to ne zahteva spremembe obstoječih dokumentov.

```mermaid
erDiagram
    TEREN ||--o{ REZERVACIJA : "je rezerviran v"
    TEREN ||--o{ DELOVNI_CAS : "ima"
    TEREN ||--o{ ZAPORA : "ima"
    UPORABNIK ||--o{ REZERVACIJA : "ustvari"
    UPORABNIK {
        string uid PK
        string ime
        string priimek
        string email
        string vloga
    }
    TEREN {
        string id PK
        string ime
        string sport
    }
    REZERVACIJA {
        string id PK
        string terenId FK
        string igralecId FK
        string datum
        int ura
        timestamp zacetek
        string status
    }

    ZAPORA {
        string id PK
        string terenId FK
        string tip
        string datum
        int dneviMaska
        int maska
        string razlog
    }

    DELOVNI_CAS {
        string id PK
        string terenId FK
        int maska
        int odpiranje
        int zapiranje
    }

```

### Uporabnik (`uporabniki/{uid}`)

ID dokumenta je enak `uid` računa v Firebase Authentication, zato vsak račun ima natanko en profil.

| Atribut | Tip | Obvezen | Opis |
|---|---|---|---|
| uid | string | da | ID dokumenta, enak `uid` v Firebase Authentication |
| ime | string | da | ime igralca, npr. »Ana«; izpiše se v pozdravu na zaslonu »Termini« (US-01) |
| priimek | string | da | priimek igralca |
| email | string | da | e-pošta, s katero se prijavi |
| vloga | string | da | `igralec` ali `upravljalec`; po prijavi določi, kateri zaslon se odpre (US-02). Upravljalec je en sam in upravlja edini center |
| ustvarjeno | timestamp | da | čas registracije |

Profil igralca ustvari aplikacija ob registraciji. Profil upravljalca pripravi operater vnaprej v bazi.

### Teren (`tereni/{terenId}`)

| Atribut | Tip | Obvezen | Opis |
|---|---|---|---|
| id | string | da | ID dokumenta, npr. `teren1` |
| ime | string | da | npr. »Teren 1« |
| sport | string | da | `tenis`, `padel`, `squash` …; filter na zaslonu »Termini« (US-03) |
| odpiranje | int | da | ura prvega termina, npr. `16` |
| zapiranje | int | da | ura, ob kateri se konča zadnji termin, npr. `22` (zadnji termin je 21:00–22:00) |

### Rezervacija (`rezervacije/{terenId}_{datum}_{ura}`)

ID dokumenta je sestavljen iz terena, dneva in ure, npr. `teren1_2026-12-15_18`. Isti termin ima zato vedno isti ID in v bazi ne moreta obstajati dve rezervaciji za isti termin (US-04). Rezervacija se ustvari v transakciji: aplikacija prebere dokument s tem ID-jem in ga zapiše samo, če ne obstaja ali ima status `odpovedana`. Če dva igralca rezervirata hkrati, Firestore transakcijo drugega ponovi, ta pa vidi, da je termin zaseden, in izpiše »Termin je žal že zaseden«. Transakcija brez povezave ne uspe, zato se izpiše »Ni povezave. Rezervacija ni bila oddana.«

| Atribut | Tip | Obvezen | Opis |
|---|---|---|---|
| id | string | da | `{terenId}_{datum}_{ura}` |
| terenId | string | da | rezervirani teren |
| terenIme | string | da | kopija imena terena, da zaslon »Moje rezervacije« ne bere še terena |
| datum | string | da | dan v obliki `YYYY-MM-DD`, npr. `2026-12-15`; po njem se iščejo rezervacije za izbrani dan |
| ura | int | da | ura začetka termina, npr. `18` |
| zacetek | timestamp | da | začetek termina kot čas; za razvrščanje, skrivanje preteklih terminov (US-03, US-05) in pravilo 2 ur pri odpovedi (US-06) |
| igralecId | string | da | `uid` igralca, ki je rezerviral; po njem zaslon »Moje rezervacije« najde njegove rezervacije (US-05) |
| igralecIme | string | da | ime za dnevni urnik, npr. »Ana« (US-07) |
| status | string | da | `aktivna` ali `odpovedana` (US-06) |
| ustvarjeno | timestamp | da | čas rezervacije |

Odpovedana rezervacija ostane v bazi s statusom `odpovedana`, dokler termina ne rezervira nekdo drug; takrat jo nova rezervacija prepiše. Aplikacija odpovedanih rezervacij ne prikazuje.

**Poizvedbe:**

| Zaslon | Poizvedba |
|---|---|
| Termini (US-03) | `tereni` kjer `sport == S`; `rezervacije` kjer `datum == D` |
| Moje rezervacije (US-05) | `rezervacije` kjer `igralecId == uid` in `zacetek >= zdaj`, urejeno po `zacetek` (potreben sestavljen indeks) |
| Dnevni urnik (US-07) | `rezervacije` kjer `datum == D`, kot tok sprememb (`snapshots()`), da se urnik osveži brez ročnega osveževanja |

**Hramba:** glavni vir podatkov je strežnik (Cloud Firestore). Firestore na napravi hrani predpomnilnik, zato so nazadnje naloženi termini in rezervacije vidni tudi brez povezave, vendar jih aplikacija takrat ne more spreminjati: rezervacija in odpoved potrebujeta povezavo. Ker se rezervacija ustvari v transakciji na strežniku, do konflikta ne pride: velja tista rezervacija, ki jo strežnik zapiše prva. Prijava (Firebase Authentication) ostane shranjena na napravi, zato se igralcu ni treba prijavljati ob vsakem zagonu.

---

## 7. Zunanji vmesniki (če velja)

‹Za vsak zunanji sistem en podrazdelek (7.1, 7.2 …). API-ji naprave so zadnji podrazdelek. Če imate lasten strežnik, njegov API opišite v `docs/openapi.yaml` in se tu nanj sklicujte.›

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

### 8.1 ‹Ime poteka›

‹Sekvenčni diagram za najpomembnejši potek v aplikaciji. Če aplikacija uporablja oddaljene podatke, narišite vsaj dva, npr. oddajo podatkov in prijavo uporabnika. Kjer je napaka mogoča (ni povezave, strežnik vrne napako), jo diagram pokaže.›

```mermaid
sequenceDiagram
    actor U as ‹Vloga›
    participant A as Aplikacija
    participant S as ‹Strežnik›
    U->>A: ‹dejanje›
    A->>S: ‹zahteva›
    alt uspeh
        S-->>A: ‹odgovor›
        A-->>U: ‹kaj vidi uporabnik›
    else napaka
        S-->>A: ‹napaka›
        A-->>U: ‹sporočilo o napaki›
    end
```

### 8.2 ‹Ime drugega poteka› (če velja)

‹Drugi sekvenčni diagram.›

### 8.3 Stanja: ‹objekt› (če velja)

‹Diagram stanj za vsak objekt, ki ima statuse (naročilo, rezervacija, prijava …).›

```mermaid
stateDiagram-v2
    [*] --> ‹Stanje1›
    ‹Stanje1› --> ‹Stanje2› : ‹dogodek›
    ‹Stanje2› --> [*]
```

### 8.4 Algoritem: ‹ime› (če velja)

‹Vsako netrivialno pravilo ali izračun.›

- **Vhod:** ‹podatki, s tipi in enotami›
- **Izhod:** ‹rezultat, s tipom in enoto›
- **Pravilo:** ‹formula ali psevdokoda›
- **Robni primeri:** ‹prazni podatki, deljenje z 0, ni lokacije …›
- **Primer:** ‹izračun z dejanskimi številkami›

Maske za dneve v tednu

- **Vhod:** število, omejeno na prvih 7 bitov iz razpona [1, 127].
- **Izhod:** vsebovanost dnevov.
- **Pravilo:** vsaj eden izmed prvih 7 bitov z leve mora biti 1. Biti predstavljajo dneve v tednu 1. ponedeljek, 2. torek, 3. sreda, ..., in 7. bit petek.
- **Robni primeri:** vhod I je izven razpona, dvojna vsebovanost v zapisu časov kdaj je termin odprt.
- **Primer:** 31 DEC, 0001 1111 BIN -> dnevi v tednu, 96 DEC 0110 0000 BIN -> 
vikend.

---

## 9. Sledljivost

‹Tabelo posodabljajte med razvojem. Na zagovoru po njej pregledamo, kaj deluje. Zgodba je »narejena« šele, ko so njeni scenariji preverjeni.›

| Zgodba | Prioriteta | Zasloni | Preverjanje | Stanje |
|---|---|---|---|---|
| US-01 |	Must | Registracija | Ročni  test po scenarijih |	V delu |
| US-02	| Must | Prijava | Ročni test po scenarijih | V delu |
| US-03	| Must | Termini | Ročni test po scenarijih | V delu |
| US-04	| Must | Povzetek | rezervacije	Ročni test po scenarijih | Načrtovano |
| US-05	| Must | Moje rezervacije | Ročni test po scenarijih | Načrtovano |
| US-06	| Must | Moje rezervacije | Ročni test po scenarijih | Načrtovano |
| US-07	| Must | Dnevni urnik | Ročni test po scenarijih | Načrtovano |

---

## 10. Zgodovina sprememb

| Različica | Datum | Spremembe |
|---|---|---|
| 0.1 | 2026-11-21 | Prva različica: glava, namen in uporabniki |
| 0.2 | 2026-12-08 | Obseg, uporabniške zgodbe US-01–US-18 s prioritetami in scenariji |
| 0.3 | 2026-12-08 | Slovar pojmov, platforma samo Android, prva nefunkcionalna zahteva |
| 0.4 | 2026-12-10 | Podatkovni model za zgodbe Must in en center: zbirke uporabniki, tereni, rezervacije |
| 0.5 | 2026-12-12 | Implementacija registracije in prijave, uporabniških vlog, upravljanja seje ter navigacije glede na vlogo uporabnika. |
| 0.6 | 2026-12-12 | Posodobitev podatkovnega modela. |

---

## Kontrolni seznam pred oddajo

‹Pred oddajo preverite in nato ta razdelek pobrišite.›

- [ ] Dokument je v repozitoriju kot `docs/SPECIFIKACIJA.md`, repozitorij je javen, `README.md` kaže nanj.
- [ ] Uvod ima vloge, obseg in seznam »izven obsega«.
- [ ] Vsaka zgodba ima oznako, del »da …«, prioriteto MoSCoW in vsaj dva scenarija Given / When / Then.
- [ ] Nefunkcionalne zahteve so merljive in vključujejo varnost, zasebnost in dovoljenja.
- [ ] Vsak zaslon ima skico in seznam zgodb, ki jih pokriva.
- [ ] Diagram konteksta C4 in diagram plasti aplikacije. Diagram vsebnikov, če ima aplikacija strežnik ali zunanje storitve.
- [ ] Podatkovni model (ER diagram ali shema dokumentov) in tabela atributov za vsako entiteto. Jasno je, kje so podatki shranjeni.
- [ ] Vsak zunanji API ima primer zahteve in odgovora ter opis napak. Lasten strežnik: `docs/openapi.yaml`.
- [ ] Vsaj en sekvenčni diagram, z oddaljenimi podatki vsaj dva. Diagram stanj za objekte s statusi, algoritmi z vhodom, izhodom, pravilom in primerom.
- [ ] Razdelki »(če velja)«, ki jih aplikacija nima, imajo en stavek, zakaj ne.
- [ ] Tabela sledljivosti je posodobljena s trenutnim stanjem aplikacije.
- [ ] Diagrami se na GitHubu pravilno izrišejo.