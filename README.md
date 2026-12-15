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

## Dolina Mgieł • 0.4
Uruchom skrót Szept Żurawi na pulpicie. Każdy klient wybiera własną postać. Podejdź do Mirosta na placu i wciśnij E. J pokazuje etap wyprawy, M mapę.

- Obracaj się w stronę celu. Tab wybiera przeciwnika. LPM łączy cięcia, PPM osłania od przodu wyłącznie z założoną tarczą, Q wykonuje unik. Od poziomu 2 użyj 1 do ciężkiego ataku. Pod 2 jest mikstura.
- F otwiera okno pobliskich łupów. Kliknij konkretną pozycję lub zbierz wszystko przez R. Sakiewki znikają po dwóch minutach.
- I otwiera torbę. Dwuklik zakłada wyposażenie lub zużywa przedmiot. C pokazuje statystyki. U kupca zaznacz towar i potwierdź sprzedaż klawiszem Enter.
- Enter otwiera czat. Alt pokazuje kursor. Otwarcie panelu nie zatrzymuje walki.

## 0.5 • The Living Valley
Kreator pozwala zmieniać proporcje, twarz, włosy, oczy, skórę i kaftan. Przeciągnij postać i użyj kółka do zbliżenia. Podgląd w wyborze korzysta z ostatnich lokalnych danych po zalogowaniu. Kółko steruje też kamerą w świecie.

Od poziomu 2 na środku placu naciśnij C i wybierz drogę. Strażnik oszczędza wytrzymałość przy bloku i opóźnia kolejny cios przeciwnika przy bloku z puklerzem. Tropiciel wykonuje dalszy unik za 16 WYT. Zmiana na placu jest bezpłatna. Po zabezpieczeniu traktu porozmawiaj z Rutą i wybierz Warsztat. Na mapie M użyj LPM, by zaznaczyć punkt, lub PPM, by go usunąć.

./generate_living.sh odtwarza model Reed, animacje oraz roślinność i kapliczkę. Do sprawdzenia nowych mechanik służą skrypty check_living.gd i check_rig.gd uruchamiane przez .local/godot --headless --path game --script res://scripts/nazwa.gd.

## Pierwsza służba • 0.5.1
W kreatorze możesz losować imię, cały wygląd lub pojedyncze cechy. Na placu podejdź do Mirosta, a potem dostarcz list Żelisowi przy północnej bramie. Załóż kaftan w torbie. Opcjonalna próba obok Żelisa uczy reakcji na złoty sygnał. Esc → Pomoc i samouczek pozwala wyłączyć i wznowić podpowiedzi bez cofania fabuły. Alt wyświetla dodatkowe informacje.
