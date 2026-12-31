# Wizja i zasady gry

Kurier odkrywa świat przez podróże, zlecenia, walkę i pracę. Rozwój ma otwierać sensowne wybory wyposażenia, specjalizacji i szlaków zdobywania materiałów. Dostęp do trudniejszych miejsc wynika z geografii, zagrożeń i wiedzy zdobytej w grze. Profesje są dobrowolne.

## Preferencje gracza

- Najpierw wiarygodność z perspektywy gracza. Złoża wyrastają ze skał, rośliny mają siedliska, stanowiska mają gospodarzy lub wyraźne przeznaczenie. Każda przeszkoda blokująca ruch musi być widoczna.
- Oszczędny HUD. Cele i śledzenie pod minimapą, zanikające powiadomienia z lewej nad czatem. Tooltip ponad kontrolkami, bez ×1. Kontekstowe podpowiedzi po zwłoce. W panelach przewijanie, Wstecz i X.
- Ręczny atak, opcjonalna seria i kamera według README. Kierunek ciosu przeciwnika zostaje ustalony przy przygotowaniu. Widoczna strefa i rozstrzygnięcie serwera muszą się pokrywać. Animacja czytelna także bez oznaczeń.
- Poziom 2 daje wybór między Ciężkim atakiem i Zapałem bojowym. Na poziomie 4 dochodzą Kamienny płaszcz lub Drugi oddech oraz niezależny wybór pasywny. Zmiany poza walką zachowują odnowienia.
- Głód, jedzenie i wielorazowe opatrunki wspierają planowanie wypraw. Najedzenie pokazuj w liczbach całkowitych z zachowaniem precyzji obliczeń.

## Gospodarka i odkrycia

Sakwa zwiększa wspólną pojemność. Magazyn przy skrzyni przechowuje materiały osobno dla każdej postaci. Rzemiosło korzysta z obu zasobów. Gotowanie wymaga stanowiska kulinarnego. Warsztat i ulepszanie mają oddzielne interfejsy. Blokada pozycji chroni ją przed płatnym odświeżeniem.

Drzewo produkcji rozlicza wspólne zapasy, braki i wydajność półproduktów. Mapa podaje obszary znanych źródeł. Wiedza o łupie nie przyznaje przedmiotu. U NPC złota gwiazda wskazuje fabułę, niebieski romb zadanie poboczne, a stonowana zielona kartka zlecenie. Przy rozmowie rozpoczynającej zadanie gracz widzi kategorię przed interakcją. W ofertach wpisy z `T.CLIENTS` to zlecenia odnawialne, a jednorazowe „Skórzane mocowania” są poboczne. „Serce ze śniegu” ma u Witosza oznaczenie poboczne. Dziennik zachowuje osobną zakładkę rozwoju.

## Szlak Kuriera i zaufanie mieszkańców

Zakładka „Fabuła” odsłania tylko bieżący etap i ukończone zadania. Dziennik, rozmowa i panel celu korzystają z jednej numeracji. Złota gwiazda oznacza fabułę, niebieski romb zadanie poboczne, a stonowany zielony zwój zlecenie. „Szlak otwarty” zamyka historię bez kolejnego numeru.

Po osiągnięciu celu w terenie zadanie ma stan **Gotowe do oddania**. Dziennik i panel celu podają imię, nad mieszkańcem pojawia się znacznik oddania w kolorze kategorii. W rozmowie wybierz „Zdaj raport” lub oddaj wymagane przedmioty. Dopiero wtedy dostajesz nagrody, dostęp do usług i następny etap. Rozmowa będąca całym celem od razu zamyka etap. Przy zdobyciu kilofa jeden odbiór rozlicza oba powiązane zadania.

