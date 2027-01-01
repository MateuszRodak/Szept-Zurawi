# Mapa kodu

Punktem startu jest game/project.godot → scenes/Valley.tscn → scripts/valley.gd. Poniższe nazwy odnoszą się do game/scripts. Jedna baza kodu obsługuje klienta, serwer (--server) i próby (--probe). Łączność ENet na pętli lokalnej. Klient przesyła intencje. Przed zmianą kontraktu sprawdź odbiorcę, migawki, zapis i UI.

| Obszar | Gdzie zacząć |
|---|---|
| Serwer | realm.gd dziedziczy po trades.gd, ten po pack.gd, a pack.gd po campaign.gd. Od interakcji i walki przejdź do profesji, następnie własności przedmiotów i zapisu. |
| Postać | pack.gd obsługuje wczytanie, migracje, przeliczenie statystyk i save_user. Pliki hero-*.json zależą od skrótu klucza profilu. Zachowaj identyfikatory, domyślne pola starych zapisów i atomowy zapis przez plik tymczasowy. |
| Przedmioty | catalog.gd definiuje stabilne indeksy i statystyki. forge.gd zawiera ofertę. resources.gd zawiera zasoby i przetwarzanie. production.gd rozlicza drzewo. storage.gd obsługuje widok magazynu. |
| Walka | motor.gd, realm.gd, threat.gd, bestiary.gd. Serwer zamraża wielokąty ostrzeżeń i używa ich do trafień. Serwer wysyła pole ostrzegawcze tylko postaciom znającym dany ruch. |
| Obraz i UI | view.gd, avatar.gd, atmosphere.gd, village_fx.gd i interface.gd. Przy zmianach własnoręcznie rysowanych kontrolek sprawdź także obszary kliknięć i warstwy. |

## Panel postaci i rozmowy

Widok `hero` w `interface.gd` otwiera `hero_sheet.gd`. Karta korzysta ze wspólnego podglądu modelu, katalogu, ikon wyposażenia i serwerowej operacji `swap`. Styl i komponenty są w `atlas_style.gd`, a dane sekcji w `hero_stats.gd`. Kolejne parametry dodawaj do sekcji wraz z ikoną, jednostką i opisem źródeł. Kontenery ustalają położenie wierszy. Używaj migawki serwera, `C.build_stats`, obliczeń broni i `status_effects.gd`. Uwzględnij pola odświeżające widok po zmianie wartości.

`order` pobiera jeden wpis według ID rozmówcy. Zmiana rozmówcy albo utrata dostępu zamyka widok. Wypłatę weryfikuje serwer według dotychczasowego biletu. Nie dodawaj zleceń do `TAB_NAMES`. W Kuchni zachowaj indeksy `KITCHEN` i `MEALS`. Pojedyncze porcje trafiają do wspólnej listy po ID wyniku. Przy takim samym produkcie pierwszeństwo ma dostępna receptura profesji. Drzewo produkcji otwiera właściwy wiersz Kuchni.

Próby klienta na danych tymczasowych to `tools/reaction.sh --atlas-card`, `tools/reaction.sh --orders --dialogue`, `tools/reaction.sh --provisions --dialogue` oraz `tools/reaction.sh --task-list`.

## Profile lokalne i usuwanie postaci

Klient i serwer lokalny korzystają z tego samego katalogu danych Godota. `character_profiles.gd` buduje ścieżkę zapisu wyłącznie ze skrótu klucza profilu. Własność w grze lokalnej potwierdza znajomość klucza pasującego do imienia w `display.cfg`. Osoby korzystające z tego samego konta systemowego i katalogu danych mają dostęp do tej samej listy postaci.

W `valley.gd` serwer wiąże podgląd z połączeniem na dwie minuty i odczytuje zapisany poziom. Dla dawnego formatu odtwarza go z PD według wcześniejszych progów. Przed pierwszym wejściem postać ma poziom 1. Potwierdzenie jest jednorazowe. Serwer ponownie sprawdza właściciela, imię, poziom i brak aktywnej sesji. Zmiany dotyczą tylko plików o dozwolonych końcówkach i wpisów danego profilu. Przy błędzie podmiany rejestru serwer przywraca odłożone pliki. `roster_revision` chroni przed zapisaniem starej listy przez drugiego klienta. Klient i serwer na czas zapisu rezerwują rejestr przez utworzenie pustego katalogu `display.cfg.lock`. Jeśli po awarii katalog pozostał, przed jego usunięciem zamknij wszystkie procesy gry i sprawdź stan plików `.removing`. Pusta lista po usunięciu ostatniej postaci jest prawidłowa.

## Przygotowanie i przerywanie umiejętności

`player_skills.gd::LIBRARY` opisuje techniki postaci przez stabilne ID, typ, ikonę, teksty i właściwe parametry. `interface.gd::skill_pages` i `skill_details` budują z nich karty. Nie przypisuj umiejętności przez iterowanie biblioteki. Za dostęp odpowiadają osobno wybory slotów i wymagania poziomu w `catalog.gd`. Zachowuj kolejność zapisanych wyborów, nowe opcje dopisuj na końcu.

`catalog.gd::cast_rules` łączy definicje przygotowywanych umiejętności z `CAST_CLOCKS`. Dla nowego kanału podaj pole zegara, slot i pole terminu gotowości. W definicji umiejętności określ czas, odnowienie i komunikat. Ustaw niezależnie `movement` i `damage`. Ruch obejmuje kierunek, skok i stan w powietrzu. Obrót kamery nie wysyła intencji ruchu. Każde źródło obrażeń powinno przekazać faktyczną stratę HP do `apply_damage` po unikach i redukcjach.

Serwer uruchamia `begin_cast`, a `interrupt_cast` sprawdza przyczynę przerwania. `finish_cast` zeruje zegar i raz rozlicza wynik. Efekt umiejętności dodaj tylko w gałęzi sukcesu. `C.cast_cooldown` stosuje najpierw bieżącą redukcję postaci (`cooldown_reduction`, ułamek domyślnie 0), następnie przy przerwaniu mnożnik `INTERRUPTED_COOLDOWN` (0,30). Zapis zawiera termin gotowości. Wylogowanie przerywa trwające przygotowanie. Klient korzysta z zegarów serwera w migawkach HUD i awatara. Zwykłe zamachy bronią i prace przy zasobach mają osobne reguły.

Serwer przechowuje termin `brake_end`. Po wczytaniu przywraca tylko pozostały czas. Śmierć kasuje efekt, zachowując odnowienie. `build_stats` przelicza pancerz po pasywie i dodaje szybkość do premii z pasa. Zachowaj ułamek pancerza do rozliczenia trafienia. `modified_damage` skaluje cios z broni przed premiami warunkowymi. Ten sam rachunek obowiązuje w panelu C. Po zakończeniu odbuduj statystyki z aktualnego wyposażenia. Wspólny stan awatara na pozycji 19 przenosi ujemny czas do wybuchu, dodatni czas efektu albo zero. Zsynchronizuj wersje klienta i serwera.

### Próby na tymczasowych danych

Każdą komendę uruchamiaj z oddzielnym katalogiem danych. Do prób usuwania używaj tylko wygenerowanych profili.

```bash
XDG_DATA_HOME="$(mktemp -d)" .local/godot --headless --path game -s res://scripts/check_special.gd -- --brake
XDG_DATA_HOME="$(mktemp -d)" tools/shared_hp.sh --brake
XDG_DATA_HOME="$(mktemp -d)" .local/godot --headless --path game -s res://scripts/check_keeper.gd -- --removal
XDG_DATA_HOME="$(mktemp -d)" .local/godot --headless --path game -s res://scripts/check_keeper.gd -- --casts
XDG_DATA_HOME="$(mktemp -d)" tools/reaction.sh --delete-test
XDG_DATA_HOME="$(mktemp -d)" tools/reaction.sh --cast-test
XDG_DATA_HOME="$(mktemp -d)" tools/reaction.sh --cast-test --damage
XDG_DATA_HOME="$(mktemp -d)" tools/reaction.sh --cast-test --complete
```

## Świat

hex.gd definiuje współrzędne osiowe, promień 68, komórki CELLS, połączenia LINKS i punkty orientacyjne. Zachowaj kolejność istniejących ID.

| ID | Współrzędne | Region | Sąsiednie przejścia |
|---|---|---|---|
| 0 | 0,0 | Dolina Mgieł z osadą i bezpieczną sztolnią | 1, 2, 3, 5 |
| 1 | 0,1 | Zimowa kraina z wieżą Witosza | 0 |
| 2 | −1,0 | Nawiedzona kopalnia z jeziorem i komorą kryształów | 0 |
| 3 | 0,−1 | Kraina Ruin z zachodnim pomnikiem | 0 przez łuk dwóch strażników, 4 przez bramę |
| 4 | 0,−2 | Plac Zamkowy | 3 |
| 5 | −1,1 | Grzęzawisko | 0 przez obóz przy drodze do kopalni |

