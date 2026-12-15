# Szept Żurawi
Kubuntu x86_64. Po sklonowaniu uruchom ./setup.sh i ./import.sh. Wymagane Bash, curl, unzip, tar, xz, Python 3 i Git. Narzędzia trafiają do .local. Diagnostyka przez tools/check.sh. Zasoby są już w repozytorium.

## Uruchomienie lokalne
W katalogu ~/MMORPG uruchom ./run_server.sh i poczekaj na READY. W osobnym terminalu z tego samego katalogu wykonaj ./run_client.sh. Powtórz dla drugiego gracza. Wybierz Graj. Esc otwiera menu bez zatrzymania świata, Alt uwalnia kursor. WASD porusza względem kamery, Shift przyspiesza, spacja skacze, F10 zamyka klienta. Serwer zatrzymasz przez Ctrl+C. Opcja ./run_client.sh --en tłumaczy nazwę osady, nowe panele pozostają polskie.

## Narzędzia
- ./run_editor.sh otwiera edytor.
- ./generate_assets.sh regeneruje modele i wykonuje import.
- ./run_tests.sh sprawdza import, fizykę i dwa okna gry. Potrzebuje sesji graficznej.
- ./run_multiplayer_test.sh uruchamia tylko test ENet. Wyniki w logs/server, logs/a i logs/b, obrazy w logs/<id>.png.
- ./build.sh eksportuje pakiet danych do builds/Szept.pck. Uruchom przez .local/godot --main-pack builds/Szept.pck przy działającym serwerze.

## Dolina Mgieł • 0.3.0
Skrót Szept Żurawi na pulpicie uruchamia lokalny serwer i menu. Wybierz Graj lub utwórz nowy profil. Drugi klient powinien wybrać inną postać. Na początku podejdź do Mirosta na placu i naciśnij E. Odbierzesz kaftan. Naciśnij I i kliknij go dwukrotnie, aby go założyć. Północny trakt za łukiem prowadzi do wilków. Na południu znajdziesz gobliny.

- LPM lub 1 uruchamia cięcie. Powtarzaj w ciągu 1,35 s, aby połączyć trzy ciosy. 2 to ciężki cios, PPM blok, Q lub 3 unik, 4 odnowa zdrowia. 5–0 zużywają manę.
- Tab zmienia cel w pobliżu. Bez wybranego celu serwer szuka najbliższego w zasięgu. F zbiera łup.
- E otwiera dialog i od razu zalicza odwiedziny, a u Malwy przywraca zdrowie. Sprzedaż u Iwa obejmuje pierwszy zajęty slot torby.
- I otwiera 30 slotów. Przeciągaj lub klikaj dwukrotnie. C pokazuje statystyki. J otwiera zadania, M mapę. Enter otwiera i wysyła czat.
- Przytrzymaj Alt, aby wyświetlić kursor i sprawdzić koszt umiejętności. Esc wraca do gry lub otwiera menu. W trakcie przeglądania paneli wrogowie nadal atakują.
- ./tools/gallery.sh --sizes testuje menu i generuje zrzuty 1080p, 1440p i 2160p poza ekranem. ./tools/journey.sh testuje zadanie, walkę i łup. Uruchamiaj testy sieciowe kolejno, używają tego samego portu.
