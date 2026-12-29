#!/bin/sh
# Prints the key of the top free card of a project in a list. Exits 1 when there is none.
# It asks Tarmac directly, so checking costs nothing.
#
#   TARMAC_URL=https://tarmac.example.com TARMAC_TOKEN=... waiting.sh "To do" "Example app"
set -eu

body=$(printf '{"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"next_card","arguments":{"list":"%s","project":"%s"}}}' "$1" "$2")

answer=$(curl -fsS -X POST "${TARMAC_URL%/}/mcp" \
    -H "Authorization: Bearer $TARMAC_TOKEN" \
    -H 'Content-Type: application/json' \
    -H 'Accept: application/json, text/event-stream' \
    -d "$body")

key=$(printf '%s' "$answer" | sed -n 's/.*"structuredContent":{"card":{"key":"\([A-Z][A-Z0-9]*-[0-9][0-9]*\)".*/\1/p')

[ -n "$key" ] && printf '%s\n' "$key"
