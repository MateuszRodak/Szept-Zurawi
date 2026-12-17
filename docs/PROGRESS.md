0 — zainstalowano narzędzia i wygenerowano 5 zestawów BLEND/GLB/PNG. Import GLB zakończony, scena wymaga skryptu valley.gd.
1 — scena uruchomiona graficznie, sprawdzono zrzut. Test ruchu 160 taktów, wysokość 1,23 m, ściana x=6,35. Ponowny import bez błędów.
2 — 15.12.2026. Pierwsze kryterium multiplayer spełnione. Po poprawie typu Vector2 i konfliktu X11 NO GRAB ./run_tests.sh przeszedł bez błędów. Serwer odnotował dwa JOIN i dwa LEFT, oba klienty potwierdziły ruch, animację i skok obu awatarów. Sprawdzono oba obrazy docs/client-a.png i docs/client-b.png. ./build.sh oraz start serwera z PCK zakończone powodzeniem. Procesy testowe zakończone. Pozostałe prace w NEXT_STEPS.md.

0.3.0 • 15.12.2026. Menu 3D, HUD i panele, ENet z wejściem po wyborze profilu, czat, serwerowy RPG, 10 nowych modeli GLB z plikami Blender, muzyka i efekty. ./run_tests.sh potwierdził ruch i czat obu klientów oraz logikę Realm. tools/journey.sh potwierdził rozmowę, założenie kaftana, zabicie wilka i zebranie łupu przez ENet (70 PD, 17 zł). tools/gallery.sh zapisuje obrazy do logs. Po ostrzeżeniu o MTU migawki kompresowane przez DEFLATE, ponowne testy czyste.
0.3.0 • Drugi przebieg. Wszystkie trzy typy wrogów mają pięciokościowe szkielety z Blendera i klipy Idle, Walk, Strike. Dodano oświetlenie ognia, sadzawkę, kołysanie kwiatów, ptaki, wiatr, smugi, trafienia, wybór celu, odstęp w zwarciu i kursor Alt. Ponowione run_tests i journey zakończone powodzeniem. KDE ograniczyło okna testowe do 1792 × 1008. Do sprawdzenia docelowych rozmiarów narzędzie galerii używa SubViewport.
Końcowa weryfikacja 0.3.0 • Po naprawie sygnału rozłączenia przy zmianie sceny tools/gallery.sh --sizes potwierdził RETURN home true. Zrzuty menu i HUD w 1080p, 1440p i 2160p w logs, bez błędów. Kolejno ./run_tests.sh, tools/journey.sh oraz ./build.sh zakończone sukcesem. Pakiet builds/Szept.pck. Uruchomiono istniejący skrót przez KDE, potwierdzono serwer 127.0.0.1:31875 i widoczne menu (docs/menu-0.3.png). Podgląd HUD i walki w docs/hud-0.3.png i docs/combat-0.3.png. Ograniczenia i następne prace w KNOWN_ISSUES.md i NEXT_STEPS.md.

