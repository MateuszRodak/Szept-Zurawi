# Stan przekazania • 24.12.2026

Zadania • realm.gd i interface.gd uzgadniają dostępność Dzwonu po „Sygnale z ruin” i meldunku po „Złamanej klamrze”. Malwa przyjmuje dwa krwawniki za posiłek po jawnym przyjęciu zadania. W quest_markers.gd pozostały same ikony. Numerację fabuły nadal wyznacza STORY_ORDER. PASS check_intro (także starszy stan v5, pełna torba i błąd zapisu), check_interactions, check_square, check_crosscut, check_renewal, check_storage, check_keeper i check_realm. Przeszły tools/shared_hp.sh --quest-targets oraz tools/reaction.sh z --start-quests, --herbs, --votive, --task-list i --living. Obejrzano rozmowy i miętę. Następnie oceń w zwykłej grze moment odblokowania Dzwonu i czytelność samych ikon.

Bestiariusz • 9 wpisów według species i 18 niezależnych efektów według imprints. PPM na jaju w torbie → Wytop. Serwer zapisuje odkrycie i zachowuje jajo. PASS check_bestiary, check_discovery, check_echoes, check_keeper, check_square, check_threat oraz tools/shared_hp.sh z --book i bez opcji. Obejrzano pusty bestiariusz, style, kartę po zabójstwie, okno wytopu i pierwszą cechę. Sprawdzono migrację na przygotowanym zapisie. Wcześniejsze wersje nie rejestrowały wytopu. Następnie oceń tempo odkrywania efektów w zwykłej grze.

Zadania i zagrożenie • interface.gd i valley.gd pokazują kategorie przed przyjęciem oraz kolor poziomu dla każdego gracza. Serwer w realm.gd ustala wspólne HP z HP_PER_LEVEL_PERCENT=10. PASS check_threat, check_interactions, check_focus, check_mine i check_renewal. W tools/shared_hp.sh klienci na poziomach 1 i 6 widzieli po trafieniu 438/448 HP. Sprawdzono rozmowy, oferty, znaczniki i panel celu na zrzutach z --task-list, --orders, --votive, --foundry i próby dwóch klientów. Następnie oceń długość walk w grupie o różnych poziomach.

Linux Mint 22.2 • pełne środowisko lokalne z Godot 4.8 stable i Blenderem 4.5.18 LTS. PASS bootstrap.sh --offline --full, import, otwarcie 11 oczyszczonych BLEND, check_living.gd, edytor, play.sh na pustych danych i tools/reaction.sh (interakcja i --foundry). Obejrzano hutę. Serwer po zamknięciu klienta zwolnił port 31875. Zapisy pozostają oddzielne.

Gra ma pięć połączonych regionów, lokalny multiplayer, rozwój postaci i profesji, warsztat, magazyn, bestiariusz, Żurawity i jaja echa. Ostatnia zmiana świata (e5f8880) przeniosła pomnik i księgę do zachodniego lasu ruin. Historię wcześniejszych etapów zawierają CHANGELOG.md i Git.

Repozytorium publiczne MateuszRodak/Szept-Zurawi. Po commicie wykonaj zwykły push według AGENTS.md.

Potwory korzystają z cech i stałych bonusów opisanych w GAME_DESIGN.md. Nowe jaja losują jeden efekt. Kowadło zużywa materiał także po porażce. Przeszły check_temper, check_square, check_echoes, check_sigils i tools/reaction.sh --book. Sprawdzono wygląd karty bestiariusza. Do oceny w grze pozostają koszt +9 i kombinacje dwóch jaj.

Druga strefa kopalni • Hex.HAUL prowadzi od zachodniego wyciągu przez przodek do huty. Model Bloomery generuje blender/scripts/goblin_foundry.py. PASS check_mine oraz tools/reaction.sh --foundry i --foundry --pit. Po ostrzeżeniu MTU migawki pomijają pola zgodne z początkowym stanem potworów. Klient i serwer wymagają tej samej wersji. Obejrzano obie komory. Pozostaje ocena balansu przy kilku graczach.

Kopalnia • styl Górnicy (indeks 8), Odprysk (26), osobne patrole Sztygarów, rozjazd, nowa huta i pomost. Modele generuje pit_workshop.py. PASS check_mine.gd (w tym wejście bez skoku) i tools/reaction.sh --foundry, także --junction i --west. Obejrzano trzy ujęcia. Do oceny w grze walka z drugim Sztygarem przy zachodnich torach.

Otoczenie kuźni i kopalni • modele z blender/scripts/pit_fire.py, lokalne światła w pit_fire.gd. PASS check_mine, check_trades oraz tools/reaction.sh z --yards, --foundry, --foundry --haul i --foundry --west. Obejrzano ujęcia miasta i kopalni. W trzech miejscach kopalni aktywne były 4 z 16 efektów. Bez pomiaru różnicy FPS.
