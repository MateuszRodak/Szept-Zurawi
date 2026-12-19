# Ograniczenia i sygnały do obserwacji

- W próbach multiplayer odnotowano pakiet ENet 1470 B przy MTU 1392 B. Przy rozbudowie migawek sprawdź rozmiar i fragmentację.
- Przy długiej nieobecności w dolinie obserwowano skok czasu klatki przy powrocie. Przed optymalizacją odtwórz tę trasę i sprawdź check_thaw.gd. Wyniki zależą od pamięci i sprzętu.
- Automatyczna instalacja dotyczy Linux x86-64. Nie potwierdzono innych platform ani migracji prywatnych profili między komputerami.
- Metadane dawnej historii wymagają decyzji przed wysłaniem. Szczegóły w DECISIONS.md.
