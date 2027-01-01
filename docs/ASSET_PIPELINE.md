# Produkcja
./generate_assets.sh uruchamia blender/scripts/forge.py w tle, zapisuje źródła w blender/models, GLB w game/assets i podglądy Cycles w blender/previews. Następnie Godot importuje GLB. Przed regeneracją zapisz własne zmiany w Git, pliki generowane są zastępowane. Oś Z Blendera przechodzi w Y Godot. Początek w podstawie. Zachowaj nazwy ArmL, ArmR, LegL, LegR. Materiały jednobarwne bez map UV. Podglądy mają osobne światło poza eksportem.

## Leśne place w ruinach
`.local/blender -b --factory-startup --python-exit-code 1 -P blender/scripts/forest_court.py` odtwarza tylko ArchiveArch, CourtLamp i PilgrimSeat w formatach BLEND i GLB. Korzysta z funkcji w galleries.py. Przed regeneracją sprawdź ręczne poprawki, po eksporcie wykonaj `./import.sh`. Za rozmieszczenie i kolizje odpowiada `terrain.gd::forest_court`, a oba środki placów wyznaczają `Hex.MEMORIAL` i `Hex.LETTER`.

## Puste jajo Miry
Samo Puste jajo Miry wygenerujesz przez `.local/blender -b --factory-startup --python-exit-code 1 -P blender/scripts/echoes.py -- --empty`. Model i ikona `EmptyEgg` mają jasną skorupkę bez znaku rodzaju ani stylu.

## Goblin Tragarz

Uruchom `.local/blender -b --factory-startup --python-exit-code 1 -P blender/scripts/bestiary.py -- --porter=0` dla wersji ze skrzynią i portretu. Powtórz z `--porter=1` dla worków i `--porter=2` dla tkanin. Eksport obejmuje wybraną wersję, wspólne klipy i pochyloną postawę. Po `./import.sh` sprawdź `tools/reaction.sh --bog` na tymczasowych danych. Rekwizyty i roślinność mokradeł powstają bezpośrednio w Godocie.

## Wilk śnieżny

`.local/blender -b --factory-startup --python-exit-code 1 -P blender/scripts/bestiary.py -- --snow-wolf` generuje wyłącznie `RimeWolf` ze wspólnej geometrii wilka. Odmiana ma własne umaszczenie, portret i klip `DeepBite` z cofnięciem szyi i zwarciem szczęk. Po `./import.sh` sprawdź animację i portret przez `tools/reaction.sh --pack` z tymczasowym katalogiem danych.

## Mały jednorożec
`.local/blender -b --factory-startup --python-exit-code 1 -P blender/scripts/unicorn.py` odtwarza źródło BLEND, model GLB, podgląd i portret Unicorn. Siatka ma segmenty ważone do stawów, a kontakt kopyt jest kluczowany przy 75% animacji ataku. Ruchy oparte na kopytach mają osobne klipy kopnięcia, tratowania, tupnięcia oraz obu stron wierzgania. Po eksporcie uruchom `./import.sh`.

## Dolina Mgieł
./chapter_assets.sh generuje 10 dodatkowych kompletów w Blenderze, korzystając z funkcji forge.py i rig.py. Po nim wykonaj ./import.sh. Dla samych potworów użyj .local/blender -b --factory-startup --python-exit-code 1 -P blender/scripts/chapter.py -- --foes. Zachowaj nazwy animacji Idle, Strike, Walk i węzeł AnimationPlayer. Wszystkie potwory mają sztywną wagę 1 na segment. Model miecza Dawn zawiera klatki ruchu, runtime steruje ruchem ręki kuriera niezależnie. python3 tools/sound.py regeneruje WAV 22,05 kHz. Logo w game/assets/crest.svg, portrety i ikony rysuje interface.gd.

W 0.5.4 living.py dołącza wardrobe.py przed eksportem Reed.glb. Wear00 jest płaszczem podstawowym. Pozostałe warstwy WearNN odpowiadają identyfikatorom sprzętu, dzielą szkielet i skalę kuriera. Modele katalogowe pozostają oddzielne. items.py ładuje supplies.py. Argument Blendera `-- --supplies` ogranicza eksport do nowych zapasów i materiałów.

Zasoby 0.6.0 generuje blender/scripts/items.py z argumentem Blendera `-- --riches`. Definicje są w riches.py. Identyfikatory 40–71 obejmują materiały, produkty, narzędzia i kirys. Wyższe numery dotyczą modeli otoczenia. living.py generuje animacje pracy i warstwę Wear71 z wardrobe.py. tools/work_sounds.py tworzy odgłosy uderzeń i wody. Po regeneracji uruchom ./import.sh.

## Przenośność eksportu

Uruchamiaj generatory z katalogu głównego po ./bootstrap.sh --full. Zmieniaj wyłącznie potrzebny zestaw, sprawdzając wcześniej ręczne poprawki w .blend. Materiały i animacje pakuj wewnątrz GLB. Nie zapisuj ścieżek domowych w polu File renderu PNG. Nowe skrypty powinny ustawiać render.use_stamp_filename = False.

Po eksporcie uruchom ./import.sh i dodaj nowe źródła, eksporty oraz metadane importu do indeksu. Wykonaj `python3 tools/verify_assets.py`. Opcja --clean modyfikuje pliki, więc stosuj ją po kopii roboczej. Usuwa pole File z lokalną ścieżką PNG i zamienia dokładny katalog domowy zakończony bajtem zerowym w skompresowanym BLEND na // z zachowaniem długości pola. Pozostałe odwołania popraw ręcznie w Blenderze. Sprawdź otwarcie modeli, ponownie dodaj zmienione pliki i obejrzyj wynik w grze.
