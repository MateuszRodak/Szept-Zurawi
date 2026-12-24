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

| Kolejność | Zadanie | Cel i konsekwencje |
|---|---|---|
| 1 | Ostatni lot poczty | Porozmawiaj z Mirostem na środku placu. |
| 2 | Pięć par rąk | Pomóż każdemu raz w dowolnej kolejności. Dziennik pokazuje pięć osób i licznik. Po piątej pomocy otwiera się stół z bezpłatnymi narzędziami. |
| 3 | Kilof kuriera | Odbierz kilof przy stole na południe od kuźni. |
| 4 | Pierwsza żyła | Wydobądź miedź przy zachodniej sztolni. Otwierają się obróbka i opcjonalny meldunek. |
| 5 | Ogień pod tyglem | Przetop rudę na sztabkę przy stole. |
| 6 | Złamana klamra | Porozmawiaj z Rutą. Potrzeba dwóch miejsc na kaftany. Otwierają się warsztat, ulepszanie i poszukiwanie zapisków transportu. |
| 7 | Drugi szew | Podejmij próbę połączenia dwóch identycznych przedmiotów tego samego stopnia. Niepowodzenie też zalicza zadanie. |
| 8 | Ślady na trakcie | Pokonaj dwa wilki w Dolinie. |
| 9 | Zasadzka tarniny | Pokonaj trzy gobliny w Dolinie. Ruta może zaoferować kolejne projekty. |
| 10 | Wieża pośród śniegu | Odszukaj Witosza na południu. Odblokuj szlif Żurawitów i opcjonalne „Serce ze śniegu”. |
| 11 | Śnieżni listonosze | Pokonaj dwa bałwany w Zimowej krainie. |
| 12 | Sygnał z ruin | Pokonaj strażnika Doliny. Do przejścia przez bramę obaj wartownicy muszą być martwi. List Miry otwiera „Echo na pasie”. |
| 13 | Warta bez imion | Pokonaj dwóch nieumarłych w Krainie Ruin. |
| 14 | Dzwon powrotu | Uderz w dzwon przed pomnikiem w zachodnim lesie. |
| 15 | Ostatnia pieczęć | Zanieś wieści Mirostowi. Odblokuj ostatni próg projektów Ruty. |

### Pięć niezależnych linii

Pierwsze zadanie każdej osoby otwiera jej podstawowe usługi. Mirost przekazuje list od razu. Pozostałe prośby przyjmuje się w rozmowie. Kolejne prośby wymagają poprzedniej i wskazanego etapu fabuły. Za kolejne przysługi gracz dostaje 10, 20 i 30 PD oraz 3, 9 i 15 zł. Trzecia otwiera odnawialne zlecenia tylko u tego mieszkańca. Żadne zlecenie nie jest warunkiem fabuły.

| Osoba | Pierwsza pomoc i usługi | Druga prośba | Trzecia prośba |
|---|---|---|---|
| Mirost | **List bez adresu**. Dostarczenie listu Żelisowi otwiera magazyn poczty. | **Skrzynka pocztowa** po 4. Przynieś deskę. | **Czerwony sznur** po 8. Pokonaj goblina. |
| Ruta | **Ślady na stole**. Oględziny stołu otwierają sklep kowalki. | **Okucia do sakw** po 5. Oddaj dwie sztabki miedzi. | **Skórzane mocowania** po 7. Dostarcz wyprawioną skórę. |
| Iwo | **Pierwszy remanent**. Sprawdzenie skrzyni poczty otwiera kupno i sprzedaż. | **Połów dla Iwa** po 3. Dostarcz dwa okonie. | **Pierwszy utarg**. Sprzedaj towar Iwowi. |
| Żelis | **Próba warty**. Zamach w stronę strażnika daje kaftan, chleb, opatrunek i dostęp do treningu uniku. | **Wypłoszyć watahę** po 7. Pokonaj wilka. | **Bezpieczny trakt** po 8. Pokonaj dwa gobliny. |
| Malwa | **Zapas dla Malwy**. Dwa krwawniki otwierają sklep z zapasami i kuchnię. | **Mięta dla Malwy** po 3. Przynieś trzy gałązki. | **Ciepła strawa**. Przygotuj dowolny posiłek. |

Zadania poboczne w dzienniku pokazują przyjęte prośby. Dostawy dla mieszkańców korzystają z torby i magazynu. Próbę broni, oględziny, gotowanie, sprzedaż i walkę zalicza czynność po przyjęciu prośby. Wspólne cele fabuły i aktywnych próśb można realizować jednocześnie.

