---
name: commit-msg
description: Proponuje komunikat commita w konwencji Conventional Commits na podstawie zmian w indeksie (git diff --staged). Nie commituje.
disable-model-invocation: true
allowed-tools: Bash(git diff *)
---

## Zmienione pliki (staged)

!`git diff --staged --stat`

## Zmiany (staged, bez treści uv.lock)

!`git diff --staged -- . ':!uv.lock'`

## Instrukcje

1. Jeśli lista plików powyżej jest pusta, napisz, że nie ma zmian w indeksie (trzeba najpierw zrobić `git add`), i zakończ. Nie proponuj komunikatu na podstawie zmian spoza indeksu.
2. Opieraj się tylko na powyższym diffie. Jeśli wynik został obcięty, obejrzyj pozostałe pliki przez `git diff --staged -- <plik>`.
3. Zaproponuj jeden komunikat w konwencji Conventional Commits:
   - nagłówek `typ(zakres): opis`, zakres opcjonalny (np. `frontend`);
   - typ: `feat`, `fix`, `docs`, `test`, `chore` albo `refactor`;
   - opis po angielsku (jak w historii repo), w trybie rozkazującym, małą literą, bez kropki, nagłówek do 72 znaków;
   - treść po pustej linii tylko wtedy, gdy trzeba wyjaśnić, dlaczego zmiana powstała;
   - zmianę łamiącą zgodność oznacz `!` po typie lub zakresie i stopką `BREAKING CHANGE:`.
4. Nie dodawaj `Co-Authored-By` ani żadnych stopek o Claude.
5. Jeśli w indeksie są niezwiązane zmiany, napisz to i zaproponuj podział na osobne commity z komunikatem dla każdego.
6. Ostrzeż, jeśli w indeksie są pliki `.env`, `*.db` albo coś, co wygląda na sekret. Nie przytaczaj ich zawartości.
7. Pokaż komunikat w bloku kodu. Nie uruchamiaj `git commit`, `git add` ani `git push`. Decyzję podejmuje użytkownik.