| Nr | Zadanie | Cel | Rozliczenie |
|---|---|---|---|
| 1 | Ostatni lot poczty | Odszukaj starszego na środku placu. | Rozmowa z Mirostem |
| 2 | Pięć par rąk | Pomóż każdemu raz w dowolnej kolejności. Dziennik pokazuje pięć osób i licznik. Raport otwiera stół z narzędziami. | Mirost |
| 3 | Kilof kuriera | Wykonaj „Trzonek z przecinki”. | Odbiór kilofa u Ruty |
| 4 | Pierwsza żyła | Wydobądź miedź przy zachodniej sztolni. Raport otwiera obróbkę i opcjonalny meldunek. | Ruta |
| 5 | Ogień pod tyglem | Przetop rudę na sztabkę przy stole. | Ruta |
| 6 | Złamana klamra | Zrób miejsce na dwa kaftany. Rozmowa otwiera warsztat, ulepszanie i poszukiwanie zapisków transportu. | Rozmowa z Rutą |
| 7 | Drugi szew | Spróbuj połączyć dwa identyczne przedmioty tego samego stopnia. Niepowodzenie także liczy się do celu. | Ruta |
| 8 | Ślady na trakcie | Pokonaj dwa wilki w Dolinie. | Żelis |
| 9 | Zasadzka tarniny | Pokonaj trzy gobliny w Dolinie. Po raporcie Ruta może zaoferować kolejne projekty. | Żelis |
| 10 | Wieża pośród śniegu | Odszukaj Witosza na południu. Odblokuj szlif Żurawitów i opcjonalne „Serce ze śniegu”. | Rozmowa z Witoszem |
| 11 | Śnieżni listonosze | Pokonaj dwa bałwany w Zimowej krainie. | Witosz |
| 12 | Sygnał z ruin | Pokonaj strażnika Doliny. Do przejścia przez bramę obaj wartownicy muszą być martwi. Po raporcie list Miry otwiera „Echo na pasie”. | Żelis |
| 13 | Warta bez imion | Pokonaj dwóch nieumarłych w Krainie Ruin. | Żelis |
| 14 | Dzwon powrotu | Uderz w dzwon przed pomnikiem w zachodnim lesie. | Mirost |
| 15 | Ostatnia pieczęć | Przekaż pióro i wieści rodzinom. Odblokuj ostatni próg projektów Ruty. | Rozmowa z Mirostem |

### Pięć niezależnych linii

Oddanie pierwszej przysługi otwiera podstawowe usługi mieszkańca. Mirost przekazuje list od razu. Pozostałe prośby przyjmuje się w rozmowie. Kolejne prośby wymagają poprzedniej i wskazanego etapu fabuły. Za trzy stałe przysługi gracz dostaje 10, 20 i 30 PD oraz 3, 9 i 15 zł. Ostatnia otwiera odnawialne zlecenia tylko u tego mieszkańca. Żadne zlecenie nie jest warunkiem fabuły.

| Osoba | Pierwsza pomoc i usługi | Dalsze prośby | Ostatnia prośba |
|---|---|---|---|
| Mirost | **List bez adresu**. Zanieś list Żelisowi i wróć do Mirosta po dostęp do magazynu poczty. | **Skrzynka pocztowa** po 4. Przynieś deskę. | **Czerwony sznur** po 8. Pokonaj goblina. |
| Ruta | **Ślady na stole**. Obejrzyj stół i wróć po dostęp do sklepu. | **Trzonek z przecinki** po 2. **Okucia do sakw** po 5. Oddaj dwie sztabki miedzi. | **Skórzane mocowania** po 7. Dostarcz wyprawioną skórę. |
| Iwo | **Pierwszy remanent**. Sprawdź skrzynię poczty i wróć po dostęp do handlu. | **Połów dla Iwa** po 3. Dostarcz dwa okonie. | **Pierwszy utarg**. Sprzedaj towar Iwowi. |
| Żelis | **Próba warty**. Po zamachu w stronę strażnika zgłoś się po kaftan, chleb, opatrunek i trening uniku. | **Wypłoszyć watahę** po 7. Pokonaj wilka. | **Bezpieczny trakt** po 8. Pokonaj dwa gobliny. |
| Malwa | **Zapas dla Malwy**. Dwa krwawniki otwierają sklep z zapasami i kuchnię. | **Mięta dla Malwy** po 3. Przynieś trzy gałązki. | **Ciepła strawa**. Przygotuj dowolny posiłek. |