Do 12 m od postaci nad potrzebnym obiektem widać ikonę w kolorze kategorii. Model zachowuje naturalne materiały bez obwódki i podświetlenia. Gdy kilka zadań dotyczy tego samego celu, pierwszeństwo ma złota fabuła, potem niebieskie zadanie poboczne i na końcu zielone zlecenie. Wskazówki dotyczą m.in. roślin, łowisk, złóż, łupów, polowań, ksiąg i dzwonu. Znikają po osiągnięciu wymaganej ilości lub zmianie etapu. Przy odnawialnym zleceniu dostawy liczy się zawartość torby, a przy produkcji także składniki w magazynie. Wskazówki są osobne dla każdej postaci i nie dodają punktów na mapie.

„List spod skał” rozpoczyna się przy skrzyni górników. Oddaj Rucie meldunek za 12 zł. Zadania eksploracyjne, zapiski i pieczęć są opcjonalne. Dzwon jest częścią fabuły i nie wymaga przyjmowania osobnego zadania u Mirosta.

„Zapas dla Malwy” przyjmuje się przyciskiem w rozmowie z uzdrowicielką. Po zebraniu dwóch krwawników wybierz „Oddaj krwawniki”. Malwa pobiera je najpierw z torby, potem z magazynu i wydaje jeden Posiłek podróżnika. Jeśli nagroda się nie zmieści, zioła zostają u postaci. Po ukończeniu zadania można ponownie zamawiać posiłki za zioła.

### Mistrzostwo zielarskie i ulepszenia

Zielarstwo zachowuje progi 0, 30, 80 i 150 PD. Dla poziomu L powyżej 4 potrzeba łącznie 150 + 90 × (L − 4) + 20 × (L − 4)² PD. Każdy poziom po czwartym dodaje punkt procentowy szansy na dodatkową sztukę i skraca zbiór o 0,5% bazowego czasu. Limit to 30 (16 010 PD). Pozostałe profesje również mają 30 poziomów. Poziomy 1–4 zachowują dotychczasowe progi. Powyżej 4 stosujemy wzór zielarstwa ze współczynnikami 76 i 15 dla górnictwa, 65 i 11 dla drwalstwa, 65 i 7 dla skórowania oraz 70 i 13 dla rybołówstwa. Górnictwo po poziomie 4 zwiększa szansę na dodatkową sztukę bez skracania wydobycia. Po osiągnięciu limitu materiały wpadają normalnie, bez kolejnych PD.

Ruta łączy dwa identyczne przedmioty o tym samym stopniu. Szanse kolejnych stopni od +1 do +9 wynoszą 50%, 45%, 40%, 35%, 30%, 25%, 20%, 15% i 10%. Główny egzemplarz pozostaje bezpieczny, drugi znika przy każdej próbie. Na każdym stopniu od +4 do +9 Ruta wymaga dodatkowo jednej sztuki materiału dobranego do części wyposażenia. Zużywa ją również przy porażce, najpierw z torby, potem z magazynu. Odrzucona próba lub błąd zapisu niczego nie zużywa. Zakładka przy składniku włącza lub wyłącza śledzenie jego poznanych źródeł na mapie.

Jeśli nosisz przedmiot +N i masz już udane łączenie tego modelu do +N, jego projekt w ofercie Ruty daje poziom o jeden niższy (minimum +0). Materiały mnożymy przez 2 do potęgi poziomu wyniku. Opłatę za pracę pobieramy raz. Samo wytwarzanie nie zapisuje osiągnięcia.

### Wydobycie, zlecenia i jakość broni

Jedna interakcja uruchamia wydobywanie do wyczerpania tej samej żyły. Kolejna interakcja lub ruch przerywa pracę. Każdy cykl rozlicza się osobno.

Po trzech przysługach mieszkaniec losuje zlecenie. Mirost, Ruta, Iwo i Malwa odbierają dostawy z torby. Żelis liczy pokonanych przeciwników po przyjęciu zlecenia zgodnie z zasadami udziału w walce. Nowa oferta zastępuje rozliczoną bez oczekiwania.

Jakość egzemplarza broni wynosi od −100% do +100%. Oba końce bazowego zakresu obrażeń są mnożone przez 1 + 0,0015 × jakość i zaokrąglane do liczb całkowitych. Dopiero potem gra dodaje premie. W warsztacie i sklepie przed powstaniem egzemplarza widać wartości bazowe. Ulepszanie zachowuje jakość przedmiotu głównego.

### Umiejętności pasywne i Żurawity

