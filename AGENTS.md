# Szept Żurawi • start sesji

1. Wykonaj `git status -sb` i `git log -3 --oneline`. Przeczytaj docs/PROGRESS.md i docs/NEXT_STEPS.md. Chroń lokalne zmiany użytkownika. Przy przerwanej pracy najpierw sprawdź diff oraz ostatni udany test.
2. Otwórz tylko dokumentację dotyczącą zadania i wskazane moduły. Kod i aktualne dane mają pierwszeństwo przed historycznymi wpisami. Nie wczytuj całego changelogu ani katalogu logs.
3. Kod po angielsku, UI i odpowiedzi po polsku. Podejmuj samodzielnie odwracalne decyzje projektowe. Użytkownik regularnie gra. Priorytetem są działające zmiany i wygląd z kamery gracza. Bez ponawiania audytów i identycznych prób.
4. Serwer wyłącznie na 127.0.0.1. Serwer rozstrzyga fizykę, nagrody i zmiany stanu. Bez zmian zapory, przenoszenia katalogu, edycji skrótu, usuwania zapisów ani przepisywania historii. Nigdy nie wklejaj identyfikatorów profili do raportów.
5. Zachowaj zasady „Sterowanie i walka” w README. Kamera niezależna od walki. LPM działa bez celu. Tylko trafienie ręcznym podstawowym atakiem z włączoną opcją może rozpocząć serię. Tab tylko wskazuje. Bez pościgu, automatycznego obracania i przycisków nad przeciwnikiem.
6. Zakończ etap celowanym testem i sprawdzeniem logu. Zaktualizuj właściwy dokument w miejscu zmiany, zastąp bieżący stan w PROGRESS.md i dopisz jeden wpis do CHANGELOG.md. NEXT_STEPS.md zmieniaj przy zmianie priorytetów. Przed przerwaniem zapisz niedokończone pliki, ostatni wynik i pierwszy krok wznowienia. Nie kopiuj pełnych raportów.
7. Dodaj do indeksu jawnie tylko własne pliki, sprawdź `git diff --cached --check` i zakres zmian. Wykonaj lokalny commit etapu, o ile użytkownik nie zlecił inaczej. Podsumuj wykonanie, rzeczywiste testy i ograniczenia.

## Skalowalność całej gry

