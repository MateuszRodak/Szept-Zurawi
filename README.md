# Szept Żurawi

Polska gra RPG 3D o kurierach Doliny Mgieł. Klient i lokalny serwer ENet korzystają z jednego projektu Godot. Dla Codexa punktem wejścia jest [AGENTS.md](AGENTS.md).

## Pierwsze uruchomienie

Wymagany Linux x86-64, Bash i Python 3.9+. Do gry potrzebna jest sesja graficzna z OpenGL. Środowisko odniesienia to Kubuntu 24.04. Na Linux Mint 22.2 sprawdzono tryb `--full`, edytor i grę z lokalnym serwerem. Repozytorium jest publiczne, pobranie nie wymaga logowania.

```bash
git clone https://github.com/MateuszRodak/Szept-Zurawi.git
cd Szept-Zurawi
./bootstrap.sh --check --play
./bootstrap.sh --play
./play.sh
```

## Wybór środowiska

| Polecenie | Zakres |
|---|---|
| `./bootstrap.sh --play` | Godot i import gotowych zasobów gry |
| `./bootstrap.sh --dev` | Jak wyżej oraz kontrola plików Git, importów i zasobów przez Python i zstd |
| `./bootstrap.sh --full` lub `./bootstrap.sh` | Pełny development z Blenderem do pracy nad grafiką |
| `./bootstrap.sh --check` | Tylko diagnoza i plan, domyślnie pełnego środowiska |
| `./bootstrap.sh --offline --dev` | Przygotowanie bez pobierania, działa też z pozostałymi trybami |
| `./bootstrap.sh --clean-cache` | Usunięcie tylko archiwów o zgodnym SHA-256 z działającą lokalną kopią narzędzia |

`--check` można łączyć z trybem i `--offline`. Kod powodzenia diagnostyki oznacza wykonalny plan, który może wymagać pobierania. Kontrola OpenGL i dopasowania fontów jest informacyjna. Skrypt nie uruchamia menedżera pakietów. Na Ubuntu doinstaluj wyłącznie brakujące pakiety wskazane w raporcie. Do klonowania potrzebny jest git. Polecenie ss dostarcza iproute2. Przy pobieraniu potrzebne są curl i certyfikaty CA, przy rozpakowaniu unzip lub tar i xz-utils. Zalecane fonty to fonts-dejavu-core oraz fonts-urw-base35. Opcjonalna diagnostyka wymaga fontconfig i mesa-utils.

Wybór wersji przebiega od jawnej ścieżki przez dotychczasowe dowiązanie i lokalną kopię po programy godot, godot4 i blender z PATH. Wymagane są Godot 4.8 stable oraz w pełnym trybie Blender 4.5.18. Niezgodne programy systemowe pozostają bez zmian. Do wskazania własnych binariów użyj pełnych ścieżek, np. `SZEPT_GODOT="$HOME/bin/godot" ./bootstrap.sh --dev`. Analogicznie działa SZEPT_BLENDER. Błędne jawne wskazanie przerywa operację. Po aktualizacji systemowej ponownie uruchom diagnostykę i bootstrap w wybranym trybie.

Jeśli brakuje zgodnego programu, instalator sprawdza archiwum w .local/, a w razie jego braku pobiera je i sprawdza SHA-256. Do pracy offline skopiuj w razie potrzeby Godot_v4.8-stable_linux.x86_64.zip i blender-4.5.18-linux-x64.tar.xz do .local/. Programy oraz dowiązania pozostają poza Git. Nie kopiuj dowiązań systemowych z innego komputera. Przy problemach z uruchomieniem sprawdź biblioteki zaufanego programu przez ldd. Nie uruchamiaj gry jako root.

