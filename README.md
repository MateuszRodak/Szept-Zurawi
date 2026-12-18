# Szept Żurawi
Kubuntu x86_64. Po sklonowaniu uruchom ./setup.sh i ./import.sh. Wymagane Bash, curl, unzip, tar, xz, Python 3 i Git. Narzędzia trafiają do .local. Diagnostyka przez tools/check.sh. Zasoby są już w repozytorium.

## Uruchomienie lokalne
W katalogu ~/MMORPG uruchom ./run_server.sh i poczekaj na READY. W osobnym terminalu z tego samego katalogu wykonaj ./run_client.sh. Powtórz dla drugiego gracza. Wybierz Graj. Esc otwiera menu bez zatrzymania świata, Alt udostępnia kursor. WASD porusza względem kamery, Shift przyspiesza, spacja skacze, F10 zamyka klienta. Serwer zatrzymasz przez Ctrl+C. Opcja ./run_client.sh --en tłumaczy nazwę osady, nowe panele pozostają polskie.

## Narzędzia
- ./run_editor.sh otwiera edytor.
- ./generate_assets.sh regeneruje modele i wykonuje import.
- ./run_tests.sh sprawdza import, fizykę i dwa okna gry. Potrzebuje sesji graficznej.
- ./run_multiplayer_test.sh uruchamia tylko test ENet. Wyniki w logs/server, logs/a i logs/b, obrazy w logs/<id>.png.
- ./build.sh eksportuje pakiet danych do builds/Szept.pck. Uruchom przez .local/godot --main-pack builds/Szept.pck przy działającym serwerze.

## Dolina Mgieł • 0.4
Uruchom skrót Szept Żurawi na pulpicie. Każdy klient wybiera własną postać. Podejdź do Mirosta na placu i wciśnij E. J pokazuje etap wyprawy, M mapę.

- Obracaj się w stronę celu. Tab wybiera przeciwnika. LPM wykonuje zamach, PPM osłania od przodu wyłącznie z założoną tarczą, Q wykonuje unik. Od poziomu 2 klawisz 1 uruchamia ciężki atak. Od poziomu 2 w zakładce Umiejętności (K) możesz poza walką zamienić go na Zapał bojowy. Slot zachowuje skrót i pozostały czas odnowienia. Pod 2 jest wybrany zapas. Od poziomu 4 wybierz w K drugą umiejętność aktywną pod klawisz 3. Kamienny płaszcz kosztuje 15 WYT i ogranicza otrzymywane obrażenia o 45% przez 6 s. Drugi oddech przywraca 35 WYT i podwaja naturalną regenerację wytrzymałości przez 6 s. Oba wybory mają wspólną odnowę 35 s.
- F otwiera okno pobliskich łupów. Kliknij konkretną pozycję lub zbierz wszystko przez R. Sakiewki znikają po dwóch minutach.
- I otwiera torbę. Dwuklik zakłada wyposażenie lub zużywa przedmiot. C pokazuje statystyki. U kupca zaznacz towar i potwierdź sprzedaż klawiszem Enter.
- Enter otwiera czat. Alt udostępnia kursor. Otwarcie panelu nie zatrzymuje walki.

## 0.5 • The Living Valley
Kreator pozwala zmieniać proporcje, twarz, włosy, oczy, skórę i kaftan. Przeciągnij postać i użyj kółka do zbliżenia. Podgląd w wyborze korzysta z ostatnich lokalnych danych po zalogowaniu. Kółko steruje też kamerą w świecie.

Od poziomu 2 na środku placu naciśnij C i wybierz drogę. Strażnik oszczędza wytrzymałość przy bloku i opóźnia kolejny cios przeciwnika przy bloku z puklerzem. Tropiciel wykonuje dalszy unik za 16 WYT. Zmiana na placu jest bezpłatna. Po zabezpieczeniu traktu porozmawiaj z Rutą i wybierz Warsztat. Na mapie M użyj LPM, by zaznaczyć punkt, lub PPM, by go usunąć.

./generate_living.sh odtwarza model Reed, animacje oraz roślinność i kapliczkę. Do sprawdzenia nowych mechanik służą skrypty check_living.gd i check_rig.gd uruchamiane przez .local/godot --headless --path game --script res://scripts/nazwa.gd.

## Pierwsza służba • 0.5.1
W kreatorze możesz losować imię, cały wygląd lub pojedyncze cechy. Na placu podejdź do Mirosta, a potem dostarcz list Żelisowi przy północnej bramie. Załóż kaftan w torbie. Opcjonalna próba obok Żelisa uczy reakcji na złoty sygnał. Esc → Pomoc i samouczek pozwala wyłączyć i wznowić podpowiedzi bez cofania fabuły. Alt wyświetla dodatkowe informacje.

