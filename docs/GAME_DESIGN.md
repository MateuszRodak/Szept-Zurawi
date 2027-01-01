# Wizja i zasady gry

Kurier odkrywa świat przez podróże, zlecenia, walkę i pracę. Rozwój ma otwierać sensowne wybory wyposażenia, specjalizacji i szlaków zdobywania materiałów. Dostęp do trudniejszych miejsc wynika z geografii, zagrożeń i wiedzy zdobytej w grze. Pierwsze lekcje profesji prowadzą przez początek fabuły. Dalsza specjalizacja jest dobrowolna.

## Skalowalność

Skalowalność jest zasadą projektowania całej gry od pierwszego prototypu. Nie znamy docelowych poziomów postaci i profesji ani liczby profesji, przedmiotów, wariantów materiałów, tierów, rodzajów stworzeń, stylów, atrybutów, umiejętności, przeciwników, NPC, lokacji, biomów, plastrów mapy, zadań czy receptur. Aktualna zawartość i progi balansu mogą się zmieniać.

Dodanie kolejnego elementu znanej kategorii powinno polegać głównie na dopisaniu definicji. Łącz komponenty i szablony przez trwałe ID. Nazwy służą prezentacji. Oddziel tabele progresji, parametry i warunki zgodności od kodu wykonującego mechanikę. Listy, siatki i przewijanie dostosuj do liczby widocznych wpisów. Sprawdzaj koszt przy większej liczbie graczy i obiektów. Relacje wyznaczaj raz albo po zdarzeniu, przetwarzaj tylko zainteresowane obiekty. Rozwiązuj rzeczywiste problemy bieżącej zmiany, bez przebudowy niezależnych systemów na zapas.

## Wczesny etap rozwoju

Twórca regularnie gra w Szept Żurawi. Osobiście ocenia grywalność, balans, ergonomię, wygląd i progresję postaci. W kolejnych poleceniach zgłasza błędy wizualne i funkcjonalne oraz uwagi do mechanik. Każdą iterację kończymy techniczną weryfikacją zmienionych funkcji i ich bezpośrednich zależności. Wybieramy krótkie, celowane próby. Unikamy rutynowego uruchamiania pełnego zestawu, symulowania całej rozgrywki i budowania zbędnej infrastruktury.

Projektujemy grę przez eksperymenty i kolejne próby w świecie. Decydują aktualne założenia, spójność rozgrywki, prostota kodu i łatwość dalszych zmian. Gdy mechanika się zmienia, można zastąpić poprzednie rozwiązanie, uprościć struktury danych i usunąć zbędny kod, przedmioty, duplikaty oraz nieaktualne opisy. Sprawdź najpierw powiązania z łupem, zadaniami, recepturami, ulepszeniami i zapisem.

Nie dopisuj zastosowań tylko po to, by zachować dawny przedmiot. Jeśli jego rola pozostaje otwarta, można go odłożyć do „Nieznanych”. Przy kolejnych przeglądach zdecyduj, co wykorzystać, a co usunąć. Porzucone pomysły można odtworzyć z historii Gita albo zaprojektować od nowa. Unikaj rozbudowanych warstw zgodności dla wycofanych mechanik.

Rzeczywiste zapisy gracza podlegają ochronie. Jeżeli zmiana wymaga resetu, poinformuj użytkownika przed jego wykonaniem. Nie usuwaj zapisów postaci bez wyraźnego polecenia. Do testów używaj odizolowanych danych.

Dopuszczamy etapy bez zakończenia i mechaniki z otwartymi decyzjami. Zgłaszaj brakujące elementy krain, przeciwników, przedmiotów, profesji i zadań. Pozostaw miejsce na przemyślaną zawartość. Nie dodawaj przypadkowych warunków tylko po to, by zapełnić tabelę.

## Ukończenie krain i poziom postaci

Maksymalny dostępny poziom równa się liczbie **różnych trwale ukończonych klastrów** postaci. Kolejność jest dowolna. Nowa postać zaczyna na poziomie 1. Wejście odkrywa krainę, a ukończenie jej finału odblokowuje ją na stałe. Można swobodnie podróżować przed ukończeniem.

| Kraina | Warunek ukończenia |
| --- | --- |
| Dolina Mgieł | Automatycznie przy tworzeniu postaci. Jedyny wyjątek startowy. |
| Zimowa kraina | Po „Wieży pośród śniegu” zakończyć „Serce ze śniegu” u Witosza i przynajmniej raz osadzić Żurawit. Zachowaj zaliczenie po wyjęciu. |
| Nawiedzona kopalnia | Finał do zaprojektowania. „List spod skał” i prace górników nie zamykają historii kopalni. |
| Kraina Ruin | Zakończyć „Dzwon powrotu” z raportem u Mirosta i oddać mu pióro w „Ostatniej pieczęci”. W ten sposób kończy się wątek warty i rodzin kurierów. |
| Plac Zamkowy | Finał do zaprojektowania. Poszukiwania z „Ostatniego transportu” łączą kilka krain i pozostają opcjonalne. |
| Grzęzawisko | Finał do zaprojektowania. Wejście, badanie obozów i polowanie nie zwiększają limitu. |

Dla kolejnej krainy określ, jaki problem gracz rozwiąże po poznaniu miejsca. Może to być finał lokalnej historii, boss lub uruchomienie istotnego mechanizmu. Podstawowe narzędzia, nauka profesji, pierwszy zbiór, rozmowa czy zwykłe zwycięstwo wprowadzają w przygodę. Jeśli brakuje zakończenia, pomiń warunek. Sprawdź progi poziomu postaci, dostępność sprzętu i osiągalność finału przed zwiększeniem limitu.

Każde ukończenie zwiększa limit o jeden. Do awansu potrzebne są również zgromadzone PD. Na granicy można napełnić bieżący pasek do 100%. Dalszych PD postaci nie naliczaj do zwiększenia limitu. Wtedy wykorzystaj zachowane PD. Profesje rozwijają się niezależnie. Starsze postacie zachowują poziom i PD nawet ponad limit. Kolejny awans wymaga limitu co najmniej równego nowemu poziomowi.

Obecnie można osiągnąć poziom 3 przy 260 PD i zapełnić pasek do 480 PD. Dalsze awanse, sprzęt i umiejętności wymagające poziomu 4 lub wyższego poczekają na kolejne finały. To tymczasowy skutek dostępnej zawartości.

Mapa **M** ukrywa nieodkryte krainy oraz ich liczbę. Odwiedzone oznaczaj wygaszoną pieczęcią, ukończone złotą pieczęcią i obrysem. Wskazanie pokazuje stan, wpływ na limit oraz poznane etapy celu. Pomijaj nieustalone wymagania. Na mapie podawaj liczbę ukończonych krain i limit, w panelu **C** poziom i limit. Pierwsze ukończenie sygnalizuj jednorazową animacją.

## Preferencje gracza

- Najpierw wiarygodność z perspektywy gracza. Złoża wyrastają ze skał, rośliny mają siedliska, stanowiska mają gospodarzy lub wyraźne przeznaczenie. Każda przeszkoda blokująca ruch musi być widoczna.
- Oszczędny HUD. Cele i śledzenie pod minimapą, zanikające powiadomienia z lewej nad czatem. Tooltip ponad kontrolkami, bez ×1. Kontekstowe podpowiedzi po zwłoce. W panelach przewijanie, Wstecz i X.
- Ręczny atak, opcjonalna seria i kamera według README. Kierunek ciosu przeciwnika zostaje ustalony przy przygotowaniu. Widoczna strefa i rozstrzygnięcie serwera muszą się pokrywać. Animacja czytelna także bez oznaczeń.
- Testowo od poziomu 1 można przypisać Ostatni Hamulec. Na poziomie 2 dochodzą Ciężki atak i Zapał bojowy. Na poziomie 4 dochodzą Kamienny płaszcz lub Drugi oddech oraz niezależny wybór pasywny. Zmiany poza walką zachowują odnowienia.
- Głód, jedzenie i wielorazowe opatrunki wspierają planowanie wypraw. Najedzenie pokazuj w liczbach całkowitych z zachowaniem precyzji obliczeń.

## Gospodarka i odkrycia

Sakwa zwiększa wspólną pojemność. Magazyn przy skrzyni przechowuje materiały osobno dla każdej postaci. Rzemiosło korzysta z obu zasobów. Gotowanie odbywa się przy palenisku Malwy poprzez usługę „Kuchnia”. Warsztat i ulepszanie mają oddzielne interfejsy. Blokada pozycji chroni ją przed płatnym odświeżeniem.

### Dostęp do stanowisk

**P – Profesje.** Klawisz i ikona kilofa zawsze otwierają bezpośrednio przewijaną listę profesji. Każdy wpis pokazuje ikonę, nazwę, opis i narzędzie. Przed nauką wskazuje zadanie i nauczyciela. Po nauce pokazuje poziom, PD w bieżącym poziomie, pasek postępu, aktualne premie i odblokowane możliwości. Przy maksymalnym poziomie podaje sumę PD. Panel nie ma zakładek, receptur, sterowania produkcją ani pamięci ostatniego stanowiska.

Receptury wybierasz i przypinasz przy właściwym stanowisku. Użyj interakcji w świecie (domyślnie **E**) albo odpowiedniej usługi mieszkańca. Śledzenie składników nadal działa w terenie. Odejście przerywa pracę bez pobrania składników. Te same zasady obowiązują przy produkcji ze śledzonego planu. Zbieranie surowców w terenie nadal wymaga odpowiedniej profesji i przenośnego narzędzia.

| Stanowisko | Czynności |
|---|---|
| Stół Ruty | Trzonki, deski, wyprawianie skór i futer, odzyskiwanie i wykonywanie narzędzi |
| Piec Ruty | Wytop miedzi, żelaza i srebra |
| Warsztat Ruty | Kord kuriera i projekty wyposażenia |
| Kowadło Ruty | Ulepszanie wyposażenia |
| Palenisko Malwy | Gotowanie, również z rozmowy |
| Huta goblinów | Przetop odłamków metalu na żelazo |

Ruta obsługuje też projekty i ulepszenia osobiście przy kuźni. W warsztacie wybierz „Stałe receptury”, aby wykonać kord. Przy stole Ruty po nauce fachu można odzyskać brakujące narzędzie ucznia, a od poziomu 3 wykonać narzędzie mistrza. Narzędzia wykonuje się pojedynczo. Przy palenisku wybierz „Kuchnia” w rozmowie z Malwą.

Drzewo produkcji rozlicza wspólne zapasy, braki i wydajność półproduktów. Mapa podaje obszary znanych źródeł. Wiedza o łupie nie przyznaje przedmiotu. U NPC złota gwiazda wskazuje fabułę, niebieski romb zadanie poboczne, a stonowana zielona kartka zlecenie. Przy rozmowie rozpoczynającej zadanie gracz widzi kategorię przed interakcją. „Skórzane mocowania” i „Serce ze śniegu” są zadaniami pobocznymi. Dziennik zachowuje osobną zakładkę rozwoju.

