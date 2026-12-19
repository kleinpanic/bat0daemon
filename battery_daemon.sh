#!/usr/bin/env bash

# Version of the script
VERSION="1.0.1"

# Check for version option
if [[ "$1" == "--version" ]]; then
    echo "battery_daemon.sh version $VERSION"
    exit 0
fi

# Path to the battery monitor binary
BINARY_PATH="/usr/local/bin/battery_monitor"

# Log file
LOG_FILE="/tmp/battery_monitor.log"

# Create Log Directory if it doesn't exist
LOG_DIR=$(dirname "$LOG_FILE")

if [ ! -d "$LOG_DIR" ]; then
    mkdir -p "$LOG_DIR"
fi 

if [ ! -e "$LOG_FILE" ]; then
    echo "Creating the log file"
    touch "$LOG_FILE"
fi

# This runs unattended under systemd, so don't try sudo here: just report and stop.
if [ ! -w "$LOG_FILE" ]; then
    echo "Cannot write to the log: $LOG_FILE (owned by another user?). Exiting."
    exit 1
fi

# Log starting message and environment variables
{
    echo "Starting battery monitor script"
    echo "DISPLAY=$DISPLAY"
    echo "XAUTHORITY=$XAUTHORITY"
} >> "$LOG_FILE"

# Check if binary exists and is executable
if [ ! -x "$BINARY_PATH" ]; then
    echo "Binary not found or not executable: $BINARY_PATH" >> "$LOG_FILE"
    exit 1
fi

check_x_server() {
    if xset q > /dev/null 2>&1; then
        echo "X Server is running."
        return 0
    else 
        echo "X Server is not running yet."
        return 1
    fi
}

until check_x_server; do 
    sleep 1
done

while true; do 
    if pgrep -x "dwm" > /dev/null; then
        echo "dwm running"
        # Replace this script with the battery monitor (output goes to the log file);
        # systemd restarts the service if it exits with an error.
        exec "$BINARY_PATH" >> "$LOG_FILE" 2>&1
    else 
        echo "waiting for DWM to start"
        sleep 1
    fi 
done
