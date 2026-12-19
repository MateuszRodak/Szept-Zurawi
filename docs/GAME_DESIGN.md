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

Drzewo produkcji rozlicza wspólne zapasy, braki i wydajność półproduktów. Mapa podaje obszary znanych źródeł. Wiedza o łupie nie przyznaje przedmiotu. W dzienniku i u NPC rozróżniaj fabułę, ważne zadania rozwojowe i zlecenia odnawialne.

### Mistrzostwo zielarskie i ulepszenia

Zielarstwo zachowuje progi 0, 30, 80 i 150 PD. Dla poziomu L powyżej 4 potrzeba łącznie 150 + 90 × (L − 4) + 20 × (L − 4)² PD. Każdy poziom po czwartym dodaje punkt procentowy szansy na dodatkową sztukę i skraca zbiór o 0,5% bazowego czasu. Limit to 30 (16 010 PD). Pozostałe profesje również mają 30 poziomów. Poziomy 1–4 zachowują dotychczasowe progi. Powyżej 4 stosujemy wzór zielarstwa ze współczynnikami 76 i 15 dla górnictwa, 65 i 11 dla drwalstwa, 65 i 7 dla skórowania oraz 70 i 13 dla rybołówstwa. Górnictwo po poziomie 4 zwiększa szansę na dodatkową sztukę bez skracania wydobycia. Po osiągnięciu limitu materiały wpadają normalnie, bez kolejnych PD.

Ruta łączy dwa identyczne przedmioty o tym samym stopniu. Szanse kolejnych stopni od +1 do +9 wynoszą 50%, 45%, 40%, 35%, 30%, 25%, 20%, 15% i 10%. Główny egzemplarz pozostaje bezpieczny, drugi znika przy każdej próbie. Na każdym stopniu od +4 do +9 Ruta wymaga dodatkowo jednej sztuki materiału dobranego do części wyposażenia. Pobiera ją tylko po sukcesie, najpierw z torby, potem z magazynu. Zakładka przy składniku włącza lub wyłącza śledzenie jego poznanych źródeł na mapie.

Jeśli nosisz przedmiot +N i masz już udane łączenie tego modelu do +N, jego projekt w ofercie Ruty daje poziom o jeden niższy (minimum +0). Materiały mnożymy przez 2 do potęgi poziomu wyniku. Opłatę za pracę pobieramy raz. Samo wytwarzanie nie zapisuje osiągnięcia.

### Wydobycie, zlecenia i jakość broni

Jedna interakcja uruchamia wydobywanie do wyczerpania tej samej żyły. Kolejna interakcja lub ruch przerywa pracę. Każdy cykl rozlicza się osobno.

Po ukończeniu początkowych zleceń danego NPC pojawia się kolejne. Ruta, Iwo i Malwa odbierają dostawy z torby. Żelis liczy pokonanych przeciwników po przyjęciu zlecenia zgodnie z zasadami udziału w walce. Nowa oferta zastępuje rozliczoną bez oczekiwania.

Jakość egzemplarza broni wynosi od −100% do +100%. Oba końce bazowego zakresu obrażeń są mnożone przez 1 + 0,0015 × jakość i zaokrąglane do liczb całkowitych. Dopiero potem gra dodaje premie. W warsztacie i sklepie przed powstaniem egzemplarza widać wartości bazowe. Ulepszanie zachowuje jakość przedmiotu głównego.

### Umiejętności pasywne i Żurawity

Od poziomu 4 w zakładce Umiejętności (K) otwórz Pasywne. Jeden wybór można zmieniać lub wyłączać za darmo poza walką. Potęga witalności daje 1% maksymalnego HP jako bazowy DPS. Ofensywne poświęcenie zamienia 20% pancerza (zaokrąglenie do najbliższego punktu, minimum jeden przy dodatnim pancerzu) na 1,45 DPS za punkt. Premia do trafienia to DPS razy odstęp ataków broni. Ułamek określa szansę na dodatkowy punkt. Krytyk, Zapał bojowy i mistrzostwo działają dalej na wynik.

Witosz mieszka pod wieżą magów w zimowej krainie. W zadaniu „Serce ze śniegu” opowie o Pieczęci Białego Kuriera. Bałwan Śnieżny ma 0,5% szansy na pozostawienie pieczęci. Kliknięcie jej w torbie odblokowuje jeden pusty slot. Dwuklik lub przeciągnięcie wymienia Żurawit. U Witosza można poświęcić zapasowe Żurawity na rozwój wybranego egzemplarza.

Żurawity można zdobyć wyłącznie w łupach. Witalność wypada z niedźwiedzi i bałwanów, Ochrona ze strażników ruin, tarczowników i sztygara, a Precyzja z goblinów i włóczników.

