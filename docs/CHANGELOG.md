0 — zainstalowano narzędzia i wygenerowano 5 zestawów BLEND/GLB/PNG. Import GLB zakończony, scena wymaga skryptu valley.gd.
1 — scena uruchomiona graficznie, sprawdzono zrzut. Test ruchu 160 taktów, wysokość 1,23 m, ściana x=6,35. Ponowny import bez błędów.
2 — ENet na pętli lokalnej, autorytatywna fizyka, migawki 20 Hz, test dwóch okien, eksport PCK.
0.3.0 • Dolina Mgieł. Menu z profilami, HUD, pięć zadań, trzy rodzaje potworów, pięciu mieszkańców, ekwipunek, walka, czat i lokalny zapis JSON.
0.3.0 • Animacje szkieletowe potworów, efekty trafień i otoczenia, Alt do obsługi paska umiejętności.
0.3.0 • Naprawiono powrót z gry do menu i odizolowano profile testowe. Sprawdzono skrót KDE.
0.4 • Szlak kuriera, AStarGrid2D, fazy walki, łupy z identyfikatorami, handel i sloty, osobne rendery wyposażenia.
0.4 • Bestiariusz, stroje mieszkańców, portrety, widoczne wyposażenie, osobny kanał ekwipunku i ścieżka migracji 0.3.
0.4 — Dodano stragany Iwa i Malwy, kuźnię Ruty i bramę ruin. Źródła odtwarza ./generate_landmarks.sh.
0.5 The Living Valley • Kurier ze szkieletem, kreator, kamera z zoomem, portret i torba 3D, teren i roślinność, mapa, warsztat i dwie drogi kuriera.
0.5.1 • Pierwsza służba. Losowanie w kreatorze, dostawa do Żelisa, opcjonalna próba, pomoc i zapis wskazówek. Tarcza wymagana do bloku, czas utraty celu 2,4 s, regeneracja po powrocie i 4 s spokoju. Pierwsza skóra, warsztat po wizycie u Ruty, napary z kryształu u Malwy od etapu ruin.
0.5.2 • Autoatak na jeden cel z podejściem serwerowym, przejęcie sterowania przez gracza, ikony z Blendera, osobne paski, trwałe podpowiedzi i napary z dostawy.
0.5.3 • Swobodna kamera, LPM bez celu, opcja automatycznej kontynuacji po trafieniu. Usunięto pościg i przycisk walki. Tab jest niezależny.

## 0.5.4
- Łupy według gatunku, prowiant i zbieranie krwawnika, gotowanie u Malwy, regeneracja i opatrunki.
- Wygaszanie przeszkód na linii widoku z zachowaniem kolizji.
- Warstwy stroju na szkielecie kuriera, animacja opatrywania, podgląd sprzętu, porównania i atomowe zamiany.

## 0.5.5
Warsztat Ruty ma stałą recepturę rękawic i trzy losowe projekty. Dodano płatne odświeżanie, porównanie sprzętu, liczniki składników oraz epicki naszyjnik Skrzydła Przełęczy. Modele, ikony i statystyki wcześniejszych przedmiotów pozostały bez zmian.

## 0.6.0 • Bogactwa Doliny
Pięć profesji i pięć dobrowolnych zleceń. Zachodni szlak ze sztolnią, obozem i ruinami, strumień i łowiska na wschodzie. Nowe surowce, dwa poziomy narzędzi, obróbka partiami, kuchnia, kirys oraz nowe składniki w recepturach Ruty. Skóry i futra pozyskuje się z wilków podczas skórowania.

## 0.6.1 — World Immersion & Itemization
- Wydobycie ze ścian i wychodni, nowy ruch kilofa, poszycie leśne, powalone pnie, ławice ryb.
- Licznik przedmiotu od dwóch sztuk. Porównanie sześciu broni z zakresem obrażeń i tempem. Serwer losuje obrażenia przed premiami serii, krytykiem i gardą.

## 0.7.0 — Żyjący Świat, etap pierwszy
- Nowa odnoga kopalni, przesyłka dla Ruty, śledzenie składników w warsztacie.
- Ścinanie wybranych sosen, łowienie z brzegu i zmiana położenia odrastających roślin.