`Hex.BOG_GATE` leży przy X −49, Z 32,91. Oba materiały gruntu korzystają z `Marsh.blend_bank` wokół tego samego punktu. Odległość od ścieżki, szum i położenie względem granicy sterują mieszaniem podłoża. `banks` rozdziela roślinność według właściciela punktu. Mgłę mieszaj również od strony Doliny. Uwzględnij [granice biomów](ART_DIRECTION.md#granice-biomów) przy kolejnych połączeniach. Drogi i place w `BOG_TRAILS` oraz `BOG_CAMPS` są wspólne dla minimapy, terenu i patroli. `marsh.gd` buduje obóz, drogi, pomosty i las. Serwer i klient używają tego samego ziarna oraz wysokości, przeszkód i siatki nawigacji. Losowanie dekoracji nie może zmieniać kolizji. Płytkie rozlewiska są częścią powierzchni gruntu. `marsh_art.gd` współdzieli siatki dekoracji. Sprawdzaj też dekoracje sąsiadów i pogodę podczas doczytywania. Pominięcie `finale` jest zamierzone.

`valley.gd::compact_mobs` zachowuje indeksy całej obsady. Przesyła zmiany w regionie gracza i sąsiednich przy przejściach z zapasem względem doczytywania. Odległe patrole nie powiększają pakietu o swoje pozycje i animacje. Uruchamiaj zgodne wersje klienta i serwera.

Nowe ID dopisuj na końcu. Zgraj przejścia, geometrię terrain.gd, routes.gd, kolizje, listy zasobów, scenografię, atmosferę i mapę. Zweryfikuj dojście oraz powrót po odrodzeniu strażników.

regions.gd przygotowuje sąsiedztwo lokalnie. Odłączone fragmenty pozostają w pamięci, przy presji RAM zwalniany jest najstarszy zbędny fragment. Serwer uwzględnia wszystkich graczy. Stan zasobów, odnowienia i łupy muszą przetrwać zmianę aktywnego regionu.

### Klastry i limit poziomu

Przestrzegaj [zasad finałów](GAME_DESIGN.md#ukończenie-krain-i-poziom-postaci). Dopisuj definicje na końcu `hex.gd::CELLS`. Indeks jest trwałym ID. Tylko kraina startowa ma `start`. Opcjonalne `finale.steps` wymaga wszystkich kroków. Krok `story` sprawdza zamknięty etap o stabilnym ID, `field` wartość trwałego pola. Widoczność wskazówek mapy kontroluje `show` lub `after`. Nowy rodzaj warunku dodaj w `campaign.gd::finale_step`, wspólnym dla walidacji i prezentacji. Brak finału pozostawia obszar dostępnym do eksploracji.

`pack.gd` przechowuje odwiedziny w `regions`, unikatowe ukończenia w `completed`, a pierwszą aktywację Żurawitu w `orb_used`. Przy wczytaniu `unlock_regions` uznaje trwałe osiągnięcia. Osadzony Żurawit lub zachowane postępy jego rozwoju potwierdzają użycie. Bez takiego dowodu po dawnym wyjęciu trzeba ponownie go osadzić. Przy zmianie stanu finału użyj `save_milestone`. Dopiero udany zapis wysyła właścicielowi jednorazowe zdarzenie. Logowanie nie powtarza animacji.

Zapis v10 rozszerzono o opcjonalne pola. Zachowuj `level` niezależnie od `xp`. Serwer ogranicza nowe PD w `credit` do progu następnego poziomu względem wyższego z pułapu i zachowanego poziomu. `recalc` sprawdza łącznie PD oraz liczbę ukończeń. Progi `catalog.gd::XP` można wydłużać. Po ostatnim wpisie stosuj ostatni odstęp. Sprawdź `check_sigils.gd -- --clusters` oraz `tools/reaction.sh --keeper`.

### Wznowienie wyprawy

Po ruchu serwer w `regions.gd::remember_location` zachowuje ostatni punkt na podłożu i kierunek postaci. Podczas skoku pozostaje poprzedni punkt. Pole `location` od wersji v7 jest opcjonalne i zawiera `region`, `x`, `y`, `z` oraz `heading` w radianach. Śmierć czyści pozycję. Serwer zapisuje postać co 5 s oraz przy rozłączeniu. Przy wylogowaniu i zamknięciu okna klient czeka do 2 s na potwierdzenie zapisu. Usunięcie tymczasowego katalogu sesji przez `play.sh` pozwala serwerowi uruchomionemu przez skrypt zapisać pozostałych graczy przed zakończeniem procesu.

`valley.gd::join` wywołuje `regions.gd::restore_location` przed pierwszą migawką. Serwer sprawdza region, aktywuje okolicę, wyznacza wysokość z rzeczywistego podłoża i sprawdza nachylenie, kolizje kapsuły gracza oraz możliwość dojścia. W razie przeszkody szuka miejsca w tym samym regionie co 0,5 m do 6 m, z zachowaniem blokady przejścia. Przy braku bezpiecznego miejsca lub prawidłowych danych pozostaje punkt startowy w wiosce.

Sprawdź regiony przez `XDG_DATA_HOME="$(mktemp -d)" .local/godot --headless --path game -s res://scripts/check_regions.gd -- --position`. Skrypt `tools/check_position.sh` używa własnego tymczasowego katalogu, serwera próbnego na 127.0.0.1 i trzech sesji klienta do sprawdzenia zapisu, restartu i zerwania połączenia.

### Klasyfikacja przedmiotów, stosy i ikony

Przy zmianach katalogu stosuj [zasady wczesnego rozwoju](GAME_DESIGN.md#wczesny-etap-rozwoju) i [podział przedmiotów](GAME_DESIGN.md#kategorie-torby-i-magazynu). Usuń zbędne ścieżki poprzedniej mechaniki. Zachowuj tylko potrzebne zależności i chroń zapisy. Sprawdź odwołania do ID przed usunięciem definicji.

- `catalog.gd` przechowuje kolejność `Category`, etykiety i reprezentatywne ikony `CATEGORIES` oraz klasyfikator `category(k)`. Przy dodaniu kategorii uzupełnij te definicje. Oba panele buduje `interface.gd::category_tabs`. Przycisk kategorii korzysta z samej tekstury lub znaku zapytania przy ID 0. Ramka i cyfra tieru należą wyłącznie do ikon przedmiotów. Filtr `group` zawęża grupę materiałów w magazynie. Warunek `material(k)` określa możliwość depozytu, niezależnie od kategorii wyświetlania.
- Dla surowca profesji podaj poziom w `GATHER_TIERS`, dla składnika rzemiosła użyj `CRAFT_MATERIALS`. Specjalne łupy handlowe bez tieru umieszczaj w `TRADE_LOOT`. Pozostałe przedmioty materiałowe trafiają do „Nieznanych”. Przeglądaj je przed dodaniem receptur lub usunięciem. Poziom surowca pochodzi z katalogu niezależnie od źródła, rzadkości i wariantu. `interface.gd::draw_item` rysuje ikonę, rzymski numer z `MATERIAL_LEVELS`, ramkę z `TIER_COLORS` i ilość. Wywołuj `icon` lub `button_item` również w nowych panelach. Nie wypalaj oznaczeń w plikach PNG.
- `C.STACK_LIMIT` wynosi 200. O pojemności przedmiotu rozstrzyga `C.stack`. Serwerowy `pack.gd::give` sprawdza miejsce na całość, dopełnia stosy według dokładnego ID i tworzy kolejne. `split` oraz `discard` weryfikują `stack_token` i wersję ekwipunku. Token ma 6 bitów na indeks torby i 8 na ilość. Przed podniesieniem limitu powyżej 255 zmień format tokenu. `swap` łączy zgodne stosy. Zapisuj kopię stanu przed zatwierdzeniem.
- `stock` nadal przechowuje łączną ilość według ID. `storage.gd::layout_stacks` grupuje wpisy według `C.group`, pomija stosy poza widokiem i ponownie wykorzystuje przyciski. Każda kolumna ma oddzielny suwak. Przewijanie korzysta z przefiltrowanych list. Lewa kolumna pokazuje rzeczywisty podział torby. Transfer wskazuje ID i łączną ilość, a serwer sprawdza dostęp do magazynu, `stock_seq`, dostępność i pojemność torby.

### Efekty postaci i łup bałwanów

`valley.gd` przekazuje właścicielowi stan efektów serwera. `status_effects.gd::rows_for` korzysta z czasu migawki. W `TIMED` dodaj nazwę, ikonę, treść podpowiedzi i flagę `negative` pod kluczem stanu. Stan może zawierać czas lub słownik z `time`, opcjonalnym `stacks` i liczbą pozostałych impulsów `left`. Dla impulsów określ `interval`. `STACKED` wiąże liczniki aktywnych efektów jaj z terminami wygaśnięcia. HUD zawija każdy rząd i pomija efekty zakończone. Nie dodawaj zegarów po stronie klienta. Próba w grze `tools/reaction.sh --status-ui` sprawdza jednoczesne efekty i ich wygasanie.

W `catalog.gd` tabela `SNOW_DROPS` korzysta z niezależnych prawdopodobieństw `SNOW_SEAL_CHANCE` oraz `SNOW_ORB_CHANCE`. Przy kolejnej odmianie sprawdź jej tabelę. Próba `check_sigils.gd -- --snow` obejmuje losowanie, odbiór przy wolnej i pełnej torbie, użycie pieczęci i raport.

### Stanowiska profesji i tier wyposażenia

`resources.gd::STATIONS` opisuje identyfikatory, miejsca, krawędzie robocze i zasięgi. `T.station(index)` rozwiązuje stanowisko receptury. Dla Obróbki wpisz klucz w siódmym polu wiersza `MILL`. Kuchnia, narzędzia i przetop złomu mają przypisanie wspólne dla grupy. Identyfikator wykorzystują też wskazówki, znaczniki zadań i źródła w księdze.

Serwer wysyła listę dostępnych stanowisk. `trades.gd::station_access` sprawdza dystans, wysokość i przeszkody na początku i w każdym kroku pracy, również przed wypłatą. `realm.gd::action` sprawdza też usługi natychmiastowe i bezpośrednią obsługę u Ruty. Stan otwartego okna ani wybrana zakładka nie dają uprawnień. Przy dodawaniu receptury sprawdź obsługę z P, z planu produkcji i przez interakcję. Użyj `check_trades.gd -- --stations` oraz `tools/reaction.sh --station-ui`.

W `resources.gd::sites` dopisuj punkty na końcu, aby zachować indeksy wyczerpania zapisane w świecie. Pierwsze dwa pola to ID typu stanowiska i pozycja. Opcjonalne trzecie pole zawiera profil stanowiska. `gather_rule` nakłada go na parametry z `TYPES`. ID stanowisk 44 i 45 zachowują modele, czasy i progi dostępu. Próg, PD, liczbę kłód, czas pracy i odnowienie zimowej sosny ustawiaj w `WINTER_PINE`, a położenie w `WINTER_GROVES`. Wysokość podłoża, pnia i kolizji wyznacza wspólne `Hex.snow_height`. Klient i serwer korzystają z tego samego progu. Serwer sprawdza poziom i narzędzie na początku pracy oraz przed wypłatą.

Przy rozbudowie stosuj [reguły materiałów](GAME_DESIGN.md#poziomy-i-naturalne-odmiany-materiałów). `catalog.gd::material_level` odpowiada za poziom materiału i rzymski sufiks. Stare stosy sosny 44 zachowują ID jako Drewno I, dębu 45 jako Suche drewno I. Zachowano ich ceny. Mokre i żywiczne zajmują nowe ID 127 i 128. Magazyn rozszerza tablicę o zera. Oddzielaj fizyczne operacje na dokładnym ID (stos, sprzedaż, magazyn) od zapotrzebowania. `C.ingredients` rozwija ogólny składnik do rodziny, `C.supply` liczy zapas, `pack.gd::consume` pobiera z torby przed magazynem. Zlecenia zaliczają nowe czynności po aktywacji. Przy wymaganiu konkretnej odmiany użyj jej ID. Zachowaj stare indeksy receptur.

Dla materiałów objętych wariantami podaj w profilu dokładnie jedno `base` i jedno `variant`. Przy kolejnych gatunkach korzystaj z istniejących ID. `T.outputs` dostarcza oba do indeksu `sites_by_item`. Ogólne i szczegółowe cele mogą współistnieć na jednym stanowisku. Serwer w `trades.gd::work_tick` po walidacji i ustaleniu liczby sztuk wykonuje jeden rzut 1–100 dla całego uzysku. `resources.gd::material_for` wybiera wynik według poziomu sprzed naliczenia PD. Balans określają `VARIANT_PER_LEVEL` i `VARIANT_CAP`, niezależnie od `PROFESSION_CAP` i `extra_chance`. Używaj wylosowanego ID w wypłacie, odkryciach i zdarzeniu zbioru.

Grzyb I zachowuje ID 47 dawnego Borowika. `MUSHROOMS` obejmuje także ID 138–140. `BOLETE` i profile `MARSH_CAPS` wybierają wariant, a `CAP_BEDS` dokłada stanowiska na końcu listy. Kształt i kolor kapelusza wynikają z profilu. `terrain.gd::valley_trails` tworzy interaktywne skupiska na właściwym plastrze. Przy odroście zachowaj region i typ źródła, przelicz wysokość również przy wczytaniu pozycji. `regions.gd::patch` przenosi model także po doczytaniu plastra. Sprawdź `check_trades.gd -- --mushrooms` oraz `tools/reaction.sh --bog` na tymczasowych danych.

Ławice zachowują numery stanowisk, modele i czas pracy. Profile `PERCH`, `TROUT` i `CAVE_TROUT` wybierają odmianę. Typ łowiska 50 obejmuje dwa siedliska, dlatego odczytuj pełne stanowisko przez `T.gather_rule`. Stary okoń (49) staje się bazową rybą, pstrąg (50) złocistą. ID 132 i 133 to odmiany pasiasta i ciemnogrzbieta. `trades.gd::add` uogólnia starsze dostawy pstrąga do Iwa z zachowaniem ilości i wypłaty.

Łup po walce losuje `C.roll` z tabel przeciwnika. Osobno `realm.gd::defeat` przydziela szczątki uprawnionej postaci. `C.SKIN` wskazuje bazę, `C.SKIN_VARIANTS` jej jedyną specjalną odmianę. `T.gather_rule` i `T.outputs` dostarczają ten sam zestaw serwerowi i znacznikom. Zachowuj w wiedzy postaci źródło `skin:` tylko dla wylosowanego surowca. Przy wczytaniu usuń dawne wpisy skórowania dla ID 22, zachowując łup i dane z walki. ID 19 pozostaje bazową skórą.

Po zmianie materiałów sprawdź `T.recipe` (obróbka, kuchnia, narzędzia, przetop), `T.MEALS` (pojedyncze porcje w Kuchni), `Forge.RECIPES` oraz `Forge.costs`. Dla każdej pozycji potwierdź dostępność składników z działających stanowisk, łupów, sklepów lub osiągalnych receptur. Sprawdź liczniki, pobranie z torby i magazynu, znaczniki i teksty. Do kontroli futer służą filtry `-- --fur` w `check_production.gd`, `check_trades.gd` i `check_interactions.gd`. Filtry sprawdzają `check_storage.gd -- --categories` oraz `tools/reaction.sh --storage --categories`.

`Forge.costs(k,rank)` przyjmuje bieżący stopień i łączy materiał z `FINISH` oraz jedną porcję z `DISHES` dla docelowego +4 do +9. Ten sam koszt zasila listę składników, przycisk, powiadomienie o możliwości ulepszenia i śledzenie. Serwer `pack.gd::upgrade` sprawdza oba egzemplarze i pobiera koszt na kopii stanu przed losowaniem. Po udanym zapisie obowiązuje wynik próby wraz z wydatkiem. [Tabela potraw i progów](GAME_DESIGN.md#ulepszanie-wyposażenia).

W `catalog.gd` funkcja `equipment_tier` rozpoznaje przedmioty zakładane w slotach, narzędzia, Żurawity i jaja na pas. Zwraca zero dla przedmiotów poza wyposażeniem. Obecne modele mają `FIRST_LOCATION_TIER`. Przy kolejnych lokacjach wpisuj nowe stabilne ID sprzętu i ich tier do `EQUIPMENT_TIERS`. Wszystkie źródła korzystają z tej samej definicji. Tier nie zależy od bieżącego heksagonu gracza i nie wymaga migracji zapisów. `D[k][3]` określa rzadkość (`RARITY`), a `ranks` stopień ulepszenia. Próg oferty kowala `smith_tier` służy wyłącznie fabule.

## Zadania

`interface.gd::DEVELOPMENT_END` wiąże pola zadań rozwojowych z ich końcowymi stanami. `development_entries` grupuje wpisy według ukończenia, zachowując kolejność w grupach. Porównuj stan z wartością końcową przez równość. Pieczęć Witosza czeka na raport w stanie 3 i kończy się w stanie 2. `first_journal_tab` wybiera zakładkę przy otwarciu dziennika. Kolejność `STORY_ORDER` pozostaje niezależna.

`campaign.gd` to wspólny katalog reguł. `MAIN` przypisuje stabilnemu ID zdarzenie, cel, liczbę, nagrody i teksty. Nowemu krokowi nadaj kolejny wolny indeks na końcu danych, a jego ID wstaw do `STORY_ORDER` w wybranym miejscu. Zachowaj ID epilogu 6. `story_title` numeruje według pozycji. `next_story_step` omija zaliczone etapy. W warunkach używaj `passed` lub `story_target`, bo ID kroku nie określa kolejności. `HUNT_REGIONS` ogranicza cel do odpowiedniej krainy.

`LINES` grupuje zadania według indeksu mieszkańca. Wiersz określa zdarzenie, cel, liczbę, wymagany ukończony krok fabuły i teksty. `trust` przechowuje liczbę ukończonych próśb, a `errands` licznik bieżącej prośby (−1 przed przyjęciem). Zachowaj kolejność istniejących wierszy przy rozszerzaniu linii. `SERVICES` łączy klucz usługi z mieszkańcem i wymaganym krokiem. Wartość −1 w polu mieszkańca oznacza sam wymóg fabularny. `MILESTONES` i `FIRST_SERVICE` opisują odblokowania. `contracts` wymaga ukończenia całej linii.

Dla każdego celu terenowego dodaj w `REPORTS` ID zleceniodawcy i kwestię dialogową. Wyjątki to bezpośrednia rozmowa i odbiór narzędzia. `reporter` sprawdza licznik bieżącego kroku. `passed` wymaga również opuszczenia tego kroku. Żądanie `report` podaje NPC i stabilne ID etapu. `ready_side` dla dostaw sprawdza na bieżąco torbę i magazyn, dla innych próśb licznik zdarzeń. Dopiero oddanie podnosi zaufanie. Meldunek górników i pieczęć Witosza rozróżniają przyjęcie i oddanie przez oczekiwany stan zadania. `seal_ready` sprawdza torbę przy aktywnym zadaniu lub potwierdzenie wcześniejszego zużycia pieczęci. Serwer odbiera ją raz. Dodatkowe prośby po pełnej linii zaufania korzystają z `EXTRA_ERRANDS` z własnym indeksem zapisu. Alternatywy wyposażenia używają odrębnych ID katalogu. `ALTERNATE_WEAR` pozwala współdzielić model z inną paletą, `MOVEMENT_BONUS` zasila obliczenia ruchu klienta i serwera.

Przekazanie przedmiotu (`handover`) korzysta z `REPORTS` i opcjonalnego tekstu przycisku. `pack.gd::reconcile_story_items` przy wejściu w etap oraz wczytaniu postaci oznacza finał jako gotowy. Raport o dzwonie i „Oddaj pióro” mają osobne ID. Pełna torba przy odbiorze pióra od Żelisa pozostawia potwierdzenie w dzienniku. Usuwaj list po przekazaniu Żelisowi, a pióro po rozliczeniu finału. Wczytanie zakończonych etapów usuwa pozostałe kopie bez kolejnej wypłaty. Sprawdź `check_campaign.gd -- --feather` i `tools/reaction.sh --feather` na tymczasowych danych.

Serwer sprawdza właściciela, etap, położenie i warunki czynności. Żądanie `errand` zawiera ID NPC i znacznik etapu z bitem przyjęcia, więc powtórzenie nie przyjmuje automatycznie kolejnej prośby. `inspect` potwierdza oględziny przy stanowisku. `campaign_event` rozlicza postęp w stanie tej samej postaci co praca, dostawa lub walka. `commit_event` zapisuje kopię przed zatwierdzeniem transakcji. Pokonanie przeciwnika wykorzystuje dotychczasowe uczestnictwo w walce i zapis nagród. Prywatne dane w `valley.gd` obejmują postęp, stan zleceń i zasoby. Klient nie wysyła wyniku zadania.

### Zapis zleceń i materiałów

Serwer korzysta z jednego generatora `commissions.gd`. Nowy mieszkaniec potrzebuje stałego ID, pozycji i indywidualnej linii próśb. Nie dopisuj mu puli celów. `configure` indeksuje miejsca występowania, stanowiska i pozycje NPC. `pool` wybiera cele z danych postaci bez parametru zleceniodawcy. `options` odrzuca niewykonalne poziomy, a `draw` wybiera poziom, grupy czynności, cele, ilości i wypłatę. Wagi, kolory, przedziały ilości i ekonomię zmieniaj w stałych na początku modułu, zgodnie z [zasadami projektowymi](GAME_DESIGN.md#zlecenia).

Przy dodawaniu celu określ grupę, stabilny typ zdarzenia i ID celu, przedziały w `BANDS`, sposób prezentacji oraz jedno autorytatywne źródło postępu. Puste pasmo wyłącza dany poziom. Dla specjalnego wariantu przedział opisuje liczbę prób, którą mnożymy przez prawdopodobieństwo wariantu. Nie zmieniaj faktycznych szans zbioru. Poziom postaci ogranicza polowania z uwzględnieniem sufitu poziomu gracza. Sprawdzaj zwycięstwa w `species` i osiągalne siedliska. Odwiedzone regiony rejestruje `regions.gd::remember_location` na prawidłowym podłożu. Receptura wymaga czynnej usługi i osiągalnych składników, także po rozwinięciu półproduktów. Losowe projekty, które można utracić przed wykonaniem, nie są podstawą zobowiązania.

`Journal` należy do jednej postaci. Kluczem `rows` jest ID mieszkańca. Indeks zdarzenie + cel prowadzi bezpośrednio do otwartych liczników. Zdarzenie dotyka tylko pasujących wierszy, bez obecności NPC w scenie. Po ukończeniu celu usuń go z indeksu. Przy odczycie odbuduj indeks raz. Migawki prywatne zawierają wyłącznie zlecenia sąsiednich mieszkańców wyszukane po siatce przestrzennej w promieniu najdalszego odbioru z zapasem 2 m. `npc_markers.gd` ustala odległości, skalę i animację. `npc_marks` zwraca kategorie i stany odbiorów. `valley.gd` przekazuje je do wspólnego rzędu ikon z pozycją niezależną od kołysania modelu. `quest_markers.gd` współdzieli parametry odbioru z archiwum Miry. Nie kopiuj pełnego indeksu do projektów zmian torby ani pakietów sieciowych.

`realm.gd::defeat` zalicza rodzaj i odmianę uczestnikom walki. `trades.gd::work_tick` rozlicza pracę po udanym zbiorze lub produkcji. Przy połowach korzystaj z `species` profilu łowiska. `produce` rozlicza bezpośrednią produkcję u NPC. Tylko rzeczywisty odbiór z prywatnej sakiewki lub łąki zasila właściwe cele w `collect`. Pomijaj łup oczekujący przed aktywacją. Nie zasilaj zleceń z ogólnego `give`, stanu torby, podglądu receptury ani polecenia klienta. Sektory eksploracji są unikatowe w obrębie celu, a pierwsza pozycja po logowaniu nie daje postępu.

`pack.gd` zapisuje w v10 odwiedzone regiony, `commissions` według NPC, poziom, cele i progi, liczniki, sektory, nagrodę, gotowość oraz numer odbioru. Gotowość po odczycie wynika z liczników. Wczytanie uzupełnia tylko brakujące zlecenia uprawnionych osób. Migracja zachowuje u mieszkańca najwyżej jeden rozpoczęty licznik czynności o największym ułamku realizacji, z dotychczasowym progiem i zapłatą. Dostawy z torby nie stanowiły dowodu pracy. Dla nich wylosuj nowe cele od zera. W starszych zapisach odtwarzaj odwiedziny z ostatniej pozycji, potwierdzonych stanowisk zbioru i zwycięstw nad odmianami występującymi tylko w jednym regionie. Pozostałe krainy wracają do puli po ponownej wizycie.

Żądanie `order` przekazuje tylko ID NPC i numer odbioru. Serwer weryfikuje zaufanie postaci, odległość, dojście, numer i wszystkie liczniki. `order_delta` zawiera tylko zmiany wierszy. Dopiero udany zapis kopii profilu zatwierdza wypłatę i wymianę wiersza wraz ze zmianą numeru. Pełny zapis JSON nadal obejmuje wszystkie zlecenia, choć obsługa zdarzeń i synchronizacja działają lokalnie. Pamiętaj o tym koszcie przy rozbudowie trwałego magazynu danych.

`pack.gd::learn_material` zapisuje w `materials[str(item)]` unikatowe źródła zdobytego wariantu z katalogu. Zapisuj źródło dopiero przy udanym przyznaniu przedmiotu. Zachowaj stabilne indeksy stanowisk, odmian i receptur. `knowledge` zawiera także obserwacje potencjalnych łupów i pozostaje osobne. Migracja odtwarza polowanie Żelisa, zawartość torby i magazynu oraz potwierdzone wyniki skórowania i produkcji. Z dawnego zbioru uwzględnij też specjalne warianty ryb i drewna, które nie trafiały do wiedzy przez sam zwiad. Nie odtwarzaj wariantów ze spotkania z wrogiem ani z samego oglądania stanowiska.

W `interface.gd` osobny Bestiariusz pod **B** buduje zakładki rodzajów i stylów z odkrytych atrybutów. Filtruj ruchy przez `Threat.known` i efekty przez `C.imprint_known`. [Księga Wiedzy](GAME_DESIGN.md#księga-wiedzy) ma własne `BOOK_TABS` z katalogiem potworów, materiałami i umiejętnościami kuriera. Ustawienie `knowledge` pamięta ostatnią zakładkę księgi dla profilu. Oba panele współdzielą układ stron, `book_leaf` i niezależną pamięć przewijania. `variant_card` wylicza pełną listę odkrytych stylów odmiany oraz odwraca tylko potwierdzone relacje materiałów z `enemy` i `skin`. Nie wyświetlaj całej tabeli dropu.

`material_book.gd` grupuje tylko ID z `materials` według katalogu. `confirmed` obsługuje klucze `site:indeks`, `skin:rodzaj_modelu`, `enemy:odmiana`, `recipe:indeks`, `shop:NPC` oraz pojedyncze źródła `meadow` i `cache`. `resources.gd::site_source` grupuje stanowiska według profilu źródła i krainy pod pierwszym stabilnym indeksem, również przy wczytaniu dawnych odkryć. Dla ruchomych źródeł `origins` zapisuje krainy według materiału i źródła w chwili pozyskania. Dla stałych miejsc korzystaj z potwierdzonego punktu. Na karcie łącz nazwy i pokazuj wyłącznie poznane krainy. Nie zgaduj miejsca starszego łupu. Torba i magazyn potwierdzają tylko materiał. Pomijaj ogólne `job` i niejednoznaczne dawne stanowiska. Rozbudowując źródła, sprawdź zapis przy odbiorze, etykietę i filtr znacznika.

`quest_markers.gd` stosuje ten sam filtr do ręcznych wierszy. Przy zmianie odkryć odbuduj indeksy łupu i skórowania oraz dwa zestawy miniaturek stanowisk, z ręcznym licznikiem i bez niego. Nie ograniczaj celów zadań i przepisów do poznanych źródeł. Akcja `material` ustawia wybór w `wanted` tylko dla poznanego ID. Lista poszukiwań wykorzystuje dokładną liczbę sztuk w torbie. Stan listy pochodzi z serwera, niezależnie od zakładek receptur.

### Wspólne znaczniki celów

`quest_markers.gd::resolve` przelicza cele po zmianie prywatnego stanu, wyborów receptur lub postaci. Łączy zadania, receptury z półproduktami i ręczne poszukiwania. Wyklucz zlecenia na każdym etapie. Każdy cel zachowuje kategorię, postęp i próg. Wartość −1 oznacza szukanie materiału bez progu. Polowania zadań używają klucza `-(kind + 1)` z filtrami regionu zgodnymi z serwerem. Czynność wydobycia trafia tylko do stanowisk. Zapotrzebowanie na przedmiot trafia do pasujących źródeł, w tym stanowisk produkcji z indeksu receptur.

`interface.gd::recipe_plan` współdzieli wynik `production.gd::build_many` między HUD, drzewem i znacznikami. Przelicza plan po zmianie kosztów, zapasów, dostępu do usług, poziomów profesji lub preferencji postaci. Indeks produktów powstaje z receptur stanowisk, w tym przetopu złomu, oraz pojedynczych porcji w Kuchni Malwy. Zachowuj indeksy wyboru wariantu. Brakującą liczbę sztuk dziel przez wydajność z zaokrągleniem w górę. Rozwijaj składniki do liści, przerywając powtórzenie ID na bieżącej ścieżce. Osobno oznacz blokadę receptury, komplet składników i produkt już posiadany.

`C.exact_supply` zasila jedną pulę fizycznych sztuk. Jeśli ogólny koszt zużył odmianę wymaganą w innej gałęzi, ponownie rozdziel zapas z rezerwacją ścisłych wymagań. Przenoś planowaną nadwyżkę partii do kolejnych gałęzi bez doliczania jej do ekwipunku. `totals` i `allocated` z całego planu wyznaczają po jednym fioletowym liczniku na składnik. Skrócenie listy w HUD nie ogranicza głębokości obliczeń.

`interface.gd::tracked_entries` czyta lokalne zakładki receptur `plans` w `display.cfg` osobno dla każdej postaci, ze zgodnością ze starszymi `blueprints` i `tracking`. Każdy wpis przechowuje rodzaj, ID i parametr (liczbę partii lub stopień). Pomijaj dawne wpisy `order`. Ostatni dostępny wpis zasila panel i drzewo. O stanie zadań, łupie i dostępności szczątków rozstrzyga serwer.

`terrain.gd` podczas budowy regionu indeksuje stanowiska w `sites_by_item`. Inne interakcje rejestruj przez `quest_prop`. `begin_snapshot` wybiera pasujące, dostępne źródła w aktywnych regionach. `valley.gd` zgłasza przeciwników podczas zwykłej aktualizacji modeli i przekazuje prywatne sakiewki. Powiązania odmian pochodzą z `C.DROPS`, `C.BONUS_DROPS`, `C.egg_pool`, `C.SKIN` i `T.outputs`. Uzupełniaj wspólne tabele łupu. `merge_rows` grupuje wpisy według ikony i pary liczb. `paint` rzutuje pobliskie grupy na HUD, sprawdza widoczność i omija zajęte miejsca oraz etykiety. Nie dodawaj obwódek modeli ani osobnych pętli przeglądających świat w każdej klatce.

W `valley.gd::creature` wspólny węzeł `EnemyAnchor` interpoluje na kliencie kolejne pozycje serwera z uwzględnieniem wysokości terenu przez jeden odstęp migawek (`SNAPSHOT_TICKS`). Przy odrodzeniu lub przemieszczeniu powyżej 2 m ustawia pozycję natychmiast. Trafienia i geometria ataków korzystają z pozycji serwera. Wyskok i wysunięcie przy ciosie dotyczą wyłącznie potomka `model`. Etykieta, HP, stan walki oraz `quest_markers.gd::enemy` korzystają ze wspólnego, stabilnego węzła. W `quest_markers.gd::paint` rzutuj etykietę na HUD także bez aktywnych celów. `interface.gd::enemy_health` rysuje pasek 112 × 18 jednostek HUD z wartości `m.hp` i `m.max` z serwera. Nazwę, poziom i HP rysuj z jednego zaokrąglonego punktu w tej samej klatce. Miniatury kotwicz do górnej krawędzi etykiety, a liczby obrażeń rysuj po rozmieszczeniu miniaturek. Rzeczywista szarża zmienia pozycję także na serwerze. O widoczności etykiety decydują życie, wybór celu, dystans od gracza i widoczność środka etykiety z kamery. Nie wiąż znaczników z kością, stanem animacji ani zawartością `zone`.

Sprawdź przez `XDG_DATA_HOME="$(mktemp -d)" tools/reaction.sh --combat-markers` oraz w nowym katalogu z dodatkowym `--pounce`. Próby obserwują pchnięcia szkieletu i skoki wilka, także po wybraniu celu, ze śledzeniem zadania i przepisu oraz ukrytym polem ataku.

[Lekcje profesji](GAME_DESIGN.md#nauka-profesji-zbierackich) definiują `campaign.gd::LESSONS` oraz `MENTORS` w kolejności profesji. `side_slot` wplata je między przysługi zaufania i chroni przyjęte prośby. Zachowaj indeksy pięciu liczników zaufania i historycznego kilofa. W zapisie v8 `errands[5 + job]` przyjmuje −1 przed przyjęciem, licznik od 0 podczas lekcji i `TRAINED` (−2) po wypłacie. `skills[job]` ma −1 dla nowej postaci bez nauki (poziom 0), potem sumę PD od 0 (poziom 1). `finish_side` rozlicza naukę i narzędzie w jednym zapisie. Weryfikuj `trained_for` i narzędzie także na ścieżkach poza zwykłym zbieraniem, w tym przy łące Malwy i przydziale szczątków. Receptury odtworzenia 61–65 działają tylko po nauce przy pustym miejscu w zestawie. Ulepszenie wymaga narzędzia ucznia.

Migracja do v8 zachowuje PD, stary początkowy poziom 1, sprzęt, zaufanie i przyjęty w v7 „Trzonek z przecinki”. Posiadane narzędzie, zdobyte PD lub wcześniejszy postęp odpowiedniej linii potwierdzają naukę bez wypłacania nagród. Dawny „Zapas dla Malwy” można było rozpocząć bez sierpa, więc przy rozpoczętej lub ukończonej prośbie uzupełniamy brakujący sierp. Bez świadectwa nauki postać zachowuje poziom i musi ukończyć lekcję przed pierwszym zbiorem. Po migracji sam przedmiot nie odblokowuje profesji.

Migracja sprzed v6 rozszerza sześć liczników fabuły. Migracja odtwarza etap według starej trasy i zachowuje częściowe liczniki. Po dawnej dostawie listu podstawowe usługi pozostają dostępne z wyjątkiem rozpoczętej prośby Malwy. Dawne odnawialne zlecenia potwierdzają zaufanie. Postać z kilofem nie musi odbierać go ponownie. Zaległe 24 zł za już użyty dzwon trafia do postaci raz podczas migracji. Ukończony dawny finał pozostaje zaliczony. Rozpoczęte, niezakończone bicie w dzwon można dokończyć.

## Testy zależne od zmiany

Stosuj [zasady iteracyjnego testowania](GAME_DESIGN.md#wczesny-etap-rozwoju). Uruchamiaj wybraną próbę na osobnych danych. W logach sprawdź komunikat PASS i brak błędów skryptu.

- Dla kosztu potraw i planowania użyj selektora `-- --dishes` w odpowiednim skrypcie `check_temper.gd`, `check_production.gd` lub `check_interactions.gd`. Widok u Ruty i łączenie powiadomień sprawdza `XDG_DATA_HOME="$(mktemp -d)" tools/reaction.sh --dishes`.
- Łowiska sprawdza `check_trades.gd -- --fish`, a prywatny odbiór, przepełnienie torby i jaja `check_bestiary.gd -- --auto-loot`.

- `XDG_DATA_HOME="$(mktemp -d)" .local/godot --headless --path game -s res://scripts/check_campaign.gd -- --professions` sprawdza naukę pięciu profesji, blokadę poziomu 0, migrację v7, ponowienie raportu i odzyskanie narzędzia. `tools/reaction.sh --professions` pokazuje panel początkowy i ofertę Malwy.
- W tym samym trybie z oddzielnym katalogiem danych uruchom `check_trades.gd -- --wood` dla rozkładu losowania, źródeł, stosów, magazynu, sprzedaży i receptur oraz `check_interactions.gd -- --wood` dla oględzin i liczników. `tools/reaction.sh --source-markers` sprawdza znaczniki drzew w świecie.
- `XDG_DATA_HOME="$(mktemp -d)" .local/godot --headless --path game -s res://scripts/check_storage.gd` sprawdza klasyfikację, limity, dzielenie i przepełnienie stosów, transfer oraz zapis. Uruchom `tools/reaction.sh` w osobnym katalogu danych kolejno z `--storage`, `--storage --stacks` i `--stack-sale` dla filtrów, ikon i sprzedaży.
- `XDG_DATA_HOME="$(mktemp -d)" tools/reaction.sh --snow-marker` sprawdza znacznik podczas trafienia, ruchu, obrotu kamery i ataku bałwana.
- `XDG_DATA_HOME="$(mktemp -d)" .local/godot --headless --path game -s res://scripts/check_trades.gd -- --winter-logging` sprawdza dojście, próg, narzędzia, uzysk i odrost. W grze sprawdź odmowę przez `XDG_DATA_HOME="$(mktemp -d)" tools/reaction.sh --winter-logging` i osobno ścięcie z dodatkowym `--cut`.
- `XDG_DATA_HOME="$(mktemp -d)" .local/godot --headless --path game -s res://scripts/check_interactions.gd -- --equipment-journal` sprawdza klasyfikację katalogu i kolejność zadań. `XDG_DATA_HOME="$(mktemp -d)" tools/reaction.sh --equipment-journal` pokazuje dziennik, porównanie broni i narzędzia.

`check_campaign.gd` sprawdza katalog, migrację v5 i v6, ponowne logowanie z oczekującym raportem, odmowę zapisu, ponowienie żądania, całą trasę bez zleceń, pięć linii, nieudaną próbę ulepszenia, komunikaty i izolację obserwatora. Próby `tools/reaction.sh` z opcjami `--reports`, `--pick-quest` i `--task-list` sprawdzają przyciski i znaczniki. `check_square.gd` bada przejście między placami, kolizje i interakcje, a `--votive` zapisuje ujęcia obu stron. Test kampanii przemieszcza postać między punktami, wywołuje rozstrzygnięcie pokonania przeciwnika i dostarcza surowce do późniejszych próśb. `tools/journey.sh` sprawdza pierwszą drogę i walkę w ruchu przez sieć. `test_progress.gd` przygotowuje stany dla prób późniejszych usług.

Dla dostępności zadań uruchom `check_intro.gd`, `check_square.gd` i `check_crosscut.gd`. Próby `tools/reaction.sh --start-quests` i `tools/reaction.sh --herbs` sprawdzają pierwszą rozmowę z Mirostem oraz przyjęcie, brakujące zioło i odbiór nagrody u Malwy.

Do zleceń użyj skryptów Godota `check_renewal.gd` i `check_trades.gd` z argumentami `-- --orders`. Odkrycia, wznowienie poszukiwań i migrację sprawdza `check_discovery.gd -- --materials`. Na tymczasowym profilu `tools/reaction.sh --knowledge` sprawdza zakładki, skróty, przewijanie, siatkę wariantów, grupy źródeł i śledzenie. Próba `tools/reaction.sh --orders` sprawdza wielocelowy panel u Iwa, zielone zwoje, odbiór, kolejne losowanie i niezależność poszukiwań.

Same znaczniki sprawdzisz przez `XDG_DATA_HOME="$(mktemp -d)" .local/godot --headless --path game -s res://scripts/check_interactions.gd -- --quest-targets`. Próby z kamerą uruchamiaj na osobnych danych. `tools/shared_hp.sh --quest-targets` sprawdza dwie postacie przy tym samym krzaku, niezależne poszukiwania, zakładki kuchni i sakiewki. `tools/reaction.sh --wolf-markers` sprawdza polowanie, łup, skórowanie i zmianę celu mapy. `tools/reaction.sh --source-markers` obejmuje żyłę, drzewo i powalony pień. Dla rozmowy, dziennika i dzwonu użyj kolejno `tools/reaction.sh --task-list`, `tools/reaction.sh --orders --journal-review` i `tools/reaction.sh --votive` na osobnych danych.

### Wieloczęściowe ataki

`Threat.pattern` składa prostokąty, wielokąty kołowe i wycinki pierścienia we współrzędnych lokalnych. Przecięcie prostokątów tworzy krzyż lub X. Po przeliczeniu na świat serwer przycina obszar do przeszkód i bezpiecznej wioski w `Threat.area`. Szarża jednorożca przesuwa prostokąt, Fala polany zwiększa promień, a Wierzganie zmienia stronę. Każda faza poznanego ruchu ma własną zapowiedź. Klient trianguluje wielokąty serwera i dzieli trójkąty do projekcji na nierówny grunt. Lokalna wiedza o przeciwniku nie zmienia wyniku trafienia.

`realm.gd` przechowuje pozycję i kierunek rozpoczęcia oraz zbiór postaci, z którymi dany atak miał kontakt. Każdy gracz rozlicza atak najwyżej raz, także przy nakładaniu wielokątów lub kolejnych fazach. Unik zużywa kontakt i pozostaje skuteczny. Szarża zmienia pozycję stworzenia po sprawdzeniu przejścia. Pozycje, fazy i wielokąty pochodzą z serwera. Jak poprzednio klient i serwer wymagają tej samej wersji.

`check_patterns.gd` sprawdza kształty, przejście na polanę, neutralność, obrażenia, unik, łup i odkrycia. `tools/shared_hp.sh --patterns` porównuje ID przeciwnika, numer ataku i trzy fazy tej samej fali na dwóch klientach. Przy „Silny na” 11 klient otrzymuje i rysuje kolejne pierścienie, przy 6 dostaje pustą strefę i ukrywa pole.

### Bestiariusz i łup

#### Projekt przeciwnika

Stosuj [zasadę skalowalności](GAME_DESIGN.md#skalowalność) we wszystkich systemach. Łącz definicje przez stabilne ID, oddziel konfigurację od wykonania, indeksuj współdzielone dane przy inicjalizacji i aktualizuj zależności po zdarzeniach. Nowe elementy mają trafiać do list, obliczeń i interfejsu bez dopisywania osobnych przypadków po nazwie.

Przed implementacją rozpisz źródła jego mechanik. Zastanów się, co zachowa stworzenie po zmianie broni, profesji lub sposobu walki, a co powinno przejść na inny gatunek korzystający z tego samego stylu.

- **Rodzaj** ma nazwę, portret, opis i zawsze dokładnie trzy ataki w kolejności podstawowy, średni, mocny. Listy cech i bonusów pasywnych rozwijaj niezależnie od siebie i od trzech ataków. Wszystkie odmiany dziedziczą komplet. Wyłącznie karta rodzaju ma podstrony „Ataki”, „Cechy” i „Bonusy pasywne”.
- **Styl** ma nazwę, ikonę, opis i obecnie dokładnie jeden unikatowy atrybut. Wzór stanowi Garda Wojownika. Nowe style również zaczynają z jednym wpisem. Rozszerzenie wymaga wyraźnej decyzji właściciela gry. Zostaw listy w danych i interfejsie. Bieżącą liczbę sprawdzają testy, bez limitu w kodzie gry. Każdy wpis ma jedno jajo wiedzy i działa tak samo u wszystkich odmian. Nie dziel karty na siłę ataku, cechy ani bonusy.
- **Odmiana** wskazuje dokładnie jeden rodzaj i dowolną liczbę zgodnych stylów, również zero. `Book.compatible` odrzuca powtórzenia, nieznane ID i konflikty. Jeżeli atrybuty się wykluczają, podaj listę ID w `excludes` po dowolnej stronie pary. Domyślnie można je łączyć. Nazwa, wygląd i bazowe parametry mogą się różnić. Katalog przedstawia odkryte kombinacje. Podział kart i warunki odkrywania opisuje [GAME_DESIGN.md](GAME_DESIGN.md#odkrywanie-bestiariusza).

| Odmiana | Rodzaj | Style walki |
|---|---|---|
| Wilk mgielny | Wilk | Brak |
| Wilk śnieżny | Wilk | Gryzienie, w watasze również Grupa |
| Mały jednorożec | Jednorożec | Kopyta |
| Strażnik ruin | Nieumarły | Wojownik |
| Szkielet tarczownik | Nieumarły | Tarczownik |
| Szkielet włócznik | Nieumarły | Włócznik |
| Sztygar Pustej Zmiany | Nieumarły | Górnik |
| Goblin tarniny | Goblin | Brak |
| Goblin górnik | Goblin | Górnik |
| Goblin Tragarz | Goblin | Samotnie bez stylu, w ekipie Grupa |
| Niedźwiedź srebrnogrzywy i śnieżny | Niedźwiedź | Pazury |

#### Dodawanie odmiany lub kategorii

1. W `bestiary.gd` użyj istniejących ID. Nowy atrybut dopisz na końcu `Attribute`, a metadane do `ATTRIBUTES`. Pole `portrait` wskazuje portret w `assets/faces`, `icon` wskazuje pole atlasu `assets/hud/styles.svg`. Opis trafia do `tip`.
2. Wybierz lub dopisz rekord `KINDS` z modelem, nazwą, poziomem, statystykami, parametrami AI, odrodzenia, nagród i prezentacji. Dobierz `DROPS`, `EGG_ODDS` i opcjonalnie `SKIN` w `catalog.gd`. Dopisz do `VARIANTS` wiersz z indeksem `kind` oraz listą ID `attributes`, np. `[Attribute.WOLF, Attribute.BITE]`. Pozycja w `VARIANTS` jest trwałym ID odmiany. Przy ponownym użyciu rekordu modelu nadaj odrębny `tag` i ustaw go przed `Book.identify`. Nie utożsamiaj indeksów modeli, odmian, atrybutów ani profili. Ustaw stanowisko w `realm.gd` przed `generator.configure`, aby zlecenia znały rzeczywiste źródła i liczebność.
3. W `threat.gd::ATTACKS` zarejestruj ruch pod jednym ID atrybutu. Dla rodzaju pozycja ruchu wyznacza próg `Book.UNLOCK` (3, 6, 11) w `Threat.mastery_rank`. `Threat.known` odczytuje „Silny na” przez `Book.level(u.bestiary[owner(move)])`. Poziom postaci, wiedza o stylu i kształt ataku nie wpływają na ten próg. `FOLLOW_UP` mapuje kolejne fazy na ten sam wpis. `IMPACT` steruje rozliczeniem walki i dźwiękiem. Dla każdego kształtu i każdej fazy `realm.gd::observed_mobs` wywołuje `Threat.known` osobno dla każdego obserwatora. Ruch stylu wymaga dokładnie bitu jaja wskazanego przez `STYLE_EGGS`. Przy braku wiedzy serwer zeruje `zone` w kopii dla tej postaci. `Threat.warning` warunkuje pole oraz odliczanie. Dla obrony serwer sprawdza właściciela i znajomość `RIPOSTE` albo `GUARD` przed dodaniem `read_guard`. Samo `counter` określa geometrię. Każdy zasięg i dodatkowa wskazówka, również dla cechy pasywnej, wymaga tego samego odkrycia co jej karta. Zachowaj oryginalną strefę dla `hurt`, czas, animacje, dźwięki i efekty. Nie dodawaj osobnych flag ostrzeżeń ani wyjątków dla mocnych lub specjalnych ataków.
4. W `catalog.gd::PROFILES` przypisz profil wyłącznie rodzajowi. Każdy profil może dostarczyć cechę (`TRAITS`, `TRAIT_ITEMS`), bonus (`INNATE`, `PASSIVE_ITEMS`) albo oba. Każdy wpis ma własne trwałe ID jaja. `ECHOES` wiąże profil z grafiką jaja. Pomijaj brakujące wpisy. Zachowaj dawne ID. Przykładowo profil 10 dodaje tylko cechę „Nogi za pas” z jajem 137. Parametry i ilustrację wpisu określa `HASTE`. `C.movement_factor` sprawdza bieżący ułamek HP przy ruchu oraz na karcie postaci. W stylu zarejestruj jeden ruch, reakcję lub efekt pasywny w `ATTACKS`, jajo w `Threat.STYLE_EGGS` i parametry grafiki, jakości oraz ceny w `STYLE_ART`. Opisy reakcji i klucze starszych zapisów są w `SPECIALS`. Wspólna lista `C.effect_items` zasila kartę w `interface.gd` i pulę łupu `egg_pool(variant, grouped)`. W `choose` zachowaj dostęp do trzech ataków rodzaju. Różnice nazw animacji mapuj przez `clips` odmiany.
5. Kolejną niezależną kategorię dopisz w `CATEGORIES` i powiąż jej atrybuty jak wyżej. Interfejs iteruje po kategoriach i atrybutach. Sprawdź szerokość zakładek, kartę, liczniki, przejście ze starszego zapisu i ewentualny wybór nowych ruchów w AI. Premia do obrażeń z mistrzostwa obejmuje rodzaj i każdy przypisany styl. Jeden poziom ponad pierwszy daje odpowiednio 1 i ⅓ punktu procentowego. Zmiana tej reguły wymaga jawnego przeliczenia w `Book.damage` i `Book.percent`.

#### Współdziałanie stylów i grupy

`Book.styles` indeksuje stałe style odmiany. Grupa jest atrybutem konkretnego spotkania. Nigdy nie dopisuj jej do `VARIANTS`. `Book.encounter` łączy atrybuty odmiany z Grupą przy rzeczywistym członkostwie. Tę samą decyzję stosuj przy sprawdzaniu zgodności, naliczaniu obrażeń z mistrzostwa, odkryciach i losowaniu jaja. Przechowuj ją także w prywatnym łupie do czasu odbioru. Serwer przy wyborze ruchu sprawdza dostępne propozycje przez `Threat.style_move`. Po użyciu ruchu stylu pierwszeństwo uzyskuje kolejny styl. Jeśli brak propozycji, atakuje rodzaj. Reakcje i efekty pasywne sprawdzaj osobno według ich wyzwalaczy. Nie wstawiaj efektu pasywnego do rotacji ruchów. Wszystkie użyte klipy muszą istnieć w modelu. Zwycięstwo zwiększa liczniki każdego przypisanego atrybutu, a `egg_pool` łączy właściwe jaja wszystkich źródeł. Każde jajo odsłania tylko swój wpis.

`realm.gd::SQUAD_SPAWNS` wiąże unikatowe ID z centrum, promieniem, tempem i słownikiem liczebności według ID odmiany. W `frost_patrol` użyto `{Book.SNOW_WOLF:3}`. Dla grupy mieszanej podaj kolejne pary odmiana–liczebność. `spawn_squad` zapisuje trasę w `senses[i].patrol`. Dopiero gdy łączna liczebność przekracza jeden, wszyscy członkowie dostają stałe `group_id`. Decyduje konfiguracja przy utworzeniu. Odległość, wspólny obóz i bieżące `pack_peers` nie nadają ani nie odbierają członkostwa. Nie ma lidera. Wspólny czas wyznacza punkt patrolu, indywidualne przesunięcie i kąt flankowania rozdzielają ścieżki. Korekta odstępu uwzględnia żywych członków tylko tej grupy. Po utracie celu członkowie wracają do swoich stanowisk.

`alert_squad` przekazuje cel żywym sojusznikom bez dopisywania udziału w zabójstwie. Członkostwo zapewnia koordynację. Wyłącznie posiadacze stylu Grupa dostają premię za wszystkich pozostałych żywych członków. Przy utworzeniu, śmierci i odrodzeniu `refresh_squad` przelicza tylko daną grupę. `monster_hp` dodaje do podstawy profil i ustaloną premię poziomu, potem stosuje mnożnik `1 + pack_peers × PACK_HP_PERCENT / 100`. Serwer zachowuje ułamek aktualnego HP i przynajmniej 1 HP u żywych. Parametry Gryzienia i Grupy są w `threat.gd` (`BITE_INTERVAL`, `BITE_MULTIPLIER`, `BLEED_*`, `PACK_HP_PERCENT`). Serwer rozlicza krwawienie przez wspólną obsługę obrażeń.

Dla patrolu transportowego wpisz w definicji grupy wektor `legs` zamiast promienia. Od środka do obu końców trasy użyj przeciwnych zwrotów tego wektora. Na każdym końcu jest postój (`pause`, domyślnie 2,4 s). Pilnuj zasięgu powrotu do bazy. Lista `loads` w `KINDS` wybiera modele bez mnożenia odmian. Grzęzawisko ma 3, 4 i 5 tragarzy w obozach oraz 6 na drogach. Każda ekipa reaguje osobno.

Sprawdź drogę, patrole, próg HP, jaja i wznowienie przez `check_bestiary.gd -- --bog`. W tymczasowym katalogu danych `tools/reaction.sh --bog-gate` sprawdza przejście i powrót, a `tools/reaction.sh --bog` pokazuje obóz, mapę i obie karty. `tools/shared_hp.sh --patterns` porównuje także widoczność koła tarczownika u dwóch graczy.

Sprawdź grupę przez `XDG_DATA_HOME="$(mktemp -d)" .local/godot --headless --path game -s res://scripts/check_bestiary.gd -- --pack`. W kliencie `XDG_DATA_HOME="$(mktemp -d)" tools/reaction.sh --pack` sprawdza watahę, ruch, Bestiariusz i katalog.

#### Postęp postaci i łup

`Book.families` grupuje tylko odkryte odmiany po ID rodzaju. `knowledge["formation:"+str(variant)]` zachowuje potwierdzone wystąpienia samotne i grupowe. Zachowaj stare mistrzostwo i jaja. Bez potwierdzenia nie przypisuj Grupy do odmiany na podstawie samego licznika zwycięstw.

Na odkrytej karcie Bestiariusza używaj pełnych list z `ATTACKS` oraz `C.effect_items`. Rozdzielaj cechy i bonusy tylko na karcie rodzaju. Wybieraj rysowanie według `Threat.known` lub `C.imprint_known`. Do `draw_locked` przekazuj wyłącznie neutralny tytuł, wskazówkę i ewentualny stopień ataku. Postęp bierze próg z `Threat.mastery_rank`. Porady zdradzające mechanikę pokaż dopiero po poznaniu wpisów karty. Nie przesyłaj geometrii ostrzeżenia na podstawie widoczności karty.

Przed utworzeniem wewnętrznych zakładek `interface.gd::book_controls` filtruje karty przez `Book.discovered`, a katalog przez `Book.members`. `Book.victories` porównuje licznik zwycięstw atrybutu z sumą zwycięstw jego odmian i wybiera większą wartość. Dzięki temu przy niepełnej historii karta i widoczny licznik są zgodne, bez podwójnego zaliczania i zmiany progów mistrzostwa. Odkryty efekt jaja nie stanowi dowodu zwycięstwa. Zachowuj historię efektów nawet przy ukrytej karcie. Nowe ID dodawaj z zerowym licznikiem. Nie wyprowadzaj zwycięstw nad nową odmianą ze wspólnego rodzaju ani stylu.

Sprawdź historię zwycięstw przez `XDG_DATA_HOME="$(mktemp -d)" .local/godot --headless --path game -s res://scripts/check_bestiary.gd -- --exploration`. Widoczność rodzajów, stylów oraz odmian w obu panelach przed pierwszym zwycięstwem i po nim sprawdź przez `XDG_DATA_HOME="$(mktemp -d)" tools/reaction.sh --exploration`.

Zapis v10 zachowuje tablice o rozszerzalnej długości. `species` liczy zwycięstwa osobno dla odmian, `bestiary` dla wspólnych atrybutów. Istniejące indeksy odmian, atrybutów oraz jaj pozostają stałe. Jednorożec, Pazury i Kopyta mają dopisane ID. W starszych zapisach pokonane niedźwiedzie zaliczają już zdobytą wiedzę o Pazurach. Przy wczytaniu krótszej tablicy serwer wyodrębnia gobliny górników do pozycji 9 według różnicy między licznikiem stylu Górnik a liczbą sztygarów. Wymaga wiarygodnych liczników. Gdy brakuje historii odmian i wynik nie jest jednoznaczny, pozostaje samo mistrzostwo. Nowa długość tablicy zapobiega powtórzeniu podziału.

`realm.gd::defeat` przyznaje zwycięstwo i przekazuje ID rozpoznanej odmiany do losowania prywatnego łupu. Pokonanie przeciwnika, obserwacja jego ataku i poziom stylu nie uczą wpisów stylu. `roll_egg` losuje jeden efekt z puli pokonanego osobnika. Jaja echa rodzajów można założyć na pas. Jaja wiedzy stylów odkrywają pojedyncze atrybuty w chwili zebrania. Aktualne ID wynikają z `TRAIT_ITEMS`, `PASSIVE_ITEMS` i `STYLE_EGGS`. Używaj `Book.learn` oraz `Book.knows`. Starsza maska `imprints` zachowuje znaczenie. Po przekroczeniu dokładności pojedynczej liczby JSON zapis przechodzi na słownik grup po 53 bity.

Zwycięstwo odkrywa siedlisko. `knowledge["range:"+str(variant)]` gromadzi ID krain tej odmiany. Katalog przecina je z odwiedzinami gracza. Nie zgaduj odmiany na podstawie wspólnego modelu. Wskazówka źródła i wpis o materiale w katalogu powstają dopiero po odebraniu konkretnego łupu w `collect`. Nie losuj odkrycia z całej tabeli przeciwnika. Przed losowaniem `defeat` zapamiętuje długość prywatnej listy. Wyłącznie serwer przekazuje ten indeks do `pack.gd::collect` dla automatycznego odbioru nowych przedmiotów. Odbiór ręczny sprawdza dodatkowo odległość 2,5 m i żądany token lub wszystkie pobliskie przedmioty. Oba tryby sprawdzają ważność i korzystają z `room_for` oraz `give`. Reszta zachowuje token, jakość, pochodzenie i pierwotny termin wygaśnięcia. Przy odmowie zapisu łup pozostaje do odbioru. Osobno przydzielaj szczątki do skórowania.

Po zatwierdzeniu odbioru, zakupu, nagrody, pracy lub wytworzenia `item_notice` wysyła prywatne zdarzenie `item` z ID, ilością i widoczną nazwą. `valley.gd::report` przekazuje je do `interface.gd::notify_item`. Zegar biegnie tylko dla widocznych wierszy. Czas wyświetlania i sumowania ustalają `C.ITEM_NOTICE_SECONDS` oraz `C.ITEM_MERGE_SECONDS`. Powiadomienia o PD mają oddzielną kolejkę tekstową.

Przy odbiorze jaja `collect` sprawdza przynależność efektu do atrybutów źródła. Zapisuje torbę oraz bit `Book.egg_bit(item)` w prywatnym `imprints` w jednej transakcji. Powtórne zebranie nie powiela wpisu ani komunikatu. Sprzedaż, wyrzucenie i zmiana pasa pozostawiają bit. Zachowuj ID jaj niezależnie od kolejności kart. Przed przekroczeniem 53 bitów maski zmień sposób zapisu ze względu na precyzję liczb JSON.

Nie używaj ponownie ID ruchów z pustymi pozycjami w `MOVES` ani ID jaj z `RETIRED_ECHO` i `RETIRED_LORE`. Wartości w obu słownikach to dawne ceny sprzedaży. `pack.gd::add` usuwa wycofane bity odkryć i wymienia każdą posiadaną sztukę z torby lub pasa na złoto. Nie wypłaca nic za sam bit i nie przyznaje zastępczych odkryć. Serwer utrwala całą migrację jednym zapisem. W razie błędu przerywa logowanie.

Dla zapisu bez znacznika `egg_lore` funkcja `C.migrate_style_lore` przenosi wcześniej dostępne ruchy ze starych reguł widoczności, progów oraz ukończonych wpisów `style_lore`. Zachowuje bity aktywnych jaj i liczniki. Kolejny zapis zawiera znacznik. Nowe odkrycia stylów wymagają właściwego łupu. Nie dodawaj nowych ruchów do tabel migracji.

W zadaniu Miry `echo_job` przechowuje teraz wyłącznie etap (0–4). Po pokonaniu nieumarłego w ruinach etap 2 czeka na odbiór. Odczytanie księgi przenosi Puste jajo do torby i zmienia etap na 3 w jednym zapisie. W starszych zapisach ID oczekującej nagrody przechodzi na etap 2. Przedmioty już odebrane mają wspólne ID z łupem, bez informacji o źródle. Zachowaj je i dotychczasowe odkrycia.

`C.belt_egg` rozpoznaje jaja zakładane na pas, w tym `C.EMPTY_EGG` (126). Puste jajo pozostaje poza profilami, `effect_owner`, pulą łupu i maską odkryć. `C.build_stats` dodaje `EMPTY_EGG_HP` po ograniczeniu listy do aktywnych kieszeni. Próby na osobnych zapisach to `XDG_DATA_HOME="$(mktemp -d)" .local/godot --headless --path game -s res://scripts/check_square.gd -- --empty-egg` i `XDG_DATA_HOME="$(mktemp -d)" tools/reaction.sh --empty-egg`.

Pojemność kieszeni definiuje `C.BELT_POCKETS`. Serwer zatwierdza zmianę pasa i zwrot jaj do torby jednym zapisem. Liczba kieszeni ogranicza wszystkie premie oraz warunek u Miry. Wczytanie starszego zapisu próbuje odesłać jaja z niedostępnych kieszeni do torby. Przy braku miejsca zachowuje je w nieaktywnych kieszeniach, skąd gracz może je odzyskać po zrobieniu miejsca. Format zapisu i indeksy kieszeni pozostają zgodne.

Po zmianie stylów użyj `XDG_DATA_HOME="$(mktemp -d)" .local/godot --headless --path game -s res://scripts/check_bestiary.gd -- --style-rules` oraz `XDG_DATA_HOME="$(mktemp -d)" tools/reaction.sh --style-rules`. Pierwsza próba sprawdza właścicieli ruchów, rotacje, pojedynczy wpis i łup każdego stylu, prywatne odkrycia oraz wczytanie wycofanych jaj. Druga sprawdza każdą kartę stylu w grze.

Do sprawdzenia samych reguł bestiariusza użyj `XDG_DATA_HOME="$(mktemp -d)" .local/godot --headless --path game -s res://scripts/check_bestiary.gd -- --book-rules`. Próba obejmuje progi, źródła jaj, trwałość odkryć, migrację Pazurów i widoczność każdej umiejętności przed odkryciem i po nim. Sprawdza też trafienie bałwana przy ukrytym polu. `XDG_DATA_HOME="$(mktemp -d)" tools/reaction.sh --book-rules` sprawdza karty rodzajów i stylów. Przy rozbudowie zestawu odmian uzupełnij oczekiwane kombinacje w `check_bestiary.gd`. Pełna próba tego modułu obejmuje także dostępność ruchów i animacji. `tools/reaction.sh --catalogue` sprawdza obie strony katalogu, a `tools/shared_hp.sh --book` przeprowadza walkę z kontrolowanym łupem i obserwatorem na drugim kliencie.

Po imporcie uruchamiaj wybraną próbę z katalogu głównego, np. `.local/godot --headless --path game -s res://scripts/check_regions.gd`. Sprawdź PASS, błędy i logi. Dla sterowania sprawdź check_focus.gd i tools/focus.sh. Dla widoków użyj odpowiedniej próby tools/reaction.sh (np. --votive dla pomnika) i obejrzyj kadr. Testy graficzne wymagają sesji graficznej. Przy zmianach zapisu użyj osobnego XDG_DATA_HOME dla wszystkich procesów testu. Sprawdź ponowne wczytanie, odmowę niedozwolonej operacji i brak duplikacji. Nie testuj na prywatnych zapisach.