## Rozmowy z mieszkańcami

W rozmowie pokazuj dialog, dostępne zadania i raporty, odblokowane usługi oraz wyjście. Każda usługa ma jeden punkt wejścia. „Kup” otwiera sklep, „Sprzedaj” otwiera sprzedaż u Iwa, „Kuchnia” u Malwy udostępnia przepisy, „Warsztat” u Ruty służy do wytwarzania wyposażenia, a „Ulepszanie” do łączenia przedmiotów. Skróty pojedynczych zakupów, gotowania i śledzenia składników pozostaw we właściwym widoku usługi.

## Szlak Kuriera i zaufanie mieszkańców

Zakładka „Fabuła” odsłania tylko bieżący etap i ukończone zadania. Dziennik, rozmowa i panel celu korzystają z jednej numeracji. Złota gwiazda oznacza fabułę, niebieski romb zadanie poboczne, a stonowany zielony zwój zlecenie. „Szlak otwarty” zamyka historię bez kolejnego numeru.

Po osiągnięciu celu w terenie zadanie ma stan **Gotowe do oddania**. Dziennik i panel celu podają imię, nad mieszkańcem pojawia się znacznik oddania w kolorze kategorii. W rozmowie wybierz „Zdaj raport” lub oddaj wymagane przedmioty. Dopiero wtedy dostajesz nagrody, dostęp do usług i następny etap. Rozmowa będąca całym celem od razu zamyka etap. Przy zdobyciu kilofa jeden odbiór rozlicza oba powiązane zadania.

| Nr | Zadanie | Cel | Rozliczenie |
|---|---|---|---|
| 1 | Ostatni lot poczty | Odszukaj starszego na środku placu. | Rozmowa z Mirostem |
| 2 | Pięć par rąk | Pomóż każdemu raz w dowolnej kolejności. Dziennik pokazuje pięć osób i licznik. Raport otwiera kolejne lekcje profesji. | Mirost |
| 3 | Kilof kuriera | Wykonaj „Trzonek z przecinki”. | Odbiór kilofa u Ruty |
| 4 | Pierwsza żyła | Wydobądź miedź przy zachodniej sztolni. Raport otwiera obróbkę i opcjonalny meldunek. | Ruta |
| 5 | Ogień pod tyglem | Przetop rudę na sztabkę przy piecu Ruty. | Ruta |
| 6 | Złamana klamra | Zrób miejsce na dwa kaftany. Rozmowa otwiera warsztat, ulepszanie i poszukiwanie zapisków transportu. | Rozmowa z Rutą |
| 7 | Drugi szew | Spróbuj połączyć dwa identyczne przedmioty tego samego stopnia. Niepowodzenie także liczy się do celu. | Ruta |
| 8 | Ślady na trakcie | Pokonaj dwa wilki w Dolinie. | Żelis |
| 9 | Zasadzka tarniny | Pokonaj trzy gobliny w Dolinie. Po raporcie Ruta może zaoferować kolejne projekty. | Żelis |
| 10 | Wieża pośród śniegu | Odszukaj Witosza na południu. Odblokuj szlif Żurawitów i opcjonalne „Serce ze śniegu”. | Rozmowa z Witoszem |
| 11 | Śnieżni listonosze | Pokonaj dwa bałwany w Zimowej krainie. | Witosz |
| 12 | Sygnał z ruin | Pokonaj strażnika Doliny. Do przejścia przez bramę obaj wartownicy muszą być martwi. Żelis przekazuje Pióro z pieczęcią. Po raporcie list Miry otwiera „Echo na pasie”. | Żelis |
| 13 | Warta bez imion | Pokonaj dwóch nieumarłych w Krainie Ruin. | Żelis |
| 14 | Dzwon powrotu | Uderz w dzwon przed pomnikiem w zachodnim lesie. | Mirost |
| 15 | Ostatnia pieczęć | Po raporcie o dzwonie wybierz „Oddaj pióro” w tej samej rozmowie. Odblokuj ostatni próg projektów Ruty. | Mirost |

### Pięć niezależnych linii

Oddanie pierwszej przysługi z tabeli otwiera podstawowe usługi mieszkańca. Malwa najpierw uczy rozpoznawać zioła. Kurier ma już list przy pierwszej rozmowie z Mirostem. Żelis odbiera go przy północnej bramie. Pozostałe prośby przyjmuje się w rozmowie. Kolejne prośby wymagają poprzedniej i wskazanego etapu fabuły. Za trzy stałe przysługi gracz dostaje 10, 20 i 30 PD oraz 3, 9 i 15 monet. Ostatnia otwiera odnawialne zlecenia tylko u tego mieszkańca. Żadne zlecenie nie jest warunkiem fabuły.

| Osoba | Pierwsza pomoc i usługi | Dalsze prośby | Ostatnia prośba |
|---|---|---|---|
| Mirost | **List bez adresu**. Zanieś list Żelisowi i wróć do Mirosta po dostęp do magazynu poczty. | **Skrzynka pocztowa** po 4. Przynieś deskę. | **Czerwony sznur** po 8. Pokonaj goblina. |
| Ruta | **Ślady na stole**. Obejrzyj stół i wróć po dostęp do sklepu. | **Okucia do sakw** po 5. Oddaj dwie sztabki miedzi. | **Skórzane mocowania** po 7. Dostarcz wyprawioną skórę. |
| Iwo | **Pierwszy remanent**. Sprawdź skrzynię poczty i wróć po dostęp do handlu. | **Połów dla Iwa** po 3. Dostarcz dwie ryby dowolnej odmiany. | **Pierwszy utarg**. Sprzedaj towar Iwowi. |
| Żelis | **Próba warty**. Po zamachu w stronę strażnika zgłoś się po kaftan, chleb, opatrunek i trening uniku. | **Wypłoszyć watahę** po 7. Pokonaj wilka. | **Bezpieczny trakt** po 8. Pokonaj dwa gobliny. |
| Malwa | **Zapas dla Malwy**. Dwa krwawniki otwierają sklep z zapasami i kuchnię. | **Mięta dla Malwy** po 3. Przynieś trzy gałązki. | **Ciepła strawa**. Przygotuj dowolny posiłek. |

### Nauka profesji zbierackich

Nowa postać zaczyna każdy fach na poziomie **0**. Do zbioru potrzebne są ukończona lekcja, odpowiednie narzędzie i poziom wymagany przez stanowisko. Dotyczy to również krwawnika na łące i skórowania po walce. Samo posiadanie sprzętu nie wystarcza. Przyjęcie lekcji i osiągnięcie celu pozostawiają fach zamknięty. Po powrocie do nauczyciela oddanie prośby daje poziom 1, narzędzie ucznia w zestawie, komunikat o obu nagrodach, 20 PD postaci i 9 monet. Utracone narzędzie ucznia można odtworzyć przy stole Ruty bez powtarzania wypłaty. Narzędzia mistrza nadal wymagają poziomu 3, narzędzia ucznia, materiałów i złota.

| Profesja | Nauczyciel i prośba | Cel przed powrotem | Narzędzie |
|---|---|---|---|
| Zielarstwo | Malwa • Liście jak piórka | Obejrzyj krwawnik przy północnej bramie bez zrywania. | Sierp ucznia |
| Drwalstwo | Mirost • Znaki na korze | Sprawdź nacięcia na powalonej sośnie za zachodnią bramą. | Siekiera ucznia |
| Górnictwo | Ruta • Trzonek z przecinki | Dostarcz dwie sztuki dowolnego drewna I. | Kilof ucznia |
| Skórowanie | Żelis • Ślad na podszyciu | Pokonaj wilka na północy. Nie trzeba skórować. | Nóż garbarski ucznia |
| Rybołówstwo | Iwo • Przynęta na okonie | Przynieś chleb z ziarnem z Próby warty lub sklepu Iwa. | Wędka ucznia |

Lekcja Malwy następuje po powitaniu, przed „Zapasem dla Malwy”. Dopiero dostawa ziół liczy się do pięciu przysług. Pozostałe lekcje wchodzą między pierwszą a drugą przysługę po raporcie „Pięć par rąk”. W głównym wątku siekiera otwiera drogę do drewna dla Ruty. Odbiór kilofa jednocześnie kończy „Kilof kuriera” (+15 PD i 3 monety). Lekcje Żelisa i Iwa rozwijają ich własne linie. Przy projektowaniu nowych lekcji zapewnij cel możliwy przed nauką fachu i dostępne źródło wymaganych składników.

Jeśli postać ma nieukończone zadania rozwojowe, dziennik otwiera zakładkę **Rozwój**. U góry pozostają zadania w toku oraz gotowe do oddania, aż do odbioru nagrody. Poniżej jest historia ukończonych zadań. W obu grupach obowiązuje kolejność „Echo na pasie”, „Serce ze śniegu”, „List spod skał”. Gdy nie ma już otwartych zadań rozwojowych, dziennik otwiera fabułę. Gracz może w każdej chwili zmienić zakładkę.

Zadania poboczne w dzienniku pokazują przyjęte prośby. Dostawy dla mieszkańców korzystają z torby i magazynu. Próbę broni, oględziny, gotowanie, sprzedaż i walkę zalicza czynność po przyjęciu prośby. Wspólne cele fabuły i aktywnych próśb można realizować jednocześnie.

W promieniu 12 m widać do ośmiu grup wskazówek. Pierwszeństwo mają bliższe obiekty z wolnym miejscem nad nimi. Miniatury z ekwipunku zachowują własne kolory. Złoty pasek przy liczniku oznacza fabułę, niebieski prośbę poboczną, fioletowy przepis, turkusowy ręczne poszukiwania. Modele zachowują naturalne materiały. Skrzyżowane miecze oznaczają cel polowania, a ikona przedmiotu nad przeciwnikiem wskazuje możliwy łup lub materiał ze skórowania. Po walce znaczniki obejmują pozostałości w prywatnej sakiewce i dostępne szczątki.

Romb przy nazwie wyróżnia wybrany cel. Nazwa, poziom, pasek HP i miniaturki celów pozostają nad przeciwnikiem podczas ataków. Pasek ma stałą szerokość i cienką ramkę. Czerwone wypełnienie pokazuje pozostałe zdrowie, ciemne tło pokazuje ubytek. Liczby na pasku podają aktualne i maksymalne HP z uwzględnieniem premii przeciwnika. Odliczanie i garda mają osobne miejsce. Liczby obrażeń unoszą się nad miniaturami, a ruch kamery i animacje nie powinny zmieniać odstępów między elementami oznaczenia. Widoczność czerwonego pola zależy od wiedzy w bestiariuszu.