- Krwawnik Malwy rośnie przy wschodniej krawędzi północnej bramy. Zbiory i czas odnowienia bez zmian.
- Warsztat Ruty pozwala poświęcić kopię wyposażenia na próbę +1 do +4 z szansami 100%, 95%, 90% i 85%. Ulepszenia przetrwają zmianę slotu i logowanie.

### 2026-12-16
- Wilki, gobliny i strażnicy sygnalizują po dwa ataki. Strefa pozostaje nieruchoma do kontaktu, po którym przeciwnik potrzebuje czasu na powrót do ruchu.
- Umiejętności i podpowiedzi paska akcji czytają skróty z InputMap. Sprzedaż można zatwierdzić i anulować myszą. Warsztat i ulepszanie są dostępne bezpośrednio u Ruty.

### 2026-12-16
- W menu widać wybranego kuriera w ostatnio zapisanym stroju. Niedostępne zasoby mają czerwone oznaczenie i kłódkę. Przy dostępnych interakcjach może pojawić się krótkie przypomnienie.
- Kłódki u Ruty zachowują projekty podczas odświeżania. Rękawice poczty dołączają do puli losowej.

### 2026-12-16
- Bestiariusz na pasku nawigacji pokazuje mistrzostwo w walce z wilkami, goblinami i nieumarłymi. Premie i oznaczenia stref rozwijają się oddzielnie dla każdej rodziny.
- Nowe animacje i ataki to rozszarpanie wilka, rozłupanie goblina i pchnięcie strażnika. Mocne ciosy mają dłuższe przygotowanie i zadają około 35% więcej obrażeń przed obroną.

### 2026-12-16
- Iwo udostępnia prywatny magazyn surowców z wyszukiwaniem, sortowaniem, filtrami i przenoszeniem partii. Receptury korzystają z obu zapasów.
- Powiększono dziewięć stref bez zmiany odległości rozpoczęcia ataku. Wilk upada na bok i pozostaje w końcowej pozie podczas skórowania.

### 2026-12-16
- Początek sztolni pozostaje bezpieczny. Za drugim łukiem Sztygar Pustej Zmiany patroluje główny chodnik i boczne wyrobisko. W bocznej części odsłonięto kolejną żyłę żelaza i srebra. Sztygar dzieli mistrzostwo z nieumarłymi.

### Zapasy i wydobycie

- Podgląd posiłku, faktyczny przyrost najedzenia i ochrona przed zużyciem porcji przy pełnym pasku.
- Konfigurowalne skróty L i P. Skrzynia magazynu poczty zastępuje usługę u Iwa.
- W kopalni do ośmiu aktywnych żył w 22 miejscach. Wspólne cykle wydobycia, stopniowe odsłanianie skały i rotacja miejsc po odnowie.

### Zasięg interakcji i zlecenia

- Zwiększono tolerancję zbierania, skórowania, pracy przy złożach i dostępu do skrzyni. Ujednolicono zasięg wskazania i pracy.
- Rozmówcy pokazują własne zlecenia. Po rozliczeniu ostatniego zlecenia oferta zostaje wygaszona. Oznaczenia nad mieszkańcami zależą od postępów i zapasów danej postaci.

### Rozmowy, żywność i Topór Przesieki

- Wstecz i krzyżyk w panelach mieszkańców. Przewijanie handlu, łupów, przetwarzania, narzędzi, kuchni i dłuższych list zleceń.
- Dziesięć stopni najedzenia, uporządkowanie ofert i receptur oraz podgląd składników.
- Nowy topór dwuręczny w losowanej ofercie Ruty z ikoną i animacjami oburęcznymi.

### Czytelność i progresja

- Całkowite wartości najedzenia, ukrycie nazw i obrysów nieznanych ataków, dwie oprawy pochodni w sztolni.
- Kolejne stopnie ulepszeń mają szanse 100/90/80/70%. Zielarstwo rozwija się do poziomu 30. Koniec naliczania PD po osiągnięciu limitu każdej profesji.

## 2026-12-16 — Górnictwo, profesje i warsztat Ruty

Nowa animacja Mine z oburęcznym chwytem i efektami kontaktu. Wszystkie profesje do 30, ulepszanie do +9, receptury do +8 zależne od udanych połączeń i noszonego wyposażenia. Serwer odrzuca nieaktualną ofertę i poziom receptury.

### Wydobycie ciągłe, zlecenia i jakość

