# Stan przekazania • 31.12.2026

Znaczniki, drwalstwo, dziennik i T1 • Wspólny punkt modelu i HUD wygładza ruch przeciwnika. Sześć sosen szadziowych wymaga poziomu 4 i daje po 22 PD. Dziennik otwiera aktywny Rozwój. Katalog obejmuje 53 definicje wyposażenia T1 wraz ze starszymi ID. PASS na danych tymczasowych w check_trades --winter-logging, check_interactions --equipment-journal oraz reaction.sh --winter-logging (odmowa i --cut), --equipment-journal, --snow-marker, --combat-markers (szkielet i --pounce). Obejrzano trafienie i atak bałwana, drzewo, pień, dziennik, porównanie broni i narzędzia.

Pas i bestiariusz • Pas wędrowca udostępnia dwie kieszenie. Serwer odsyła jaja z niedostępnych kieszeni do torby albo odrzuca zmianę wyposażenia. Starszy zapis z pełną torbą zachowuje jaja nieaktywne do odzyskania. Oba niedźwiedzie dzielą ataki i efekty, a karty atrybutów nie pokazują przełącznika odmian. PASS 17 testów Godota, echo-belt, catalogue i shared_hp --book na dwóch klientach. Obejrzano kieszenie przed założeniem pasa i po nim, kartę rodzaju oraz katalog.

Oddawanie zadań i leśne place • Po piątej przysłudze zgłoś się do Mirosta, przyjmij „Trzonek z przecinki” i oddaj Rucie dwie sosnowe kłody za Kilof ucznia. REPORTS w campaign.gd określa odbiorców raportów. Zapis v7 zachowuje narzędzia. Archiwum Miry stoi 16 m na wschód od dzwonu. PASS 28 testów Godot, w tym check_campaign, check_square i check_crosscut, 10 prób interfejsu, journey, shared_hp --quest-targets oraz verify_assets. Obejrzano rozmowy, dziennik, znaczniki i oba widoki w ruinach. Następnie oceń w zwykłej grze tempo powrotów do Żelisa i Mirosta.

Zadania i zagrożenie • interface.gd i valley.gd pokazują kategorie przed przyjęciem oraz kolor poziomu dla każdego gracza. Serwer w realm.gd ustala wspólne HP z HP_PER_LEVEL_PERCENT=10. PASS check_threat, check_interactions, check_focus, check_mine i check_renewal. W tools/shared_hp.sh klienci na poziomach 1 i 6 widzieli po trafieniu 438/448 HP. Sprawdzono rozmowy, oferty, znaczniki i panel celu na zrzutach z --task-list, --orders, --votive, --foundry i próby dwóch klientów. Następnie oceń długość walk w grupie o różnych poziomach.

Linux Mint 22.2 • pełne środowisko lokalne z Godot 4.8 stable i Blenderem 4.5.18 LTS. PASS bootstrap.sh --offline --full, import, otwarcie 11 oczyszczonych BLEND, check_living.gd, edytor, play.sh na pustych danych i tools/reaction.sh (interakcja i --foundry). Obejrzano hutę. Serwer po zamknięciu klienta zwolnił port 31875. Zapisy pozostają oddzielne.

Gra ma pięć połączonych regionów, lokalny multiplayer, rozwój postaci i profesji, warsztat, magazyn, bestiariusz, Żurawity i jaja echa. Historię wcześniejszych etapów zawierają CHANGELOG.md i Git.

Repozytorium publiczne MateuszRodak/Szept-Zurawi. Po commicie wykonaj zwykły push według AGENTS.md.

Potwory korzystają z cech i stałych bonusów opisanych w GAME_DESIGN.md. Nowe jaja losują jeden efekt. Kowadło zużywa materiał także po porażce. Przeszły check_temper, check_square, check_echoes, check_sigils i tools/reaction.sh --book. Sprawdzono wygląd karty bestiariusza. Do oceny w grze pozostają koszt +9 i kombinacje dwóch jaj.

Druga strefa kopalni • Hex.HAUL prowadzi od zachodniego wyciągu przez przodek do huty. Model Bloomery generuje blender/scripts/goblin_foundry.py. PASS check_mine oraz tools/reaction.sh --foundry i --foundry --pit. Po ostrzeżeniu MTU migawki pomijają pola zgodne z początkowym stanem potworów. Klient i serwer wymagają tej samej wersji. Obejrzano obie komory. Pozostaje ocena balansu przy kilku graczach.

Kopalnia • styl Górnicy (indeks 8), Odprysk (26), osobne patrole Sztygarów, rozjazd, nowa huta i pomost. Modele generuje pit_workshop.py. PASS check_mine.gd (w tym wejście bez skoku) i tools/reaction.sh --foundry, także --junction i --west. Obejrzano trzy ujęcia. Do oceny w grze walka z drugim Sztygarem przy zachodnich torach.

Otoczenie kuźni i kopalni • modele z blender/scripts/pit_fire.py, lokalne światła w pit_fire.gd. PASS check_mine, check_trades oraz tools/reaction.sh z --yards, --foundry, --foundry --haul i --foundry --west. Obejrzano ujęcia miasta i kopalni. W trzech miejscach kopalni aktywne były 4 z 16 efektów. Bez pomiaru różnicy FPS.