**Trzonek z przecinki** to dodatkowa prośba Ruty o drewno do naprawy dawnego kilofa pocztowego. Przyjmij ją po raporcie „Pięć par rąk”. Weź bezpłatną siekierę ze stołu na południe od kuźni i zetnij dwie sosny. Oddaj dwie sosnowe kłody Rucie. Dostajesz Kilof ucznia bezpośrednio do zestawu, 20 PD i 9 zł za przysługę oraz 15 PD i 3 zł za etap główny. Pozostałe podstawowe narzędzia nadal czekają przy stole. Postacie z dowolnym kilofem pomijają tę przysługę.

Jeśli postać ma nieukończone zadania rozwojowe, dziennik otwiera zakładkę **Rozwój**. U góry pozostają zadania w toku oraz gotowe do oddania, aż do odbioru nagrody. Poniżej jest historia ukończonych zadań. W obu grupach obowiązuje kolejność „Echo na pasie”, „Serce ze śniegu”, „List spod skał”. Gdy nie ma już otwartych zadań rozwojowych, dziennik otwiera fabułę. Gracz może w każdej chwili zmienić zakładkę.

Zadania poboczne w dzienniku pokazują przyjęte prośby. Dostawy dla mieszkańców korzystają z torby i magazynu. Próbę broni, oględziny, gotowanie, sprzedaż i walkę zalicza czynność po przyjęciu prośby. Wspólne cele fabuły i aktywnych próśb można realizować jednocześnie.

W promieniu 12 m widać do ośmiu grup wskazówek. Pierwszeństwo mają bliższe obiekty z wolnym miejscem nad nimi. Miniatury z ekwipunku zachowują własne kolory. Złoty pasek przy liczniku oznacza fabułę, niebieski prośbę poboczną, zielony zlecenie, fioletowy przepis. Modele zachowują naturalne materiały. Skrzyżowane miecze oznaczają cel polowania, a ikona przedmiotu nad przeciwnikiem wskazuje możliwy łup lub materiał ze skórowania. Po walce liczą się faktyczna zawartość własnej sakiewki i dostępne szczątki.

Romb przy nazwie wyróżnia wybrany cel. Nazwa, poziom, pasek HP i miniaturki celów pozostają nad przeciwnikiem podczas ataków. Pasek ma stałą szerokość i cienką ramkę. Czerwone wypełnienie pokazuje pozostałe zdrowie, ciemne tło pokazuje ubytek. Liczby na pasku podają aktualne i maksymalne HP z uwzględnieniem premii przeciwnika. Odliczanie i garda mają osobne miejsce. Liczby obrażeń unoszą się nad miniaturami, a ruch kamery i animacje nie powinny zmieniać odstępów między elementami oznaczenia. Widoczność czerwonego pola zależy od wiedzy w bestiariuszu.

Jeden przedmiot ma jedną ikonę na obiekcie. Różne wymagania mają osobne liczniki, np. 2/3 i 2/5 mięty. Jeśli obie liczby są identyczne, przy wspólnym liczniku widać paski odpowiednich kategorii. Zlecenia dostaw wymagają towaru w torbie. Prośby mieszkańców i przepisy uwzględniają także magazyn. Zadanie wydobycia liczy wykonane czynności, nawet jeśli postać ma już rudę. Po osiągnięciu celu jego licznik znika, a przy niedoborze wraca, dopóki cel jest aktywny. Znacznik odbioru nagrody pozostaje u właściwego NPC.

Zakładka przy przepisie włącza lub wyłącza śledzenie dla tej postaci. Można wybrać kilka przepisów. Zmiana liczby partii i ponowne kliknięcie zakładki aktualizuje zapotrzebowanie tego przepisu. Panel pod minimapą pokazuje ostatni wybór i liczbę pozostałych. Na mapie przycisk **↻** przełącza cel panelu i drzewa produkcji. **Zakończ śledzenie** wyłącza tylko wybraną zakładkę. Wszystkie aktywne plany działają w terenie jednocześnie, bez dodawania punktów na mapie.

