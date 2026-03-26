#!/bin/sh

if [ -z "$API_URL" ] && [ -f ../.env ]; then
  # shellcheck disable=SC3046
  source ../.env
fi


# Input files (passed as arguments)
MMD_FILE=$1
MMV_FILE=$2

# Check arguments
if [ -z "$MMD_FILE" ] || [ -z "$MMV_FILE" ]; then
  echo "Usage: ./add_data.sh <file.mmd> <file.mmv>"
  exit 1
fi

# Check files exist
if [ ! -f "$MMD_FILE" ] || [ ! -f "$MMV_FILE" ]; then
  echo "Error: One or both files not found"
  exit 1
fi

echo "Loading values..."

# Step 1: read values file into simple lookup
get_value() {
  grep "^$1 " "$MMV_FILE" | cut -d' ' -f2-
}


echo "Processing entries..."

# Step 2: get unique entries (t1, t2, ...)
entries=$(cut -d' ' -f2 "$MMD_FILE" | sort | uniq)

for e in $entries
do
  # Extract value_ids
  goal_id=$(grep "entry $e property goal" "$MMD_FILE" | awk '{print $6}')
  target_id=$(grep "entry $e property target" "$MMD_FILE" | awk '{print $6}')

  # Skip invalid (missing required fields)
  if [ -z "$goal_id" ] || [ -z "$target_id" ]; then
    echo "Skipping $e (missing goal/target)"
    continue
  fi

  # Lookup actual values
  name=$(get_value "$goal_id")
  target=$(get_value "$target_id" | tr -d '%')

  # Skip invalid (missing values)
  if [ -z "$name" ] || [ -z "$target" ]; then
    echo "Skipping $e (invalid value_id)"
    continue
  fi

  if echo "$name" | grep -Eq '^[[:space:]]*[0-9]+%[[:space:]]*$'; then
    echo "Skipping $e (goal looks like percentage, likely invalid source data)"
    continue
  fi

  # Build JSON
  json="{\"name\":\"$name\",\"targetPercentage\":$target}"

  echo "Sending: $json"

  # Send request
  # Send request and capture both body + status
  response=$(curl -s -w "\n%{http_code}" \
    -X POST "$API_URL" \
    -H "Content-Type: application/json" \
    -d "$json")

  response_code=$(printf "%s" "$response" | tail -n1)
  response_body=$(printf "%s" "$response" | sed '$d')

  if [ "$response_code" != "201" ]; then
    echo "Failed to insert $e (HTTP $response_code)"
    echo "Response body: $response_body"
  else
    echo "Inserted $e successfully"
  fi

  # Basic error handling
  if [ "$response" -ne 201 ]; then
    echo "Failed to insert $e (HTTP $response)"
  fi

  echo ""
done

echo "Seeding complete."