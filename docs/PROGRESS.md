# Stan przekazania • 19.12.2026

Gra ma pięć połączonych regionów, lokalny multiplayer, rozwój postaci i profesji, warsztat, magazyn, bestiariusz, Żurawity i jaja echa. Ostatnia zmiana świata (e5f8880) przeniosła pomnik i księgę do zachodniego lasu ruin. Historię wcześniejszych etapów zawierają CHANGELOG.md i Git.

Repozytorium MateuszRodak/Szept-Zurawi jest publiczne. Etap instalatora obejmuje setup.sh, tools/environment.py, bootstrap.sh i tests/environment.sh. Na nowym komputerze zacznij od diagnostyki z README. Po commicie wykonaj push zgodnie z AGENTS.md.

Potwierdzono wybór wersji, ochronę obcych plików, diagnostykę oraz pełny import offline w izolowanej kopii. Po usunięciu kopii archiwów ponowny setup wykorzystał rozpakowane narzędzia. Do sprawdzenia na innym sprzęcie pozostaje start graficzny i zgodność bibliotek. Szczegóły dalszej pracy w NEXT_STEPS.md.

Ekwipunek • zmiany w pack, realm, catalog, forge i interface. PASS check_relics, check_satchel, check_longaxe oraz próba graficzna --satchel. Klient --relics zakończył PASS, skrypt reaction.sh zgłosił ostrzeżenie ENet 1434 B przy MTU 1392 B. Monitorować według KNOWN_ISSUES.md.