0.4 • Pierwszy etap przebudowy po audycie. Nowy katalog i sakiewki, 27 zestawów przedmiotów z Blendera, sterowane przez serwer fazy ataku i sześć kolejnych etapów szlaku. Sprawdzono run_tests.sh (w tym 2 klienty), gallery.sh i journey.sh. Pierwszy pomiar walki z wilkiem 8,98 s od rozpoczęcia ataku, po walce 65/120 HP. W teście pełnej torby brakowało testowego aktora przy sprawdzaniu czasu życia. Poprawiono dane testowe i wykrywanie ERROR w logach, powtórzono testy.
0.4 • Nowe modele dziewięciu postaci i ich portrety. Wrogowie mają osobne klipy Idle, Walk, Strike, Guard, Hurt, Fall. Sprawdzono kontakt w grze, przywrócono widok kamery w ruinach. Zweryfikowano zakup, wybór łupu i sprzedaż z potwierdzeniem przez interfejs. Dane prywatne podróżują oddzielnie przy zmianach. Test migracji zachowuje kopię JSON 0.3.
0.4 — Dodano stragany Iwa i Malwy, kuźnię Ruty i bramę ruin. Źródła odtwarza ./generate_landmarks.sh.
0.5 • Reed z wagami i klipami, AnimationTree, kreator i podgląd wyposażenia. Nowe zalesienie, kapliczki, mapa i punkt użytkownika. Dwie drogi od poziomu 2, pięć receptur Ruty. Sprawdzono ruch kości i broni, warsztat, próg i unik Tropiciela, kreator, handel, dwa klienty ENet oraz eksport PCK.
0.5.1 • W Godot i Blenderze przejrzano klatki ataków. Poprawiono drugą dłoń i mocowanie tarczy. check_intro.gd, tools/intro.sh, tools/journey.sh, podgląd wilka i eksport PCK zakończone. Na przyszłość sprawdzić w ruchu przenikanie włosów i rękawic przy różnych konfiguracjach. Nie zweryfikowano wszystkich kombinacji.
0.5.2 • tools/focus.sh potwierdził na ENet wybór celu, dwuklik, przerwanie, wznowienie, podejście, napar, brak następnego celu po pokonaniu wilka i otwarcie torby. check_focus.gd potwierdził unik, przejęcie ruchu i kolejkę ciężkiego ataku. check_intro.gd sprawdził leczenie i odblokowanie receptury. Eksport PCK udany. Stan wskazówek i przypisanie zapasu korzystają z lokalnego display.cfg. Pozostaje ręczne sprawdzenie ponownego logowania oraz przejść między drzewami przy dużym opóźnieniu.
0.5.3 • check_focus.gd potwierdził warunki rozpoczęcia, wstrzymania i zakończenia serii oraz brak zmiany celu. tools/focus.sh potwierdził w kliencie ENet ustawienie, pusty zamach, trafienie bez Tabu, obrót kamery i kursor w torbie. Aktualne zasady w README i AGENTS zastępują zapis 0.5.2.

0.5.4 • Zapis v5 przechowuje HP, najedzenie, termin odnowienia opatrunku, zbiory i zadanie Malwy. Przed migracją powstaje kopia .pre_survival. Pierwszy napar staje się zestawem, każdy kolejny daje 7 zł. check_survival.gd sprawdza profil testowy, przerwanie leczenia, pełną torbę i zasłanianie przez brzozę. check_intro.gd obejmuje gotowanie i zbiory. tools/gear.sh sprawdza dwuklik i leczenie przez ENet. review_gear.gd zapisuje w logs/ widoki trzech sylwetek z kompletem sprzętu.

0.5.5 • Dane warsztatu są w game/scripts/forge.gd. FEES ustala opłatę według poziomu. WEIGHTS podaje względne wagi pojedynczych receptur. Waga trójki to iloczyn ich wag. Wybór wyklucza poprzedni skład, powtarzające się sloty i legendy. Profil v5 przechowuje offer i revision. Serwer odrzuca zlecenia ze starszej wersji oferty. check_forge.gd sprawdza m.in. stary profil, nieudany zapis, wznowienie sesji i wykonanie naszyjnika. tools/forge.sh sprawdza przycisk oraz aktualizację salda i panelu przez ENet. Model i ikonę i39 odtwarza blender/scripts/items.py z argumentem Blendera `-- --crane`.

0.6.0 • Bogactwa Doliny. Definicje w resources.gd, rezerwacje i transakcje w trades.gd. Profil v5 otrzymał opcjonalne tablice skills, kit i orders. Bez tych pól gracz rozpoczyna profesje od zera, zachowując wyposażenie i ofertę Ruty. Dostęp do receptur wynika z zapisanych poziomów. Serwer przechowuje odrodzenia w user://valley-resources-v1.json według indeksu w T.sites(). Przy zmianie kolejności węzłów trzeba przenieść identyfikatory lub zmienić wersję pliku. Zapis świata poprzedza zapis nagrody, więc awaria procesu między tymi operacjami może wyczerpać węzeł bez przyznania łupu.

check_trades.gd sprawdza m.in. wyłączność, przerwania i produkcję. check_mastery.gd obejmuje srebro i ponowne wczytanie. tools/resources.sh i tools/workshop.sh uruchamiają osobne próby ENet na porcie testowym. Podglądy ruchu przygotowuje review_trades.gd.

0.6.1 • World Immersion & Itemization. 20 żył w sztolni, 3 na zachodnich wychodniach, niezmieniona kolejność identyfikatorów. Osobne warstwy Bedrock/Vein i Remains/Deadfall w Blenderze. Drwalstwo wykorzystuje martwe drewno. Wspólne formatowanie liczebności oraz zakresów obrażeń. DPS bazowy dotyczy pierwszego ciosu w rytmie taktów serwera, przed serią, krytykiem i gardą. Testy check_immersion, check_trades, check_mastery i tools/resources.sh zaliczone. Sprawdzono obrazy sztolni, wychodni, lasu, strumienia i karty broni. Zbudowano builds/Szept.pck.

