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
| **Različica dokumenta** | 0.7, 2026-12-12 |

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
  When vnese ime »Ana«, priimek »Novak«, e-pošto »ana@primer.si« in geslo z vsaj 8 znaki ter pritisne »Ustvari račun«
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
| NFR-01 | Zanesljivost | Brez povezave so zadnje naložene lastne rezervacije dostopne iz predpomnilnika; novih rezervacij in odpovedi ni mogoče potrditi. | Letalski način po uspešnem nalaganju rezervacij. |
| NFR-02 | Varnost (MASVS-AUTH) | Igralec ne more spremeniti svoje vloge ali odpovedati tuje rezervacije. | Poskus nedovoljenega zapisa v Firestore Emulatorju. |
| NFR-03 | Varnost (MASVS-NETWORK) | Komunikacija s Firebase poteka prek TLS. | Pregled omrežnih povezav in konfiguracije SDK. |
| NFR-04 | Zasebnost (MASVS-PRIVACY) | Igralec vidi zasedenost, ne pa identitete drugih igralcev. | Poskus branja tuje rezervacije z računom igralca. |
| NFR-05 | Dostopnost | Dotikalne površine imajo najmanj 48 × 48 logičnih pik. | Pregled zaslonov v Flutter Inspectorju. |
| NFR-06 | Integriteta | Pri dveh sočasnih zahtevah za isti termin uspe največ ena. | Sočasna rezervacija z dvema računoma. |


### 3.1 Osebni podatki in dovoljenja

‹Vsi osebni podatki, ki jih aplikacija zbira (lokacija, fotografije, e-pošta …), in vsa dovoljenja. Dovoljenje zahtevajte takrat, ko ga uporabnik potrebuje, ne ob prvem zagonu. Kaj se zgodi, če ga uporabnik zavrne, zapišite kot robni scenarij pri zgodbi.›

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

Skice oziroma posnetki dejanskih zaslonov še niso priloženi; pred oddajo jih je treba dodati v `docs/img/`.

| Zaslon | Elementi | Pokriva |
|---|---|---|
| Prijava | E-pošta, geslo, prijava, povezava do registracije | US-02 |
| Registracija | Ime, priimek, e-pošta, geslo, ustvarjanje računa | US-01 |
| Termini | Izbira športa in datuma, kartice terenov, ure in statusi | US-03 |
| Povzetek rezervacije | Teren, datum, ura, cena, potrditev | US-04 |
| Moje rezervacije | Seznam prihajajočih rezervacij in odpoved | US-05, US-06 |
| Dnevni urnik | Izbira dneva, tereni, ure, imena igralcev | US-07 |

---

## 5. Arhitektura

### 5.1 Kontekst (C4, raven 1)

‹Vaša aplikacija kot ena škatla, okrog nje uporabniki in zunanji sistemi.›

```mermaid
flowchart LR
    I[Igralec] --> A[Zaigraj]
    U[Upravljalec] --> A
    A --> F[Firebase]
    O[Operater] --> F
```

### 5.2 Vsebniki (C4, raven 2) (če velja)

‹Iz česa je sistem sestavljen: mobilna aplikacija, strežnik, baza, zunanje storitve, in kako se povezujejo. Notranjost aplikacije sodi v 5.3. Če nimate strežnika, to napišite.›

```mermaid
flowchart LR
    A[Flutter aplikacija] -->|TLS| AUTH[Firebase Authentication]
    A -->|TLS| DB[(Cloud Firestore)]
    A --> C[(Lokalni predpomnilnik SDK)]
    A -. načrtovano .-> B[Cloud Function za rezervacije]
    B -. transakcija .-> DB
```

### 5.3 Plasti aplikacije

‹Kako je razdeljena koda. Google priporoča: uporabniški vmesnik → ViewModel (stanje zaslona) → repozitorij → viri podatkov. Enako velja za Flutter, le imena so drugačna. V enem odstavku napišite, katere knjižnice uporabljate za posamezno plast.›

```mermaid
flowchart LR
    UI[Zasloni in stanje] --> AS[AuthService]
    UI --> CS[CourtService]
    UI --> RS[ReservationService]
    UI --> AV[AvailabilityService]
    AS --> F[Firebase SDK]
    CS --> F
    RS --> F
    AV --> M[Dart modeli]
```

Flutter in GoRouter skrbita za prikaz in navigacijo. AuthService upravlja sejo in profil. CourtService bere terene in zapore, ReservationService upravlja rezervacije, AvailabilityService pa je načrtovan kot čista računska plast brez dostopa do Firebase. Rezervacijski servisi in strežniško preverjanje so načrtovani, ne že dokončani.

---

## 6. Podatkovni model

Cloud Firestore hrani podatke enega športnega centra. Centra in prostih terminov ne hranimo kot samostojnih dokumentov. Termine izračunamo iz delovnega časa, zapor, zasedenosti in trenutnega časa. Cena je celo število v evrskih centih. Časovni pas centra je Europe/Ljubljana. ID dokumenta ni podvojen kot polje dokumenta.

