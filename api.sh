#!/usr/bin/env bash

BASE_URL=""
METHOD=""
ENDPOINT=""
BODY=""
AGAIN=""
STATUS_CODE=""
BODY_RESPONSE=""
RED="\033[31m"
GREEN="\033[32m"
YELLOW="\033[33m"
BLUE="\033[34m"
RESET="\033[0m"

choose_method() {
  local choice

  echo "Select HTTP method:"
  echo "1) GET"
  echo "2) POST"
  echo "3) PUT"
  echo "4) PATCH"
  echo "5) DELETE"
  echo "q) QUIT"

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
    q)
      exit 1
      ;;
    *)
      echo "❌ Invalid choice."
      ;;
    esac
  done
}

enter_baseurl() {
  read -rp "Enter the base URL: " BASE_URL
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

reset_request_state() {
  METHOD=""
  ENDPOINT=""
  BODY=""
  STATUS_CODE=""
  BODY_RESPONSE=""
}

print_status() {
  local status="$1"

  if ((status >= 200 && status < 300)); then
    echo -e "${GREEN}${status}${RESET}"
  elif ((status >= 400 && status < 500)); then
    echo -e "${RED}${status}${RESET}"
  elif ((status >= 500)); then
    echo -e "${YELLOW}${status}${RESET}"
  else
    echo -e "${BLUE}${status}${RESET}"
  fi
}

response_message() {
  echo "======================================================="
  echo "Response"
  echo "======================================================="

  echo -n "Status: "
  print_status "$STATUS_CODE"

  echo
  if echo "$BODY_RESPONSE" | jq -e . >/dev/null 2>&1; then
    echo "$BODY_RESPONSE" | jq '.'
  else
    echo "$BODY_RESPONSE"
  fi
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

  # curl "${curl_args[@]}" | jq '.'
  local response
  response=$(
    curl "${curl_args[@]}" \
      -w "\n%{http_code}"
  )

  STATUS_CODE="${response##*$'\n'}"
  BODY_RESPONSE="${response%$'\n'*}"

  response_message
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

echo "======================================================="
echo "WELCOME TO LET'S CURL"
echo "AUTHOR: [github.com/hisbilislami]"
echo "======================================================="
echo

enter_baseurl
echo
while true; do
  clear

  echo "======================================================="
  echo "LET'S CURL"
  echo "BASE URL: $BASE_URL"
  echo "AUTHOR: [github.com/hisbilislami]"
  echo "======================================================="
  echo
  choose_method
  echo

  choose_endpoint
  if method_requires_body; then
    enter_body
  fi
  send_request

  reset_request_state

  echo
  echo
  read -rp "Another request? (Y/n): " AGAIN

  [[ "$AGAIN" =~ ^[Nn]$ ]] && break
done