## Sterowanie i walka
Ruszaj myszą, by obrócić kamerę. Rolka zmienia odległość. W grze kursor jest przechwycony. Przytrzymaj Alt, aby korzystać z ikon. Otwarcie panelu zwalnia kursor, powrót do gry przywraca kamerę.

LPM wykonuje zamach wyposażoną bronią, również w powietrze. Tab tylko zmienia wskazanie przeciwnika. W F9 możesz włączyć opcję „Automatyczny atak”. Domyślnie jest wyłączona. Trafienie ręcznym podstawowym atakiem rozpoczyna serię na trafionym przeciwniku. Samodzielnie wybierasz kierunek i utrzymujesz dystans. Obrócenie się plecami, przeszkoda lub zbyt duża odległość wstrzymują kolejne ciosy. X, Esc lub otwarcie panelu kończy serię. Po śmierci celu kolejna walka wymaga nowego trafienia LPM.

Na dole po prawej są panele. K pozwala przypisać opatrunek lub jedzenie do slotu 2. B otwiera warsztat po jego odblokowaniu w pobliżu Ruty. F9 otwiera ustawienia. Zapasów użyjesz także klikając je w torbie. Żelis wydaje chleb i wielorazowy opatrunek. Jeśli zabrakło miejsca, zestaw odbierzesz u Malwy. Podpowiedzi są zapamiętywane lokalnie dla każdej postaci. Esc → Pomoc i samouczek pozwala je zresetować.

## Zapasy i wyposażenie 0.5.4

Opatrunek przywraca 30% maksymalnego zdrowia po 2,5 s. Trafienie, atak, blok lub unik przerywają opatrywanie. Odnowienie trwa 90 s od rozpoczęcia. Jedzenie podnosi najedzenie. Po pięciu sekundach poza walką wraca do 1% zdrowia na sekundę. Najedzenie starcza na 75 minut online. Krwawnik i jabłko znajdziesz obok północnej kapliczki. Malwa upiecze surowe mięso, ugotuje gulasz z krwawnikiem lub da prowiant za dwie rośliny.

Dwuklik zakłada lub zdejmuje sprzęt. Podczas przeciągania podświetlają się zgodne miejsca. Przy wymianie broni dwuręcznej i tarczy serwer odkłada kolidujący przedmiot do torby. Gdy zabraknie miejsca, cały zestaw pozostaje bez zmian.

## Warsztat Ruty

Po zadaniu „Złamana klamra” otwórz warsztat w rozmowie z Rutą lub klawiszem B przy kuźni. Trzy wylosowane receptury należą do postaci. Zostaną z nią również po awansie, wykonaniu przedmiotu i wylogowaniu. Najedź na przedmiot, aby porównać statystyki i sprawdzić źródła materiałów.

Odświeżenie kosztuje 3 zł na poziomach 1–3, 4 zł na poziomach 4–5 i 5 zł od poziomu 6. Zmienia się co najmniej jeden projekt. Pierwszą ofertę otrzymujesz za darmo. Po ukończeniu „Ostatniej pieczęci” na poziomie 6 możesz trafić na epickie Skrzydła Przełęczy.

## 0.6.0 • Bogactwa Doliny

Znajdź stół na południe od kuźni Ruty. Podejdź do niego, zatrzymaj się i naciśnij **E**. Wybierz bezpłatne narzędzie ucznia. Każde ma własne miejsce w zestawie profesji. Ikona kilofa na pasku otwiera panel profesji, receptur i zleceń. Przytrzymaj Alt, aby korzystać z kursora.

| Profesja | Gdzie zacząć | Dalszy rozwój |
|---|---|---|
| Górnictwo | Miedź i węgiel na zachód od wioski | Żelazo i srebro w sztolni za zakrętem na północ |
| Drwalstwo | Powalone sosny na południowy zachód od kuźni | Dębina w pobliżu opuszczonego obozu |
| Zielarstwo | Mięta przy stawie na wschodzie | Grzyby w cieniu i jagody przy ruinach |
| Skórowanie | Odbierz nóż przed polowaniem na wilki | Srebrne futro od drugiego poziomu |
| Rybołówstwo | Kręgi na wodzie na wschód od wioski | Pstrągi w strumieniu płynącym na południe |

Podejdź do zasobu i naciśnij E raz. Ruch i atak przerywają pracę. Przy łowieniu branie i wyciągnięcie ryby następują automatycznie. F nadal otwiera zwykłe łupy. Wilka może oskórować w ciągu 52 sekund ostatni z uprawnionych uczestników starcia posiadających nóż.