Jeden przedmiot ma jedną ikonę na obiekcie. Różne wymagania mają osobne liczniki, np. 2/3 i 2/5 mięty. Jeśli obie liczby są identyczne, przy wspólnym liczniku widać paski odpowiednich kategorii. Ręczne poszukiwania pokazują ilość w torbie bez progu. Prośby mieszkańców i przepisy uwzględniają także magazyn. Zadanie wydobycia liczy wykonane czynności, nawet jeśli postać ma już rudę. Po osiągnięciu celu jego licznik znika, a przy niedoborze wraca, dopóki cel jest aktywny. Znacznik odbioru nagrody pozostaje u właściwego NPC.

Zakładka przy przepisie włącza lub wyłącza śledzenie dla tej postaci. Można wybrać kilka przepisów. Zmiana liczby partii i ponowne kliknięcie zakładki aktualizuje zapotrzebowanie tego przepisu. Panel pod minimapą pokazuje ostatni wybór i liczbę pozostałych. Na mapie przycisk **↻** przełącza cel panelu i drzewa produkcji. **Zakończ śledzenie** wyłącza tylko wybraną zakładkę. Wszystkie aktywne plany działają w terenie jednocześnie, bez dodawania punktów na mapie.

Panel i drzewo rozwijają brakujące półprodukty automatycznie. Wcięte składniki dotyczą tylko brakujących porcji po uwzględnieniu wydajności partii. „Gotowe do wytworzenia” oznacza komplet składników przy odblokowanej recepturze. Danie pozostaje na 0/1 aż do otrzymania porcji. Po jej zdobyciu gałąź i jej zbędne znaczniki znikają, po zużyciu wracają. Przy zablokowanym przepisie panel podaje wymaganą usługę lub poziom profesji.

Wszystkie śledzone przepisy współdzielą zapasy i nadwyżki z partii. Każda sztuka pokrywa jeden koszt. Wymaganie konkretnej odmiany ma pierwszeństwo przed ogólnym. Fioletowy licznik przy źródle sumuje zapotrzebowanie ze wszystkich gałęzi, także tych poza widoczną częścią panelu. Zadania zachowują własne liczniki. Przykładowo trzy pieczone ryby i pięć zup grzybowych przy dwóch gałązkach mięty dają jeden fioletowy licznik 2/8.

„List spod skał” rozpoczyna się przy skrzyni górników. W rozmowie z Rutą wybierz „Oddaj meldunek” za 12 monet. Zadania eksploracyjne, zapiski i pieczęć są opcjonalne. Dzwon jest częścią fabuły i nie wymaga przyjmowania osobnego zadania u Mirosta.

„Zapas dla Malwy” przyjmuje się przyciskiem w rozmowie z uzdrowicielką. Po zebraniu dwóch krwawników wybierz „Oddaj krwawniki”. Malwa pobiera je najpierw z torby, potem z magazynu i wydaje jeden Posiłek podróżnika. Jeśli nagroda się nie zmieści, zioła zostają u postaci. Po ukończeniu zadania można przygotować kolejne porcje za zioła w Kuchni.

### Poziomy profesji i źródła surowców

Po nauce zielarstwa poziomom 1–4 odpowiada kolejno 0, 30, 80 i 150 PD. Dla poziomu L powyżej 4 potrzeba łącznie 150 + 90 × (L − 4) + 20 × (L − 4)² PD. Każdy poziom po czwartym dodaje punkt procentowy szansy na dodatkową sztukę i skraca zbiór o 0,5% bazowego czasu. Limit to 30 (16 010 PD). Pozostałe profesje również mają 30 poziomów. Poziomy 1–4 zachowują dotychczasowe progi. Powyżej 4 stosujemy wzór zielarstwa ze współczynnikami 76 i 15 dla górnictwa, 65 i 11 dla drwalstwa, 65 i 7 dla skórowania oraz 70 i 13 dla rybołówstwa. Górnictwo po poziomie 4 zwiększa szansę na dodatkową sztukę bez skracania wydobycia. Po osiągnięciu limitu materiały wpadają normalnie, bez kolejnych PD.

**Rozwój profesji otwiera nowe stanowiska w świecie.** Próg zależy od poziomu danej profesji. Sprawniejszy sprzęt przyspiesza pracę, ale nie pozwala ominąć progu. Stanowisko podaje poziom wymagany i aktualny. Nowe odmiany mogą dostarczać znanego materiału, z większą nagrodą za trudniejszą pracę.

Po zwykłej sośnie (poziom 1, 10 PD), dębie (poziom 2, 12 PD) i możliwości wykonania siekiery mistrza (poziom 3) przychodzi czas na **sosnę szadziową**. Od poziomu 4 drwalstwa (150 PD) można ścinać sześć takich drzew w Zimowej krainie. Rozpoznasz je po wysokiej ośnieżonej koronie i dwóch ochrowych opaskach na pniu. Każde daje 22 PD drwalstwa do limitu oraz dwie sztuki drewna z szansą na trzecią. Drzewo odrasta po 5 minutach.

### Poziomy i naturalne odmiany materiałów

Poziom sklasyfikowanego materiału zapisujemy cyfrą rzymską na końcu nazwy. Cała pierwsza lokacja, w tym kopalnia, ruiny i Zimowa kraina, dostarcza poziomu I dla wyposażenia T1. Kolejne lokacje wprowadzą poziomy II, III, IV i dalsze. Poziom jest niezależny od progu profesji, rzadkości i wariantu. W obrębie poziomu planujemy bazę i początkowo trzy rzadsze odmiany każdego materiału. Nazwa opisuje właściwość surowca. Unikaj numeracji odmian, plusów, stopni jakości i ogólników typu „doskonały”.

Obecnie warianty mają drewno, skóra, futro, ryby i grzyby. Każde źródło z wariantami ma bazę i **jeden** stały wynik specjalny. Wygląd i siedlisko pomagają rozpoznać źródło. Nowy gatunek może korzystać z istniejącej pary. Zimowe sosny dają drewno żywiczne, bez dodatkowego rodzaju drewna zimowego.

| Źródło | Liczba | Drwalstwo | Baza | Odmiana specjalna |
|---|---:|---:|---|---|
| Powalona sosna na zachodzie | 4 | 1 | Drewno I | Suche drewno I |
| Powalony dąb | 4 | 2 | Drewno I | Suche drewno I |
| Pień przy wodzie | 1 | 1 | Drewno I | Mokre drewno I |
| Sosna nad wodą | 2 | 1 | Drewno I | Mokre drewno I |
| Stojąca sosna na zachodzie | 4 | 1 | Drewno I | Żywiczne drewno I |
| Sosna szadziowa | 6 | 4 | Drewno I | Żywiczne drewno I |

**Grzyby** zbieramy sierpem po nauce zielarstwa. Każde skupisko daje Grzyb I albo przypisaną odmianę. Nazwa gatunku oznacza źródło. Starsze zapasy Borowika I stają się Grzybem I. Zupa grzybowa i Leśny posiłek przyjmują dowolny wariant. Liczba sztuk i losowanie korzystają ze wspólnych zasad zbioru.

| Źródło | Kraina | Skupiska | Zielarstwo | Wariant | PD | Odnowienie |
|---|---|---:|---:|---|---:|---:|
| Borowik | Dolina Mgieł | 7 | 2 | Mięsisty grzyb I | 12 | 185 s |
| Błotniak | Grzęzawisko | 4 | 1 | Mięsisty grzyb I | 10 | 150 s |
| Mszak | Grzęzawisko | 4 | 2 | Młody grzyb I | 12 | 185 s |
| Bagiennik | Grzęzawisko | 4 | 3 | Podsuszony grzyb I | 16 | 225 s |

**Łup z walki i pozyskiwanie surowców są niezależne.** Tabela przeciwnika określa zawartość sakiewki bez względu na profesję i narzędzie. Oba niedźwiedzie mają po 12% szansy na Srebrne futro, specjalny łup handlowy bez tieru. Skórowanie dostępnych szczątków wymaga nauki u Żelisa i noża. Nowe stworzenia mogą korzystać z tych samych rodzin materiałów.

| Źródło | Skórowanie | Baza | Odmiana specjalna |
|---|---:|---|---|
| Wilk mgielny | 1 | Skóra I | Elastyczna skóra I |
| Wilk śnieżny | 1 | Futro I | Grube futro I |
| Niedźwiedź srebrnogrzywy | 1 | Futro I | Grube futro I |
| Niedźwiedź śnieżny | 1 | Futro I | Grube futro I |

Gatunek określa łowisko. Każdy połów dostarcza jedną z dwóch postaci tego samego materiału. Każda odmiana ma własny stos i cenę. Pieczenie i dostawy do Iwa przyjmują dowolną mieszankę, wędzenie wymaga złocistej ryby.

| Łowisko | Poziom rybołówstwa | Baza | Odmiana specjalna |
|---|---:|---|---|
| Okoń · wschodni staw | 1 | Ryba I | Pasiasta ryba I |
| Pstrąg strumieniowy · zakole | 2 | Ryba I | Złocista ryba I |
| Pstrąg jaskiniowy · kopalnia | 2 | Ryba I | Ciemnogrzbieta ryba I |

Przy podejściu i podczas pracy eksponuj ikonę odmiany przypisanej do źródła. Gdy źródło nie ma odmiany, pokazuj bazę. Przed rozpoczęciem zbioru podaj nazwę wyniku specjalnego, źródło oraz szanse obu wyników dla tej postaci. W razie blokady wyjaśnij przyczynę. Ten podgląd niczego nie odkrywa. Po zbiorze powiadomienie, liczniki i Księga materiałów uwzględniają faktycznie odebrany przedmiot.

Liczba graficznych kropelek identyfikuje odmianę w rodzinie niezależnie od tieru, jakości, mocy, ceny i rzadkości. Baza ma zero kropelek. Przypisanie jest stałe przy zmianach kolejności i rozszerzaniu tabeli. Zachowuj naturalne nazwy, bez przyrostków „+1”.

| Baza | 1 kropla | 2 krople | 3 krople |
|---|---|---|---|
| Drewno I | Suche drewno I | Mokre drewno I | Żywiczne drewno I |
| Grzyb I | Młody grzyb I | Mięsisty grzyb I | Podsuszony grzyb I |
| Ryba I | Pasiasta ryba I | Ciemnogrzbieta ryba I | Złocista ryba I |
| Skóra I | Elastyczna skóra I | — | — |
| Futro I | Grube futro I | — | — |

Krwawnik I, Mięta I, Czarne jagody I, Ruda miedzi I, Ruda żelaza I, Ruda srebra I i Węgiel I mają obecnie tylko postać podstawową.

Po udanej pracy serwer losuje rodzaj całej partii. Szansa odmiany to **min(poziom profesji, 50)%**, reszta przypada bazie (zawsze co najmniej 50%). Poziom 0 wyklucza zbiór. Poziomy 1, 5, 10 i 25 dają 1%, 5%, 10% i 25%. Dla przyszłych poziomów 50, 75 i 100 szansa wyniesie 50%. Limit dotyczy tylko rodzaju łupu. Powodzenie pracy, ilość, dodatkowa sztuka, PD i odnowienie zachowują własne reguły.

