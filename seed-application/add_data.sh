#!/bin/sh

if [ -z "$API_URL" ] && [ -f ../.env ]; then
  . ../.env
fi

MMD_FILE=$1
MMV_FILE=$2

if [ -z "$MMD_FILE" ] || [ -z "$MMV_FILE" ]; then
  echo "Usage: ./add_data.sh <file.mmd> <file.mmv>"
  exit 1
fi

if [ ! -f "$MMD_FILE" ] || [ ! -f "$MMV_FILE" ]; then
  echo "Error: One or both files not found"
  exit 1
fi

MAX_RETRIES=${MAX_RETRIES:-10}
RETRY_DELAY=${RETRY_DELAY:-5}

echo "Waiting for backend at $API_URL..."

until curl -s "$API_URL" > /dev/null 2>&1; do
  echo "Backend not ready yet, retrying in 5 seconds..."
  sleep 5
done

echo "Loading values..."

get_value() {
  grep "^$1 " "$MMV_FILE" | cut -d' ' -f2-
}

send_with_retry() {
  json="$1"
  entry="$2"

  attempt=1
  while [ "$attempt" -le "$MAX_RETRIES" ]; do
    echo "Attempt $attempt/$MAX_RETRIES for $entry"

    response=$(curl -s -w "\n%{http_code}" \
      -X POST "$API_URL" \
      -H "Content-Type: application/json" \
      -d "$json")

    response_code=$(printf "%s" "$response" | tail -n1)
    response_body=$(printf "%s" "$response" | sed '$d')

    if [ "$response_code" = "201" ]; then
      echo "Inserted $entry successfully"
      return 0
    fi

    echo "Failed to insert $entry (HTTP $response_code)"
    echo "Response body: $response_body"

    if [ "$attempt" -lt "$MAX_RETRIES" ]; then
      echo "Retrying in $RETRY_DELAY seconds..."
      sleep "$RETRY_DELAY"
    fi

    attempt=$((attempt + 1))
  done

  echo "Giving up on $entry after $MAX_RETRIES attempts"
  return 1
}

echo "Processing entries..."

entries=$(cut -d' ' -f2 "$MMD_FILE" | sort | uniq)

for e in $entries
do
  goal_id=$(grep "entry $e property goal" "$MMD_FILE" | awk '{print $6}')
  target_id=$(grep "entry $e property target" "$MMD_FILE" | awk '{print $6}')

  if [ -z "$goal_id" ] || [ -z "$target_id" ]; then
    echo "Skipping $e (missing goal/target)"
    continue
  fi

  name=$(get_value "$goal_id")
  target=$(get_value "$target_id" | tr -d '%')

  if [ -z "$name" ] || [ -z "$target" ]; then
    echo "Skipping $e (invalid value_id)"
    continue
  fi

  if echo "$name" | grep -Eq '^[[:space:]]*[0-9]+%[[:space:]]*$'; then
    echo "Skipping $e (goal looks like percentage, likely invalid source data)"
    continue
  fi

  json="{\"name\":\"$name\",\"targetPercentage\":$target}"

  echo "Sending: $json"
  send_with_retry "$json" "$e"
  echo ""
done

echo "Seeding complete."