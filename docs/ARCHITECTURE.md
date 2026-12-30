# Mapa kodu

Punktem startu jest game/project.godot → scenes/Valley.tscn → scripts/valley.gd. Poniższe nazwy odnoszą się do game/scripts. Jedna baza kodu obsługuje klienta, serwer (--server) i próby (--probe). Łączność ENet na pętli lokalnej. Klient przesyła intencje. Przed zmianą kontraktu sprawdź odbiorcę, migawki, zapis i UI.

| Obszar | Gdzie zacząć |
|---|---|
| Serwer | realm.gd dziedziczy po trades.gd, ten po pack.gd, a pack.gd po campaign.gd. Od interakcji i walki przejdź do profesji, następnie własności przedmiotów i zapisu. |
| Postać | pack.gd obsługuje wczytanie, migracje, przeliczenie statystyk i save_user. Pliki hero-*.json zależą od skrótu klucza profilu. Zachowaj identyfikatory, domyślne pola starych zapisów i atomowy zapis przez plik tymczasowy. |
| Przedmioty | catalog.gd definiuje stabilne indeksy i statystyki. forge.gd zawiera ofertę. resources.gd zawiera zasoby i przetwarzanie. production.gd rozlicza drzewo. storage.gd obsługuje widok magazynu. |
| Walka | motor.gd, realm.gd, threat.gd, bestiary.gd. Serwer zamraża wielokąty ostrzeżeń i używa ich do trafień. Wiedza ujawnia dodatkowe ostrzeżenia dla słabszych ruchów. |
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

`campaign.gd` to wspólny katalog reguł. `MAIN` przypisuje stabilnemu ID zdarzenie, cel, liczbę, nagrody i teksty. Nowemu krokowi nadaj kolejny wolny indeks na końcu danych, a jego ID wstaw do `STORY_ORDER` w wybranym miejscu. Zachowaj ID epilogu 6. `story_title` numeruje według pozycji. `next_story_step` omija zaliczone etapy. W warunkach używaj `passed` lub `story_target`, bo ID kroku nie określa kolejności. `HUNT_REGIONS` ogranicza cel do odpowiedniej krainy.

`LINES` grupuje zadania według indeksu mieszkańca. Wiersz określa zdarzenie, cel, liczbę, wymagany ukończony krok fabuły i teksty. `trust` przechowuje liczbę ukończonych próśb, a `errands` licznik bieżącej prośby (−1 przed przyjęciem). Zachowaj kolejność istniejących wierszy przy rozszerzaniu linii. `SERVICES` łączy klucz usługi z mieszkańcem i wymaganym krokiem. Wartość −1 w polu mieszkańca oznacza sam wymóg fabularny. `MILESTONES` i `FIRST_SERVICE` opisują odblokowania. `contracts` wymaga ukończenia całej linii. `trades.gd::order_ids` filtruje oferty i pozwala domknąć dawną przyjętą dostawę.

Dla każdego celu terenowego dodaj w `REPORTS` ID zleceniodawcy i kwestię dialogową. Wyjątki to bezpośrednia rozmowa i odbiór narzędzia. `reporter` sprawdza licznik bieżącego kroku. `passed` wymaga również opuszczenia tego kroku. Żądanie `report` podaje NPC i stabilne ID etapu. `ready_side` dla dostaw sprawdza na bieżąco torbę i magazyn, dla innych próśb licznik zdarzeń. Dopiero oddanie podnosi zaufanie. Meldunek górników i pieczęć Witosza rozróżniają przyjęcie i oddanie przez oczekiwany stan zadania.

Serwer sprawdza właściciela, etap, położenie i warunki czynności. Żądanie `errand` zawiera ID NPC i znacznik etapu z bitem przyjęcia, więc powtórzenie nie przyjmuje automatycznie kolejnej prośby. `inspect` potwierdza oględziny przy stanowisku. `campaign_event` rozlicza postęp w stanie tej samej postaci co praca, dostawa lub walka. `commit_event` zapisuje kopię przed zatwierdzeniem transakcji. Pokonanie przeciwnika wykorzystuje dotychczasowe uczestnictwo w walce i zapis nagród. Prywatne dane w `valley.gd` obejmują postęp, stan zleceń i zasoby. Klient nie wysyła wyniku zadania.

Klient w `quest_markers.gd` wyznacza brakujące cele z prywatnego stanu postaci, ofert `T.order` i drzewa produkcji. Zasoby i łupy korzystają z ID przedmiotu, polowania z klucza `-(gatunek + 1)`. Inne obiekty rejestruj przez `terrain.gd::quest_prop` i powiąż klucz z aktywnym etapem w `resolve`. `refresh` śledzi dostępne modele w pobliżu i zarządza wyłącznie ikonami Sprite3D. Materiały modeli pozostają bez zmian. O zaliczeniu celu decyduje serwer.

