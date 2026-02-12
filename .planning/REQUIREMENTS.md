# Requirements: Casino Game iOS

**Defined:** 2026-02-12
**Core Value:** Satysfakcjonujące, dopracowane doświadczenie automatu — płynne animacje, nagradzający feedback (haptic, wizualny), compelling lobby zachęcające do próbowania każdej maszyny.

## v1 Requirements

### Lobby

- [ ] **LOBBY-01**: Użytkownik widzi siatkę kart z podglądem wszystkich automatów (ikona, nazwa, opis)
- [ ] **LOBBY-02**: Użytkownik może wybrać automat i przejść do gry
- [ ] **LOBBY-03**: Użytkownik widzi swoje saldo monet w nagłówku lobby
- [ ] **LOBBY-04**: Użytkownik może wrócić z gry do lobby

### Automat - Mechanika

- [ ] **SLOT-01**: Użytkownik może kręcić automatem jednym tapnięciem przycisku Spin
- [ ] **SLOT-02**: Bębny animują się z losowym przeskakiwaniem symboli przed zatrzymaniem
- [ ] **SLOT-03**: Bębny zatrzymują się sekwencyjnie (staggered stops) dla budowania napięcia
- [ ] **SLOT-04**: System wykrywa wygrane na liniach poziomych
- [ ] **SLOT-05**: System wykrywa wygrane na liniach ukośnych
- [ ] **SLOT-06**: Różne mnożniki w zależności od rzadkości symbolu
- [ ] **SLOT-07**: Symbole Wild zastępują dowolny standardowy symbol
- [ ] **SLOT-08**: Symbole Scatter uruchamiają bonusowe funkcje
- [ ] **SLOT-09**: Tryb Quick Spin przyspiesza animacje dla doświadczonych graczy

### Gry

- [ ] **GAME-01**: 7-8 różnych automatów z unikalnymi motywami (SF Symbols)
- [ ] **GAME-02**: Gry z siatką 3x3 (klasyczne, ~5 paylines)
- [ ] **GAME-03**: Gry z siatką 5x3 (standardowe, 10-25 paylines)
- [ ] **GAME-04**: Gry z siatką 4x4 (unikalne, 15-20 paylines)
- [ ] **GAME-05**: Każda gra ma unikatowy zestaw symboli i kolorystykę

### Ekonomia

- [ ] **ECON-01**: Startowy balans 10 000 wirtualnych monet
- [ ] **ECON-02**: Saldo zapisuje się w pamięci telefonu (@AppStorage)
- [ ] **ECON-03**: Użytkownik może zmieniać stawkę (bet) przed każdym spinem
- [ ] **ECON-04**: Codzienny bonus — darmowe monety raz na 24h
- [ ] **ECON-05**: Ratunkowe monety gdy saldo spadnie do zera
- [ ] **ECON-06**: Streak bonusy — mnożniki za kolejne dni logowania (3/7/14 dni)

### Efekty wizualne

- [ ] **VFX-01**: Tło Deep Navy (#001d3d) z gradientem Gold/Orange na przyciskach
- [ ] **VFX-02**: Zaokrąglone kontenery z efektem szkła (Materials)
- [ ] **VFX-03**: Neonowe akcenty podkreślające zwycięskie linie
- [ ] **VFX-04**: Animacja licznika monet przy wygranej (rolling counter)
- [ ] **VFX-05**: Efekty cząsteczkowe przy wygranych (confetti, coin burst)
- [ ] **VFX-06**: Tiery wygranych — Small/Big/Mega/Jackpot z eskalującymi efektami
- [ ] **VFX-07**: Elegancka typografia pasująca do estetyki kasyna

### Feedback

- [ ] **FEED-01**: Haptic feedback przy spinie (wibracja startu)
- [ ] **FEED-02**: Haptic feedback przy wygranej (eskalujący z wielkością wygranej)
- [ ] **FEED-03**: Haptic feedback przy zmianie stawki

## v2 Requirements

### Progresja

- **PROG-01**: Achievements / odznaki per gra
- **PROG-02**: Bonus round variations (unikalne per automat)
- **PROG-03**: System odblokowywania gier progresywnie

## Out of Scope

| Feature | Reason |
|---------|--------|
| Prawdziwe pieniądze / IAP | Social casino only — brak prawdziwych pieniędzy |
| Multiplayer / online | Single-player, brak backendu |
| Backend / serwer | Wszystko lokalne, @AppStorage |
| Leaderboardy / Game Center | Nie potrzebne w v1 |
| Dźwięki audio (pliki) | Haptic feedback only, zero bundled audio |
| Turnieje | Wymaga infrastruktury online |
| VIP / leveling system | Zbyt skomplikowane dla 7-8 gier |

## Traceability

| Requirement | Phase | Status |
|-------------|-------|--------|
| LOBBY-01 | — | Pending |
| LOBBY-02 | — | Pending |
| LOBBY-03 | — | Pending |
| LOBBY-04 | — | Pending |
| SLOT-01 | — | Pending |
| SLOT-02 | — | Pending |
| SLOT-03 | — | Pending |
| SLOT-04 | — | Pending |
| SLOT-05 | — | Pending |
| SLOT-06 | — | Pending |
| SLOT-07 | — | Pending |
| SLOT-08 | — | Pending |
| SLOT-09 | — | Pending |
| GAME-01 | — | Pending |
| GAME-02 | — | Pending |
| GAME-03 | — | Pending |
| GAME-04 | — | Pending |
| GAME-05 | — | Pending |
| ECON-01 | — | Pending |
| ECON-02 | — | Pending |
| ECON-03 | — | Pending |
| ECON-04 | — | Pending |
| ECON-05 | — | Pending |
| ECON-06 | — | Pending |
| VFX-01 | — | Pending |
| VFX-02 | — | Pending |
| VFX-03 | — | Pending |
| VFX-04 | — | Pending |
| VFX-05 | — | Pending |
| VFX-06 | — | Pending |
| VFX-07 | — | Pending |
| FEED-01 | — | Pending |
| FEED-02 | — | Pending |
| FEED-03 | — | Pending |

**Coverage:**
- v1 requirements: 34 total
- Mapped to phases: 0
- Unmapped: 34

---
*Requirements defined: 2026-02-12*
*Last updated: 2026-02-12 after initial definition*
