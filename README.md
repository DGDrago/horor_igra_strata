# Amulet of the Dead Bride

Izometrijska horor igra u HTML-u i JavaScriptu koju je napisao lokalni jezični model Strata 177B+vis. Junak Edmund u dvorcu od 40 soba skuplja osam dijelova amuleta, izbjegava zamke, vampire, duhove i zombije i na kraju budi uspavanu nevjestu.

*An isometric horror game in HTML and JavaScript written by local language models: a first version by Qwen4-35B-A3B (llama.cpp), then fixed and extended by Qwen3.8-Flash-Next 177B running in Strata. Run `pokreni_igru.bat` on Windows, or `python -m http.server 8000` in this folder and open http://localhost:8000/.*

## Pokretanje

Potrebni su Python 3 ([python.org](https://www.python.org/downloads/)) i moderan preglednik (Chrome, Edge, Firefox).

**Windows:** dvoklik na `pokreni_igru.bat`. Skripta u ovoj mapi pokreće lokalni web server na priključku 8000 i otvara http://localhost:8000/ u zadanom pregledniku. Igra radi dok je otvoren prozor servera, a zatvaranjem prozora server se gasi.

**Ručno (Windows, macOS, Linux):** otvorite terminal u ovoj mapi i upišite

```
python -m http.server 8000
```

pa u pregledniku otvorite http://localhost:8000/.

Igra se ne može pokrenuti dvoklikom na `index.html`, jer preglednici stranici otvorenoj s diska (`file://`) ne dopuštaju učitavanje `castle.json` i datoteka iz mape `assets`. Ako je priključak 8000 zauzet, u naredbi (i u `.bat` datoteci) promijenite broj, npr. u 8001.

### Kontrole

| Tipka | Radnja |
|---|---|
| strelice ili WASD | hodanje u 8 smjerova |
| razmaknica | skok |
| E / Q / F | uzmi predmet / ispusti odabrani predmet / upotrijebi odabrani predmet |
| 1-3 | odabir mjesta u inventaru |
| M | karta posjećenih soba |
| N / B | glazba / zvučni efekti uključeni ili isključeni |
| Esc | pauza |

## Kako je igra nastala

- Igra je dio testa lokalnih jezičnih modela za Bug.hr. Svi natjecatelji dobili su istu specifikaciju (`SPEC.md`), isti raspored dvorca (`castle.json`) i isti paket grafike i zvuka (`assets/`).
- Igra je nastala u dva koraka na stolnom računalu s grafičkom karticom RTX 4080, u agentskom alatu OpenCode:
  1. **Qwen4-35B-A3B** (llama.cpp) napisao je prvu cjelovitu verziju po specifikaciji, 18. i 19. prosinca 2026. (`index.html` od oko 63 KB i 1.560 redaka).
  2. **Qwen3.8-Flash-Next 177B** (kvantizacija IQ3_XXS, pokrenut u Strati, s vidom) preuzeo je tu verziju i u šest sesija, 19. i 20. prosinca 2026., ispravljao greške i dograđivao je prema popisima s igranja i snimkama zaslona. Konačni `index.html` ima oko 114 KB i 2.400 redaka; oko 80 % dužih redaka iz Qwen4 verzije ostalo je nepromijenjeno i čine otprilike polovicu konačnog koda.
- `STATUS.md` i `status2.md` do `status5.md` bilješke su koje je model sam vodio između sesija. `bug list.md`, `bug list.txt` i `Pitanja.md` popisi su grešaka i pitanja s igranja, koje je model zatim ispravljao.
- Cijela igra je u jednoj datoteci, `index.html`, bez vanjskih biblioteka.

## Licenca

**Kod i dokumenti** (`index.html`, `castle.json`, datoteke `.md` i `.txt` u glavnoj mapi, `pokreni_igru.bat`) objavljeni su pod licencom [The Unlicense](LICENSE), odnosno kao javno dobro: smijete ih koristiti, mijenjati i dijeliti bez ikakvih uvjeta.

**Grafika, zvuk, glazba i fontovi u mapi `assets/`** nisu naši i zadržavaju licence svojih autora, navedene u tablici ispod i u `assets/CREDITS.txt`. Većina je CC0, ali neki traže navođenje autora (CC-BY 3.0, OGA-BY 3.0, Reinerova licenca), a fontovi su pod licencom SIL OFL 1.1. Tko želi te resurse koristiti u vlastitom projektu, neka ih preuzme s izvornih stranica i poštuje njihove uvjete.

## Izvori resursa

### Grafika

| Što | Autor | Licenca | Izvor |
|---|---|---|---|
| Junak (T_thief), vampir (T_vlad), vampirica (T_darkprincess, prebojena), nevjesta (T_princess), duh (T_ghost, prebojen), zombi (T_green_zombie, prebojen), šišmiš (T_bat), plamen (T_flamewallflames), šiljci i rešetke (T_blocking_things), škrinje (T_chestcollection_iso), lijesovi i odar (T_sarkophag_iso), kugla sa šiljcima (T_rotating_spikebowl), baklje (Tfeuer), teksture poda i zidova (T_tiled_floor_iso, Tdungeonwall) | Reiner "Tiles" Prokein | besplatno i za komercijalnu upotrebu uz navođenje autora; sirove grafike ne smiju se dijeliti kao zaseban paket resursa ([uvjeti](https://www.reinerstilesets.de/lizenz/)) | [reinerstilesets.de](https://www.reinerstilesets.de) |
| Ikone predmeta, rešetka na vratima, pozadina naslovnog ekrana | izrađeno za ovaj test | CC0 | ovaj repozitorij |

### Fontovi

| Font | Autor | Licenca | Izvor |
|---|---|---|---|
| UnifrakturMaguntia | j. 'mach' wust, Peter Wiegel | SIL OFL 1.1 (`assets/fonts/OFL_UnifrakturMaguntia.txt`) | [Google Fonts](https://fonts.google.com/specimen/UnifrakturMaguntia) |
| IM FELL English | Igino Marini | SIL OFL 1.1 (`assets/fonts/OFL_IMFellEnglish.txt`) | [Google Fonts](https://fonts.google.com/specimen/IM+Fell+English) |

### Zvučni efekti

| Paket | Autor | Licenca | Izvor |
|---|---|---|---|
| 50 RPG Sound Effects (koraci, vrata, škrinja, predmeti) | Kenney | CC0 | [OpenGameArt](https://opengameart.org/content/50-rpg-sound-effects) |
| RPG Sound Pack (šapat duha, zamah, bočica, raspelo, rešetka) | artisticdude | CC0 | [OpenGameArt](https://opengameart.org/content/rpg-sound-pack) |
| Horror Hit Soundpack 1 (trzaji) | psychhead_ | CC0 | [OpenGameArt](https://opengameart.org/content/horror-hit-soundpack-1) |
| Horror Sound Effects Library (vriskovi, smijeh, zombiji, ambijent, jinglovi) | Little Robot Sound Factory | CC-BY 3.0 | [OpenGameArt](https://opengameart.org/content/horror-sound-effects-library), [littlerobotsoundfactory.com](https://www.littlerobotsoundfactory.com) |
| Vatra, klizanje kamena, siktanje vampira, cvrkut šišmiša | izrađeno za ovaj test | CC0 | ovaj repozitorij |

### Glazba

| Datoteka | Skladba | Autor | Licenca | Izvor |
|---|---|---|---|---|
| `music/title.ogg` | Beyond Redemption (Dark Solemn Choral with Organ) | ISAo | OGA-BY 3.0 | [OpenGameArt](https://opengameart.org/content/dark-solemn-choral-with-organ) |
| `music/castle.ogg` | Kokopelli's Graveyard Theme | CleytonKauffman | CC0 | [OpenGameArt](https://opengameart.org/content/kokopellis-graveyard-theme) |
| `music/crypt.ogg` | Cathedral in the forest | congusbongus | CC0 | [OpenGameArt](https://opengameart.org/content/cathedral-in-the-forest-ambient-loop) |
| `music/alternative.ogg` | Horror Loop | TinyWorlds | CC0 | [OpenGameArt](https://opengameart.org/content/horror-loop) |

Svi zvukovi i glazba pretvoreni su u Ogg Vorbis i ujednačeni po glasnoći. Sprajtovi su iz izvornih BMP sličica složeni u listove (`assets/manifest.json` opisuje veličinu sličica, sidrišta i animacije).