Zapis v7 przechowuje dodatkowy licznik `errands[5]` dla `PICK_JOB`. Wersja v6 wnosi pięć dotychczasowych liczników bez przesuwania pozycji zaufania i przyjętych dostaw. `side_slot` wybiera prośbę o drewno po raporcie dla Mirosta, gdy brak kilofa. Trwałe `kit[0]` potwierdza odbiór. Pierwszy indeks receptur narzędzi pozostaje zarezerwowany. Interfejs pomija go, a serwer blokuje wytworzenie podstawowego kilofa i ulepszenie bez narzędzia.

Migracja sprzed v6 rozszerza sześć liczników fabuły i pięć pozycji zleceń. Dawna pozycja 3 pozostaje na dokończenie dostawy skóry. Mirost zajmuje pozycję 5. Migracja odtwarza etap według starej trasy i zachowuje częściowe liczniki. Po dawnej dostawie listu podstawowe usługi pozostają dostępne z wyjątkiem rozpoczętej prośby Malwy. Dawne odnawialne zlecenia potwierdzają zaufanie. Postać z kilofem nie musi odbierać go ponownie. Zaległe 24 zł za już użyty dzwon trafia do postaci raz podczas migracji. Ukończony dawny finał pozostaje zaliczony. Rozpoczęte, niezakończone bicie w dzwon można dokończyć.

## Testy zależne od zmiany

`check_campaign.gd` sprawdza katalog, migrację v5 i v6, ponowne logowanie z oczekującym raportem, odmowę zapisu, ponowienie żądania, całą trasę bez zleceń, pięć linii, nieudaną próbę ulepszenia, komunikaty i izolację obserwatora. Próby `tools/reaction.sh` z opcjami `--reports`, `--pick-quest` i `--task-list` sprawdzają przyciski i znaczniki. `check_square.gd` bada przejście między placami, kolizje i interakcje, a `--votive` zapisuje ujęcia obu stron. Test kampanii przemieszcza postać między punktami, wywołuje rozstrzygnięcie pokonania przeciwnika i dostarcza surowce do późniejszych próśb. `tools/journey.sh` sprawdza pierwszą drogę i walkę w ruchu przez sieć. `test_progress.gd` przygotowuje stany dla prób późniejszych usług.

Dla dostępności zadań uruchom `check_intro.gd`, `check_square.gd` i `check_crosscut.gd`. Próby `tools/reaction.sh --start-quests` i `tools/reaction.sh --herbs` sprawdzają pierwszą rozmowę z Mirostem oraz przyjęcie, brakujące zioło i odbiór nagrody u Malwy.

Zadania sprawdzają `check_interactions.gd` oraz `tools/shared_hp.sh --quest-targets` z dwiema postaciami przy tym samym krzaku. Dla rozmowy, dziennika i dzwonu użyj kolejno `tools/reaction.sh --task-list`, `tools/reaction.sh --orders --journal-review` i `tools/reaction.sh --votive` na osobnych danych.

### Wieloczęściowe ataki

`Threat.pattern` składa prostokąty, wielokąty kołowe i wycinki pierścienia we współrzędnych lokalnych. Przecięcie prostokątów tworzy krzyż lub X. Po przeliczeniu na świat serwer przycina obszar do przeszkód i bezpiecznej wioski w `Threat.area`. Fazy tratowania przesuwają prostokąt, fazy tupnięcia zwiększają promień, a wierzganie zmienia stronę. Każda faza ma własną zapowiedź. Klient trianguluje wielokąty serwera i dzieli trójkąty do projekcji na nierówny grunt. Lokalna wiedza o przeciwniku nie zmienia wyniku trafienia.

`realm.gd` przechowuje pozycję i kierunek rozpoczęcia oraz zbiór postaci, z którymi dany atak miał kontakt. Każdy gracz rozlicza atak najwyżej raz, także przy nakładaniu wielokątów lub kolejnych fazach. Unik zużywa kontakt i pozostaje skuteczny. Doskok i tratowanie zmieniają pozycję stworzenia po sprawdzeniu przejścia. Pozycje, fazy i wielokąty pochodzą z serwera. Jak poprzednio klient i serwer wymagają tej samej wersji.

`check_patterns.gd` sprawdza kształty, przejście na polanę, neutralność, obrażenia, unik, łup i odkrycia. `tools/shared_hp.sh --patterns` porównuje podpisy wielokątów wszystkich trzech faz fali na dwóch klientach.

### Bestiariusz i łup