Przy stole Ruty przetworzysz partie do 10 sztuk. Przy Malwie działa zakładka Kuchnia. Zlecenia przyjmiesz dobrowolnie u Ruty, Żelisa, Malwy i Iwa. Kupiec Iwo skupuje też nadwyżki. Narzędzia mistrza wymagają trzeciego poziomu profesji, materiałów i 5 zł. Stałe receptury narzędzi są niezależne od płatnego losowania.

### Zapasy i górnictwo

- L otwiera i zamyka bestiariusz, P panel profesji. Obie litery można zmienić w ustawieniach. B nadal otwiera warsztat przy Rucie.
- Najedź na żywność, żeby sprawdzić efekt posiłku. Kliknięcie w torbie zużywa jedną porcję, chyba że pasek jest pełny. Przytrzymaj Alt i najedź na pasek najedzenia, aby zobaczyć regenerację.
- Magazyn poczty oznaczono na mapie. Podejdź do skrzyni przy domu na południowym zachodzie wioski i użyj interakcji (domyślnie E). Stanowiska nadal korzystają z zapasów bez wypłaty.
- Każde wydobycie wymaga osobnej interakcji. Miedź wystarcza na 2–5 cykli, żelazo na 2–4, węgiel i srebro na 2–3. Żyły są wspólne dla wszystkich górników. Po wyczerpaniu szukaj kolejnej żyły w tej samej okolicy.

### Rozmowy, kuchnia i Topór Przesieki

Wstecz w lewym górnym rogu cofa do poprzedniego widoku. Krzyżyk po prawej zamyka rozmowę. Dłuższe listy przewiniesz kółkiem lub suwakiem.

Najedzenie rośnie co 10 punktów, od 10 do 100. Kolejne produkty to jabłko, chleb z ziarnem, suszone mięso, pieczyste, pieczony okoń, zupa grzybowa, gulasz z ziołami, posiłek podróżnika, leśny posiłek i wędzony pstrąg. Suszenie mięsa z miętą daje dwie porcje. Wędzenie pstrąga wymaga dwóch gałązek mięty i rybołówstwa na poziomie 3.

Od poziomu 3 po odblokowaniu warsztatu wśród losowanych receptur może pojawić się Topór Przesieki. Wymaga 14 zł, dwóch sztabek żelaza, trzonka i wyprawionej skóry. Zablokuj recepturę kłódką przed odświeżaniem, jeśli planujesz ulepszanie. Możesz wytwarzać kolejne egzemplarze z tej samej receptury.

### Mistrzostwo zielarskie i ulepszenia

Zielarstwo zachowuje progi 0, 30, 80 i 150 PD. Dla poziomu L powyżej 4 potrzeba łącznie 150 + 90 × (L − 4) + 20 × (L − 4)² PD. Każdy poziom po czwartym dodaje punkt procentowy szansy na dodatkową sztukę i skraca zbiór o 0,5% bazowego czasu. Limit to 30 (16 010 PD). Pozostałe profesje również mają 30 poziomów. Poziomy 1–4 zachowują dotychczasowe progi. Powyżej 4 stosujemy wzór zielarstwa ze współczynnikami 76 i 15 dla górnictwa, 65 i 11 dla drwalstwa, 65 i 7 dla skórowania oraz 70 i 13 dla rybołówstwa. Górnictwo po poziomie 4 zwiększa szansę na dodatkową sztukę bez skracania wydobycia. Po osiągnięciu limitu materiały wpadają normalnie, bez kolejnych PD.

Ruta łączy dwa identyczne przedmioty o tym samym stopniu. Szanse kolejnych stopni od +1 do +9 wynoszą 100%, 95%, 90%, 85%, 80%, 75%, 70%, 65% i 60%. Główny egzemplarz pozostaje bezpieczny, drugi znika przy każdej próbie. Na +4, +6, +8 i +9 Ruta wymaga dodatkowo jednej sztuki materiału dobranego do części wyposażenia. Pobiera ją tylko po sukcesie, najpierw z torby, potem z magazynu. Zakładka przy składniku włącza lub wyłącza śledzenie jego poznanych źródeł na mapie.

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

- Wilk (1,8%) zwraca 6 lub 9 WYT za uniknięty cios, raz na przewrót.
- Niedźwiedź (2,6%, śnieżny 3,5%) zwraca 14 lub 21 WYT po trafieniu pozostawiającym mniej niż połowę HP, raz na 12 s.
- Szadź z bałwanów (2,8%) skraca odnowę drugiej grupy o 2 lub 3 s za udział w pokonaniu przeciwnika. Efekt nie skraca czasu działania umiejętności.
