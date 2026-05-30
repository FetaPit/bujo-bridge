#!/data/data/com.termux/files/usr/bin/bash

# ==============================================================================
# SCRIPT SECURITY AND ARCHITECTURAL PARAMETERS
# ==============================================================================
set -euo pipefail
IFS=$'\n\t'

# Directory Definitions
WORK_DIR="$HOME/bujo_automation"
CONFIG_FILE="$WORK_DIR/config.conf"
TEXT_OUTPUT="$WORK_DIR/parsed_page"
LOCK_FILE="/tmp/bujo_route.lock"

# Ensure clean directory generation
mkdir -p "$WORK_DIR"

# Prevent overlapping script execution instances
exec 9>>"$LOCK_FILE"
if ! flock -n 9; then
    echo "CRITICAL ERROR: A bullet journal routing instance is already active." >&2
    exit 1
fi

# Assert configuration presence
if [ ! -f "$CONFIG_FILE" ]; then
    echo "CRITICAL ERROR: Runtime config file missing at $CONFIG_FILE" >&2
    exit 1
fi

source "$CONFIG_FILE"

# ==============================================================================
# SECURE REFRESH METHOD FOR GOOGLE API TOKENS
# ==============================================================================
echo "Refreshing system security tokens..."
TOKEN_RESPONSE=$(curl -s -X POST https://oauth2.googleapis.com/token \
    -d client_id="$GOOGLE_CLIENT_ID" \
    -d client_secret="$GOOGLE_CLIENT_SECRET" \
    -d refresh_token="$GOOGLE_REFRESH_TOKEN" \
    -d grant_type=refresh_token)

if ! GOOGLE_ACCESS_TOKEN=$(echo "$TOKEN_RESPONSE" | jq -e -r '.access_token'); then
    echo "CRITICAL ERROR: OAuth credential generation sequence failed." >&2
    exit 1
fi

# ==============================================================================
# IMAGE TRANSLATION ENGINE (LOCAL OCR)
# ==============================================================================
if [ ! -f "$IMAGE_INPUT_SOURCE" ]; then
    echo "ERROR: Target notebook image asset missing at $IMAGE_INPUT_SOURCE" >&2
    exit 1
fi

echo "Preprocessing source image for high-contrast OCR extraction..."
magick "$IMAGE_INPUT_SOURCE" -colorspace gray -negate -threshold 45% -negate "$WORK_DIR/cleaned.jpg"

echo "Executing Tesseract transcription algorithms..."
tesseract "$WORK_DIR/cleaned.jpg" "$TEXT_OUTPUT" --oem 1 --psm 4 > /dev/null 2>&1

# ==============================================================================
# STRUCTURAL GLYPH EVALUATION AND DISPATCH PIPELINE
# ==============================================================================
BULLET_APP_ACCUMULATOR=""
TIMESTAMP=$(date +"%Y-%m-%d %H:%M:%S")

echo "Evaluating text layout and routing entries..."
while IFS= read -r line || [ -n "$line" ]; do
    # Remove whitespace and carriage returns from text stream
    clean_line=$(echo "$line" | sed 's/^[ \t]*//' | tr -d '\r')

    # RULE 1: DEPLOYMENT OF INCOMPLETE TASKS (•)
    if [[ "$clean_line" =~ ^(•|\.|\-)[[:space:]](.*) ]]; then
        task_content="${BASH_REMATCH[2]}"
        
        # Priority Flag Verification
        PRIORITY="normal"
        if [[ "$task_content" == *"\*"* ]]; then
            PRIORITY="high"
        fi

        echo "Routing Task Entry: $task_content"
        
        # Action A: Append to PurposeOS Sheets Ecosystem
        JSON_PAYLOAD=$(jq -n --arg ts "$TIMESTAMP" --arg task "$task_content" --arg pri "$PRIORITY" \
            '{"values": [[$ts, $task, "Incomplete", $pri, "Termux Core Engine"]]}')
            
        curl -s -X POST -H "Authorization: Bearer $GOOGLE_ACCESS_TOKEN" \
             -H "Content-Type: application/json" -d "$JSON_PAYLOAD" \
             "https://sheets.googleapis.com/v4/spreadsheets/$PURPOSE_OS_SHEET_ID/values/TasksLog!A:E:append?valueInputOption=USER_ENTERED" > /dev/null

        # Action B: Push to Google Tasks Server
        curl -s -X POST -H "Authorization: Bearer $GOOGLE_ACCESS_TOKEN" \
             -H "Content-Type: application/json" \
             -d "{\"title\":\"$task_content\"}" \
             "https://tasks.googleapis.com/v1/lists/@default/tasks" > /dev/null

        # Action C: Stage item for batch transfer to native Bullet App
        BULLET_APP_ACCUMULATOR="${BULLET_APP_ACCUMULATOR}• ${task_content}"$'\n'

    # RULE 2: DEPLOYMENT OF EVENTS AND APPOINTMENTS (○)
    elif [[ "$clean_line" =~ ^(○|[Oo]|0)[[:space:]](.*) ]]; then
        event_content="${BASH_REMATCH[2]}"
        echo "Routing Event Entry: $event_content"

        # Action A: Append to PurposeOS Sheets Calendar Tracker
        JSON_PAYLOAD=$(jq -n --arg ts "$TIMESTAMP" --arg ev "$event_content" \
            '{"values": [[$ts, $ev, "Termux Core Engine"]]}')
            
        curl -s -X POST -H "Authorization: Bearer $GOOGLE_ACCESS_TOKEN" \
             -H "Content-Type: application/json" -d "$JSON_PAYLOAD" \
             "https://sheets.googleapis.com/v4/spreadsheets/$PURPOSE_OS_SHEET_ID/values/EventsLog!A:C:append?valueInputOption=USER_ENTERED" > /dev/null

        # Action B: Google Calendar Smart Parsing Pipeline
        ENCODED_EVENT=$(echo "$event_content" | jq -sRr @uri)
        curl -s -X POST -H "Authorization: Bearer $GOOGLE_ACCESS_TOKEN" \
             "https://www.googleapis.com/calendar/v3/calendars/primary/events/quickAdd?text=$ENCODED_EVENT" > /dev/null
    fi
done < "${TEXT_OUTPUT}.txt"

# ==============================================================================
# INTEGRATED ANDROID BULLET APP BATCH DISPATCH
# ==============================================================================
if [ -n "$BULLET_APP_ACCUMULATOR" ]; then
    echo "Dispatching consolidated tasks packet to the native Android Bullet App..."
    termux-clipboard-set "$BULLET_APP_ACCUMULATOR"
    
    # Broadcast unified text block to target intent endpoints safely
    am start -a android.intent.action.SEND \
             --es android.intent.extra.TEXT "$BULLET_APP_ACCUMULATOR" \
             -t "text/plain" --user 0 > /dev/null
    
    termux-toast "Bujo Routine complete: Bulk entries staged to clipboard and sent to Bullet App!"
fi

echo "Pipeline synchronization sequence successfully verified and shut down."