Od poziomu 4 w zakładce Umiejętności (K) otwórz Pasywne. Jeden wybór można zmieniać lub wyłączać za darmo poza walką. Potęga witalności daje 1% maksymalnego HP jako bazowy DPS. Ofensywne poświęcenie zamienia 20% pancerza (zaokrąglenie do najbliższego punktu, minimum jeden przy dodatnim pancerzu) na 1,45 DPS za punkt. Premia do trafienia to DPS razy odstęp ataków broni. Ułamek określa szansę na dodatkowy punkt. Krytyk, Zapał bojowy i mistrzostwo działają dalej na wynik.

Witosz mieszka pod wieżą magów w zimowej krainie. W zadaniu „Serce ze śniegu” opowie o Pieczęci Białego Kuriera. Bałwan Śnieżny ma 0,5% szansy na pozostawienie pieczęci. Kliknięcie jej w torbie odblokowuje jeden pusty slot. Dwuklik lub przeciągnięcie wymienia Żurawit. U Witosza można poświęcić zapasowe Żurawity na rozwój wybranego egzemplarza.

Żurawity można zdobyć wyłącznie w łupach. Witalność wypada z niedźwiedzi i bałwanów, Ochrona ze strażników ruin, tarczowników i sztygara, a Precyzja z goblinów i włóczników.

Przez 2 sekundy przygotowania Zapału bojowego stój w miejscu. Ruch, skok, unik, atak i otrzymanie obrażeń przerywają przygotowanie. Możesz obracać kamerę. Naturalne odzyskanie 10% maksymalnych HP kosztuje 1 punkt najedzenia.

### Odkrywanie bestiariusza

Na początku każda postać widzi 0/9 typów i 0/18 cech. Pierwsze zwycięstwo zaliczone przez serwer odsłania dany gatunek. Uczestnicy walki zachowują indywidualne zaliczenie według zasad nagród. Samo przebywanie w pobliżu nie daje odkrycia. Wspólne mistrzostwo rodziny nie odsłania pozostałych gatunków. Na liście stylów ukryte są także portrety nieznanych przeciwników.

W bestiariuszu ataki stworzeń są nadal odkrywane przez poziomy mistrzostwa. Umiejętności stylów mają po 1% szansy na odkrycie za pokonanie wroga, który wykorzystał daną zdolność. Najpóźniej przy 175. takim zwycięstwie poznasz ją na stałe.

### Ekwipunek i jaja echa

W ekwipunku (I) wybierz ikonę kategorii. Pierwsza pokazuje całą torbę. Przewijaj kółkiem lub suwakiem. Licznik uwzględnia wszystkie zajęte miejsca. Narzędzia profesji pozostają w swoim zestawie.

Dwa uchwyty przy pasie mieszczą różne jaja echa. Dwuklik zakłada lub zdejmuje jajo. Przeciągnij nowe jajo na wybrany uchwyt, aby je wymienić. Zmiana pasa nie zwalnia uchwytów.

Aby poznać efekt, w torbie kliknij jajo prawym przyciskiem myszy i wybierz „Wytop”. Serwer sprawdza jajo, miejsce w torbie i aktualność operacji. Po udanym zapisie odsłania jeden efekt i pozostawia jajo w torbie. Każdy z dziewięciu gatunków ma osobną cechę warunkową i bonus pasywny. Zdobycie lub założenie jaja nie odkrywa efektu. Starsze jaja 79–87 mają własne działanie i nie podlegają wytopowi.

Jaja różnych gatunków uruchamiają efekty sytuacyjne. Pełny katalog i bieżące wartości sprawdzaj w catalog.gd. Ukryta księga Miry w ruinach wprowadza w tę mechanikę.

### Obsługa ekwipunku

Szlif rozwija tylko założony Żurawit. W torbie wybierasz składniki. Sakwa gościńca jest dostępna u Iwa za 39 zł od poziomu 2 i w losowaniu u Ruty (2 wyprawione skóry, srebrne futro z niedźwiedzia, ostry kieł i 7 zł). Broń dwuręczna odkłada tarczę do torby i blokuje jej slot. Brak miejsca przerywa zamianę.

PPM w torbie otwiera potwierdzenie trwałego usunięcia całego stosu bez łupu na ziemi. Serwer sprawdza pozycję, typ, ilość i wersję wyposażenia. Chronione są przedmioty zadaniowe, narzędzia profesji, opatrunek, pieczęć oraz ostatnia użyteczna broń przy pustej ręce.

### Balans kowadła

Premia do obu granic obrażeń to poziom ulepszenia razy większa z wartości 2 i 2,7 × odstęp ataków w sekundach, zaokrąglona po mnożeniu. Wolne bronie zyskują więcej na cios. Jakość modyfikuje bazę przed dodaniem premii. Wzmocniono też HP, obrażenia rękawic, blok i krytyki. Pozostawiono skalę pancerza ze względu na płaską redukcję obrażeń. Sakwa zachowuje zakres 3–12 miejsc.