Naslednja shema je ciljni model. Zaradi zasebnosti je zasedenost ločena od osebnih podatkov rezervacije; oba dokumenta se ob rezervaciji in odpovedi spremenita atomsko. Predlagana izvedba je zaupanja vredna Cloud Function, ki preveri tudi delovni čas, zapore, ceno in časovni pas. Neposredni odjemalski zapis teh dokumentov je prepovedan. Ta del še ni implementiran.

```mermaid
erDiagram
    TEREN ||--o{ DELOVNI_CAS : ima
    TEREN ||--o{ ZAPORA : ima
    TEREN ||--o{ REZERVACIJA : vsebuje
    UPORABNIK ||--o{ REZERVACIJA : ustvari
    REZERVACIJA ||--o| ZASEDENOST : zasede
    UPORABNIK {
        string uid PK
        string ime
        string priimek
        string email
        string vloga
        timestamp ustvarjeno
    }
    TEREN {
        string id PK
        string ime
        string sport
        int maxIgralcev
        boolean aktiven
        timestamp ustvarjeno
    }
    DELOVNI_CAS {
        int_array dnevi
        int odpiranje
        int zapiranje
        int cena
    }
    ZAPORA {
        string id PK
        string tip
        string datum
        int_array dnevi
        int_array ure
        string razlog
    }
    REZERVACIJA {
        string id PK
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
    }
    ZASEDENOST {
        string id PK
        string terenId FK
        string datum
        int ura
    }
```

### Uporabnik (`uporabniki/{uid}`)

| Atribut | Tip | Opis |
|---|---|---|
| uid | string | ID dokumenta, enak Firebase Authentication UID |
| ime | string | Ime uporabnika |
| priimek | string | Priimek uporabnika |
| email | string | E-pošta računa |
| vloga | string | igralec ali upravljalec |
| ustvarjeno | timestamp | Čas registracije |

Profil `igralca` nastane ob registraciji; profil `upravljalca` pripravi `operater`. Manjkajoč profil ne dovoljuje dostopa do zaščitenih podatkov. Uporabnik ne more spremeniti svoje vloge.

### Teren (`tereni/{terenId}`)

| Atribut | Tip | Opis |
|---|---|---|
| id | string | ID dokumenta, npr. tenis_1 |
| ime | string | Prikazno ime |
| sport | string | tenis, padel, squash, badminton |
| maxIgralcev | int | Največje število igralcev |
| aktiven | bool | Ali je teren v ponudbi |
| delovniCas | array of maps | Tedenski urnik |
| ustvarjeno | timestamp | Čas nastanka |

### Delovni čas (vdelan v teren)

| Atribut | Tip | Opis |
|---|---|---|
| dnevi | array of int | Dnevi 1–7, ponedeljek–nedelja |
| odpiranje | int | Prva ura, 0–23 |
| zapiranje | int | Konec zadnjega termina, 1–24 |
| cena | int | Cena enournega termina v centih, večja od 0 |

Vsak dan nastopa največ enkrat. Če dan manjka, je teren zaprt. Velja odpiranje < zapiranje.

```json
[
  {"dnevi":[1,2,3,4,5],"odpiranje":8,"zapiranje":22,"cena":1500},
  {"dnevi":[6,7],"odpiranje":10,"zapiranje":20,"cena":2000}
]
```

### Zapora (`tereni/{terenId}/zapore/{zaporaId}`)

| Atribut | Tip | Opis |
|---|---|---|
| id | string | Npr. 2026-12-25_vzdrzevanje ali ponavljajoca_odmor |
| tip | string | enkratna ali ponavljajoca |
| datum | string ali null | YYYY-MM-DD za enkratno zaporo |
| dnevi | array of int | Dnevi ponavljanja; pri enkratni zapori prazen seznam |
| ure | array of int | Začetne ure blokiranih terminov, 0–23 |
| razlog | string ali null | Opis zapore |

Več zapor na isti dan se združi z unijo ur. Opisni ID mora biti unikaten znotraj terena; ob konfliktu se doda pripona. ID ni vir datuma. Zapora ne sme samodejno izbrisati obstoječih rezervacij; operater mora pred spremembo preveriti konflikte.

### Rezervacija (`rezervacije/{terenId}_{datum}_{ura}`)

| Atribut | Tip | Opis |
|---|---|---|
| id | string | Deterministični ID termina |
| terenId | string | ID terena |
| terenIme, sport | string | Kopija podatkov terena |
| datum | string | Lokalni datum centra YYYY-MM-DD |
| ura | int | Lokalna začetna ura |
| zacetek | timestamp | Absolutni čas začetka, izračunan na strežniku |
| igralecId | string | UID lastnika |
| igralecIme | string | Ime za upravljalca |
| cena | int | Cena ob rezervaciji v centih |
| status | string | aktivna ali odpovedana |
| ustvarjeno | timestamp | Čas rezervacije |
| odpovedano | timestamp ali null | Čas odpovedi |

