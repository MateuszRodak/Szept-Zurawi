# Decyzje techniczne

- Lokalny klient i autorytatywny serwer ułatwiają próby multiplayer. Dane JSON oraz display.cfg pozostają prywatne. Nie wystawiaj serwera do sieci.
- Linux x86-64, Godot Compatibility, 1280×720 i limit 60 FPS to punkt odniesienia. Wersje narzędzi i sumy kontrolne znajdują się w setup.sh. Systemowe fonty mają wpływ na UI.
- Zwykły Git obejmuje źródła, gotowe eksporty, pliki .uid i .import. Największy historyczny plik przy przygotowaniu do synchronizacji miał 1,74 MiB. Git LFS rozważ dla nowych ciężkich tekstur, filmów lub szybko rosnących binariów. Nie migruj historii bez zgody.
- Ścieżki zasobów i skryptów pozostają stabilne. .local/, game/.godot/, logs/ i builds/ nie są wymagane w klonie. Lokalne eksperymenty w .local/ oraz prywatny GAME_AUDIT.md nie są częścią procedury odtwarzania.

## Przed udostępnieniem

Bieżące zasoby oczyszczono ze ścieżek domowych. Starsze commity zawierają lokalne ścieżki w metadanych PNG i BLEND. Git zachowuje także autorstwo i adresy commitów. Pełny push udostępnia te dane osobom z dostępem do repozytorium. Przejrzyj je lokalnie i ogranicz dostęp.

Jeżeli metadane historyczne muszą pozostać lokalne, użyj po akceptacji osobnego repozytorium z czystym snapshotem. Wyeksportuj git archive HEAD do pustego katalogu, zainicjuj tam Git, ustaw neutralne dane autora i zatwierdź pliki. Zachowaj oryginalną historię lokalnie. Taki wariant rozdziela historie i wymaga dalszej pracy na klonach nowego repozytorium. Nie łącz potem obu historii przez push. Alternatywą jest synchronizacja pełnej historii wyłącznie na własnym szyfrowanym nośniku.
