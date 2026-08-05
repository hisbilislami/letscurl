#!/usr/bin/env bash

BASE_URL="http://localhost:4000"

METHOD=""
ENDPOINT=""
BODY=""
AGAIN=""

choose_method() {
  local choice

  echo "Select HTTP method:"
  echo "1) GET"
  echo "2) POST"
  echo "3) PUT"
  echo "4) PATCH"
  echo "5) DELETE"

  while true; do
    read -rp "Choose [1-5]: " choice

    case "$choice" in
    1)
      METHOD="GET"
      break
      ;;
    2)
      METHOD="POST"
      break
      ;;
    3)
      METHOD="PUT"
      break
      ;;
    4)
      METHOD="PATCH"
      break
      ;;
    5)
      METHOD="DELETE"
      break
      ;;
    *)
      echo "❌ Invalid choice."
      ;;
    esac
  done
}

choose_endpoint() {
  read -rp "Endpoint: " ENDPOINT
}

enter_body() {
  read -rp "Body (optional): " BODY
}

request_information_banner() {
  echo "======================================================="
  echo "Request"
  echo "======================================================="
  echo "Method   : $METHOD"
  echo "URL      : ${BASE_URL}${ENDPOINT}"
  echo
  echo "*Don't close this page, wait until its finish..."
  echo
}

send_request() {
  request_information_banner

  local curl_args=(
    -X "$METHOD"
    "${BASE_URL}${ENDPOINT}"
  )

  if [[ -n "$BODY" ]]; then
    curl_args+=(
      -H "Content-Type: application/json"
      -d "$BODY"
    )
  fi

  curl "${curl_args[@]}" | jq '.'
}

method_requires_body() {
  case "$METHOD" in
  POST | PUT | PATCH)
    return 0
    ;;
  *)
    return 1
    ;;
  esac

}

while true; do
  clear

  echo "======================================================="
  echo "WELCOME TO LET'S CURL"
  echo "======================================================="
  echo

  choose_method
  echo

  choose_endpoint
  if method_requires_body; then
    enter_body
  fi
  send_request

  echo
  echo
  read -rp "Another request? (Y/n): " AGAIN

  [[ "$AGAIN" =~ ^[Nn]$ ]] && break
done