### Zasedenost (`zasedenost/{terenId}_{datum}_{ura}`)

| Atribut | Tip | Opis |
|---|---|---|
| id | string | Enak ID-ju termina |
| terenId | string | ID terena |
| datum | string | Lokalni datum |
| ura | int | Začetna ura |

Dokument obstaja samo za aktivno rezervacijo in ne vsebuje osebnih podatkov. Igralci berejo zasedenost in svoje rezervacije, upravljalec vse rezervacije. Transakcija ustvari rezervacijo in zasedenost skupaj; odpoved spremeni status in odstrani zasedenost. Ponovna rezervacija prepiše odpovedani zapis, zato popolna zgodovina ni zagotovljena.

### Poizvedbe

| Zaslon | Poizvedba |
|---|---|
| Termini | tereni po sport in aktiven; zapore posameznega terena; zasedenost po datum |
| Moje rezervacije | rezervacije po igralecId, status in zacetek >= zdaj, urejeno po zacetek |
| Dnevni urnik | rezervacije po datum in status, snapshots() |

Za sestavljene poizvedbe se pripravijo potrebni indeksi. Firestore predpomnilnik ni avtoritativen vir razpoložljivosti. Rezervacija in odpoved zahtevata uspešno strežniško potrditev.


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

### 8.2 Rezervacija (ciljni potek)

```mermaid
sequenceDiagram
    actor I as Igralec
    participant A as Flutter
    participant F as Cloud Function
    participant D as Firestore
    I->>A: Potrdi termin
    A->>F: terenId, datum, ura
    F->>D: Preveri profil, teren in zapore
    F->>D: Transakcija rezervacije in zasedenosti
    alt Termin prost in veljaven
        D-->>F: Potrditev transakcije
        F-->>A: ID rezervacije
        A-->>I: Termin je rezerviran
    else Konflikt ali neveljaven termin
        F-->>A: Napaka
        A-->>I: Rezervacija ni uspela
    end
```

Brez povezave odjemalec ne potrdi rezervacije. Strežniško preverjanje in spremembe urnika morajo biti usklajeni; pri sočasnih spremembah zapor je potrebna dodatna zaščita, npr. verzija urnika, ki jo transakcija prebere.

### 8.3 Stanja rezervacije

```mermaid
stateDiagram-v2
    [*] --> aktivna: uspešna rezervacija
    aktivna --> odpovedana: pravočasna odpoved
    odpovedana --> aktivna: nova rezervacija istega termina
```

Zadnji prehod pomeni nov zapis rezervacije na istem ID-ju termina, ne ponovno aktiviranje stare rezervacije.

### 8.4 Algoritem izračuna prostih terminov

**Vhod:** teren, lokalni datum centra, delovni čas, zapore, zasedenost in trenutni čas. **Izhod:** seznam enournih terminov s statusom in ceno. Firestore hrani sezname, Dart lahko za računanje uporablja bitmaske.

- Dan v tednu d predstavlja bit d − 1 (ponedeljek 0, nedelja 6). Maska delovnikov je 31, vikenda 96.
- Ura h predstavlja bit h, od 0 do 23.
- Maska delovnega časa vsebuje ure od odpiranja do zapiranja brez končne ure.
- Maska zapor je unija vseh veljavnih enkratnih in ponavljajočih se zapor.
- Maska zasedenosti vsebuje aktivno rezervirane ure; maska preteklih terminov vsebuje ure, katerih začetek ni več v prihodnosti.

```text
prosti = delovni & ~(zapore | zasedeni | pretekli)
```

Primer: teren je odprt od 8 do 14, zapora velja ob 12, rezervacija ob 10. Za prihodnji dan so prosti termini 8, 9, 11 in 13.

Robni primeri: neaktiven teren, manjkajoč urnik, prekrivajoči se urniki (neveljavni podatki), več zapor, popolna zasedenost in sprememba časovnega pasu naprave. Pri prehodu na poletni/zimski čas se neobstoječe ali dvoumne lokalne ure ne ponujajo; običajni urniki se začnejo po teh urah. Odjemalski izračun je namenjen prikazu, strežnik ponovno preveri pogoje ob rezervaciji.

---

## 9. Sledljivost

‹Tabelo posodabljajte med razvojem. Na zagovoru po njej pregledamo, kaj deluje. Zgodba je »narejena« šele, ko so njeni scenariji preverjeni.›

| Zgodba | Prioriteta | Zasloni | Preverjanje | Stanje |
|---|---|---|---|---|
| US-01 |	Must | Registracija | Ročni  test po scenarijih |	V delu |
| US-02	| Must | Prijava | Ročni test po scenarijih | V delu |
| US-03	| Must | Termini | Ročni test po scenarijih | V delu |
| US-04 | Must | Povzetek rezervacije | Ročni test po scenarijih | Načrtovano |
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
| 0.7 | 2026-12-12 | Ciljni model urnikov in zapor, ločena zasedenost, načrt strežniškega preverjanja, arhitektura in algoritmi. |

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