- Kontynuacja cykli tej samej żyły z możliwością przerwania interakcją.
- Odnawialne dostawy dla Ruty, Iwa i Malwy oraz polowania dla Żelisa.
- Indywidualna jakość broni, uwzględniana przy trafieniach, porównywaniu i łączeniu.

16.12.2026 • Wiedza o świecie
- Wilki i niedźwiedzie dzielą mistrzostwo zwierząt. Dodano niedźwiedzia na południowo-zachodniej polanie, jego portret, ataki, łupy i skórowanie.
- Odkrycia źródeł materiałów, śledzenie receptur i zleceń na HUD oraz przybliżone obszary na mapie. Odkrycia nie tworzą przedmiotów.

17.12.2026 • Wilki i niedźwiedzie mają osobne premie i widoczność stref. Ważone losowanie nowych broni daje 0,2% szans na jakość powyżej +80%, 0,01% powyżej +95% i 0,001% na +100%. Zapał bojowy od poziomu 3 daje +20% obrażeń przez 30 s za 30 WYT, odnowienie slotu 75 s.

17.12.2026 • Ruta wymaga materiałów wykończeniowych na +4, +6, +8 i +9. Składnik przepada tylko po sukcesie. Dodano śledzenie, podgląd zapasów i powiadomienie po zdobyciu brakującego składnika do posiadanej pary.

17.12.2026 • Dodano Kotlinę Szadzi, przejście za goblinami, zimową pogodę, mapę i dwa patrolujące bałwany. Osobne mistrzostwo i trzy strefy. Wytop srebra z dwóch grudek srebrzystego szronu i węgla u Ruty od 2. poziomu górnictwa.

17.12.2026 • Wybór pasywu od poziomu 4, Pieczęć Białego Kuriera i jeden slot magiczny z trzema wymiennymi kryształami. Porównania przedmiotów uwzględniają wpływ wyposażenia na wybrany pasyw.

Sakwa gościńca u Ruty zwiększa 30 miejsc do 33–42. Zapis zachowuje kolejność torby i przesuwa metadane sprzętu. Sprawdzono zamianę, blokadę zmniejszenia pełnej torby, pieczęć i jakość.

17.12.2026 • Dolina Mgieł, Zimowa kraina i Nawiedzona kopalnia mają równe sześciokątne obszary. Przesmyk za goblinami prowadzi na południe, sztolnia za bezpiecznymi złożami skręca na zachód. W kopalni powstała pętla grot z nowymi podporami i dłuższą trasą Sztygara. Dodano atlas, oznaczenie bieżącej lokacji i wygaszaną nazwę. Klient odłącza odległe regiony, serwer uwzględnia obecność wszystkich graczy. Sakwa jest widoczna przy biodrze kuriera.

17.12.2026 • Licznik FPS w ustawieniach, pięć poziomów kryształów i szlif u Witosza. Miejscowe odsłanianie sklepienia w kopalni. Za strażnikami otwiera się droga do północnej Krainy Ruin.

17.12.2026 • Śledzone receptury na mapie i w rzemiośle, rozwijane składniki, warianty i skróty do produkcji. Warstwowe żyły czterech minerałów i poprawiona maska podziemi. W Zimowej Krainie pięć bałwanów, niedźwiedź śnieżny i wieża magów. Pieczęć Białego Kuriera ma teraz 0,5% szansy na pojedynczego bałwana.

17.12.2026 • Mroczne dziedzińce
- Chłodna mgła, wiatr i echa, spękane mury, martwe drzewa i pozostałości uzbrojenia.
- Tarczownik podnosi tarczę przez 0,64 s. Niebieski krąg oznacza 1,72 s gardy. Trafienie redukuje obrażenia o około 80% i wywołuje jedną kontrę po 1,4 s.
- Włócznik kontroluje dystans pchnięciami na 8 i 10 m oraz zamachem o kącie 166°. Zwiększone strefy pozostałych przeciwników.
- Bestiariusz przyznaje po 10 PD za stworzenie i przypisany styl. Premie sumują się do 30% za stworzenie i 10% za styl. Progi widoczności pozostają na poziomach 3, 6 i 11.