Drewno I, suche, mokre i żywiczne sprzedaje się odpowiednio za 2, 5, 3 i 6 monet. Każda odmiana ma osobny stos w torbie i magazynie. Ogólny składnik „Drewno I” przyjmuje dowolną mieszankę, także w zadaniu Ruty. Receptura na dwa trzonki wymaga jednej sztuki suchego drewna. Liczniki i oznaczenia źródeł stosują tę samą regułę. W przyszłości suche drewno może służyć do wypalania węgla drzewnego, mokre do gięcia, a żywiczne do pochodni.

**Receptury korzystają ze wspólnej tabeli surowców.** Przy zmianie materiałów zaktualizuj także istniejące przepisy, koszty ulepszeń, śledzenie i opisy. Sprawdź drogę do każdego składnika od dostępnego źródła przez wymagane profesje i półprodukty. Propozycje przyszłych odmian pozostają poza recepturami. Zachowuj uzasadnione składniki specjalistyczne, w tym odłamki metalu do przetopu.

U Ruty każda odmiana skóry nadaje się do podstawowej wyprawy i szycia wyposażenia. Podwójna wyprawa od poziomu 2 skórowania, Sakwa gościńca i Płaszcz mgły wymagają Grubego futra I. Na kowadle wystarczy dowolne Futro I do spodni i peleryny na +4 oraz rękawic, butów, pasa i sakwy na +5. Kaftan na +6 i tarcza na +7 wymagają Grubego futra I.

**Kierunki dalszego rozwoju** obejmują poniższe propozycje, jeszcze niedostępne w grze. Pełne nazwy wszystkich odmian zachowują poziom bazy. Dobieraj wartość, dostępność stanowisk i zastosowanie do konkretnej właściwości, bez stałej hierarchii.

| Baza | Proponowane odmiany | Przykładowe zastosowanie |
|---|---|---|
| Mięta I | Kwitnąca mięta I, Oszroniona mięta I, Aromatyczna mięta I | syropy, okłady, napary |
| Skóra I | Gruba skóra I, Futrzasta skóra I | osłony, pasy, podszewki |
| Ruda żelaza I | Magnetyczna ruda żelaza I, Krystaliczna ruda żelaza I, Siarczkowa ruda żelaza I | igły kompasów, inkrustacje, prażenie |
| Krwawnik I | pączkujący, kwitnący, nasienny | maści, okłady, wysiew |
| Czarne jagody I | cierpkie, soczyste, przejrzałe | sosy, soki, fermentacja |
| Surowe mięso I | chude, tłuste, żylaste | suszenie, wytapianie, wywary |
| Węgiel I | brunatny, smolisty, włóknisty | opał, smoła, filtracja |
| Kryształ mgły I | mleczny, igiełkowy, dymny | dyfuzory, igły, soczewki |
| Fragment kości I | porowaty, zbity, szpikowy | mączka, guziki, klej |
| Ostry kieł I | zakrzywiony, prążkowany, pusty | haczyki, ozdoby, gwizdki |
| Odłamki metalu I | miedziane, żelazne, srebrne | odzysk metalu, okucia, ozdoby |
| Deska I | sękata, prostosłoista, falistosłoista | opał, naprawy, zdobienia |

### Ulepszanie wyposażenia

Ruta łączy dwa identyczne przedmioty o tym samym stopniu. Szanse kolejnych stopni od +1 do +9 wynoszą 50%, 45%, 40%, 35%, 30%, 25%, 20%, 15% i 10%. Główny egzemplarz pozostaje bezpieczny, drugi znika przy każdej próbie. Próby na +1, +2 i +3 zachowują swój koszt. Od próby przejścia z +3 na +4 do każdej pary potrzeba jednej sztuki materiału dobranego do części wyposażenia oraz jednej porcji dania. Materiał może pochodzić z torby lub magazynu, jedzenie z torby. Oba składniki przepadają także przy nieudanym rzucie. Odrzucona próba lub błąd zapisu niczego nie zużywa. Koszt widoczny u Ruty i zakładka śledzenia obejmują oba składniki. Samo łączenie pozostaje bez opłaty w złocie.

Kuchnię otwiera „Zapas dla Malwy”. Zapotrzebowanie na kolejne potrawy prowadzi gracza od wilków i łąki przez staw i las do ruin oraz strumienia. Poniżej podano wymagania paleniska. Kuchnia pokazuje każde danie raz. Przed nauką odpowiedniej profesji można nadal przygotować pojedynczą porcję pieczystego lub gulaszu z tych samych składników. Gotowy gulasz sprzedaje Malwa przez „Kup”.

| Cel | Danie | Składniki na partię | Profesja przy palenisku |
|---|---|---|---|
| +4 | Pieczyste | Surowe mięso I | Skórowanie 1 |
| +5 | Gulasz z ziołami | Surowe mięso I, Krwawnik I | Zielarstwo 1 |
| +6 | Pieczona ryba | Ryba I dowolnej odmiany, Mięta I | Rybołówstwo 1 |
| +7 | Zupa grzybowa | Grzyb I, Mięta I | Zielarstwo 2 |
| +8 | Leśny posiłek | Czarne jagody I, Grzyb I, Chleb z ziarnem | Zielarstwo 3 |
| +9 | Wędzona ryba | Złocista ryba I, Mięta I ×2 | Rybołówstwo 3 |
| Poza kowadłem | Suszone mięso ×2 | Surowe mięso I, Mięta I | Zielarstwo 1 |
| Poza kowadłem | Posiłek podróżnika | Krwawnik I ×2 | Kuchnia Malwy, pojedyncza porcja |

Jeśli nosisz przedmiot +N i masz już udane łączenie tego modelu do +N, jego projekt w ofercie Ruty daje poziom o jeden niższy (minimum +0). Materiały mnożymy przez 2 do potęgi poziomu wyniku. Opłatę za pracę pobieramy raz. Samo wytwarzanie nie zapisuje osiągnięcia.

### Wydobycie

Jedna interakcja uruchamia wydobywanie do wyczerpania tej samej żyły. Kolejna interakcja lub ruch przerywa pracę. Każdy cykl rozlicza się osobno.

### Zlecenia

Każda postać odblokowuje zlecenia niezależnie po oddaniu ostatniej prośby w linii mieszkańca. Wtedy otrzymuje jednorazową wiadomość i pierwsze zlecenie. Każdy uprawniony NPC ma dokładnie jedno bieżące zlecenie tej postaci. Wszystkie działają w tle równocześnie. Gotowa nagroda czeka bezterminowo. Dopiero ręczny odbiór u zleceniodawcy wypłaca pieniądze i losuje następną pracę z zerowymi licznikami. Nie ma przyjmowania, anulowania ani wymiany zlecenia.

**Jedna globalna pula** korzysta z szablonów czynności. Na dobór wpływają poziom postaci, odwiedzone krainy, pokonane rodzaje i odmiany, zdobyte materiały, postęp fabuły i próśb, dostępne usługi, narzędzia, profesje, ich poziomy i osiągalne receptury. Zmiany puli dotyczą tylko przyszłych losowań. Ani miejsce pobytu gracza, ani położenie mieszkańca nie zwiększa wagi okolicznych celów. Także w pierwszej wiosce można zarabiać dzięki wyprawom do odległych regionów. Warto tam wracać, aby sprawdzić, kto czeka z zapłatą.

| Poziom | Waga | Zakres pracy | Stawka | Zieleń |
|---|---:|---|---:|---|
| I · Podstawowe | 10% | Jeden prosty cel, zwykle zbiór | 100% | `#A8D98A` |
| II · Średnie | 30% | Jeden dłuższy cel | 110% | `#60AD55` |
| III · Zaawansowane | 60% | 3–4 różne cele w dowolnej kolejności | 120% | `#347A43` |

Losuj proporcjonalnie do wag wykonalnych poziomów. Przy samych I i II szanse wynoszą 25% i 75%. W III preferuj połączenia walki, zbioru, produkcji i eksploracji. Spośród aktywności jednej profesji wybierz najwyżej jeden cel. Progi zależą od dostępności i czasu odrodzenia źródła, poziomu przeciwnika, biegłości, szansy wariantu, wydajności i kosztów produkcji oraz liczby celów. Podstawą wypłaty jest 100 monet z odchyleniem do 5 monet przed przemnożeniem i zaokrągleniem. Nie sumuj zapłaty za każdą sztukę ani nie doliczaj PD profesji do nagrody.

Liczą się wyłącznie czynności po aktywacji. Serwer zalicza sztuki zdobyte z właściwego źródła, wyprodukowane wyroby i ryby, ścięte stojące drzewa, oskórowane zwierzęta oraz zwycięstwa. Gatunek ryby wynika z łowiska niezależnie od wariantu materiału. Zbadanie terenu wymaga przejścia przez różne sektory 12 × 12 m w poznanej krainie. Każdy sektor liczy się raz w danym celu. Jedna czynność może zasilić wiele zleceń. Dawne zapasy, zakup, magazyn i ponowne podniesienie własnego przedmiotu nie dają postępu. Zużycie lub sprzedaż niczego nie cofa. Odbiór nie pobiera przedmiotów.

Panel „Zlecenie” otwieraj w rozmowie. Pokazuj wyłącznie bieżące zlecenie rozmówcy, jego trudność, opis, cele z ikonami i licznikami oraz wypłatę. Przycisk powrotu do rozmowy jest stały. Odbiór pokaż dopiero po wykonaniu wszystkich celów. Pomijaj zakładki, nawigację po zadaniach, inne usługi i śledzenie. Odcień zieleni zwoju przy imieniu i ramki odpowiada poziomowi. Po realizacji wszystkich celów pokaż nad NPC zielony zwój z haczykiem obok znaków zadań. Nie wyświetlaj zleceń w dzienniku, HUD celów ani na mapie. Nie generuj wskazówek nad źródłami ani automatycznych poszukiwań.

**Znaczniki odbioru.** Bez zlecenia nie ma zwoju. Mały zwój znika razem z imieniem przy 2,9 m. Kolory od jasnej do ciemnej zieleni wskazują trudność. Po odebraniu nagrody wraca mały zwój nowego zlecenia. Zwykłe oferty zadań widać do 14 m.

Do 25 m pokazuj odbiory z haczykiem, mocnym konturem, delikatnym pulsowaniem i ruchem pionowym. Powiększ je o 60% i umieszczaj obok siebie ponad imieniem. Złoto oznacza fabułę, błękit zadania poboczne i rozwojowe, jasna zieleń gotową wypłatę zlecenia. Odbiory mają pierwszeństwo przed ofertami. Wymagana rozmowa na trasie zadania jest celem pośrednim. Księga Miry też dostaje wyraźny znak, kiedy czeka tam nagroda.