Forge.FINISH ma wiersz dla każdego slotu i sześć kolumn od +4. Przykład broni w kolejności ulepszeń — pęknięta płyta, żelazo, zardzewiały relikt, srebrzysty szron, srebro i kryształ mgły. Srebro pochodzi z przetopu rudy lub szronu. Monitorować koszt kolejnych kopii. Przy 10% na +9 średnio przepada dziesięć dodatkowych +8, a uzyskanie tych kopii nadal wymaga łączenia przedmiotów +7.

### Właściwości stworzeń

Serwer dodaje do maksymalnego HP potwora 10% bazowego HP za każdy poziom przewagi. Wartość ustawia `HP_PER_LEVEL_PERCENT` w `realm.gd`. Premię obliczaj z `BASE_HP` i zaokrąglaj raz do pełnego punktu. Stały bonus gatunku dodawaj osobno. Bestiariusz podaje wartość gatunkową bez skalowania.

Przed walką zdrowy potwór skaluje się do najbliższego żywego gracza w promieniu 19 m. Pierwsze obranie celu przez potwora lub pierwsze trafienie gracza ustala jedną pulę HP na serwerze. Zmiana celu, awans i dołączenie innych graczy nie zmieniają jej do pełnej regeneracji poza walką lub odrodzenia. Kolor poziomu zależy od obserwatora. Przy przewadze 1–2 poziomów jest żółty, 3–4 pomarańczowy, od 5 czerwony. Równy lub niższy poziom zachowuje zwykły kolor.

Obok umiejętności aktywnych bestiariusz pokazuje odkryte efekty jaj. Potwór korzysta z obu. Nowe jajo dziedziczy jeden efekt z równą szansą przy powstaniu, także w zadaniu Miry. Na pasie można łączyć oba warianty jednego gatunku. Zachować kolejność gatunków w katalogu ze względu na zapis ID 88–105. Starsze jaja 79–87 zachowują własne efekty i skalowanie przy mistrzostwie 6.

| Stworzenie | Cecha | Stały bonus |
|---|---|---|
| Wilk | +20% obrażeń na otwarcie i po 5 s bez trafienia | +10% szybkości ataku |
| Goblin | +4% obrażeń po trafieniu na 4 s, do 4 kumulacji | +1 obrażeń, +5% szybkości ataku |
| Strażnik ruin | +1 pancerza po otrzymaniu ciosu na 5 s, do 3 kumulacji | +1 obrażeń i pancerza |
| Sztygar | +20% obrażeń mocnego ataku | +3 obrażeń |
| Niedźwiedź | +18% obrażeń poniżej połowy własnego HP | +2 pancerza |
| Bałwan | −20% otrzymywanych obrażeń powyżej 75% HP | +24 maks. HP |
| Niedźwiedź śnieżny | +20% obrażeń przeciw celowi poniżej 40% HP | +2 obrażeń, +3% szybkości ataku |
| Tarczownik | +15% obrażeń kolejnego trafienia w ciągu 3 s od otrzymania ciosu | +1 pancerza, +7% szybkości ataku |
| Włócznik | +12% obrażeń z ponad 2 m | +1 obrażeń, +12 maks. HP |

### Huta goblinów

Od zachodniego wyciągu w Nawiedzonej Kopalni odchodzi południowy chodnik. Sześciu goblinów pracuje przy kamieniu. Pod nadzorem reagują z bliska (3,2 m). Gdy zginie przypisany nieumarły, przestają pracować i zaczepiać graczy do jego odrodzenia. Nadal odpowiadają na atak. Przy rynnie pieca interakcja przetapia dwa Odłamki metalu w jedno Żelazo z wykorzystaniem torby i magazynu. Piec zapewnia opał. Receptura działa wyłącznie w hucie.

Na rozjeździe po południowej stronie stawu kilof prowadzi na zachód do dodatkowego przodka z jedną odnawialną żyłą żelaza na dwóch ścianach. Piec wskazuje wschodni chodnik do huty. Drugi Sztygar patroluje zimną galerię na północny zachód od stawu.

Styl Górnicy zdobywają w bestiariuszu gracze pokonujący Sztygarów lub gobliny z kilofem. Zwykłe gobliny zachowują tylko rodzinę. Odprysk rozszerza się do 5,4 m na dystansie 5,6 m i odbiera przy trafieniu 15 WYT. Obowiązuje wspólny system odkrywania specjalizacji (1% po walce z użyciem zdolności, gwarancja przy 175. próbie).
