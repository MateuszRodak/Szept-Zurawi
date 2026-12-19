# Decyzje techniczne

- Lokalny klient i autorytatywny serwer ułatwiają próby multiplayer. Dane JSON oraz display.cfg pozostają prywatne. Nie wystawiaj serwera do sieci.
- Linux x86-64, Godot Compatibility, 1280×720 i limit 60 FPS to punkt odniesienia. Wersje narzędzi i sumy kontrolne znajdują się w tools/environment.py. Systemowe fonty mają wpływ na UI.
- Zwykły Git obejmuje źródła, gotowe eksporty, pliki .uid i .import. Największy historyczny plik przy przygotowaniu do synchronizacji miał 1,74 MiB. Git LFS rozważ dla nowych ciężkich tekstur, filmów lub szybko rosnących binariów. Nie migruj historii bez zgody.
- Ścieżki zasobów i skryptów pozostają stabilne. .local/, game/.godot/, logs/ i builds/ nie są wymagane w klonie. Lokalne eksperymenty w .local/ oraz prywatny GAME_AUDIT.md nie są częścią procedury odtwarzania.

## Środowisko i publikacja

- Projekt jest publiczny na GitHubie pod MateuszRodak/Szept-Zurawi. Właściciel zaakceptował metadane starszych commitów. Nowe zasoby nadal kontroluj przed zatwierdzeniem.
- Używamy dokładnych wersji narzędzi ze względu na zgodność importu, API Blendera i animacji. Inne wydania 4.5.x wymagają odrębnej weryfikacji przed dopuszczeniem. Gotowe GLB pozwalają pracować nad kodem bez Blendera.
- setup.sh przygotowuje narzędzia. bootstrap.sh dodaje weryfikację i import. Dowiązania .local/godot i .local/blender zachowują zgodność skryptów. Instalator rozpoznaje własne cele przez pliki .managed-* i pierwotne względne ścieżki wersjonowanych programów. Nie zastępuje obcych plików.
- Test wyboru wersji i ochrony plików uruchom przez `tests/environment.sh`. Wykorzystuje zastępcze programy w katalogu tymczasowym. Pełny import sprawdzaj osobno na kopii roboczej.