### Księga Wiedzy

Księga Wiedzy ma trzy zakładki w kolejności **Katalog potworów**, **Księga materiałów**, **Księga umiejętności**. Pierwsze dwie odsłaniają świat stopniowo, wyłącznie na podstawie odkryć postaci. Ukrywaj puste działy, zablokowane informacje, zastępcze ikony, luki w siatce i liczbę niepoznanych źródeł. Trzecia opisuje dostępny katalog technik kuriera z warunkami użycia. Osobny Bestiariusz pod **B** służy wiedzy o rodzajach stworzeń i stylach walki.

Ikona otwartej książki przywraca ostatnią zakładkę postaci. **Katalog potworów** grupuje wyłącznie pokonane odmiany w zwijane działy według rodzaju z jego portretem. Liczby mówią tylko o odkrytych odmianach. Pomijaj puste działy. Prawa strona pokazuje portret, nazwę, poziom, bazowe HP, liczbę zwycięstw nad konkretną odmianą, rodzaj, wszystkie jej odkryte style i odwiedzone krainy potwierdzone zwycięstwem nad daną odmianą. Wyświetlaj osobno łup z walki i skórowania, wyłącznie po zdobyciu danego materiału z tego źródła. Nie kopiuj tu kart umiejętności. **Księga materiałów** otwiera się też bezpośrednio pod **N**. Skróty można zmienić w F9. Obie strony przewijają się niezależnie. Przy przełączaniu zachowaj wybór i położenie list.

Księga Materiałów zaczyna się pusta. Pierwsze zdobycie konkretnego wariantu dodaje go na stałe, także po sprzedaży, zużyciu lub utracie. Po lewej rozwijaj kategorie ekwipunku i grupy surowców. Siatka pokazuje ikony z tierem przedmiotu, nazwą po najechaniu i zakładką dla poszukiwanych wariantów. Po prawej podaj zastosowanie i dokładne ilości w torbie i magazynie. Przy każdym rodzaju źródła grupuj potwierdzone miejsca pozyskania według odkrytych krain. Nie powtarzaj poszczególnych drzew ani nie przypisuj lokalizacji na podstawie samego posiadania materiału. Wymagany poziom profesji pokazuj przy interakcji w świecie.

Dla każdego wariantu osobno odkrywaj stanowiska zbioru, skórowanie, bezpośredni łup, receptury, handel i nagrody. Każde powiązanie wymaga rzeczywistego odbioru z danego źródła. Przykładowo wydobycie rudy srebra ujawnia złoże. Dopiero odebranie tej rudy po pokonaniu sztygara odsłania go jako źródło łupu. Obserwacja, zwycięstwo, otwarcie sklepu i podgląd przepisu nie wystarczą.

„Śledź materiał” dodaje wariant do prywatnej listy „Poszukiwane materiały”. Możesz szukać kilku wariantów naraz, bez progu. Licznik reaguje na zmiany w torbie. Wybór trwa po ponownym logowaniu aż do wyłączenia w księdze albo przez × na liście. Ręczne miniatury pojawiają się wyłącznie przy potwierdzonych źródłach dokładnego ID. Szukanie bazy obejmuje wszystkie poznane dla niej źródła niezależnie od ich specjalności. Zbiór bazy nie zwiększa licznika odmiany. Zlecenia nie uruchamiają śledzenia. Wspólny znacznik zachowuje niezależne liczniki zadań i receptur.

### Jakość broni

Jakość egzemplarza broni wynosi od −100% do +100%. Oba końce bazowego zakresu obrażeń są mnożone przez 1 + 0,0015 × jakość i zaokrąglane do liczb całkowitych. Dopiero potem gra dodaje premie. W warsztacie i sklepie przed powstaniem egzemplarza widać wartości bazowe. Ulepszanie zachowuje jakość przedmiotu głównego.

### Umiejętności pasywne i Żurawity

Od poziomu 4 w zakładce Umiejętności (K) otwórz Pasywne. Jeden wybór można zmieniać lub wyłączać za darmo poza walką. Potęga witalności daje 1% maksymalnego HP jako bazowy DPS. Ofensywne poświęcenie zamienia 20% pancerza (zaokrąglenie do najbliższego punktu, minimum jeden przy dodatnim pancerzu) na 1,45 DPS za punkt. Premia do trafienia to DPS razy odstęp ataków broni. Ułamek określa szansę na dodatkowy punkt. Krytyk, Zapał bojowy i mistrzostwo działają dalej na wynik.

**Łup zadaniowy** przysługuje indywidualnie tylko na aktywnych etapach, do sumy brakujących sztuk. Po oddaniu, porzuceniu lub ukończeniu zadania przelicz zapotrzebowanie pozostałych celów. Po ponownym rozpoczęciu uwzględnij obecny zapas. Zasada dotyczy dedykowanego łupu. Zwykłe materiały, wyposażenie, przedmioty kolekcjonerskie oraz przedmioty rozpoczynające zadanie nadal wypadają według własnych tabel.

Witosz mieszka pod wieżą magów w zimowej krainie. W zadaniu „Serce ze śniegu” opowie o Pieczęci Białego Kuriera. Każdy Bałwan Śnieżny ma 10% szansy na Pieczęć Białego Kuriera tylko podczas poszukiwania jej dla Witosza. Niezależnie od zadania ma 1,2% szansy na Żurawit Witalności. Wcześniejsza pieczęć w torbie spełnia cel i blokuje kolejną. Zachowaj stare kopie, które można wykorzystać lub sprzedać. Wystarczy jedna pieczęć. Przy pełnej torbie podnieś ją z ziemi po zwolnieniu miejsca. Z pieczęcią w torbie zgłoś się do Witosza. Przy raporcie odbierze jedną sztukę i otworzy slot. Jeśli pieczęć zużyto wcześniej w zadaniu, wystarczy raport. Użycie pieczęci poza zadaniem nadal otwiera slot bezpośrednio. Dwuklik lub przeciągnięcie wymienia Żurawit. U Witosza można poświęcić zapasowe Żurawity na rozwój wybranego egzemplarza.

Żurawity można zdobyć wyłącznie w łupach. Witalność wypada z niedźwiedzi i bałwanów, Ochrona ze strażników ruin, tarczowników i sztygara, a Precyzja z goblinów i włóczników.

Naturalne odzyskanie 10% maksymalnych HP kosztuje 1 punkt najedzenia.

### Umiejętności kuriera

Wspólna biblioteka obejmuje umiejętności aktywne i pasywne. Wpis opisuje technikę niezależnie od sposobu jej zdobycia. W przyszłości dostęp mogą nadawać rozwój postaci, wyposażenie, przedmiot albo zadanie. Dodanie wpisu do katalogu samo w sobie nie daje prawa użycia. Wyboru dokonujesz poza walką pod K. Techniki potworów pozostają w ich własnym systemie.

W księdze po lewej rozwijaj niepuste grupy z ikonami i wyróżnieniem wybranej techniki. Po prawej pokazuj ilustrację, typ, krótką opowieść, dokładne działanie, właściwe liczby, warunki aktywacji i przerwania. Pomijaj nieistotne koszty, czasy i zera.

**Magazynowanie** to nadrzędna umiejętność pasywna wszystkich kurierów. Pierwsza podumiejętność **Magazynowanie materiałów** określa pojemność jednego stosu w torbie. Jej karta pokazuje aktualny limit. Działa od początku także na istniejących postaciach, bez przydzielania do slotu. Szczegóły dalszego rozwoju i źródła przyszłych modyfikatorów pozostają do zaprojektowania. Obecnie brak poziomów, PD i dodatkowych premii Magazynowania.

**Nazwy mają charakter.** Szukaj krótkiego powiedzonka, ironii, bezczelności lub dosadnego żartu. „Zęby do kieszeni”, „Z buta” czy „Nie dziś, kostucho” to przykłady tonu. Unikaj ogólników w rodzaju „Potężne Uderzenie”. Opis może brzmieć jak komentarz kuriera po bójce. Mechanikę i wartości podawaj precyzyjnie.

**Sąd Ostateczny** to natychmiastowe wzmocnienie własnej postaci. Testowo każdy kurier ma oddzielny skrót **4** od początku gry, niezależnie od wyborów pod K. Docelowy sposób zdobycia pozostaje otwarty. Wymaga założonych fizycznych skrzydeł. Można używać bez broni, celu i kosztu WYT, w ruchu, w walce i na bezpiecznym terenie. Obowiązuje zakaz użycia po śmierci i przy przełamanej gardzie.

Przez **180 s** Sąd daje +75% szybkości podstawowych ataków, +20% szybkości ruchu, +15 punktów procentowych szansy na trafienie krytyczne i +30% obrażeń trafienia krytycznego (×1,50 → ×1,95 przed dodatkowymi efektami). Premie szybkości sumują się z wyposażeniem i innymi aktywnymi premiami. Odnowienie **30 s** biegnie od aktywacji. Ponowne użycie odnawia pełne 180 s i uruchamia krótszą animację. Obowiązuje jeden zestaw premii. Zmiana krainy zachowuje efekt. Po wylogowaniu czas nadal biegnie. Śmierć kończy przemianę bez zerowania odnowienia. Skrzydła, uniesienie i fala są wizualne, bez lotu i obrażeń obszarowych.

**Ostatni Hamulec** testowo zajmuje slot I od poziomu 1. Wymaga broni i 20 WYT. Podczas przygotowania stój w miejscu. Ruch, skok, atak, unik, śmierć lub wylogowanie przerywają przygotowanie. Cios, który przeżyjesz, pozwala je dokończyć. Wspólna odnowa slotu wyklucza kumulowanie z Zapałem bojowym. Krótki zryw zwiększa tempo kosztem ochrony. Zapał daje dłuższą premię bez tej kary. Docelowy sposób zdobycia Ostatniego Hamulca pozostaje otwarty.

### Efekty postaci

Górny rząd pokazuje wzmocnienia, w tym Sąd Ostateczny, Ostatni Hamulec, Zapał bojowy, aurę i aktywne bonusy jaj. Pod nim osobny rząd z czerwonymi ramkami pokazuje krwawienie, Podcięcie i przełamanie gardy. Każdy efekt ma ikonę oraz pozostały czas. Przytrzymaj Alt i najedź na ikonę, aby sprawdzić działanie i wartości. Licznik w rogu pokazuj tylko przy rzeczywistych nałożeniach. Kropla krwi oznacza utratę 2 HP co sekundę przez 3 s. Kolejne ugryzienie odnawia czas. Ikona znika po ostatnim impulsie.

Każde przyszłe wzmocnienie i osłabienie przypisz do odpowiedniego rzędu i opisz na podstawie parametrów walki. Używaj wspólnego układu ikon, czasu i podpowiedzi.

### Przygotowanie umiejętności