0.7.0 • Żyjący Świat, pierwszy etap. Boczna galeria na wschód od trzeciego łuku, 4 przeniesione żyły, skrzynia meldunkowa i Ruta (12 zł raz na postać). Nowe źródła z blender/scripts/drift.py. Górnik dosuwa się po E. Sześć sosen z odrostem i kolizją pniaka. Łowienie w sektorach brzegu, odrost roślin w obrębie siedlisk. Zapis dispatch domyślnie 0, patches w pliku świata. Zakładki warsztatu w ustawieniach lokalnych.
Weryfikacja w Godot 4.8 przez check_crosscut, check_immersion, check_mastery, check_trades, tools/forge.sh i tools/living.sh (bez argumentów, --seam, --pine). Widoki klienta w logs/dispatch07.png, seam07.png, pine07.png, cut07.png, pinned07.png. Paczka builds/Szept.pck przez build.sh.

Ulepszanie u Ruty • Dwa identyczne egzemplarze na tym samym stopniu, główny z torby lub założony, drugi tylko z torby. SAVE_FIELDS przechowuje ranks (30+11) i smith_seq. Stare zapisy otrzymują zera. CHANCES oraz STEPS są w catalog.gd. Test check_temper.gd sprawdza sukces, porażkę, duplikat, błąd zapisu, zamiany, porównanie i statystyki. tools/temper.sh potwierdził próbę przez ENet. Sprawdzono grafiki w logs/upgrade_before.png, upgrade_after.png, upgrade_bag.png i herb.png. Zbudowano paczkę.

### 2026-12-16 — Czytelność walki
Serwer ustala wielokąty zagrożenia na początku przygotowania i przesyła je klientom. Parametry i wybór ataku są w game/scripts/threat.gd. Nowe klipy pochodzą z blender/scripts/bestiary.py.
Sprawdzono check_threat, check_focus, tools/focus.sh, eksport PCK oraz lokalne próby tools/reaction.sh z --wolf, --goblin i --guardian (każdy z --danger oraz wariantem z dodatkowym --near). We wszystkich sześciu przypadkach udało się uniknąć trafienia. Próby sprzedaży myszą i klawiaturą oraz otwarcia obu paneli Ruty przeszły. Nie badano opóźnień sieci zdalnej.

### 2026-12-16 — Wybór kuriera, interakcje i blokady Ruty
Menu używa Avatar i lokalnego zapisu wybranej postaci. Maska locks dotyczy indeksów trzech projektów, zmiany podnoszą revision. Starsze zapisy domyślnie mają zero blokad. Rękawice (11) nie są warunkiem kampanii.
Sprawdzono check_forge (zapis, powtórzenie żądania, pełna blokada, wykonanie zablokowanego wzoru), check_focus i tools/focus.sh. Próby tools/reaction.sh z --forge-test, --resources --hints i --resources --no-tool przeszły. Obejrzano podgląd kuriera, warsztat i stany rudy. Eksport PCK udany.

### 2026-12-16 — Bestiariusz
Serwer zapamiętuje indywidualne liczniki rodzin w bestiary. Poziom L od 2 × (L−1)² zwycięstw, limit 31. Poziomy 3/6/11 odsłaniają kolejne klasy stref. Wcześniejsze zapisy startują od zera bez rekonstrukcji z zadań. Przy nowych odmianach użyj Book.FAMILY. Strefy filtruje observed_mobs wyłącznie w kopii dla klienta.
Sprawdzono check_bestiary (stary zapis, asysty, indywidualne widoki, premie, zapis), check_threat (9 obszarów), tools/reaction.sh --book i --danger z --wolf --strong --blind, --goblin --strong, --guardian oraz --guardian --pierce. Eksport PCK udany. Długoterminowy balans wymaga obserwacji w grze.