Jeśli weryfikacja zatrzyma się na `Check assets`, sprawdź wymienione pliki według [zasad przenośności eksportu](docs/ASSET_PIPELINE.md#przenośność-eksportu). Po poprawkach możesz dokończyć instalację przez `./bootstrap.sh --offline --full`, jeśli oba narzędzia są już lokalnie.

## Uruchamianie i eksport

- `./play.sh` uruchamia serwer i klienta. Korzysta też z już działającego lokalnego serwera. Zamknięcie pierwszego klienta zatrzyma serwer uruchomiony przez ten skrypt. Na nowym pulpicie można wskazać play.sh jako program skrótu.
- `./run_editor.sh` otwiera edytor. Do kilku klientów uruchom osobno `./run_server.sh`, potem `./run_client.sh` w kolejnych terminalach. UDP 31875 tylko lokalnie. Port prób to 31876.
- `./import.sh` odświeża import. `./build.sh` tworzy builds/Szept.pck. Logi i eksporty pozostają lokalne.

## Synchronizacja

Klonowanie ustawia origin automatycznie. Do wysyłania zmian potrzebujesz uprawnień i uwierzytelnienia na GitHubie. W repozytorium publicznym szczególnie sprawdzaj zakres commitu i metadane zasobów. Nigdy nie umieszczaj tokenu w adresie repozytorium.

Przed pracą sprawdź `git status -sb` i wykonaj `git pull --ff-only` na czystej gałęzi. Po zmianach zasobów uruchom import, po zmianach wersji narzędzi bootstrap. Po każdym commicie wykonaj `git push` i sprawdź wynik przed przejściem na drugi komputer. Przy rozbieżności zachowaj obie gałęzie i uzgodnij scalenie. Nie edytuj jednocześnie tych samych modeli na dwóch komputerach. Bez wymuszania push i bez synchronizacji aktywnego katalogu .git przez dysk chmurowy.

## Postacie poza Git

Na Linuksie dane Godot znajdują się w `${XDG_DATA_HOME:-$HOME/.local/share}/godot/app_userdata/Szept Żurawi/`. Zamknij wszystkie klienty i serwer na obu komputerach. Zrób oddzielne kopie obu katalogów. Przenieś szyfrowanym nośnikiem **razem** display.cfg (ustawienia i identyfikatory profili), hero-*.json wraz z kopiami migracji oraz valley-resources-v1.json. Pomiń cache, logi i pliki tymczasowe. Przywracaj do pustego katalogu danych przy tej samej wersji gry. Sprawdź listę postaci i zawartość magazynu przed dalszą grą. Utrzymuj jeden aktualny zestaw, bez automatycznego scalania zapisów.

### Powrót do gry

Serwer co 5 sekund i przy rozłączeniu zapisuje region, położenie na ziemi i kierunek postaci. Po wylogowaniu lub zamknięciu gry możesz kontynuować wyprawę w tym samym miejscu. Po awarii wrócisz do ostatniego udanego zapisu. Jeśli miejsce jest zablokowane, gra poszuka dostępnego podłoża w promieniu 6 m. Gdy go zabraknie albo zapis nie zawiera prawidłowej pozycji, zaczniesz w wiosce. Zasady odrodzenia i działania Dzwonu Powrotu pozostają bez zmian.

### Usuwanie postaci

W menu **Wybór postaci** kliknij imię, a następnie **Usuń postać**. Sprawdź imię i poziom w oknie potwierdzenia. Wpisz dokładnie imię z zachowaniem wielkości liter i wybierz **Usuń na zawsze**. Esc lub **Anuluj** zamyka okno bez usuwania. Aktywną postać trzeba najpierw wylogować.

Usunięcie jest nieodwracalne. Obejmuje zapis, jego lokalne kopie migracyjne, wyposażenie, prywatny magazyn, postępy i ustawienia tej postaci. Pozostałe postacie i zasoby świata zostają zachowane. Po usunięciu ostatniej postaci wybierz **Stwórz postać**.

## Nowa sesja

Otwórz Codexa w katalogu z AGENTS.md. Przykładowy prompt do uzupełnienia własnym zadaniem znajduje się w tym pliku.

## Sterowanie i walka
Ruszaj myszą, by obrócić kamerę. Rolka zmienia odległość. W grze kursor jest przechwycony. Przytrzymaj Alt, aby korzystać z ikon. Otwarcie panelu zwalnia kursor, powrót do gry przywraca kamerę.

LPM wykonuje zamach wyposażoną bronią, również w powietrze. Tab tylko zmienia wskazanie przeciwnika. W F9 możesz włączyć opcję „Automatyczny atak”. Domyślnie jest wyłączona. Trafienie ręcznym podstawowym atakiem rozpoczyna serię na trafionym przeciwniku. Samodzielnie wybierasz kierunek i utrzymujesz dystans. Obrócenie się plecami, przeszkoda lub zbyt duża odległość wstrzymują kolejne ciosy. X, Esc lub otwarcie panelu kończy serię. Po śmierci celu kolejna walka wymaga nowego trafienia LPM.

Domyślne skróty to I (torba), C (postać), J (dziennik), K (umiejętności), M (mapa), B (bestiariusz), N (Księga Materiałów), P (profesje) i F9 (ustawienia). W pobliżu Ruty użyj L do otwarcia odblokowanego warsztatu. Własne przypisania zmienisz w ustawieniach.

W drodze z wioski do kopalni skręć w lewo przed sztolnią. Za namiotami i wozem szukaj wąskiej ścieżki wśród drzew. Wilgotne koleiny prowadzą na Grzęzawisko. Wróć tym samym szlakiem. Kraina czeka na swój finał.

Na mapie **M** wskaż odwiedzoną krainę, aby sprawdzić postęp. Złota pieczęć oznacza ukończenie i zwiększa dostępny limit o jeden. **C** pokazuje poziom postaci i limit. Przy pełnym pasku PD na granicy poziomu [ukończ kolejną krainę](docs/GAME_DESIGN.md#ukończenie-krain-i-poziom-postaci). Pieczęć Białego Kuriera wypada z bałwanów, gdy brakuje jej w aktywnym zadaniu „Serce ze śniegu”. Witosz przyjmuje również pieczęć zdobytą wcześniej. Osadź Żurawit, aby uruchomić jego moc.

W Księdze umiejętności rozwiń **Pasywne → Magazynowanie → Magazynowanie materiałów**, aby sprawdzić limit stosu materiału w torbie (bazowo 200). Przy źródle zobaczysz możliwą odmianę i szansę zbioru. Rzymska cyfra i ramka oznaczają tier, a kropelki rozróżniają odmiany. Po odbiorze sprawdź ikonę faktycznego wyniku.

**P – Profesje.** Klawisz P i ikona kilofa otwierają wyłącznie listę profesji i ich postępy. Przy [odpowiednim stanowisku](docs/GAME_DESIGN.md#dostęp-do-stanowisk) użyj **E**, aby wybrać recepturę. Przy palenisku Malwy wybierz w rozmowie **Kuchnia**. Odejście przerywa obróbkę.

Pod paskami postaci widać wzmocnienia, a poniżej osłabienia. Przytrzymaj **Alt** i najedź na ikonę, aby sprawdzić działanie efektu. Kropla krwi oznacza krwawienie.

**B** lub skrzyżowane miecze otwierają Bestiariusz z kartami rodzajów stworzeń i stylów walki. W Katalogu potworów sprawdzisz odkryte odmiany, ich style, liczbę zwycięstw i poznane źródła łupów. Kliknij otwartą książkę, aby wrócić do ostatniej zakładki Księgi Wiedzy.

Trzecia zakładka **Księga umiejętności** opisuje aktywne i pasywne umiejętności kuriera. Załóż fizyczne skrzydła, potem naciśnij **4** lub kliknij ikonę skrzydeł z wciśniętym **Alt**, aby włączyć **Sąd Ostateczny**. Nie wymaga celu ani broni. Licznik przy skrócie pokazuje odnowienie (30 s), a przy portrecie pozostały czas przemiany (3 min). Kolejne użycie odnawia czas bez mnożenia premii.

**I** i **C** mają zakładki **Fizyczne** oraz **Duchowe**. Przełączanie zmienia tylko podgląd. Po użyciu **4** otwórz **Duchowe** i wskaż skrzydła, żeby sprawdzić źródło, premie i pozostały czas. Zdjęcie fizycznych skrzydeł kończy przemianę. Czas odnowienia nadal biegnie.

**Przesyłka zza grobu**. Za ruinami na Placu Zamkowym poszukaj rozbitego wozu między Fontanną Żurawia a zachodnimi arkadami. Podejdź do starej torby i naciśnij **E**. Wątek Barnaby znajdziesz pod **J → Poboczne**. W nagrodę otrzymasz Skrzydła Upadłego Kuriera I. Załóż je z torby. Kolejną parę wykona Ruta.

Aby wypróbować **Ostatni Hamulec**, załóż broń, poza walką otwórz **K**, wybierz go w slocie I i wróć do gry. Stań w miejscu i naciśnij **1** (domyślnie). Przygotowanie trwa sekundę i kosztuje 20 WYT. Po nim przez 20 s zadajesz o 35% więcej obrażeń fizycznych, atakujesz o 25% szybciej i tracisz 25% pancerza. Odnowienie slotu trwa 60 s.

**N** otwiera bezpośrednio Księgę materiałów. Rozwiń grupę po lewej, wybierz ikonę wariantu i kliknij „Śledź materiał”. Ręczne znaczniki pojawią się tylko przy źródłach, z których ta postać już zdobyła ten wariant. Lista „Poszukiwane materiały” pokazuje liczbę sztuk w torbie. Przytrzymaj Alt i kliknij × w wierszu, aby przestać szukać. Możesz też wyłączyć śledzenie w księdze.

Po ostatniej przysłudze u mieszkańca automatycznie rozpoczyna się jedno zlecenie. Wybierz „Zlecenie” w rozmowie, aby sprawdzić cele i nagrodę. Liczą się tylko nowe czynności. Materiały zostają u Ciebie, nawet jeśli odbierzesz zapłatę. Zielony zwój z haczykiem sygnalizuje gotowość. Wróć do tego mieszkańca, żeby odebrać pieniądze i rozpocząć kolejne zlecenie. Nie ma terminu, śledzenia ani globalnej listy. Zlecenia mogą obejmować wszystkie poznane krainy.
