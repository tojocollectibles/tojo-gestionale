#!/usr/bin/env bash
# Esegue i test del database in un Postgres temporaneo.
# Applica il "finto Supabase", tutte le migrazioni in ordine e poi ogni test.
# Uso: supabase/tests/esegui_test.sh   (serve Postgres 16 installato)
set -euo pipefail

CARTELLA_TEST="$(cd "$(dirname "$0")" && pwd)"
CARTELLA_MIGRAZIONI="$CARTELLA_TEST/../migrations"
PG_BIN="${PG_BIN:-/usr/lib/postgresql/16/bin}"

LAVORO="$(mktemp -d)"
# initdb non può girare come root: in quel caso usa l'utente postgres
if [ "$(id -u)" = "0" ]; then
  chown postgres "$LAVORO"
  COME=(runuser -u postgres --)
else
  COME=()
fi

ferma() {
  "${COME[@]}" "$PG_BIN/pg_ctl" -D "$LAVORO/dati" -m immediate stop >/dev/null 2>&1 || true
  rm -rf "$LAVORO"
}
trap ferma EXIT

"${COME[@]}" "$PG_BIN/initdb" -D "$LAVORO/dati" -U postgres --auth=trust >/dev/null
"${COME[@]}" "$PG_BIN/pg_ctl" -D "$LAVORO/dati" -l "$LAVORO/log" \
  -o "-k $LAVORO -c listen_addresses=''" -w start >/dev/null

esegui() {
  "${COME[@]}" "$PG_BIN/psql" -h "$LAVORO" -U postgres -d postgres \
    -v ON_ERROR_STOP=1 -q -X "$@"
}

echo "== Finto Supabase"
esegui -f "$CARTELLA_TEST/supporto/finto_supabase.sql"

for f in "$CARTELLA_MIGRAZIONI"/*.sql; do
  echo "== Migrazione $(basename "$f")"
  esegui -f "$f"
done

for f in "$CARTELLA_TEST"/*.sql; do
  echo "== Test $(basename "$f")"
  esegui -f "$f" 2>&1 >/dev/null | sed "s/^psql:[^ ]* NOTICE:  /  /"
done

echo "== Tutti i test sono passati"