17.12.2026 • U wrót zamczyska
- Stworzenia mają atak podstawowy, średni i mocny. Style odsłaniają Gardę od poz. 3, Blok i kontratak od poz. 11 lub Podcięcie od poz. 6. Podcięcie spowalnia o 35% na 2,5 s bez osłabiania uniku.
- Kamienny łuk i dwaj strażnicy pozostali w Dolinie. Pieczęć strzeże przełęczy, a na końcu placu w Krainie Ruin stoi zamknięta brama zamczyska.
- Zapał bojowy wymaga 2 s przygotowania. Trafienie zadające obrażenia przerywa przygotowanie. Koszt i odnowienie liczą się od rozpoczęcia.
- W kuźni Ruty stół z bronią otwiera warsztat, kowadło otwiera ulepszanie. W śledzonych recepturach można wytwarzać bezpośrednio przy stanowisku i zmieniać liczbę partii.

17.12.2026 • Serce ze śniegu
- Ruch, skok, unik, atak lub obrażenia przerywają Zapał bojowy w trakcie przygotowania. Obrót kamery nie przeszkadza.
- Naturalna regeneracja zużywa 1 punkt najedzenia na każde 10% maksymalnego HP faktycznie odzyskane.
- Witosz przeniósł się pod wieżę. Przyjmuje zlecenia szlifowania i opowiada o pieczęci odblokowującej pusty slot. Kryształy wyposażenia wypadają z przeciwników.
- Poznanie specjalnych umiejętności stylów wymaga walki z przeciwnikiem, który skorzystał z danej zdolności. Jedno losowanie na pokonanie, 1% szansy i gwarancja najpóźniej przy 175. próbie.

18.12.2026 • Filtry i przewijanie ekwipunku, Żurawity oraz dwie kieszenie na jaja echa. Na poziomie 2 można wybrać ciężki atak lub Zapał bojowy. Na poziomie 4 dochodzi Kamienny płaszcz albo Drugi oddech pod klawiszem 3. Dolina przygotowuje teren w tle i włącza obiekty partiami.

18.12.2026 • Za bramą w Krainie Ruin otwarto Plac Zamkowy. Zachodnia pętla kopalni prowadzi przez maszynownię do złóż żelaza i srebra. Zapiski „Ostatniego transportu” łączą obie lokacje. „Wyjdź z gry” zamyka listę opcji menu pauzy.

18.12.2026 • Podziemne jezioro Ciche Oko z pstrągami, grupowanie przedmiotów w widoku „Wszystkie” oraz zadanie „Echo na pasie” w Krainie Ruin. Każdy z dziewięciu rodzajów przeciwników ma własne jajo. Sześć nowych ikon i pomost wykonane w Blenderze.

18.12.2026 • Mirost zleca „Dzwon powrotu” przy pomniku kurierów w Krainie Ruin. Księga Miry pozostaje niezależnym odkryciem. W kopalni można zwiedzić Kryształowy Chór. Torba ukrywa wolne miejsca i nadal pozwala przeciągnąć wyposażenie na puste tło listy.

18.12.2026 • B otwiera i zamyka bestiariusz, L uruchamia warsztat przy Rucie. Statyczne symbole drzew na mapie są rysowane wspólnie. Kwiaty współdzielą połączoną geometrię z kolorami wierzchołków, zachowując cienie i kołysanie.

18.12.2026 • Kuchnia pozostaje u Malwy. Oznaczenia zadań mają priorytet czerwony, żółty, biały. Droga kopalniana omija dom, rozsunięto cokoły przy zachodnim trakcie. Bestiariusz pomija opis PD za udział. Uśpione heksagony pozostają w pamięci, dopóki wystarcza RAM.

18.12.2026 • Poprawiono namioty przy drodze do kopalni. Dziennik rozdziela fabułę, rozwój, zadania poboczne i zlecenia. Przejście do drzewka produkcji pojawia się jako ikona zakładki po rozpoczęciu śledzenia.

18.12.2026 • Opisy przedmiotów są nad filtrami i suwakiem. Kowadło pomija puste i niedozwolone miejsca, a po wyborze pokazuje zgodne kopie. Pod minimapą pozostają cele i receptura. Powiadomienia zanikają po lewej nad czatem.

18.12.2026 • Dzwon powrotu i ukryta księga Miry znajdują się w lesie przy zachodniej granicy ruin. Zaktualizowano wskazówki i mapę. Usunięto tarcze przenikające korzenie drzew na dziedzińcach.

19.12.2026 • Przenośny bootstrap i start gry, kontrola zasobów, usunięcie lokalnych ścieżek z modeli i grafik, instrukcja synchronizacji oraz aktualizacja pamięci projektu.