„List spod skał” rozpoczyna się przy skrzyni górników. W rozmowie z Rutą wybierz „Oddaj meldunek” za 12 zł. Zadania eksploracyjne, zapiski i pieczęć są opcjonalne. Dzwon jest częścią fabuły i nie wymaga przyjmowania osobnego zadania u Mirosta.

„Zapas dla Malwy” przyjmuje się przyciskiem w rozmowie z uzdrowicielką. Po zebraniu dwóch krwawników wybierz „Oddaj krwawniki”. Malwa pobiera je najpierw z torby, potem z magazynu i wydaje jeden Posiłek podróżnika. Jeśli nagroda się nie zmieści, zioła zostają u postaci. Po ukończeniu zadania można ponownie zamawiać posiłki za zioła.

### Mistrzostwo zielarskie i ulepszenia

Zielarstwo zachowuje progi 0, 30, 80 i 150 PD. Dla poziomu L powyżej 4 potrzeba łącznie 150 + 90 × (L − 4) + 20 × (L − 4)² PD. Każdy poziom po czwartym dodaje punkt procentowy szansy na dodatkową sztukę i skraca zbiór o 0,5% bazowego czasu. Limit to 30 (16 010 PD). Pozostałe profesje również mają 30 poziomów. Poziomy 1–4 zachowują dotychczasowe progi. Powyżej 4 stosujemy wzór zielarstwa ze współczynnikami 76 i 15 dla górnictwa, 65 i 11 dla drwalstwa, 65 i 7 dla skórowania oraz 70 i 13 dla rybołówstwa. Górnictwo po poziomie 4 zwiększa szansę na dodatkową sztukę bez skracania wydobycia. Po osiągnięciu limitu materiały wpadają normalnie, bez kolejnych PD.

**Rozwój profesji otwiera nowe stanowiska w świecie.** Próg zależy od poziomu danej profesji. Sprawniejszy sprzęt przyspiesza pracę, ale nie pozwala ominąć progu. Stanowisko podaje poziom wymagany i aktualny. Nowe odmiany mogą dostarczać znanego materiału, z większą nagrodą za trudniejszą pracę.

Po zwykłej sośnie (poziom 1, 10 PD), dębie (poziom 2, 12 PD) i możliwości wykonania siekiery mistrza (poziom 3) przychodzi czas na **sosnę szadziową**. Od poziomu 4 drwalstwa (150 PD) można ścinać sześć takich drzew w Zimowej krainie. Rozpoznasz je po wysokiej ośnieżonej koronie i dwóch ochrowych opaskach na pniu. Każde daje 22 PD drwalstwa do limitu oraz dwie sosnowe kłody z szansą na trzecią. Drzewo odrasta po 5 minutach.

Ruta łączy dwa identyczne przedmioty o tym samym stopniu. Szanse kolejnych stopni od +1 do +9 wynoszą 50%, 45%, 40%, 35%, 30%, 25%, 20%, 15% i 10%. Główny egzemplarz pozostaje bezpieczny, drugi znika przy każdej próbie. Na każdym stopniu od +4 do +9 Ruta wymaga dodatkowo jednej sztuki materiału dobranego do części wyposażenia. Zużywa ją również przy porażce, najpierw z torby, potem z magazynu. Odrzucona próba lub błąd zapisu niczego nie zużywa. Zakładka przy składniku włącza lub wyłącza śledzenie jego poznanych źródeł na mapie.

Jeśli nosisz przedmiot +N i masz już udane łączenie tego modelu do +N, jego projekt w ofercie Ruty daje poziom o jeden niższy (minimum +0). Materiały mnożymy przez 2 do potęgi poziomu wyniku. Opłatę za pracę pobieramy raz. Samo wytwarzanie nie zapisuje osiągnięcia.

### Wydobycie, zlecenia i jakość broni

Jedna interakcja uruchamia wydobywanie do wyczerpania tej samej żyły. Kolejna interakcja lub ruch przerywa pracę. Każdy cykl rozlicza się osobno.

