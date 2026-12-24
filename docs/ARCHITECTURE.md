# Mapa kodu

Punktem startu jest game/project.godot → scenes/Valley.tscn → scripts/valley.gd. Poniższe nazwy odnoszą się do game/scripts. Jedna baza kodu obsługuje klienta, serwer (--server) i próby (--probe). Łączność ENet na pętli lokalnej. Klient przesyła intencje. Przed zmianą kontraktu sprawdź odbiorcę, migawki, zapis i UI.

| Obszar | Gdzie zacząć |
|---|---|
| Serwer | realm.gd dziedziczy po trades.gd, ten po pack.gd. Od interakcji i walki przejdź do profesji, następnie własności przedmiotów i zapisu. |
| Postać | pack.gd obsługuje wczytanie, migracje, przeliczenie statystyk i save_user. Pliki hero-*.json zależą od skrótu klucza profilu. Zachowaj identyfikatory, domyślne pola starych zapisów i atomowy zapis przez plik tymczasowy. |
| Przedmioty | catalog.gd definiuje stabilne indeksy i statystyki. forge.gd zawiera ofertę. resources.gd zawiera zasoby i przetwarzanie. production.gd rozlicza drzewo. storage.gd obsługuje widok magazynu. |
| Walka | motor.gd, realm.gd, threat.gd, bestiary.gd. Oddziel geometrię trafienia od widoczności zależnej od wiedzy danej postaci. |
| Obraz i UI | view.gd, avatar.gd, atmosphere.gd, village_fx.gd i interface.gd. Przy zmianach własnoręcznie rysowanych kontrolek sprawdź także obszary kliknięć i warstwy. |

## Świat

hex.gd definiuje współrzędne osiowe, promień 68, komórki CELLS, połączenia LINKS i punkty orientacyjne. Zachowaj kolejność istniejących ID.

| ID | Współrzędne | Region | Sąsiednie przejścia |
|---|---|---|---|
| 0 | 0,0 | Dolina Mgieł z osadą i bezpieczną sztolnią | 1, 2, 3 |
| 1 | 0,1 | Zimowa kraina z wieżą Witosza | 0 |
| 2 | −1,0 | Nawiedzona kopalnia z jeziorem i komorą kryształów | 0 |
| 3 | 0,−1 | Kraina Ruin z zachodnim pomnikiem | 0 przez łuk dwóch strażników, 4 przez bramę |
| 4 | 0,−2 | Plac Zamkowy | 3 |

Nowe ID dopisuj na końcu. Zgraj przejścia, geometrię terrain.gd, routes.gd, kolizje, listy zasobów, scenografię, atmosferę i mapę. Zweryfikuj dojście oraz powrót po odrodzeniu strażników.

regions.gd przygotowuje sąsiedztwo lokalnie. Odłączone fragmenty pozostają w pamięci, przy presji RAM zwalniany jest najstarszy zbędny fragment. Serwer uwzględnia wszystkich graczy. Stan zasobów, odnowienia i łupy muszą przetrwać zmianę aktywnego regionu.

## Zadania

W `pack.gd` kolejność `STORY_ORDER` służy do wyboru następnego kroku i numerowania przez `story_title`. Wstawiaj do tej listy stabilne ID kroków w kolejności fabuły. Zachowaj istniejące indeksy danych i liczników `quests` oraz ID epilogu `STORY_END`. Numer widoczny w UI nie trafia do zapisu. `STORY_HUNTS` łączy etap z gatunkiem dla serwera, dziennika i oznaczeń w świecie.

Klient w `quest_markers.gd` wyznacza brakujące cele z prywatnego stanu postaci, ofert `T.order` i drzewa produkcji. Zasoby i łupy korzystają z ID przedmiotu, polowania z klucza `-(gatunek + 1)`. Inne obiekty rejestruj przez `terrain.gd::quest_prop` i powiąż klucz z aktywnym etapem w `resolve`. `refresh` śledzi dostępne modele w pobliżu i zarządza wyłącznie ikonami Sprite3D. Materiały modeli pozostają bez zmian. O zaliczeniu celu decyduje serwer.

Definicje zadań pobocznych w `realm.gd` (`SIDE_QUESTS`) wskazują NPC, próg fabuły oraz etap oddania. `side_stage` zwraca −1 przed odblokowaniem, zachowując stan w zapisie v5. Serwer i klient używają tej reguły w rozmowach, dzienniku i świecie. Malwa korzysta z receptury `MEALS`. Serwer zatwierdza pobranie materiałów, wydanie posiłku i postęp w jednym zapisie. Stan `herbal` trafia do klienta razem z torbą i magazynem.

## Testy zależne od zmiany

Dla dostępności zadań uruchom `check_intro.gd`, `check_square.gd` i `check_crosscut.gd`. Próby `tools/reaction.sh --start-quests` i `tools/reaction.sh --herbs` sprawdzają pierwszą rozmowę z Mirostem oraz przyjęcie, brakujące zioło i odbiór nagrody u Malwy.

Zadania sprawdzają `check_interactions.gd` oraz `tools/shared_hp.sh --quest-targets` z dwiema postaciami przy tym samym krzaku. Dla rozmowy, dziennika i dzwonu użyj kolejno `tools/reaction.sh --task-list`, `tools/reaction.sh --orders --journal-review` i `tools/reaction.sh --votive` na osobnych danych.

Bestiariusz korzysta z osobnych liczników zwycięstw `species` i mistrzostwa `bestiary`. W zapisie v5 pole `imprints` zawiera maskę efektów jaj, jeden bit na ID od `C.FIRST_IMPRINT`. W starszych zapisach brak maski oznacza brak potwierdzonego wytopu. Serwer przywraca brakujące liczniki tylko z jednoznacznych danych i wysyła odkrycia prywatnie. Uruchom `check_bestiary.gd` dla migracji i odmowy zapisu oraz `tools/shared_hp.sh --book` dla dwóch klientów, w tym obserwatora.

Po imporcie uruchamiaj wybraną próbę z katalogu głównego, np. `.local/godot --headless --path game -s res://scripts/check_regions.gd`. Sprawdź PASS, błędy i logi. Dla sterowania sprawdź check_focus.gd i tools/focus.sh. Dla widoków użyj odpowiedniej próby tools/reaction.sh (np. --votive dla pomnika) i obejrzyj kadr. Testy graficzne wymagają sesji graficznej. Przy zmianach zapisu użyj osobnego XDG_DATA_HOME dla wszystkich procesów testu. Sprawdź ponowne wczytanie, odmowę niedozwolonej operacji i brak duplikacji. Nie testuj na prywatnych zapisach.