Przez 2 sekundy przygotowania Zapału bojowego stój w miejscu. Ruch, skok, unik, atak i otrzymanie obrażeń przerywają przygotowanie. Możesz obracać kamerę. Naturalne odzyskanie 10% maksymalnych HP kosztuje 1 punkt najedzenia.

W bestiariuszu ataki stworzeń są nadal odkrywane przez poziomy mistrzostwa. Umiejętności stylów mają po 1% szansy na odkrycie za pokonanie wroga, który wykorzystał daną zdolność. Najpóźniej przy 175. takim zwycięstwie poznasz ją na stałe.

### Ekwipunek i jaja echa

W ekwipunku (I) wybierz ikonę kategorii. Pierwsza pokazuje całą torbę. Przewijaj kółkiem lub suwakiem. Licznik uwzględnia wszystkie zajęte miejsca. Narzędzia profesji pozostają w swoim zestawie.

Dwa uchwyty przy pasie mieszczą różne jaja echa. Dwuklik zakłada lub zdejmuje jajo. Przeciągnij nowe jajo na wybrany uchwyt, aby je wymienić. Zmiana pasa nie zwalnia uchwytów. Przy mistrzostwie 6 odpowiedniej rodziny efekt rośnie.

Jaja różnych gatunków uruchamiają efekty sytuacyjne. Pełny katalog i bieżące wartości sprawdzaj w catalog.gd. Ukryta księga Miry w ruinach wprowadza w tę mechanikę.

### Obsługa ekwipunku

Szlif rozwija tylko założony Żurawit. W torbie wybierasz składniki. Sakwa gościńca jest dostępna u Iwa za 39 zł od poziomu 2 i w losowaniu u Ruty (2 wyprawione skóry, srebrne futro z niedźwiedzia, ostry kieł i 7 zł). Broń dwuręczna odkłada tarczę do torby i blokuje jej slot. Brak miejsca przerywa zamianę.

PPM w torbie otwiera potwierdzenie trwałego usunięcia całego stosu bez łupu na ziemi. Serwer sprawdza pozycję, typ, ilość i wersję wyposażenia. Chronione są przedmioty zadaniowe, narzędzia profesji, opatrunek, pieczęć oraz ostatnia użyteczna broń przy pustej ręce.

### Balans kowadła

Premia do obu granic obrażeń to poziom ulepszenia razy większa z wartości 2 i 2,7 × odstęp ataków w sekundach, zaokrąglona po mnożeniu. Wolne bronie zyskują więcej na cios. Jakość modyfikuje bazę przed dodaniem premii. Wzmocniono też HP, obrażenia rękawic, blok i krytyki. Pozostawiono skalę pancerza ze względu na płaską redukcję obrażeń. Sakwa zachowuje zakres 3–12 miejsc.

Forge.FINISH ma wiersz dla każdego slotu i sześć kolumn od +4. Przykład broni w kolejności ulepszeń — pęknięta płyta, żelazo, zardzewiały relikt, srebrzysty szron, srebro i kryształ mgły. Srebro pochodzi z przetopu rudy lub szronu. Monitorować koszt kolejnych kopii. Przy 10% na +9 średnio przepada dziesięć dodatkowych +8, a uzyskanie tych kopii nadal wymaga łączenia przedmiotów +7.

### Pasywne umiejętności jaj

Aktywne są dwa różne jaja na pasie. Bestiariusz pokazuje cechę wybranego wariantu oraz wartości przed i po mistrzostwie 6 wskazanej rodziny lub stylu. Rosną zwroty WYT lub skrócenie odnowy. Warunkowe procenty obrażeń są stałe, dodawane do siebie przed premią bestiariusza.

| Gatunek | Umiejętność | Efekt |
|---|---|---|
| Wilk | Wilczy krok | Uniknięcie ciosu przywraca 6/9 WYT raz na przewrót |
| Goblin | Brudna sztuczka | Krytyk daje 3/5 WYT i zadaje o 10% więcej obrażeń |
| Strażnik ruin | Warta poległych | Udział w zwycięstwie daje 10/15 WYT |
| Sztygar | Rozłupanie | Ciężki atak zwraca 8/12 WYT, przy pełnym HP celu zadaje o 20% więcej obrażeń |
| Niedźwiedź | Ostatni zryw | Po trafieniu poniżej połowy HP 14/21 WYT i +10% obrażeń na 4 s, raz na 12 s |
| Bałwan | Szron czasu | Zwycięstwo skraca odnowę drugiej grupy o 2/3 s |
| Niedźwiedź śnieżny | Ślizg po lodzie | Uniknięcie ciosu skraca odnowę uniku o 0,3/0,5 s raz na przewrót |
| Tarczownik | Odpowiedź stali | Blok tańszy o 2/3 WYT, po utrzymanym bloku pierwsze trafienie w ciągu 3 s dostaje +18% |
| Włócznik | Długi grot | Trafienie z ponad 2 m daje 2/3 WYT i +8% obrażeń |
