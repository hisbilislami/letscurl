#!/usr/bin/env bash

BASE_URL="http://localhost:4000"

while true; do
  clear

  echo "======================================================="
  echo "WELCOME TO LET'S CURL"
  echo "======================================================="
  echo

  read -rp "Method (GET/POST/PUT/PATCH/DELETE): " METHOD
  METHOD=$(echo "$METHOD" | tr '[:lower:]' '[:upper:]')

  read -rp "Endpoint: " ENDPOINT

  read -rp "Body (optional): " BODYo

  echo
  echo "sending request..."
  echo

  if [[ -n "$BODY" ]]; then
    curl \
      -X "$METHOD" \
      "${BASE_URL}${ENDPOINT}" \
      -H "Content-Type: application/json" \
      -d "$BODY"
  else
    curl \
      -X "$METHOD" \
      "${BASE_URL}${ENDPOINT}"
  fi

  echo
  echo
  read -rp "Another request? (Y/n): " AGAIN

  [[ "$AGAIN" =~ ^[Nn]$ ]] && break
done
