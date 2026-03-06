#!/bin/bash
# Skript som lyssnar på en TCP-port och sparar mottagen data

PORT=${LISTEN_PORT:-9999}
DATA_DIR=${DATA_DIR:-/data}
LOG_FILE="$DATA_DIR/messages.log"

# Skapa mapp och loggfil
mkdir -p "$DATA_DIR"
touch "$LOG_FILE"

echo "Socket listener startar på port $PORT"
echo "Data sparas i $LOG_FILE"

# Lyssna på porten och spara data
while true; do
    socat TCP-LISTEN:"$PORT",reuseaddr,fork SYSTEM:"
        while IFS= read -r line; do
            timestamp=\$(date '+%Y-%m-%d %H:%M:%S')
            echo \"[\$timestamp] \$line\" >> $LOG_FILE
            echo \"Mottaget: \$line\"
        done
    " 2>/dev/null
    
    echo "Socat avslutades, startar om..."
    sleep 1
done
