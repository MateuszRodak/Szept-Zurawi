# Szept Żurawi • start sesji

1. Wykonaj `git status -sb` i `git log -3 --oneline`. Przeczytaj docs/PROGRESS.md i docs/NEXT_STEPS.md. Chroń lokalne zmiany użytkownika. Przy przerwanej pracy najpierw sprawdź diff oraz ostatni udany test.
2. Otwórz tylko dokumentację dotyczącą zadania i wskazane moduły. Kod i aktualne dane mają pierwszeństwo przed historycznymi wpisami. Nie wczytuj całego changelogu ani katalogu logs.
3. Kod po angielsku, UI i odpowiedzi po polsku. Podejmuj samodzielnie odwracalne decyzje projektowe. Użytkownik regularnie gra. Priorytetem są działające zmiany i wygląd z kamery gracza. Bez ponawiania audytów i identycznych prób.
4. Serwer wyłącznie na 127.0.0.1. Serwer rozstrzyga fizykę, nagrody i zmiany stanu. Bez zmian zapory, przenoszenia katalogu, edycji skrótu, usuwania zapisów ani przepisywania historii. Nigdy nie wklejaj identyfikatorów profili do raportów.
5. Zachowaj zasady „Sterowanie i walka” w README. Kamera niezależna od walki. LPM działa bez celu. Tylko trafienie ręcznym podstawowym atakiem z włączoną opcją może rozpocząć serię. Tab tylko wskazuje. Bez pościgu, automatycznego obracania i przycisków nad przeciwnikiem.
6. Zakończ etap celowanym testem i sprawdzeniem logu. Zaktualizuj właściwy dokument w miejscu zmiany, zastąp bieżący stan w PROGRESS.md i dopisz jeden wpis do CHANGELOG.md. NEXT_STEPS.md zmieniaj przy zmianie priorytetów. Przed przerwaniem zapisz niedokończone pliki, ostatni wynik i pierwszy krok wznowienia. Nie kopiuj pełnych raportów.
7. Dodaj do indeksu jawnie tylko własne pliki, sprawdź `git diff --cached --check` i zakres zmian. Wykonaj lokalny commit etapu, o ile użytkownik nie zlecił inaczej. Podsumuj wykonanie, rzeczywiste testy i ograniczenia.

## Środowisko i ciągłość

Na nowym komputerze lub po zmianie wersji zacznij od `./bootstrap.sh --check` z trybem właściwym dla zadania. Do uruchomienia wystarczy --play, do kodu --dev, do generowania grafiki --full. Korzystaj ze zgodnych programów i lokalnego instalatora. Nie zmieniaj systemowych wersji. Repozytorium jest publiczne. Właściciel udzielił stałej zgody na standardowe operacje Git w MateuszRodak/Szept-Zurawi. Po każdym commicie wykonaj zwykły push do odpowiadającej gałęzi tego repozytorium i sprawdź wynik, chyba że użytkownik poleci inaczej. Przy rozbieżności nie wymuszaj wysłania.

Przy dłuższym zadaniu aktualizuj docs/PROGRESS.md po każdym istotnym etapie, także przed zakończeniem testów. Wskaż bieżące pliki, ostatni potwierdzony wynik i następny krok. Nie czekaj na ostrzeżenie o limicie.

## Stworzenia, style walki i bestiariusz

Przed dodaniem lub zmianą przeciwnika przeczytaj [Bestiariusz i łup](docs/ARCHITECTURE.md#bestiariusz-i-łup) oraz [Odkrywanie bestiariusza](docs/GAME_DESIGN.md#odkrywanie-bestiariusza). Dla każdego ataku, cechy i bonusu wskaż jedno źródło. Rodzaj opisuje gatunek, styl rozszerza go o współdzielone mechaniki walki, a pozostałe atrybuty mogą dodawać własne właściwości. Odmiana w katalogu łączy ich ID. Sprawdź w `check_bestiary.gd` połączenie atrybutów, wybór ruchów serwera, animacje i odkrycia z jaj.

## Gdzie szukać

- README.md zawiera instalację, synchronizację, sterowanie i zapisy.
- docs/GAME_DESIGN.md opisuje wizję, preferencje i powiązania mechanik.
- docs/ARCHITECTURE.md opisuje moduły, heksagony i testy.
- docs/ART_DIRECTION.md i docs/ASSET_PIPELINE.md dotyczą stylu i Blendera. Zmieniaj generator z poszanowaniem ręcznych poprawek.
- docs/DECISIONS.md i docs/KNOWN_ISSUES.md zawierają uzasadnienia i ograniczenia. Historia jest w Git i docs/CHANGELOG.md.

## Prompt startowy

> Kontynuuj Szept Żurawi. Przeczytaj AGENTS.md, sprawdź stan Git i bieżące przekazanie prac. Wykorzystaj dotychczasowe zmiany. Zadanie — [wpisz cel]. Wykonaj celowaną weryfikację, zaktualizuj pamięć projektu i wykonaj commit i push zgodnie z AGENTS.md.