Każda umiejętność z czasem przygotowania po sukcesie otrzymuje pełne odnowienie, a po przerwaniu 30% odnowienia po modyfikatorach. Czas biegnie od chwili zakończenia lub przerwania. Obracanie kamerą nie przerywa przygotowania.

| Umiejętność | Przygotowanie | Efekt po zakończeniu | Pełna odnowa | Po przerwaniu |
|---|---|---|---|---|
| Opatrywanie ran | 2,5 s | Przywraca 30% maksymalnych HP | 90 s | 27 s |
| Zapał bojowy | 2 s | +20% obrażeń przez 30 s | 75 s | 22,5 s |
| Ostatni Hamulec | 1 s | +35% obrażeń fizycznych, +25% szybkości ataku, −25% pancerza przez 20 s | 60 s | 18 s |

Podczas opatrywania zostań w miejscu i unikaj obrażeń. Ruch, skok lub utrata HP natychmiast zatrzymują animację i pasek. Nie otrzymujesz leczenia. Pojawia się komunikat „Przerwano opatrywanie ran”. Użycie ataku, uniku lub bloku również kończy opatrywanie. Zapał bojowy zachowuje dotychczasowe warunki przerwania przez ruch, skok, unik, atak i obrażenia.

Projektując kolejną umiejętność, określ osobno jej podatność na ruch i na obrażenia. Sprawdź oba wyniki przygotowania, powrót po zalogowaniu i zachowanie kamery.

### Odkrywanie bestiariusza

Klawisz **B** lub ikona skrzyżowanych mieczy otwiera osobny Bestiariusz. Dwie zakładki służą rozwijaniu wiedzy bojowej. Wewnętrzne zakładki pojawiają się wraz z pierwszym odkrytym wpisem. Licznik „Odkryto” dotyczy bieżącej zakładki. Efekty jaj mają osobny licznik. Odkrycie karty odsłania miejsca wszystkich jej mechanik. Każde niepoznane miejsce ma neutralny kafelek z kłódką i warunkiem odblokowania. Dla ataku podaj jego stopień i aktualny oraz wymagany poziom „Silny na”. Dla cechy, bonusu lub atrybutu stylu wskaż zdobycie odpowiedniego jaja z przeciwnika. Ukryj właściwą nazwę, grafikę, działanie, liczby, geometrię i zdradzające je porady. Kłódka nie zmienia wiedzy bojowej ani ostrzeżeń.

**Eksploracja i samodzielne odkrywanie świata są podstawą gry.** Pierwsze zwycięstwo zaliczone danej postaci przez serwer odsłania pokonaną odmianę, jej rodzaj i style faktycznie przypisane pokonanemu osobnikowi. Inne odmiany nadal trzeba pokonać osobno. Nieznane karty są całkowicie ukryte, bez pustych wierszy i zastępczych nazw. Samo spotkanie, rozpoczęcie walki ani posiadanie efektu jaja nie odkrywają karty. Ta sama reguła obowiązuje po aktualizacji świata na istniejących zapisach. Nowy przeciwnik pozostaje niespodzianką.