Stosuj [zasady skalowalności](docs/GAME_DESIGN.md#skalowalność) przy każdej zmianie. Dzisiejsza liczba elementów i poziomów nie wyznacza granicy świata. Składaj zachowania ze wspólnych komponentów według stabilnych ID. Wartości balansu, progi i warianty trzymaj w rozszerzalnych danych. Buduj UI z dostępnych wpisów. Uwzględnij koszt dla wielu graczy, indeksuj powiązania i reaguj na zmiany. Unikaj wyjątków po nazwie, powielania kodu oraz abstrakcji bez bieżącego zastosowania. Rozwijaj systemy stopniowo, w zakresie zleconej zmiany.

## Wczesny etap rozwoju

Jeżeli brakuje decyzji projektowej, zostaw mechanikę, krainę, przeciwnika, przedmiot, profesję lub zadanie do dalszego opracowania i zgłoś lukę. Nie wymyślaj zastępczej zawartości dla technicznej kompletności. Granice biomów maskuj [naturalną strefą przejściową](docs/ART_DIRECTION.md#granice-biomów). Nie dodawaj tablic bez uzasadnienia w świecie. Przed zmianą klastra sprawdź [warunki finałów i awansów](docs/GAME_DESIGN.md#ukończenie-krain-i-poziom-postaci). Finał wieńczy eksplorację. Samo wejście i nauka podstaw nie zwiększają limitu. Sprawdź osiągalność finału przy wcześniejszym limicie.

Stosuj [zasady wczesnego rozwoju](docs/GAME_DESIGN.md#wczesny-etap-rozwoju). Priorytet mają aktualna koncepcja gry, prostota i łatwość eksperymentowania. Przy zastępowaniu mechaniki usuwaj zbędne definicje, kod i sprzeczne opisy. Możesz przebudować struktury danych. Nie buduj złożonej zgodności dla porzuconych rozwiązań. Przedmioty bez ustalonej roli kieruj do „Nieznanych” lub usuń po sprawdzeniu zależności. Nie wymyślaj im zastosowań na siłę. Historia Git pozwala wrócić do dawnych pomysłów.

Chroń rzeczywiste zapisy postaci. Jeśli zmiana wymaga resetu postępu, poinformuj użytkownika przed resetem. Nie usuwaj zapisów bez jego wyraźnego polecenia.

Przy zmianach surowców, łupów i receptur stosuj [wspólną tabelę materiałów](docs/GAME_DESIGN.md#poziomy-i-naturalne-odmiany-materiałów) i [kontrolę źródeł](docs/ARCHITECTURE.md#stanowiska-profesji-i-tier-wyposażenia). Rozdziel łup z walki i zbiór profesji. Aktualizuj także wcześniejsze przepisy oraz koszty ulepszeń. Sprawdź osiągalność składników, pobieranie i śledzenie. Tier rysuj tylko na przedmiotach. Ikony kategorii pozostaw bez oznaczeń tieru i kropelek. Podgląd źródła pokazuje wariant, odkrycie i powiadomienie wymagają odbioru rzeczywistego wyniku. Korzystaj z [wspólnych reguł ikon i pojemności torby](docs/ARCHITECTURE.md#klasyfikacja-przedmiotów-stosy-i-ikony). Dla dedykowanego łupu zadaniowego sprawdzaj aktywny etap i brakujące sztuki przez `QUEST_DROPS`.

**P – Profesje.** Pokazuj tylko rozwój profesji. Nie podłączaj do P zakładek, receptur, historii usług ani skrótów do [stanowisk pracy](docs/GAME_DESIGN.md#dostęp-do-stanowisk). Sprawdzaj P również po pracy przy stole i w kuchni.

Styl panelu C obowiązuje w całej grze. Nowe okna buduj na [wspólnym motywie atlasu](docs/ARCHITECTURE.md#panel-postaci-i-rozmowy) w `game/scripts/atlas_style.gd`. Zachowuj semantyczne kolory gry.

## Zlecenia i odkrywanie materiałów

Przed zmianami przeczytaj [Zlecenia](docs/GAME_DESIGN.md#zlecenia) oraz [Zapis zleceń i materiałów](docs/ARCHITECTURE.md#zapis-zleceń-i-materiałów). Każdy uprawniony NPC ma najwyżej jedno zlecenie w tle na postać. Używaj wspólnego generatora `commissions.gd` bez list ani preferencji geograficznych NPC. Ogranicz cele do poznanych i dostępnych możliwości postaci. Postęp zasilaj tylko zdarzeniami po aktywacji przez indeks celów. Nie pobieraj przedmiotów. Dopiero ręczny odbiór uruchamia następne losowanie. Nie dodawaj zleceń do dziennika, planów ani znaczników źródeł.

Przed zmianami ksiąg i znaczników przeczytaj [Księga Wiedzy](docs/GAME_DESIGN.md#księga-wiedzy). Przy potworach i materiałach pokazuj tylko wiedzę zdobytą przez postać. Ukrywaj puste sekcje. Dla każdej odmiany materiału zapisuj metodę i konkretne źródło dopiero przy odbiorze. Ten sam filtr potwierdzeń obowiązuje kartę i ręczne poszukiwania. Nie ograniczaj nim znaczników zadań ani receptur.

Zwoje aktywnych zleceń pokazuj razem z imieniem NPC. Odbiory nagród mają pierwszeństwo i wspólne parametry w `npc_markers.gd`. Zachowuj równoczesne oznaczenia różnych kategorii.

## Umiejętności kuriera

Przed dodaniem umiejętności przeczytaj [zasady biblioteki i nazewnictwa](docs/GAME_DESIGN.md#umiejętności-kuriera), [obsługę przygotowania](docs/ARCHITECTURE.md#przygotowanie-i-przerywanie-umiejętności) i [zasady animacji](docs/ART_DIRECTION.md#umiejętności-kuriera). Dodaj definicję ze stabilnym ID do `player_skills.gd`. Oddziel dostęp do umiejętności od jej karty. Księga umiejętności jest trzecią zakładką Księgi Wiedzy. K służy do przypisywania, B do bestiariusza. Sprawdź wartości po stronie serwera, czas efektu, kartę C i widok obserwatora.

Przed pracą nad wyposażeniem i wyglądem umiejętności przeczytaj [warstwy wyposażenia](docs/GAME_DESIGN.md#wyposażenie-fizyczne-i-duchowe) oraz [łączenie modeli](docs/ARCHITECTURE.md#warstwy-wyposażenia). Używaj wspólnych ID slotów i zegara źródła. Każdy przedmiot duchowy wymaga kompatybilnego fizycznego nośnika w tym samym slocie. Sprawdzaj go w UI i na serwerze. Zdjęcie kończy efekt bez resetowania odnowienia, bezpośrednia zgodna zamiana zachowuje efekt. Zachowuj jeden model w slocie, każdą premię naliczaj raz. Sprawdź zmianę sprzętu podczas efektu, odnowienie, wygaśnięcie i starszy zapis.

## Testy podczas rozwoju

Twórca regularnie gra i w kolejnych poleceniach zgłasza problemy z mechanikami, progresją, interfejsem i grafiką. Stosuj [zasady iteracyjnego testowania](docs/GAME_DESIGN.md#wczesny-etap-rozwoju). Sprawdzaj technicznie tylko dodane i zmodyfikowane funkcje oraz ich bezpośrednie powiązania. Korzystaj z celowanych prób i tymczasowych danych. Nie uruchamiaj rutynowo pełnego zestawu, nie symuluj całej gry i nie rozbudowuj bez potrzeby infrastruktury testów. Ocenę grywalności, balansu, ergonomii i wyglądu pozostaw twórcy.

## Środowisko i ciągłość

Na nowym komputerze lub po zmianie wersji zacznij od `./bootstrap.sh --check` z trybem właściwym dla zadania. Do uruchomienia wystarczy --play, do kodu --dev, do generowania grafiki --full. Korzystaj ze zgodnych programów i lokalnego instalatora. Nie zmieniaj systemowych wersji. Repozytorium jest publiczne. Właściciel udzielił stałej zgody na standardowe operacje Git w MateuszRodak/Szept-Zurawi. Po każdym commicie wykonaj zwykły push do odpowiadającej gałęzi tego repozytorium i sprawdź wynik, chyba że użytkownik poleci inaczej. Przy rozbieżności nie wymuszaj wysłania.

Przy dłuższym zadaniu aktualizuj docs/PROGRESS.md po każdym istotnym etapie, także przed zakończeniem testów. Wskaż bieżące pliki, ostatni potwierdzony wynik i następny krok. Nie czekaj na ostrzeżenie o limicie.

## Stworzenia, style walki i bestiariusz

Przed dodaniem lub zmianą przeciwnika przeczytaj [Bestiariusz i łup](docs/ARCHITECTURE.md#bestiariusz-i-łup) oraz [Odkrywanie bestiariusza](docs/GAME_DESIGN.md#odkrywanie-bestiariusza).

- Eksploracja jest podstawą gry. Dopiero pierwsze zwycięstwo postaci odsłania dany rodzaj, wszystkie przypisane style i pokonaną odmianę. Ukrywaj nieznane karty w całości. W odkrytej karcie pod B pokaż wszystkie miejsca z kłódkami i warunkami poznania, bez zdradzania efektów. Katalog grupuj według rodzaju i licz tylko odkryte odmiany. Dodanie przeciwnika, sam efekt jaja i odkrycie innej odmiany nie odsłaniają jego wpisu. Sprawdź też starszy zapis przez `--exploration`.
- Każdy rodzaj ma nazwę, ilustrację, opis, dokładnie trzy ataki (podstawowy, średni, mocny), niezależne listy cech i bonusów pasywnych. Każdy efekt wymaga własnego ID oraz odkrycia z właściwego jaja. Nie zakładaj par ani stałej liczby efektów. Ataki odkrywaj wyłącznie przez „Silny na” ten rodzaj, kolejno na poziomach 3, 6 i 11.
- Obecnie każdy styl walki, także nowy, ma dokładnie jeden unikatowy atrybut według wzoru Gardy Wojownika. Więcej wpisów dodawaj wyłącznie po wyraźnej decyzji użytkownika. Zachowaj rozszerzalną listę bez podziału na siłę ataku, cechy i bonusy. Sprawdzaj łącznie ruchy, reakcje, profile bojowe, łup i kartę stylu. Nie zostawiaj ukrytych efektów. Użyj prób `--style-rules` z ARCHITECTURE.md.
- Zwycięstwo odkrywa kartę stylu, a mistrzostwo stylu zwiększa obrażenia. Atrybut odkrywa dopiero zebranie z łupu właściwego jaja wiedzy.
- Przy każdym nowym ruchu powiąż wszystkie fazy z jednym wpisem bestiariusza. Każde dodatkowe oznaczenie mechaniki wymaga poznania dokładnie tego wpisu przez daną postać. Dotyczy to pól, kół obrony, zasięgów pasywek, liczników i podpowiedzi. Nie wyprowadzaj widoczności z samej aktywności efektu. Serwer sprawdza `Threat.known` dla każdego obserwatora niezależnie od siły i geometrii ruchu. Zachowaj animację, efekty, dźwięk i trafienie. Sprawdź różną widoczność na dwóch klientach przez `tools/shared_hp.sh --patterns`.
- Przed dodaniem przeciwnika wskaż jedno źródło każdej mechaniki. Skorzystaj z [instrukcji dodawania odmiany](docs/ARCHITECTURE.md#dodawanie-odmiany-lub-kategorii). Dobierz rekord `KINDS`, w `VARIANTS` połącz jeden rodzaj z dowolną liczbą zgodnych stylów. Sprawdź animacje, łup, skórowanie i spawn. Styl Grupa nadaje tylko rzeczywista ekipa w `SQUAD_SPAWNS` licząca przy utworzeniu co najmniej dwóch członków. Nie wpisuj go do `VARIANTS`. Odróżniaj trasę samotnika od przynależności do grupy w walce, łupie i katalogu. Zachowaj ID i indywidualne odkrycia. Sprawdź `--book-rules`, a przy zmianie grup także `--pack`.
- Bestiariusz pod **B** służy wyłącznie wiedzy bojowej o rodzajach i stylach. Katalog potworów oraz Księga materiałów należą do Księgi Wiedzy. Pokazuj tylko potwierdzone odkrycia danej postaci.

## Gdzie szukać

- README.md zawiera instalację, synchronizację, sterowanie i zapisy.
- docs/GAME_DESIGN.md opisuje wizję, preferencje i powiązania mechanik.
- docs/ARCHITECTURE.md opisuje moduły, heksagony i testy.
- docs/ART_DIRECTION.md i docs/ASSET_PIPELINE.md dotyczą stylu i Blendera. Zmieniaj generator z poszanowaniem ręcznych poprawek.
- docs/DECISIONS.md i docs/KNOWN_ISSUES.md zawierają uzasadnienia i ograniczenia. Historia jest w Git i docs/CHANGELOG.md.

## Prompt startowy

> Kontynuuj Szept Żurawi. Przeczytaj AGENTS.md, sprawdź stan Git i bieżące przekazanie prac. Wykorzystaj dotychczasowe zmiany. Zadanie — [wpisz cel]. Wykonaj celowaną weryfikację, zaktualizuj pamięć projektu i wykonaj commit i push zgodnie z AGENTS.md.