19.12.2026 • Instalator wykrywa zgodne programy, oferuje trzy tryby pracy, diagnostykę, instalację offline i opcjonalne czyszczenie archiwów. Dokumentacja uwzględnia publiczne repozytorium.

19.12.2026 • Ujednolicono instrukcje synchronizacji między komputerami. Po każdym commicie Codex wykonuje zwykły push do repozytorium projektu.

19.12.2026 • Szlif założonego Żurawitu, zakup sakwy u Iwa, srebrne futro w recepturze, blokada tarczy przy broni dwuręcznej oraz usuwanie stosu z torby po potwierdzeniu.

19.12.2026 • Pasywy dziewięciu jaj w bestiariuszu i nowe kombinacje bojowe. Szanse kowadła 50–10%, mocniejsze premie i składnik przy każdym sukcesie od +4.
20.12.2026 • Cechy i bonusy dziewięciu stworzeń, dziedziczenie jednego efektu przez jajo, trzy sekcje bestiariusza i zużycie materiałów także przy porażce.
20.12.2026 • Południowe wyrobiska, gobliny pod nadzorem nieumarłych i hutniczy odzysk żelaza z odłamków metalu.
20.12.2026 • Górnicy i Odprysk, drugi Sztygar, rozjazd do rud żelaza i kuźni goblinów, przebudowa pomostu.
20.12.2026 • Ogień, obudowy chodników i pomosty w hucie. Poprawione położenie domu Ruty, brzóz oraz oświetlenie przy straganach.
24.12.2026 • Sprawdzono pełną instalację na Linux Mint 22.2. Usunięto ścieżki domowe z 11 modeli BLEND blokujących bootstrap i dostosowano test check_living do bieżącej obsługi warsztatu.
24.12.2026 • Ikony i kategorie zadań u NPC, kolor poziomu zagrożenia nad potworami i w panelu celu, wspólne HP z premią 10% podstawy za poziom przewagi. Dodano test dwóch klientów tools/shared_hp.sh.
24.12.2026 • Bestiariusz odsłania gatunki po pierwszym zwycięstwie i cechy po wytopie echa w torbie. Dodano liczniki, powiadomienia i prywatny zapis odkryć postaci oraz test obserwatora.
24.12.2026 • Znaczniki i podświetlenie potrzebnych celów do 12 m od postaci. Dziennik pokazuje całą linię fabularną z dynamicznymi numerami wspólnymi dla rozmów i panelu celu. Sprawdzono grę dwóch postaci przy tym samym krzaku mięty.
24.12.2026 • Dzwon powrotu i meldunek Ruty odblokowują się wraz z fabułą. Malwa ma osobne przyciski przyjęcia zadania i oddania krwawników. Nad potrzebnymi obiektami pozostały ikony bez kolorowych nakładek.

25.12.2026 • Szlak Kuriera prowadzi od pierwszej rozmowy przez pomoc pięciu mieszkańcom, kopalnię, warsztat i zimową wyprawę do ruin. Każdy mieszkaniec ma trzy przysługi, własne usługi i odnawialne zlecenia. Dziennik ukrywa przyszłe etapy. Zapis v6 przenosi dawne postępy.

25.12.2026 • Ruta wydaje Kilof ucznia za „Trzonek z przecinki”. Cele terenowe czekają na raport u zleceniodawcy, a dziennik i znaczniki pokazują gotowość. Zapis v7 zachowuje wcześniej zdobyte narzędzia. W zachodnim lesie ruin powstały plac Dzwonu Powrotu z siedziskami i osobne archiwum Miry połączone kamienną drogą.

25.12.2026 • Bestiariusz grupuje wiedzę według rodzaju i stylu. Katalog pod ikoną książki pokazuje wyłącznie odkryte odmiany i ich zwycięstwa. Podniesienie jaja z łupu odkrywa przypisany efekt. Zachowano wcześniejsze odkrycia i wydzielono licznik goblinów górników.

25.12.2026 • Cechy i bonusy pasywne należą do rodzaju stworzenia. Odmiany korzystają ze wspólnych pul efektów w walce i łupach. Karta rodzaju pokazuje odkrycia według dotychczasowych ID i wartości. Katalog służy do przeglądania odkrytych odmian.