`bestiary.gd` przechowuje kategorie w `CATEGORIES`, stabilne ID w `Attribute`, a opisy i porady w `ATTRIBUTES`. Wiersz `VARIANTS` wskazuje model i zestaw statystyk przez `kind` oraz istniejące ID atrybutów przez `attributes`. Pozycja wiersza jest trwałym ID odmiany. Dodawaj wiersze i ID na końcu. Ten sam model może mieć odmianę z osobnym znacznikiem `tag`, nazwą i ikoną. `identify` rozpoznaje ją z danych potwora. Każda odmiana wymaga rodzaju, ma najwyżej jeden atrybut każdej kategorii i może nie mieć stylu. Nową kategorię dodaj do słownika, zadeklaruj atrybuty i odwołaj się do nich w odmianach. Interfejs buduje zakładki, listy i karty z tych danych. Premię obrażeń dają tylko rodzaj i styl.

Zapis v7 zachowuje tablice o rozszerzalnej długości. `species` liczy zwycięstwa osobno dla odmian, `bestiary` dla wspólnych atrybutów. Istniejące indeksy odmian, atrybutów oraz jaj pozostają stałe. Jednorożec, Pazury i Kopyta mają dopisane ID. W starszych zapisach pokonane niedźwiedzie zaliczają już zdobytą wiedzę o Pazurach. Przy wczytaniu krótszej tablicy serwer wyodrębnia gobliny górników do pozycji 9 według różnicy między licznikiem stylu Górnik a liczbą sztygarów. Wymaga wiarygodnych liczników. Gdy brakuje historii odmian i wynik nie jest jednoznaczny, pozostaje samo mistrzostwo. Nowa długość tablicy zapobiega powtórzeniu podziału.

`catalog.gd::FAMILY_PROFILES` przypisuje rodzajowi wspólną pulę profili. Każdy profil wskazuje dotychczasową cechę i bonus pasywny z zachowaniem ID. Serwer przydziela profile z puli rodzaju. Rodzaje z `COMBINED_FAMILY_EFFECTS` korzystają z całej puli, obecnie dotyczy to niedźwiedzi. Pozostałe otrzymują jeden profil według kolejności stanowiska odrodzenia. `roll_egg` losuje jeden efekt z całej puli. Zakładka rodzaju odczytuje tę samą definicję. Nie ma osobnej maski efektów w katalogu odmian.

`realm.gd::defeat` oznacza prywatny łup ID rodzaju źródłowego. `pack.gd::collect` sprawdza zasięg, ważność łupu, miejsce i przynależność efektu jaja do puli rodzaju. Serwer zapisuje torbę i maskę `imprints` razem, po czym usuwa podniesiony łup i wysyła prywatne powiadomienie. Maskę nadal indeksuje ID jaja od `C.FIRST_IMPRINT`, więc wcześniejsze odkrycia od razu trafiają na odpowiednią kartę rodzaju. Samo posiadanie jaja w starszym zapisie nie dowodzi jego pochodzenia.

Podstawowe ruchy pochodzą z `Threat.BY_FAMILY`, a specjalizacje z `Threat.SPECIALS`. Oba niedźwiedzie współdzielą reguły wyboru ataku. Odprysk wynika ze stylu Górnik. Pozostałe ruchy kilofem korzystają z animacji kombinacji Nieumarły i Górnik. Zakładki rodzaju i stylu pokazują wiedzę o atrybucie, a katalog portrety oraz dane odmian.

Pojemność kieszeni definiuje `C.BELT_POCKETS`. Serwer zatwierdza zmianę pasa i zwrot jaj do torby jednym zapisem. Liczba kieszeni ogranicza wszystkie premie oraz warunek u Miry. Wczytanie starszego zapisu próbuje odesłać jaja z niedostępnych kieszeni do torby. Przy braku miejsca zachowuje je w nieaktywnych kieszeniach, skąd gracz może je odzyskać po zrobieniu miejsca. Format zapisu i indeksy kieszeni pozostają zgodne.

`check_bestiary.gd` sprawdza odmiany, odbiór łupu, migrację i odmowę zapisu. `tools/reaction.sh --catalogue` sprawdza obie strony katalogu, a `tools/shared_hp.sh --book` przeprowadza walkę z kontrolowanym łupem i obserwatorem na drugim kliencie.

Po imporcie uruchamiaj wybraną próbę z katalogu głównego, np. `.local/godot --headless --path game -s res://scripts/check_regions.gd`. Sprawdź PASS, błędy i logi. Dla sterowania sprawdź check_focus.gd i tools/focus.sh. Dla widoków użyj odpowiedniej próby tools/reaction.sh (np. --votive dla pomnika) i obejrzyj kadr. Testy graficzne wymagają sesji graficznej. Przy zmianach zapisu użyj osobnego XDG_DATA_HOME dla wszystkich procesów testu. Sprawdź ponowne wczytanie, odmowę niedozwolonej operacji i brak duplikacji. Nie testuj na prywatnych zapisach.
