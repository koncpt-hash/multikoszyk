# Multikoszyk – prototyp

Klikalny prototyp. LP odtworzony z Figmy (Multikoszyk, węzeł 6576:13806) razem z obrazami w `assets/lp/`; koszyk wywodzi się z artifactu https://claude.ai/artifact/Qmx5Rh9rmg4HHeANpVrrJi, ale to repo jest teraz wersją główną. Ceny i opisy usług są przykładowe.

Przepływ:
- LP ze światłowodem – przełączniki TV z Amazon Prime / Netflix, czas umowy, kafle prędkości.
- „Sprawdź dostępność” – plansza ładowania na 3 sekundy.
- Koszyk – usługi dodawane w panelu bocznym, podsumowanie opłat przeliczane na żywo, licznik abonamentów komórkowych, demo z animowanym kursorem.

Strona statyczna: źródła `index.src.html` / `wireframe.src.html` + obrazy w `assets/`, budowane do `index.html` / `wireframe.html` (patrz niżej). Dostęp chroniony hasłem przez `middleware.js`.

## Pliki i OneDrive

- `index.html` i `wireframe.html` to gotowe pliki z obrazkami w środku. Działają na Vercel oraz po pobraniu (np. z OneDrive) i otwarciu dwuklikiem, bez folderu `assets` i bez serwera. Oba zawierają cały prototyp i wireframe: `index.html` startuje od prototypu, `wireframe.html` od wireframe.
- Zmiany robi się w `index.src.html` i `wireframe.src.html` (one korzystają z `assets/`), a potem polecenie `ruby build.rb` odświeża `index.html` i `wireframe.html`. Nie edytuj `index.html` ani `wireframe.html` ręcznie.