25.12.2026 • Wyposażony pas określa liczbę dostępnych kieszeni na jaja. Zmiana pasa przenosi jaja do torby lub jest blokowana przy braku miejsca. Obie odmiany niedźwiedzia współdzielą ataki i komplet efektów. Przeglądanie odmian odbywa się w katalogu.

30.12.2026 • Mały jednorożec z leśnej polany broni się po sprowokowaniu. Niedźwiedzie otrzymały Pazury, a jednorożec Kopyta. Serwer sygnalizuje trafienia wieloczęściowe oraz kolejne fazy szarży, fali i wierzgania. Bestiariusz zachowuje poprzednie odkrycia i wyświetla oba style.

30.12.2026 • Bestiariusz rozdziela ataki i efekty rodzaju od stylu. Jednorożec ma trzy własne ruchy, Kopyta zachowują kopnięcie, a skok należy do Niedźwiedzia. Serwer łączy właściwości atrybutów także przy losowaniu jaj. Karty otrzymały portrety gatunków i ikony stylów. Zachowano ID odkryć.

30.12.2026 • Każdy rodzaj ma trzy ataki odkrywane przez „Silny na” na poziomach 3, 6 i 11, jedną cechę i jeden bonus. Style mają wspólną listę wpisów odkrywanych pojedynczo po zebraniu właściwego jaja. Zachowano wcześniejsze odkrycia i przeniesiono skok drapieżnika, Nagonkę i Polarnego łowcę do Pazurów.

31.12.2026 • Znaczniki w świecie łączą zadania i wiele śledzonych receptur. Miniatury pokazują osobne liczniki przy wspólnym źródle, a skrzyżowane miecze oznaczają polowanie. Mapa pozwala przełączać i wyłączać pojedyncze zakładki postaci.

31.12.2026 • Pole ostrzegawcze każdej fazy ataku widzą tylko postacie znające dany ruch w bestiariuszu. Jedynym wpisem Pazurów jest Rozszarpanie pazurami. Trzy wycofane jaja wiedzy z torby dają po 8 zł przy wczytaniu. Wcześniejsze jaja echa działają na pasie.

31.12.2026 • Każdy z sześciu stylów ma jeden atrybut odkrywany z jaja wiedzy. Usunięto nadmiarowe ruchy oraz profile bojowe stylów. Starsze postacie odzyskują wartość wycofanych jaj z torby i pasa.

31.12.2026 • Wybór postaci pozwala trwale usunąć nieaktywną postać po potwierdzeniu jej imienia. Ruch i obrażenia przerywają opatrywanie. Umiejętności z czasem przygotowania otrzymują 30% odnowienia po przerwaniu i 100% po sukcesie.

31.12.2026 • Mira wydaje Puste jajo dające +10 maks. HP w aktywnej kieszeni pasa. Oznaczenia przeciwnika pozostają przy jego pozycji podczas animacji, a odliczanie ataku ma osobne miejsce obok informacji o zdrowiu.

31.12.2026 • Bestiariusz pokazuje tylko karty odkryte zwycięstwem. Pasek nad przeciwnikiem ma stałą szerokość i liczby HP. Serwer zapisuje region, położenie i kierunek postaci oraz sprawdza miejsce powrotu po ponownym zalogowaniu.

31.12.2026 • Znaczniki przeciwników poruszają się płynnie razem z modelem. Zimowa kraina zyskała sześć sosen szadziowych od poziomu 4 drwalstwa. Dziennik wyróżnia otwarte zadania rozwojowe, a wyposażenie pierwszej lokacji ma oznaczenie T1.

01.01.2027 • Pięć profesji zaczyna się od poziomu 0 i lekcji u mieszkańców. Zapis v8 zachowuje dorobek postaci. Dodano poziomy materiałów i cztery odmiany drewna I ze stałymi źródłami, wspólnymi licznikami receptur i serwerowym losowaniem rodzaju zbioru.

01.01.2027 • Torba i magazyn korzystają ze wspólnych kategorii, w tym Zbieralnictwa i Nieznanych. Stosy mieszczą 200 sztuk, Shift + LPM dzieli stos, a przeciąganie łączy. Ikony surowców pokazują tier i ilość. Zapisano zasady porządkowania mechanik na wczesnym etapie rozwoju.