### 2026-12-16 — Magazyn Iwa, zasięgi i zwłoki
Kategoria -2 w katalogu oznacza surowce. stock i stock_seq w zapisie v5 domyślnie startują od zera. Transfery u Iwa używają wersji i kopii zapisu. consume pobiera z torby przed magazynem przy produkcji. Zlecenia dostaw i sprzedaż nadal dotyczą torby.
Sprawdzono check_storage (1000 szt., zapis, przepełnienie torby, powtórzenie, błąd zapisu, obróbka, kowal i kuchnia), check_threat, tools/reaction.sh --storage, --fall i próby uników dla ugryzienia, wypadu oraz mocnego obrotu. Obejrzano klienta z magazynem, leżącym wilkiem i skórowaniem. Eksport PCK udany. Do regeneracji samego wilka bestiary.py przyjmuje --wolf-only po separatorze --.

### 2026-12-16 — Pusta Zmiana
Za drugim łukiem zachodniej sztolni zaczyna się obszar Sztygara. Threat.workings ogranicza pościg i wielokąty ataków. Realm.PATROL łączy oba przodki przez skrzyżowanie. Dodane żyły są na końcu T.sites, aby zachować identyfikatory zapisanych zasobów. Skrypt blender/scripts/foreman.py generuje model, klipy, portret i wózek.
Po odsunięciu wózka od punktów pracy check_mine sprawdził dojście do rud, patrol, granicę, przerwanie i wznowienie wydobycia srebra, mistrzostwo i odrodzenie. check_threat oraz tools/reaction.sh --haunt przeszły, podobnie jak eksport PCK. Na zrzutach mine_sill i mine_wind sprawdzono przejście i widoczność stref nad szynami. Balans w grupie pozostaje do sprawdzenia.

### Zapasy i żyły wielokrotnego wydobycia

Przeniesiono dostęp do zapasów do skrzyni poczty bez zmiany zapisu postaci. Dodano konfigurowalne L/P, podgląd posiłku i rozliczenie rzeczywistego przyrostu. Serwer zapisuje pozostałe cykle i pojemność w polu veins zapisu świata. Zachowano indeksy miejsc i dawne terminy odnowy. Osiem grup w kopalni i trzy pojedyncze miejsca na powierzchni. Odnowa po ostatnim cyklu trwa tyle co dawny czas pomnożony przez średnią liczbę cykli i podzielony przez liczbę miejsc grupy. To przybliżenie podaży przy ciągłej eksploatacji.

Sprawdzono check_seams (dwóch górników, przerwanie, błąd zapisu, ponowne wczytanie, wyczerpanie, rotacja, limit najedzenia), check_focus, tools/focus.sh, próby graficzne --storage, --pantry i --living --seam oraz eksport paczki. Do obserwacji pozostaje rzeczywiste tempo pozyskiwania rud przy większej liczbie graczy.

### Interakcje i zlecenia mieszkańców

Klient i serwer korzystają z T.within dla zasobów i stanowisk. Zasięg poziomy uwzględnia profesję, a osobny limit wysokości chroni przed zbieraniem z innego piętra. Widoczne wskazanie pomija zasoby zasłonięte według serwera. Na brzegu dostępna roślina ma pierwszeństwo przed łowiskiem.

T.order_ids filtruje oferty rozmówcy i dziennik przyjętych zleceń w panelu profesji. Złoty zwój wskazuje nową ofertę, turkusowy znacznik oznacza gotowość do oddania materiałów z torby. Sprawdzono check_interactions.gd, próbę graficzną tools/reaction.sh --orders u Iwa i eksport paczki.

### Obsługa NPC, kuchnia i broń dwuręczna

Wspólne sterowanie powrotem i zamknięciem, przewijanie wierszy przez VScrollBar, oddzielne indeksy receptur po sortowaniu. Warsztat pozostaje w całości widoczny. Żywność ma dziesięć stopni. Topór Przesieki ma identyfikator 72 i pliki i83, ponieważ i72 to model złoża. Generator items.py przyjmuje --longaxe, living.py tworzy klipy Axe na szkielecie Reed. review_motion.py z --axe renderuje podgląd.

Sprawdzono check_longaxe, check_intro, check_trades, check_seams, próbę graficzną tools/reaction.sh --provisions i eksport paczki. Skorygowano zasięg obu ramion po weryfikacji chwytu w Blenderze. Pomiar w Godot dotyczył jednej klatki ataku. Balans długich starć wymaga obserwacji podczas gry.

### Zielarstwo, czytelność postępu i oświetlenie kopalni