Po oddaniu ostatniej przysługi mieszkaniec losuje zlecenie. Mirost, Ruta, Iwo i Malwa odbierają dostawy z torby. Żelis liczy pokonanych przeciwników po przyjęciu zlecenia zgodnie z zasadami udziału w walce. Nowa oferta zastępuje rozliczoną bez oczekiwania.

Jakość egzemplarza broni wynosi od −100% do +100%. Oba końce bazowego zakresu obrażeń są mnożone przez 1 + 0,0015 × jakość i zaokrąglane do liczb całkowitych. Dopiero potem gra dodaje premie. W warsztacie i sklepie przed powstaniem egzemplarza widać wartości bazowe. Ulepszanie zachowuje jakość przedmiotu głównego.

### Umiejętności pasywne i Żurawity

Od poziomu 4 w zakładce Umiejętności (K) otwórz Pasywne. Jeden wybór można zmieniać lub wyłączać za darmo poza walką. Potęga witalności daje 1% maksymalnego HP jako bazowy DPS. Ofensywne poświęcenie zamienia 20% pancerza (zaokrąglenie do najbliższego punktu, minimum jeden przy dodatnim pancerzu) na 1,45 DPS za punkt. Premia do trafienia to DPS razy odstęp ataków broni. Ułamek określa szansę na dodatkowy punkt. Krytyk, Zapał bojowy i mistrzostwo działają dalej na wynik.

Witosz mieszka pod wieżą magów w zimowej krainie. W zadaniu „Serce ze śniegu” opowie o Pieczęci Białego Kuriera. Bałwan Śnieżny ma 0,5% szansy na pozostawienie pieczęci. Po użyciu pieczęci w trakcie zadania wróć do Witosza i złóż raport, aby otworzyć slot. Użycie pieczęci poza zadaniem nadal otwiera slot bezpośrednio. Dwuklik lub przeciągnięcie wymienia Żurawit. U Witosza można poświęcić zapasowe Żurawity na rozwój wybranego egzemplarza.

Żurawity można zdobyć wyłącznie w łupach. Witalność wypada z niedźwiedzi i bałwanów, Ochrona ze strażników ruin, tarczowników i sztygara, a Precyzja z goblinów i włóczników.

Naturalne odzyskanie 10% maksymalnych HP kosztuje 1 punkt najedzenia.

### Przygotowanie umiejętności

Każda umiejętność z czasem przygotowania po sukcesie otrzymuje pełne odnowienie, a po przerwaniu 30% odnowienia po modyfikatorach. Czas biegnie od chwili zakończenia lub przerwania. Obracanie kamerą nie przerywa przygotowania.

| Umiejętność | Przygotowanie | Efekt po zakończeniu | Pełna odnowa | Po przerwaniu |
|---|---|---|---|---|
| Opatrywanie ran | 2,5 s | Przywraca 30% maksymalnych HP | 90 s | 27 s |
| Zapał bojowy | 2 s | +20% obrażeń przez 30 s | 75 s | 22,5 s |

Podczas opatrywania zostań w miejscu i unikaj obrażeń. Ruch, skok lub utrata HP natychmiast zatrzymują animację i pasek. Nie otrzymujesz leczenia. Pojawia się komunikat „Przerwano opatrywanie ran”. Użycie ataku, uniku lub bloku również kończy opatrywanie. Zapał bojowy zachowuje dotychczasowe warunki przerwania przez ruch, skok, unik, atak i obrażenia.

Projektując kolejną umiejętność, określ osobno jej podatność na ruch i na obrażenia. Sprawdź oba wyniki przygotowania, powrót po zalogowaniu i zachowanie kamery.

### Odkrywanie bestiariusza

Otwórz bestiariusz klawiszem **B**. Nowa postać zaczyna z 0/6 rodzajów, 0/6 stylów, pustym katalogiem 0/11 i 0/18 odkrytych efektów jaj. Licznik „Odkryto” dotyczy bieżącej zakładki.