- **Rodzaj stworzenia** ma nazwę, ilustrację, opis i trzy podstrony. „Ataki” zawierają dokładnie trzy ruchy. „Cechy” i „Bonusy pasywne” to niezależne listy dowolnej długości. Każdy efekt ma własne ID, ikonę, nazwę, opis, parametry i odkrycie po zdobyciu odpowiedniego jaja. Do tego czasu wyświetlaj w jego miejscu kłódkę. Odmiany tego samego rodzaju współdzielą kartę, mistrzostwo i odkrycia.
- **Styl walki** ma obecnie dokładnie jeden unikatowy atrybut na jednej liście bez podziału na siłę ataku, cechy i bonusy. Ta reguła obowiązuje też nowe style, dopóki właściciel gry wyraźnie nie zdecyduje o rozszerzeniu. Zwycięstwo odsłania kartę stylu. Atrybut poznajesz po zebraniu odpowiedniego jaja wiedzy z łupu. Mistrzostwo stylu nadal daje premię do obrażeń.
- Odmiany mają osobne liczniki w [Księdze Wiedzy](#księga-wiedzy). Pokonanie Wilka mgielnego nie odsłania Wilka śnieżnego ani jego stylów.

Ataki rodzaju odkrywasz wyłącznie na podstawie parametru „Silny na” ten rodzaj. Poziom postaci nie ma wpływu na odkrycia. Obowiązują te same progi również dla ataków wielofazowych.

**Wiedza bojowa.** Każda dodatkowa wizualizacja działania przeciwnika wymaga poznania konkretnego wpisu. Dotyczy to również zasięgów pasywek, podpowiedzi, odliczania ciosów i obrony. Niebieskie koło Tarczownika wymaga jaja wiedzy „Blok i kontratak”, a wycinek przed Wojownikiem wymaga Gardy. Uniesienie tarczy widać zawsze.

**Przewidywanie ataków.** Czerwone pole na ziemi widzisz dopiero po odblokowaniu konkretnej umiejętności w bestiariuszu. Dla ataku rodzaju liczy się jego własny próg „Silny na”, a dla ruchu stylu zebranie właściwego jaja z łupu. Odkrycie odsłania wszystkie fazy tego ruchu. Pozostałe ruchy mają własne warunki. Dwaj gracze przy tym samym przeciwniku mogą widzieć różne ostrzeżenia. Każdy nadal widzi przygotowanie i wykonanie ataku. Efekty, dźwięki, obszar trafienia i obrażenia pozostają takie same.

| Atak rodzaju | Poziom „Silny na” | Niedźwiedź | Jednorożec |
|---|---|---|---|
| Podstawowy | 3 | Zamach łapą | Wierzganie |
| Średni | 6 | Szarża | Szarża jednorożca |
| Mocny | 11 | Przygniecenie | Fala polany |

### Karta postaci

Karta pod **C** wyznacza [styl atlasu podróżnika](ART_DIRECTION.md#karta-postaci) dla wszystkich okien gry. Góra pokazuje imię, specjalizację, poziom i jego limit, PD bieżącego poziomu i sumę PD. Po lewej kurier obraca i przybliża model, sprawdza noszone przedmioty, Żurawit, jaja, złoto i torbę. Dwuklik zdejmuje przedmiot fizyczny. Specjalizację można zmienić na placu od poziomu 2.

Prawa strona grupuje wartości w przewijanych kolumnach. Kondycja, obrona, mobilność, ofensywa, premie oraz aktywne efekty pojawiają się w miarę dostępności danych. Ukrywaj puste grupy. Każdy parametr ma ikonę, nazwę, wyrównaną do prawej wartość i objaśnienie po wskazaniu. Podawaj jednostki, źródła premii i wpływ efektów. Obrażenia na sekundę odnoszą się do powtarzanego pierwszego ciosu z uwzględnieniem tempa, pasywu i Zapału bojowego. Premie zależne od konkretnego trafienia oraz obrona celu są poza tą prognozą.

### Ekwipunek i jaja echa

**Tier wyposażenia określa lokacja, z której pochodzi dany model przedmiotu.** Wszystkie obecne regiony, łącznie z Grzęzawiskiem, tworzą pierwszą lokację. Każda broń, część pancerza, tarcza, pas, ozdoba, sakwa, narzędzie, Żurawit i jajo na pas ma tu T1. Sprzęt tego samego modelu zachowuje tier niezależnie od sposobu zdobycia. Materiały i jaja wiedzy nie są wyposażeniem.

Tier pozostaje niezależny od wymaganego poziomu postaci, rzadkości, jakości, bonusów oraz stopnia ulepszenia od +0 do +9. Słabszy i mocniejszy sprzęt mogą należeć do T1. Wyższe tiery wprowadzaj dopiero z nowymi lokacjami, zachowując klasyfikację starszych przedmiotów.

### Wyposażenie fizyczne i duchowe

Obie warstwy działają równocześnie. Każde miejsce na sprzęt ma ten sam identyfikator w obu widokach. Zakładki **Fizyczne** i **Duchowe** pod I oraz C przełączają wyłącznie podgląd. Statystyki obejmują całą postać. Kurier ma jedną torbę i jeden magazyn. Żurawit i kieszenie pasa pozostają osobnymi mechanikami przy fizycznym wyposażeniu.

- **Fizyczne** przedmioty zachowują własne statystyki, modele i zasady przenoszenia. Nowy slot **Skrzydła** jest zawsze widoczny. Skrzydła Upadłego Kuriera I zapewniają +5% szybkości poruszania się i +3% szybkości ataku. Każde udane ulepszenie dodaje punkt procentowy do premii tempa ataku. Od +4 potrzeba też materiału wykończeniowego i dania. Skrzydła nie zmieniają fizyki poruszania się.
- **Duchowe** przedmioty zakłada aktywne źródło. Tylko ono określa czas istnienia. Wygaśnięcie zwalnia miejsce. Podgląd pokazuje źródło, działanie, czas i ewentualny połączony przedmiot. Gracz nie może ręcznie zakładać, przeciągać, sprzedawać, wyrzucać ani składować duchowego wyposażenia.
- **Skrzydła Sądu Ostatecznego** zajmują duchowy slot skrzydeł od aktywacji do zakończenia [Sądu Ostatecznego](#umiejętności-kuriera). Odświeżenie zachowuje jedną parę. Wszystkie cztery premie pochodzą z umiejętności. Kolejnym duchowym przedmiotom można przypisywać własne, niezależne parametry.
- Każdy przedmiot duchowy wymaga kompatybilnego fizycznego nośnika w odpowiadającym mu slocie. Zapas w torbie lub magazynie się nie liczy. Bez nośnika skrót pozostaje przyciemniony i oznaczony. Próba użycia daje komunikat „Wymagane założone skrzydła.” bez kosztu, animacji ani odnowienia. Księga i podpowiedź wskazują stan wymagania. Zwykłe umiejętności zachowują własne warunki.
- Model fizyczny zapewnia konstrukcję i materiały. Duchowe pióra i energia rozwijają się na tym samym stelażu. Zdjęcie nośnika natychmiast kończy efekt i premie. Odnowienie biegnie dalej. Ponowne założenie wymaga nowej aktywacji. Bezpośrednia wymiana na zgodny model w jednej operacji zachowuje efekt i oba zegary.

Źródłem duchowego wyposażenia może w przyszłości być również pasywna umiejętność, jajo, przedmiot, zestaw, zadanie lub rozwój postaci. Przy kolejnych kombinacjach korzystaj ze [wspólnej reguły slotów](ARCHITECTURE.md#warstwy-wyposażenia).

### Przesyłka zza grobu

Jednorazową przygodę poboczną rozpoczyna odkrycie starej torby przy rozbitym wozie na zachodzie Placu Zamkowego za ruinami. Podpowiedź pojawia się dopiero w pobliżu. Takie obiekty mogą przywoływać przyjazne duchy widoczne zgodnie z osobistym postępem. Duch nie uczestniczy w walce, nie trafia do katalogu i nie otrzymuje usług ani zleceń mieszkańca. Rynek pozostaje niebezpieczny.

1. **Twarde lądowanie**. Barnaba próbuje zdążyć przed zachodem słońca. Przyjmij prośbę o odnalezienie przesyłki.
2. **Rozgrabiony rynek**. Obejrzyj przewrócony stragan, rozbitą skrzynię i punkt odbioru w dowolnej kolejności. Znaleziska są zapiskami postępu.
3. **Kurier bez terminu ważności**. Martwy Listonosz (Nieumarły, Wojownik, poziom 5) patroluje południowo-wschodnią część rynku. Po zebraniu trzech tropów zostawia jedną Niedostarczoną przesyłkę uprawnionej postaci. Po utracie paczkę można zdobyć ponownie.
4. **Przesyłka do rąk własnych**. Wróć do Barnaby i oddaj paczkę. Pieczęć Białego Kuriera i Pióro z pieczęcią pozostają poza tym wątkiem.
5. **Druga szansa**. Naprawa wymaga dokładnie 20 szt. Drewna I, 3 szt. Żywicznego drewna I, 3 szt. Grubego futra I i 10 Odłamków metalu. Liczą się też wcześniejsze zapasy w torbie i magazynie. Po rozmowie duch odchodzi, wrak zostaje.

Nagroda wynosi 90 PD z uwzględnieniem limitu, 15 monet i Skrzydła Upadłego Kuriera I do torby. Gracz zakłada je sam. Zadanie nie przyznaje umiejętności. U Ruty pozostaje stały projekt odtworzenia pary za 24 monety, 2 Trzonki I, 2 szt. Żywicznego drewna I, 1 Grube futro I i 4 Odłamki metalu. Projekt nie zajmuje miejsca w losowej ofercie.

### Alternatywne warianty wyposażenia

W tym samym slocie i tierze można zaprojektować wiele modeli o różnych zastosowaniach. Każdy zachowuje własne ID, wygląd i parametry. Przy ulepszaniu łącz tylko identyczny model o tym samym stopniu. Pokazuj różnicę względem noszonego sprzętu.

Buty tropiciela T1 od poziomu 1 dają 1 pancerza i zmniejszają koszt sprintu z 11 do 7 WYT/s. Buty wędrowca I dają +10% prędkości marszu i sprintu bez pancerza ani zniżki kosztu sprintu. Ulepszanie lekkiej pary podnosi HP i zachowuje premię ruchu.

Po „Czerwonym sznurze” i „Drugim szwie” Mirost ma dodatkową prośbę „Każdy krok ma znaczenie”. Za jedną wyprawioną skórę daje lekkie buty. Jeśli gracz nie nosi pary tropiciela i nie ma jej w torbie, dostaje też tę parę do porównania. Po oddaniu Iwo sprzedaje kolejne lekkie pary. Prośba jest niezależna od odblokowanych zleceń.

### Kategorie torby i magazynu

Korzystaj ze wspólnych grup typów przedmiotów w torbie, magazynie i księdze. Pokazuj nagłówek tylko nad niepustą grupą ikon. Obie kolumny magazynu przewijaj pionowo rolką lub suwakiem. Zachowuj położenie po przeniesieniu i ogranicz je do aktualnej długości listy.

Ekwipunek (I) i magazyn poczty mają jeden pasek kategorii. W obu panelach obowiązują te same ikony i kolejność od „Wszystkich” przez broń, wyposażenie, żywność, materiały, narzędzia, Żurawity, jaja, przedmioty zadaniowe i użytkowe po „Zbieralnictwo” i „Nieznane”. W magazynie zachowano dodatkowy filtr grup materiałów, wyszukiwanie i sortowanie. Wyszarzone przedmioty w torbie nie podlegają depozytowi. Narzędzia profesji pozostają w swoim zestawie.

- **Zbieralnictwo** obejmuje surowce profesji, również kiedy dostaniemy je z innego źródła. Należą tu skóra i futro wraz z odmianami, krwawnik, rudy miedzi, żelaza i srebra, węgiel, wszystkie cztery odmiany drewna, mięta, cztery odmiany grzybów, czarne jagody i wszystkie cztery odmiany ryby.
- **Materiały** obejmują składniki pozyskiwane z przeciwników, półprodukty oraz materiały po obróbce. Srebrne futro trafia tu jako łup z walki. Odłamki metalu od goblinów pozostają składnikiem przetopu. O klasyfikacji decyduje definicja przedmiotu.
- **Nieznane** służą do przeglądu przedmiotów o nieustalonej roli lub spoza obecnego podziału.

Oznaczenia tieru dotyczą wyłącznie ikon przedmiotów. Przyciski kategorii w torbie i magazynie pokazują sam symbol bez cyfry i ramki tieru. Na ikonie surowca zbierackiego lewy górny róg pokazuje rzymską cyfrę, a obramowanie odpowiada wyłącznie tierowi. **I – srebrny, II – zielony, III – niebieski, IV – fioletowy, V – pomarańczowy.** W pierwszej lokacji występuje tylko I. Rzadkość i wariant nie zmieniają ramki. Prawy górny róg mieści [kropelki wariantu](#poziomy-i-naturalne-odmiany-materiałów). Pomijaj je na ikonach kategorii i nagłówkach grup. Prawy dolny róg stosu pokazuje liczbę sztuk. Przy obróbce ikona składnika zbierackiego pokazuje dostępny zapas z torby i magazynu, obok widać wymaganą ilość.

### Stosy i przenoszenie

W torbie bazowy limit **200 sztuk** dla Zbieralnictwa i wszystkich pozostałych materiałów wynika z Magazynowania materiałów. Żywność i magazyn zachowują własny standard 200 sztuk. Nowe sztuki uzupełniają stosy tego samego przedmiotu, a nadwyżka zajmuje kolejne wolne miejsca. Odmiany drewna mają odrębne stosy. Broń, wyposażenie, narzędzia, jaja, Żurawity, przedmioty zadaniowe, pieczęć i wielorazowy opatrunek pozostają pojedyncze.

Shift + LPM w torbie przenosi połowę stosu do wolnej komórki. Przy nieparzystej liczbie sztuk większa część zostaje na miejscu. Przeciągnięcie na identyczny przedmiot uzupełnia docelowy stos do jego limitu, pozostawiając nadwyżkę w źródłowym. W magazynie wpisz liczbę do przeniesienia lub wybierz „Wszystko” dla całego zapasu danego przedmiotu. Magazyn może zawierać wiele stosów po 200. Łączna pojemność magazynu pozostaje bez zmian.

Pas wędrowca daje dwie kieszenie na różne jaja. Zamek oznacza kieszeń niedostępną przy obecnym wyposażeniu. Dwuklik zakłada lub zdejmuje jajo. Można je wymienić przez przeciągnięcie do dostępnej kieszeni. Zdjęcie lub wymiana pasa na model o mniejszej pojemności przenosi jaja z niedostępnych kieszeni do torby. Przy braku miejsca gra blokuje zmianę pasa. W starszym zapisie z przepełnioną torbą jajo w zablokowanej kieszeni można przenieść po zwolnieniu miejsca. Do tego czasu jego efekt jest nieaktywny.

**Odbiór łupu.** Po zwycięstwie każda uprawniona postać automatycznie otrzymuje własny wylosowany łup, również jaja i materiały specjalne. Trafia on najpierw do istniejących stosów do ich aktualnego limitu, potem do wolnych miejsc zgodnie z regułami przedmiotu. Gdy zabraknie miejsca, gracz widzi komunikat i może ręcznie zebrać resztę z prywatnej sakiewki przez 120 sekund od pokonania przeciwnika. Skórowanie i wszystkie pozostałe prace zbierackie nadal wymagają osobnej interakcji.

Lista otrzymanych przedmiotów pokazuje ikonę z ekwipunku, nazwę, tier, jeśli występuje, i liczbę sztuk. Do czterech powiadomień płynnie pojawia się i znika, pozostałe czekają w kolejce. Zdobycze tego samego rodzaju w ciągu 1,5 s sumują się i odświeżają czas widoczności. Przedmioty widać przez 4,5 s, komunikaty o PD nadal przez 4 s.

**Zdobądź jajo z tą cechą jako łup z przeciwnika**. Jajo echa odkrywa jeden efekt i można je nosić na pasie. Jajo wiedzy odkrywa jedną umiejętność stylu i działa już po podniesieniu. Można je sprzedać. Serwer przyznaje odkrycie tylko postaci, która zebrała łup do torby, pojedynczo lub razem z innymi przedmiotami. Gdy brakuje miejsca, jajo czeka na ziemi do wygaśnięcia łupu. Samo zwycięstwo, nagroda od Miry i założenie jaja na pas nie wystarczą. Ponowne zdobycie tego samego efektu nie powiela wpisu. Wiedza pozostaje po utracie jaja i ponownym logowaniu. Wcześniejsze odkrycia zachowanych wpisów pozostają ważne.

**Echo na pasie**. Księga Miry stoi w leśnym archiwum 16 m na wschód od Dzwonu Powrotu. Po pokonaniu nieumarłego w ruinach wróć do księgi po **Puste jajo**. W aktywnej kieszeni założonego pasa daje +10 maks. HP. Zdjęcie jaja lub pasa usuwa premię. Jajo nie leczy, nie ma cechy, umiejętności, rodzaju ani stylu i niczego nie odkrywa w bestiariuszu. Załóż jajo i ponownie przeczytaj list, by odebrać 18 monet. Do zakończenia zadania wystarczy też dowolne inne jajo w aktywnej kieszeni.

### Obsługa ekwipunku

Szlif rozwija tylko założony Żurawit. W torbie wybierasz składniki. Sakwa gościńca jest dostępna u Iwa za 39 monet od poziomu 2 i w losowaniu u Ruty (2 wyprawione skóry, Grube futro I, ostry kieł i 7 monet). Broń dwuręczna odkłada tarczę do torby i blokuje jej slot. Brak miejsca przerywa zamianę.

PPM w torbie otwiera potwierdzenie trwałego usunięcia całego stosu bez łupu na ziemi. Serwer sprawdza pozycję, typ, ilość i wersję wyposażenia. Chronione są przedmioty zadaniowe, narzędzia profesji, opatrunek, pieczęć oraz ostatnia użyteczna broń przy pustej ręce.

### Balans kowadła

Premia do obu granic obrażeń to poziom ulepszenia razy większa z wartości 2 i 2,7 × odstęp ataków w sekundach, zaokrąglona po mnożeniu. Wolne bronie zyskują więcej na cios. Jakość modyfikuje bazę przed dodaniem premii. Wzmocniono też HP, obrażenia rękawic, blok i krytyki. Pozostawiono skalę pancerza ze względu na płaską redukcję obrażeń. Sakwa zachowuje zakres 3–12 miejsc.

Forge.FINISH ma wiersz dla każdego slotu i sześć kolumn od +4. Przykład broni w kolejności ulepszeń — pęknięta płyta, żelazo, zardzewiały relikt, srebrzysty szron, srebro i kryształ mgły. Srebro pochodzi z przetopu rudy lub szronu. Monitorować koszt kolejnych kopii. Przy 10% na +9 średnio przepada dziesięć dodatkowych +8, a uzyskanie tych kopii nadal wymaga łączenia przedmiotów +7.

### Leśna polana i walka zwierząt

Mały jednorożec ma poziom 14. Jedno stanowisko znajduje się na polanie w północno-wschodnim lesie Doliny Mgieł. Wędruje w pobliżu polany, odpoczywa i broni się po trafieniu. Ściga sprawcę w granicach siedliska. Odnawia się po 5,5–8,5 minuty. Zwycięstwo odkrywa rodzaj Jednorożec, styl Kopyta i odmianę w katalogu. Jajo ma 12% szansy na pojawienie się w prywatnym łupie.

| Źródło | Ruch | Ostrzeżenie |
|---|---|---|
| Pazury | Rozszarpanie pazurami | Trzy równoległe ślady z bezpiecznymi przerwami |
| Kopyta | Kopnięcie | Dwa obszary za zadem |
| Jednorożec | Szarża jednorożca | Trzy kolejne fragmenty prostokątnego toru |
| Jednorożec | Fala polany | Trzy pasy fali od środka na zewnątrz |
| Jednorożec | Wierzganie | Kolejno obszary po lewej i prawej stronie |

Oba niedźwiedzie korzystają z jedynego wpisu Pazurów, Rozszarpania pazurami. Zebranie jego jaja od dowolnej odmiany odsłania trzy ślady przy obu niedźwiedziach. W przypadku Fali polany środek pierścienia pozostaje bezpieczny. Ten sam atak trafia daną postać najwyżej raz.

### Właściwości stworzeń

Serwer dodaje do maksymalnego HP potwora 10% bazowego HP za każdy poziom przewagi. Wartość ustawia `HP_PER_LEVEL_PERCENT` w `realm.gd`. Premię obliczaj z `BASE_HP` i zaokrąglaj raz do pełnego punktu. Stałe bonusy atrybutów dodawaj osobno. Katalog podaje bazowe HP przeciwnika.

Przed walką zdrowy potwór skaluje się do najbliższego żywego gracza w promieniu 19 m. Pierwsze obranie celu przez potwora lub pierwsze trafienie gracza ustala jedną pulę HP na serwerze. Zmiana celu, awans i dołączenie innych graczy nie zmieniają jej do pełnej regeneracji poza walką lub odrodzenia. Kolor poziomu zależy od obserwatora. Przy przewadze 1–2 poziomów jest żółty, 3–4 pomarańczowy, od 5 czerwony. Równy lub niższy poziom zachowuje zwykły kolor.

Przeciwnik łączy właściwości jednego rodzaju z dowolną liczbą zgodnych stylów. Każdy styl przyznaje własne mistrzostwo. Premie do obrażeń sumują się. Obie odmiany niedźwiedzia dzielą Furię, Grubą skórę i ten sam ruch Pazurów. Sztygar i goblin górnik współdzielą styl Górnik. Przy pierwszym wczytaniu starszej postaci wycofane jaja z torby i pasa są rozliczane po dawnej cenie sprzedaży.

| Rodzaj | Cechy | Stałe bonusy |
|---|---|---|
| Wilk | Zasadzka • +20% obrażeń na otwarcie i po 5 s bez trafienia | Łowca • +10% szybkości ataku |
| Goblin | Rozpęd • +4% obrażeń po trafieniu na 4 s, do 4 kumulacji. Nogi za pas • poniżej 30% HP +25% szybkości ruchu | Zwinność • +1 obrażeń, +5% szybkości ataku |
| Nieumarły | Kamienna skóra • +1 pancerza po otrzymaniu ciosu na 5 s, do 3 kumulacji | Żelazna warta • +1 obrażeń i pancerza |
| Niedźwiedź | Furia • +18% obrażeń poniżej połowy własnego HP | Gruba skóra • +2 pancerza |
| Bałwan | Lodowa skorupa • −20% otrzymywanych obrażeń powyżej 75% HP | Zmarzlina • +24 maks. HP |
| Jednorożec | Zryw polany • ciężki atak zadaje o 15% więcej obrażeń | Leśna żywotność • +1 pancerza i +18 maks. HP |

| Styl | Atrybut | Działanie |
|---|---|---|
| Wojownik | Garda | Osłania przód przez 1,15 s. Ciężki cios przełamuje gardę. |
| Tarczownik | Blok i kontratak | Przez 1,72 s czeka na trafienie. Blok osłabia cios i wyzwala kontrę po 1,4 s. |
| Włócznik | Podcięcie | Spowalnia trafioną postać o 35% na 2,5 s. |
| Górnik | Odprysk | Wachlarz odłamków odbiera 15 pkt wytrzymałości. |
| Pazury | Rozszarpanie pazurami | Trzy równoległe cięcia z bezpiecznymi przerwami. |
| Kopyta | Kopnięcie | Uderza w dwóch miejscach za stworzeniem. |
| Gryzienie | Głębokie ugryzienie | Z bliska od drugiego ataku co cztery ataki. Obrażenia ×1,2 oraz krwawienie po 2 HP co sekundę przez 3 s. Kolejne ugryzienie odnawia czas bez kumulacji obrażeń okresowych. |
| Grupa | Siła stada | +10% maksymalnego HP za każdego innego żywego członka własnej grupy. |

### Członkostwo w grupie

Styl Grupa wynika z przypisania osobnika do zorganizowanej ekipy przynajmniej dwóch członków w chwili utworzenia. Dopuszczamy różne odmiany w jednej ekipie. Wspólna kraina, sąsiedztwo i samotne patrolowanie nie nadają stylu. Każda ekipa osobno reaguje na zagrożenie. Ostatni żywy członek nadal ma styl, ale zero premii do HP. Samotnik nie daje mistrzostwa ani jaja Grupy. Katalog łączy zwycięstwa w jednej karcie odmiany. Pokazuje Grupę z zastrzeżeniem, że dotyczy wystąpienia grupowego, dopiero po pokonaniu członka ekipy tej odmiany.

### Wataha w zimowym biomie

Trzy Wilki śnieżne na poziomie 5 wspólnie patrolują polanę. Każdy dziedziczy Ugryzienie, Skok, Rozszarpanie, Zasadzkę i Łowcę od rodzaju Wilk. Gryzienie dodaje osobny atak z sekundą przygotowania i stożkiem 94° o zasięgu 3,35 m. Tylko jajo Głębokiego ugryzienia odsłania pole tego ataku. Grupa dodaje efekt pasywny. Wiedza gracza o efekcie nie warunkuje jego działania.

Wykrycie zagrożenia lub trafienie jednego członka mobilizuje jego grupę. Członkowie zajmują różne pozycje, po walce wracają do patrolu i odradzają się niezależnie po 130–175 s. Siła stada mnoży sumę bazowego HP, stałych premii i bonusu poziomu. Przy równym poziomie gracza i wilka wilk ma 160 HP samotnie, 176 w parze i 192 w trójce. Śmierć lub powrót członka zmienia maksimum przy zachowaniu procentu zdrowia z zaokrągleniem do punktu. Zmiana składu nie zmienia ustalonej premii poziomu.

Pokonanie wilka daje 42 PD. Przy 5% szansy na jajo losowany jest jeden efekt spośród dwóch efektów rodzaju i po jednym z każdego stylu. Skórowanie pozostaje osobną czynnością. Zlecenia na konkretną odmianę wymagają jej odkrycia.

### Grzęzawisko

Na drodze z wioski do kopalni skręć na południe przed sztolnią. Miniesz porzucony wóz i namioty. Wąska ścieżka wśród drzew, paproci i pni stopniowo przechodzi w błotnisty trakt. Wrócisz tą samą drogą. Woda jest płytka i bezpieczna. Bagna nie zatruwają i nie ograniczają ruchu.

Za przejściem jest mały obóz przeładunkowy z ogniskiem i zadaszeniem. Dalej na południowy zachód trakt prowadzi przez kładkę do wozów obozu transportowego. Na zachodzie za palisadą leży główny skład. Północny skrót i droga południowym brzegiem dają alternatywne podejścia. Patrole i postoje budują wrażenie ruchu towarów. Nie symulujemy gospodarki.

**Goblin Tragarz** ma poziom 4, 225 bazowych HP, moc 17 i szybkość pościgu 3,55 m/s. Dziedziczy trzy ataki Goblina, obie cechy i Zwinność. Styl Grupa daje Siłę stada w obrębie jednej ekipy. Samotny tragarz pozostaje bez stylu Grupa. Trzy ładunki dzielą jeden wpis, licznik i tabelę łupu T1. Zwycięstwo daje 43 PD przed limitem, 65% szansy na 2–6 monet i 3% szansy na jedno jajo spośród trzech efektów u samotnika lub czterech u członka ekipy. Przewożone drewno może wypaść bezpośrednio.

**Nogi za pas** działa u wszystkich goblinów oraz u kuriera noszącego odpowiednie jajo echa na pasie. „Goblin może nie grzeszy odwagą, ale kiedy robi się gorąco, nagle przypomina sobie, do czego służą nogi.” Mnożnik ruchu 1,25 działa wyłącznie poniżej 30% aktualnego maksymalnego HP. Od 30% znika. Nie kumuluje się, nie przyśpiesza ataków i nie uruchamia ucieczki. Rozpęd i Zwinność pozostają niezależne. Jajo dowolnej odmiany Goblina z tym konkretnym efektem odkrywa go na wspólnej karcie.

### Huta goblinów

Od zachodniego wyciągu w Nawiedzonej Kopalni odchodzi południowy chodnik. Sześciu goblinów pracuje przy kamieniu. Pod nadzorem reagują z bliska (3,2 m). Gdy zginie przypisany nieumarły, przestają pracować i zaczepiać graczy do jego odrodzenia. Nadal odpowiadają na atak. Przy rynnie pieca interakcja otwiera recepturę huty. Wybierz liczbę partii i „Wykonaj” lub przypnij przepis do śledzenia. Jedna partia przetapia dwa Odłamki metalu w jedno Żelazo z wykorzystaniem torby i magazynu. Piec zapewnia opał. Receptura działa wyłącznie w hucie.

Na rozjeździe po południowej stronie stawu kilof prowadzi na zachód do dodatkowego przodka z jedną odnawialną żyłą żelaza na dwóch ścianach. Piec wskazuje wschodni chodnik do huty. Drugi Sztygar patroluje zimną galerię na północny zachód od stawu.

Goblin tarniny walczy bez stylu. Odprysk rozszerza się do 5,4 m na dystansie 5,6 m i odbiera przy trafieniu 15 WYT.