Zielarstwo 1–30 korzysta z istniejącego zapisu PD bez obcinania historycznych nadwyżek. Wszystkie profesje naliczają najwyżej PD brakujące do limitu. Szanse ulepszania są wspólne dla panelu i serwera. Średni koszt kolejnego poziomu to koszt poprzedniego pomnożony przez (1 + 1/p), bo powtarzanie wymaga tylko drugiego egzemplarza. Daje to 2, 4,22, 9,50 i 23,07 sztuki.

Sprawdzono check_herbs, check_temper, --forge-test --upgrade-test, ujęcia --sconces z obu podpór (z opcją --entrance i bez), widok postaci, profesji i bestiariusza oraz eksport paczki. Nowa oprawa ma źródło blender/scripts/sconce.py.

## 2026-12-16 — Górnictwo, profesje i warsztat Ruty

Sprawdzono check_temper, check_forge i check_herbs, wydobycie --living --seam (trzy uderzenia), warsztat --forge-test --mastered (Topór Przesieki +8 z magazynu) oraz kadry Mine z Blendera. Stare zapisy bez mastered odtwarzają historię wyłącznie z zachowanego wyposażenia w torbie i na postaci. Nie da się odtworzyć poziomu sprzedanych egzemplarzy.

### Wydobycie ciągłe, zlecenia i jakość

Sprawdzono check_seams, check_interactions, check_renewal, klienta ENet z --orders oraz --forge-test --upgrade-test i eksport Linux. Serwer zapamiętuje jakość w 41 pozycjach zgodnych z ranks, a łup niesie wylosowaną wartość do torby. Starsze egzemplarze zachowują bazowe obrażenia. Oferty odnawialne wykorzystują istniejące sloty zleceń po zakończeniu wprowadzenia u danego NPC. Postęp polowania liczy się od przyjęcia zlecenia.

16.12.2026 • Zwierzęta i źródła materiałów. Zachowano indeks mistrzostwa wilków. Dawny wspólny licznik nieumarłych pozostaje w rodzinie, bez zgadywania podziału na gatunki. Wiedza w prywatnym zapisie postaci. Sprawdzono check_discovery.gd, scenariusze tools/reaction.sh --bear, --orders i --workshop, podglądy animacji Blendera oraz eksport ./build.sh. Do dalszej oceny w grze pozostaje balans starć z niedźwiedziem na różnych poziomach.

17.12.2026 • Osobne mistrzostwa wilków i niedźwiedzi. Przy trzech rodzinach rozdzielamy licznik według zgodnych danych gatunkowych. Przy braku podziału zachowujemy wynik wilków. Czwarty licznik oznacza już rozdzielony zapis. Sprawdzono check_bestiary, check_discovery, check_renewal i check_special, w tym ponowne logowanie oraz wygaśnięcie efektu. tools/reaction.sh --fervor potwierdza wybór w kliencie i aktywację. Zweryfikowano zrzuty kart, licznika i bestiariusza oraz eksport.

17.12.2026 • Forge.FINISH określa pojedynczy składnik według slotu i docelowego stopnia. Serwer sprawdza zapasy przed losowaniem, pobiera składnik wyłącznie w kopii transakcji po sukcesie. check_temper.gd sprawdza brak materiału, błąd zapisu, porażkę, zużycie z obu źródeł i progresję do +9. tools/temper.sh potwierdził obsługę zakładki dla rękawic +8, brak możliwości próby bez kryształu i zwykłe łączenie przez ENet. Sprawdzono zrzut panelu.

17.12.2026 • Kotlina Szadzi. Południowy trakt za goblinami prowadzi do przesmyku Z=49 i polan do Z=82. Punkty patroli (−6,64) i (7,74). Zasoby odtwarza .local/blender -b --factory-startup --python-exit-code 1 -P blender/scripts/winter.py oraz python3 tools/snowstep.py, następnie ./import.sh. Srebrzysty szron ma ID 73 i ikonę i84, ponieważ i73 jest już modelem złoża. Przy odczycie starych zakładek receptur zachowano indeksy kuchni i narzędzi. Sprawdzono check_winter, check_discovery, check_bestiary, tools/reaction.sh --winter i eksport. Odsunięto południową panoramę po obejrzeniu pierwszego przejścia. Zrzuty z klienta w logs/winter_*.png.

