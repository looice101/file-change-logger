#!/bin/bash
# File Change Logger

# --- VARIABLES ---
WATCH_DIR="./watched"
LOG_FILE="./logs/changes.log"

# --- COLORS ---
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# ========================
# TASK 1: INITIALIZE
# Creates folders and log file
# Commands used: mkdir, touch, echo, date, whoami
# ========================
initialize_logger() {
    echo -e "${BLUE}[*] Starting File Change Logger...${NC}"

    # create the folders if they dont exist
    mkdir -p "$WATCH_DIR"
    mkdir -p "./logs"

    # create the log file if it doesnt exist
    touch "$LOG_FILE"

    # write a session start line into the log
    echo "--- SESSION STARTED: $(date) | User: $(whoami) ---" >> "$LOG_FILE"

    echo -e "${GREEN}[✔] Watching folder: $WATCH_DIR${NC}"
    echo -e "${GREEN}[✔] Saving log to:   $LOG_FILE${NC}"
    echo ""
}

# ========================
# TASK 2: WATCH FOR CHANGES
# Takes a snapshot every 3 seconds and compares
# Commands used: find, sleep, grep
# ========================
detect_changes() {
    # save the current list of files as "before"
    find "$WATCH_DIR" -type f > /tmp/before.txt

    echo -e "${YELLOW}[*] Watching for changes... Press CTRL+C to stop.${NC}"
    echo ""

    # loop forever until user presses CTRL+C
    while true; do
        sleep 3

        # take a new snapshot "after"
        find "$WATCH_DIR" -type f > /tmp/after.txt

        # check for CREATED files (in after but not in before)
        while IFS= read -r file; do
            if ! grep -q "$file" /tmp/before.txt; then
                log_event "CREATED" "$file"
            fi
        done < /tmp/after.txt

        # check for DELETED files (in before but not in after)
        while IFS= read -r file; do
            if ! grep -q "$file" /tmp/after.txt; then
                log_event "DELETED" "$file"
            fi
        done < /tmp/before.txt

        # update before to be the current snapshot
        cp /tmp/after.txt /tmp/before.txt
    done
}

# ========================
# TASK 3: LOG THE EVENT
# Writes the change details to the log file
# Commands used: echo, date, whoami, basename
# ========================
log_event() {
    local event_type="$1"
    local filepath="$2"
    local filename=$(basename "$filepath")
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    local user=$(whoami)

    # build the log line
    local log_line="[$timestamp] EVENT: $event_type | FILE: $filename | USER: $user"

    # write to log file
    echo "$log_line" >> "$LOG_FILE"

    # print to terminal with colors
    if [ "$event_type" = "CREATED" ]; then
        echo -e "${GREEN}[+] $log_line${NC}"
    elif [ "$event_type" = "DELETED" ]; then
        echo -e "${RED}[-] $log_line${NC}"
    fi
}

# ========================
# TASK 4: GENERATE REPORT
# Reads the log and shows a summary
# Commands used: grep, wc, echo, cat
# ========================
generate_report() {
    echo -e "${BLUE}"
    echo "================================"
    echo "  FILE CHANGE LOGGER - REPORT"
    echo "  $(date '+%Y-%m-%d %H:%M:%S')"
    echo "================================"
    echo -e "${NC}"

    # check if log file exists
    if [ ! -f "$LOG_FILE" ]; then
        echo "No log file found. Run the logger first."
        exit 1
    fi

    # count events using grep -c (counts matching lines)
    local total=$(grep -c "EVENT:" "$LOG_FILE")
    local created=$(grep -c "CREATED" "$LOG_FILE")
    local deleted=$(grep -c "DELETED" "$LOG_FILE")

    echo "Total Events:  $total"
    echo -e "${GREEN}Created:       $created${NC}"
    echo -e "${RED}Deleted:       $deleted${NC}"
    echo ""
    echo "--- FULL LOG ---"
    cat "$LOG_FILE"
    echo "================================"
}

# ========================
# TASK 5: CLEAR THE LOG
# Asks user to confirm then clears the log
# Commands used: read, echo
# ========================
clear_log() {
    echo -e "${YELLOW}[!] This will clear the log file: $LOG_FILE${NC}"

    # read waits for user to type something
    read -p "Are you sure? Type yes to confirm: " answer

    if [ "$answer" = "yes" ]; then
        # empty the log file
        > "$LOG_FILE"
        echo -e "${GREEN}[✔] Log cleared.${NC}"
    else
        echo "Cancelled."
    fi
}

# ========================
# TASK 6: SCHEDULE WITH CRON
# Adds a cron job to run the logger automatically
# Commands used: crontab
# ========================
schedule_cron() {
    local minutes="$1"
    local script_path="$(pwd)/file_logger.sh"
    local cron_job="*/$minutes * * * * $script_path >> /tmp/fcl_cron.log 2>&1"

    # add the cron job
    (crontab -l 2>/dev/null; echo "$cron_job") | crontab -

    echo -e "${GREEN}[✔] Cron job set! Runs every $minutes minutes.${NC}"
    echo -e "${YELLOW}[i] To check it run: crontab -l${NC}"
}

# ========================
# HELP MESSAGE
# ========================
show_help() {
    echo ""
    echo "USAGE: ./file_logger.sh [OPTION]"
    echo ""
    echo "  -r        Generate report"
    echo "  -c        Clear the log"
    echo "  -s MIN    Schedule every MIN minutes"
    echo "  -h        Show help"
    echo ""
}

# ========================
# MAIN
# Reads the flag the user typed and runs the right task
# ========================
main() {
    # getopts reads the flags
    while getopts ":s:rch" opt; do
        case $opt in
            s) schedule_cron "$OPTARG"; exit 0 ;;
            r) generate_report; exit 0 ;;
            c) clear_log; exit 0 ;;
            h) show_help; exit 0 ;;
            :) echo "Option -$OPTARG needs a value."; exit 1 ;;
           \?) echo "Unknown option: -$OPTARG"; exit 1 ;;
        esac
    done

    # no flag typed = run the logger normally
    initialize_logger
    detect_changes
}

main "$@"
