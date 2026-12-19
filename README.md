# Szept Żurawi

Polska gra RPG 3D o kurierach Doliny Mgieł. Klient i lokalny serwer ENet korzystają z jednego projektu Godot. Dla Codexa punktem wejścia jest [AGENTS.md](AGENTS.md).

## Pierwsze uruchomienie

Środowisko odniesienia to Kubuntu 24.04 na x86-64, sesja graficzna z OpenGL i działającym sterownikiem GPU. Instalator obsługuje Linux x86-64. Na czystym Ubuntu Desktop przygotuj narzędzia i fonty. Ustaw dostęp SSH do prywatnego repozytorium i zastąp ADRES_SSH jego adresem.

```bash
sudo apt install git ca-certificates curl unzip xz-utils tar python3 zstd iproute2 fonts-dejavu-core fonts-urw-base35
git clone ADRES_SSH MMORPG
cd MMORPG
./bootstrap.sh
./play.sh
```

Bootstrap pobiera do ignorowanego .local/ Godot 4.8 stable i Blender 4.5.18 LTS, sprawdza SHA-256 archiwów, weryfikuje zasoby i importuje grę. Do instalacji offline po pobraniu kodu skopiuj oba archiwa z .local/ pod oryginalnymi nazwami przed uruchomieniem bootstrapu. Nie trzeba generować modeli. Przy brakach bibliotek sprawdź `ldd .local/blender` i `ldd .local/godot`. Nie uruchamiaj gry jako root.

- `./play.sh` uruchamia serwer i klienta. Korzysta też z już działającego lokalnego serwera. Zamknięcie pierwszego klienta zatrzyma serwer uruchomiony przez ten skrypt. Na nowym pulpicie można wskazać play.sh jako program skrótu.
- `./run_editor.sh` otwiera edytor. Do kilku klientów uruchom osobno `./run_server.sh`, potem `./run_client.sh` w kolejnych terminalach. UDP 31875 tylko lokalnie. Port prób to 31876.
- `./import.sh` odświeża import. `./build.sh` tworzy builds/Szept.pck. Logi i eksporty pozostają lokalne.

## Synchronizacja

Przed pierwszym wysłaniem przeczytaj [uwagi o prywatności](docs/DECISIONS.md). Dla pełnej historii po akceptacji jej metadanych utwórz puste prywatne repozytorium bez README i licencji. Sprawdź widoczność oraz adres, potem wykonaj raz `git remote add origin ADRES_SSH` i `git push -u origin main`. Klucze SSH konfiguruj osobno na każdym komputerze.

Przed pracą sprawdź `git status -sb` i wykonaj `git pull --ff-only` na czystej gałęzi. Po zmianach zasobów uruchom import, po zmianach wersji narzędzi bootstrap. Kończ pracę lokalnym commitem, następnie samodzielnie wykonaj `git push` przed przejściem na drugi komputer. Przy rozbieżności zachowaj obie gałęzie i uzgodnij scalenie. Nie edytuj jednocześnie tych samych modeli na dwóch komputerach. Bez wymuszania push i bez synchronizacji aktywnego katalogu .git przez dysk chmurowy.

## Postacie poza Git

Na Linuksie dane Godot znajdują się w `${XDG_DATA_HOME:-$HOME/.local/share}/godot/app_userdata/Szept Żurawi/`. Zamknij wszystkie klienty i serwer na obu komputerach. Zrób oddzielne kopie obu katalogów. Przenieś szyfrowanym nośnikiem **razem** display.cfg (ustawienia i identyfikatory profili), hero-*.json wraz z kopiami migracji oraz valley-resources-v1.json. Pomiń cache, logi i pliki tymczasowe. Przywracaj do pustego katalogu danych przy tej samej wersji gry. Sprawdź listę postaci i zawartość magazynu przed dalszą grą. Utrzymuj jeden aktualny zestaw, bez automatycznego scalania zapisów.

## Nowa sesja

Otwórz Codexa w katalogu z AGENTS.md. Przykładowy prompt do uzupełnienia własnym zadaniem znajduje się w tym pliku.

## Sterowanie i walka
Ruszaj myszą, by obrócić kamerę. Rolka zmienia odległość. W grze kursor jest przechwycony. Przytrzymaj Alt, aby korzystać z ikon. Otwarcie panelu zwalnia kursor, powrót do gry przywraca kamerę.

LPM wykonuje zamach wyposażoną bronią, również w powietrze. Tab tylko zmienia wskazanie przeciwnika. W F9 możesz włączyć opcję „Automatyczny atak”. Domyślnie jest wyłączona. Trafienie ręcznym podstawowym atakiem rozpoczyna serię na trafionym przeciwniku. Samodzielnie wybierasz kierunek i utrzymujesz dystans. Obrócenie się plecami, przeszkoda lub zbyt duża odległość wstrzymują kolejne ciosy. X, Esc lub otwarcie panelu kończy serię. Po śmierci celu kolejna walka wymaga nowego trafienia LPM.

Domyślne skróty to I (torba), C (postać), J (dziennik), K (umiejętności), M (mapa), B (bestiariusz), P (profesje) i F9 (ustawienia). W pobliżu Ruty użyj L do otwarcia odblokowanego warsztatu. Własne przypisania sprawdzisz w ustawieniach.