17.12.2026 • Pasywy i kryształy. C.build_stats oblicza bazę z wyposażenia i kryształu przed pasywem. Slot 41 obsługuje osobne pole orb, bez zmiany indeksów wyposażenia i ulepszeń. Generator blender/scripts/sigils.py zapisuje modele i ikony i85–i88. check_sigils.gd sprawdza odczyt starego profilu, obrażenia, pancerz, ograniczenia aktywacji i trwałość slotu. tools/reaction.sh --sigils sprawdza wybór pasywu myszą, otwarcie pieczęci i wymianę kryształu przez ENet.

Sakwa gościńca u Ruty zwiększa 30 miejsc do 33–42. Zapis zachowuje kolejność torby i przesuwa metadane sprzętu. Sprawdzono zamianę, blokadę zmniejszenia pełnej torby, pieczęć i jakość.

17.12.2026 • Regiony i sakwa. hex.gd zawiera współrzędne osiowe, nazwy, palety, zasoby do wczytania i bramy. Kolejne komórki dopisujemy na końcu CELLS. W LINKS umieszczamy parę indeksów, punkt wspólnej krawędzi i dwie szerokości. Granice atlasu i siatki nawigacji wynikają z wierzchołków. Środowisko, wysokości i lokalne detale mapy wymagają własnej definicji. Identyfikatory złóż pozostają stałe. regions.gd obsługuje przygotowanie z 36 m, budowę z 24 m, odłączenie poza 30 m i zwolnienie po 18 s. Serwer utrzymuje dane świata i statyczne kolizje w pamięci, dołącza fizykę dla sumy obszarów graczy.
Próby check_satchel, check_regions, check_mine oraz klienckie --satchel, --tunnel, --haunt, --hex-return i --winter. Ostatni pomiar z=43–61 przy limicie 60 na RX 6500 XT, OpenGL. FPS 60,09 → 60,27. RSS na końcu 510,1 → 492,5 MiB. CPU procesu w procentach jednego rdzenia 111,1 → 98,1. P95 17,44 → 17,50 ms. Maksymalna klatka 31,97 → 28,85 ms. Krótka próba obejmuje granicę, start jest już w zasięgu przygotowania. Brak pomiaru VRAM.

17.12.2026 • Kraina Ruin (0,-1). Wejście przez północny łuk przy z=-41. Serwer sprawdza żywych strażników 10 i 11 przy przekroczeniu w kierunku północnym. Powrót wolny. Trzy dziedzińce pozostawione do dalszej rozbudowy. Witosz przy (5,4). PD w charges zgodnie z pozycjami w torbie i orb_xp po osadzeniu. infuse używa sześciu dolnych bitów na cel i maski pozycji torby powyżej, z kontrolą smith_seq. Próby check_relics, --relics i --haunt. Bez pełnego pomiaru wydajności ani długiej sesji wieloosobowej.

17.12.2026 • Zimowe polany i śledzenie produkcji. Wariant niedźwiedzia ma indeks 6 i rodzinę 3. Wygenerowanie modeli przez bear.py -- --snow, items.py -- --ore oraz watchspire.py. Lista stanowisk korzysta z istniejących indeksów MILL i KITCHEN. production.gd rozdziela zapasy i nadwyżki partii między gałęzie. Przejście do receptury ustawia partię do 10 zgodnie z ograniczeniem serwera. Próba --frost-plan obejmuje sygnet +2, odjęcie srebra z zapasów, trzy partie z magazynu i odświeżenie braków. check_production sprawdza wspólne zasoby, wydajność oraz mistrzostwo i skórowanie. Zrzuty frost_tree, frost_tower, frost_bear i snow_record w logs.

17.12.2026 • Kraina Ruin. Trzy dziedzińce, po dwóch wojowników, tarczowników i włóczników w regionie 3. Strażnicy 10 i 11 nadal sterują łukiem. Poziom terenu uwzględniony w pozycji wrogów i przeszkodach nawigacji. Zapis rozszerza stare tablice zerami bez przeliczania istniejących zwycięstw. check_bestiary.gd i check_wardens.gd sprawdziły zapis, wkład w walkę, blok, ripostę, wyjście ze strefy i niezależną wiedzę. Próby tools/reaction.sh --wardens oraz --wardens --pike z lokalnym serwerem i klientem. Obrazy w logs/dark.png, pike.png, styles.png. Do oceny w grze pozostaje trudność spotkań mieszanych.