**Eksploracja i samodzielne odkrywanie świata są podstawą gry.** Pierwsze zwycięstwo zaliczone danej postaci przez serwer odsłania pokonaną odmianę, jej rodzaj i ewentualny styl. Inne odmiany nadal trzeba pokonać osobno. Nieznane karty są całkowicie ukryte, bez pustych wierszy i zastępczych nazw. Samo spotkanie, rozpoczęcie walki ani posiadanie efektu jaja nie odkrywają karty. Ta sama reguła obowiązuje po aktualizacji świata na istniejących zapisach. Nowy przeciwnik pozostaje niespodzianką.

- **Rodzaj stworzenia** ma nazwę, ilustrację, opis i trzy podstrony. „Ataki” zawierają dokładnie trzy ruchy. „Cechy” i „Bonusy pasywne” zawierają po jednym efekcie. Odmiany tego samego rodzaju współdzielą kartę, mistrzostwo i odkrycia.
- **Styl walki** ma obecnie dokładnie jeden unikatowy atrybut na jednej liście bez podziału na siłę ataku, cechy i bonusy. Ta reguła obowiązuje też nowe style, dopóki właściciel gry wyraźnie nie zdecyduje o rozszerzeniu. Zwycięstwo odsłania kartę stylu. Atrybut poznajesz po zebraniu odpowiedniego jaja wiedzy z łupu. Mistrzostwo stylu nadal daje premię do obrażeń.
- **Katalog przeciwników** pod ikoną książki zawiera wyłącznie odkryte odmiany. Karta pokazuje portret, nazwę, poziom, bazowe HP, liczbę pokonanych przeciwników tej odmiany i kombinację jej atrybutów. Goblin tarniny i goblin górnik mają osobne liczniki.

Ataki rodzaju odkrywasz wyłącznie na podstawie parametru „Silny na” ten rodzaj. Poziom postaci nie ma wpływu na odkrycia. Obowiązują te same progi również dla ataków wielofazowych.

**Przewidywanie ataków.** Czerwone pole na ziemi widzisz dopiero po odblokowaniu konkretnej umiejętności w bestiariuszu. Dla ataku rodzaju liczy się jego własny próg „Silny na”, a dla ruchu stylu zebranie właściwego jaja z łupu. Odkrycie odsłania wszystkie fazy tego ruchu. Pozostałe ruchy mają własne warunki. Dwaj gracze przy tym samym przeciwniku mogą widzieć różne ostrzeżenia. Każdy nadal widzi przygotowanie i wykonanie ataku. Efekty, dźwięki, obszar trafienia i obrażenia pozostają takie same.

| Atak rodzaju | Poziom „Silny na” | Niedźwiedź | Jednorożec |
|---|---|---|---|
| Podstawowy | 3 | Zamach łapą | Wierzganie |
| Średni | 6 | Szarża | Szarża jednorożca |
| Mocny | 11 | Przygniecenie | Fala polany |

### Ekwipunek i jaja echa

**Tier wyposażenia określa lokacja, z której pochodzi dany model przedmiotu.** Wszystkie pięć obecnych regionów tworzy pierwszą lokację. Każda broń, część pancerza, tarcza, pas, ozdoba, sakwa, narzędzie, Żurawit i jajo na pas ma tu T1. Sprzęt tego samego modelu zachowuje tier niezależnie od sposobu zdobycia. Materiały i jaja wiedzy nie są wyposażeniem.

Tier pozostaje niezależny od wymaganego poziomu postaci, rzadkości, jakości, bonusów oraz stopnia ulepszenia od +0 do +9. Słabszy i mocniejszy sprzęt mogą należeć do T1. Wyższe tiery wprowadzaj dopiero z nowymi lokacjami, zachowując klasyfikację starszych przedmiotów.

W ekwipunku (I) wybierz ikonę kategorii. Pierwsza pokazuje całą torbę. Przewijaj kółkiem lub suwakiem. Licznik uwzględnia wszystkie zajęte miejsca. Narzędzia profesji pozostają w swoim zestawie.