01.01.2027 • Rozdzielono łup niedźwiedzi i skórowanie. Ruta korzysta z rodzin skóry i futra. Mirost odbiera pióro osobnym przyciskiem po raporcie o dzwonie. Poprawiono sprzątanie przedmiotów zadaniowych i ikony kategorii.

01.01.2027 • Ruta wymaga potraw od +4. Śledzenie rozwija brakujące półprodukty i sumuje znaczniki. Trzy typy łowisk korzystają z jednej rodziny ryb. Łup z walki trafia do torby z kolejką powiadomień i ręcznym odbiorem nadwyżki. Doprecyzowano zasady celowanych testów.

01.01.2027 • 27 zleceń w tle z ręcznym odbiorem i zielonymi zwojami. Księga Materiałów (N), trwałe poszukiwania i wspólne miniatury źródeł. Zapis v9.

01.01.2027 • Jedno proceduralne zlecenie na NPC ze wspólnej puli, trzy poziomy, indeks nowych czynności, lokalne zielone zwoje i ręczny odbiór pieniędzy bez oddawania materiałów. Zapis v10.

- 01.01.2027 • Księga Wiedzy łączy Bestiariusz i Księgę Materiałów. Rozwijane siatki wariantów i ręczne znaczniki uwzględniają wyłącznie potwierdzone odkrycia postaci.

- 01.01.2027 • Wiele stylów jednej odmiany, Gryzienie i Grupa, patrol trzech Wilków śnieżnych, osobny Bestiariusz pod B i Katalog potworów w Księdze Wiedzy.

- 01.01.2027 • Receptury wskazują właściwe stanowiska, serwer sprawdza dostęp do końca pracy. HUD rozdziela wzmocnienia i osłabienia. Szansa na Pieczęć Białego Kuriera wzrosła z 0,5% do 10%.

- 01.01.2027 • Finały krain wyznaczają limit poziomu. Mapa pokazuje pieczęcie, księga poznane krainy źródeł, a magazyn przewijane grupy. Witosz przyjmuje pieczęć z torby. Mirost nagradza Butami wędrowca I.

- 01.01.2027 • Karta postaci C w stylu atlasu, podpowiedzi ze źródłami statystyk, jedno zlecenie rozmówcy i wspólna lista potraw w Kuchni Malwy.

- 01.01.2027 • Księga umiejętności, Ostatni Hamulec ze wspólną animacją sieciową, grafitowa karta C i wyróżnione odbiory zadań oraz zleceń.

- 01.01.2027 • Grzęzawisko połączone z obozem w Dolinie, trzy obozy i patrole Goblinów Tragarzy. Niezależne cechy i bonusy rodzaju, „Nogi za pas”, siedliska w katalogu oraz oznaczenia obrony i ataków zależne od wiedzy obserwatora.

- 01.01.2027 • Węższy trakt na Grzęzawisko, wspólne podłoże i runo, trzy źródła grzybów bagiennych, Grupa według składu patrolu, katalog według rodzaju i kłódki na odkrytych kartach Bestiariusza.

- 01.01.2027 • Magazynowanie materiałów w Księdze umiejętności, filtr łupu Witosza według etapu, podgląd odmiany i szans zbioru, stałe kropelki wariantów, czytelniejsze liczniki i wspólny motyw atlasu w całej grze.

- 01.01.2027 • P otwiera wyłącznie rozwój profesji. Receptury i narzędzia są dostępne przy odpowiednich stanowiskach. Poprawiono wskazówkę w zadaniu „Ogień pod tyglem”.

- 01.01.2027 • Sąd Ostateczny pod 4 z animowanymi skrzydłami, aureolą i niezależnym odnowieniem. Ostatni Hamulec działa 20 s. Animacja zamachu korzysta z czasu ciosu ustalonego przez serwer.

- 01.01.2027 • Dodano równoczesne wyposażenie fizyczne i duchowe z podglądem pod I i C. Nowy slot skrzydeł obsługuje Sąd Ostateczny i nakładanie jego efektów na fizyczny model. Dotychczasowy sprzęt zachowuje miejsca.

- 01.01.2027 • „Przesyłka zza grobu” na Placu Zamkowym wprowadza Barnabę, Martwego Listonosza i pierwsze fizyczne skrzydła T1 z projektem u Ruty. Sąd Ostateczny wymaga nośnika, po zdjęciu wygasa i zachowuje odnowienie. Kwoty w grze oznacza moneta z żurawiem.
