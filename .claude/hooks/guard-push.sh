#!/usr/bin/env bash
# PreToolUse (Bash): blokuje wymuszony push (--force, -f, +refspec).
# Exit 2 = blokada wywołania, a stderr wraca do Claude'a jako powód.
# --force-with-lease przechodzi, bo nie nadpisze cudzych commitów, o których lokalne repo nie wie.
# To ochrona przed pomyłką, nie pełne zabezpieczenie (aliasy gita i skrypty ją omijają).

input=$(cat)

block() {
  echo "Zablokowano: wymuszony push (git push --force, -f albo +gałąź) może nadpisać historię na serwerze. Zrób zwykły 'git push'. Jeśli nadpisanie jest naprawdę potrzebne, poproś użytkownika, żeby wykonał je sam." >&2
  exit 2
}

# Bez jq (albo przy błędzie parsowania) hook nie może przepuścić po cichu: sprawdza cały tekst.
if ! cmd=$(jq -er '.tool_input.command' <<<"$input" 2>/dev/null); then
  grep -Eq 'git.*push.*[[:space:]](--force([^-]|$)|-[[:alnum:]]*f|\+)' <<<"$input" && block
  exit 0
fi

# Sklej linie złamane "\", usuń cudzysłowy i rozbij na pojedyncze polecenia.
cmd=${cmd//$'\\\n'/ }
cmd=${cmd//[\"\']/}
segments=$(tr ';&|()`' '\n' <<<"$cmd")

# git push na początku polecenia, także po VAR=x, sudo, env, timeout N i opcjach gita (-C, -c).
prefix='^[[:space:]]*(([A-Za-z_][A-Za-z0-9_]*=[^[:space:]]*|sudo|env|command|nohup|time|then|do|timeout[[:space:]]+[0-9]+[smh]?)[[:space:]]+)*'
git_push='([^[:space:]]*/)?git([[:space:]]+(-[Cc][[:space:]]+[^[:space:]]+|--?[^[:space:]]+))*[[:space:]]+push'
forced='([[:space:]]+[^[:space:]]+)*[[:space:]]+(--force|-[[:alnum:]]*f[[:alnum:]]*|\+[^[:space:]]+)([[:space:]]|$)'

grep -Eq "${prefix}${git_push}${forced}" <<<"$segments" && block

exit 0