Pas wędrowca daje dwie kieszenie na różne jaja. Zamek oznacza kieszeń niedostępną przy obecnym wyposażeniu. Dwuklik zakłada lub zdejmuje jajo. Można je wymienić przez przeciągnięcie do dostępnej kieszeni. Zdjęcie lub wymiana pasa na model o mniejszej pojemności przenosi jaja z niedostępnych kieszeni do torby. Przy braku miejsca gra blokuje zmianę pasa. W starszym zapisie z przepełnioną torbą jajo w zablokowanej kieszeni można przenieść po zwolnieniu miejsca. Do tego czasu jego efekt jest nieaktywny.

**Zdobądź jajo z tą cechą jako łup z przeciwnika**. Jajo echa odkrywa jeden efekt i można je nosić na pasie. Jajo wiedzy odkrywa jedną umiejętność stylu i działa już po podniesieniu. Można je sprzedać. Serwer przyznaje odkrycie tylko postaci, która zebrała łup do torby, pojedynczo lub razem z innymi przedmiotami. Gdy brakuje miejsca, jajo czeka na ziemi do wygaśnięcia łupu. Samo zwycięstwo, nagroda od Miry i założenie jaja na pas nie wystarczą. Ponowne zdobycie tego samego efektu nie powiela wpisu. Wiedza pozostaje po utracie jaja i ponownym logowaniu. Wcześniejsze odkrycia zachowanych wpisów pozostają ważne.

**Echo na pasie**. Księga Miry stoi w leśnym archiwum 16 m na wschód od Dzwonu Powrotu. Po pokonaniu nieumarłego w ruinach wróć do księgi po **Puste jajo**. W aktywnej kieszeni założonego pasa daje +10 maks. HP. Zdjęcie jaja lub pasa usuwa premię. Jajo nie leczy, nie ma cechy, umiejętności, rodzaju ani stylu i niczego nie odkrywa w bestiariuszu. Załóż jajo i ponownie przeczytaj list, by odebrać 18 zł. Do zakończenia zadania wystarczy też dowolne inne jajo w aktywnej kieszeni.

### Obsługa ekwipunku

Szlif rozwija tylko założony Żurawit. W torbie wybierasz składniki. Sakwa gościńca jest dostępna u Iwa za 39 zł od poziomu 2 i w losowaniu u Ruty (2 wyprawione skóry, srebrne futro z niedźwiedzia, ostry kieł i 7 zł). Broń dwuręczna odkłada tarczę do torby i blokuje jej slot. Brak miejsca przerywa zamianę.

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

Przeciwnik korzysta równocześnie z właściwości rodzaju i stylu. Obie odmiany niedźwiedzia dzielą Furię, Grubą skórę i ten sam ruch Pazurów. Sztygar i goblin górnik współdzielą styl Górnik. Przy pierwszym wczytaniu starszej postaci wycofane jaja z torby i pasa są rozliczane po dawnej cenie sprzedaży.

| Rodzaj | Cecha | Stały bonus |
|---|---|---|
| Wilk | Zasadzka • +20% obrażeń na otwarcie i po 5 s bez trafienia | Łowca • +10% szybkości ataku |
| Goblin | Rozpęd • +4% obrażeń po trafieniu na 4 s, do 4 kumulacji | Zwinność • +1 obrażeń, +5% szybkości ataku |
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

### Huta goblinów

Od zachodniego wyciągu w Nawiedzonej Kopalni odchodzi południowy chodnik. Sześciu goblinów pracuje przy kamieniu. Pod nadzorem reagują z bliska (3,2 m). Gdy zginie przypisany nieumarły, przestają pracować i zaczepiać graczy do jego odrodzenia. Nadal odpowiadają na atak. Przy rynnie pieca interakcja przetapia dwa Odłamki metalu w jedno Żelazo z wykorzystaniem torby i magazynu. Piec zapewnia opał. Receptura działa wyłącznie w hucie.

Na rozjeździe po południowej stronie stawu kilof prowadzi na zachód do dodatkowego przodka z jedną odnawialną żyłą żelaza na dwóch ścianach. Piec wskazuje wschodni chodnik do huty. Drugi Sztygar patroluje zimną galerię na północny zachód od stawu.

Goblin tarniny walczy bez stylu. Odprysk rozszerza się do 5,4 m na dystansie 5,6 m i odbiera przy trafieniu 15 WYT.
