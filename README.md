# File Change Logger

## What Is This?
A Bash shell script that monitors a folder and automatically logs every file change that happens inside it. Every time a file is created or deleted it records the event with a timestamp, filename, and username.

---

## Why I Built This
In real life especially in security you need to know when files are being changed. If someone deletes an important file you want to know exactly when it happened and who was there. This script solves that problem using only basic Linux commands.

---

## How To Run It

### 1. Clone the repository
git clone https://github.com/looice101/file-change-logger.git
cd file-change-logger

### 2. Make the script executable
chmod +x file_logger.sh

### 3. Start the logger
./file_logger.sh

---

## Usage

| Command | What It Does |
|---|---|
| `./file_logger.sh` | Start monitoring the watched/ folder |
| `./file_logger.sh -r` | Generate a summary report |
| `./file_logger.sh -c` | Clear the log file |
| `./file_logger.sh -s 5` | Schedule to run every 5 minutes |
| `./file_logger.sh -h` | Show help menu |

---

## The 6 Tasks

**Task 1 — Initialize**
Creates the watched/ folder, logs/ folder, and changes.log file. Writes a session start line with the current date and username.
Commands used: mkdir, touch, echo, date, whoami

**Task 2 — Detect Changes**
Takes a snapshot of the folder every 3 seconds using find and compares before and after. If a file appears in the new snapshot but not the old one it is created. If it disappears it is deleted.
Commands used: find, sleep, grep, cp

**Task 3 — Log the Event**
Every time a change is detected writes a log entry with the timestamp, event type, filename, and username. Uses >> to add to the file without overwriting.
Commands used: echo, date, whoami, basename

**Task 4 — Generate Report**
Reads the log file and counts events using grep -c. Prints total events, created count, deleted count, and the full log using cat.
Commands used: grep, cat, echo

**Task 5 — Clear Log**
Asks the user for confirmation using read. If they type yes it empties the log file. Otherwise it cancels.
Commands used: read, echo

**Task 6 — Schedule with Cron**
Installs a cron job so the script runs automatically every X minutes. Uses crontab to add the job without removing existing jobs.
Commands used: crontab

---

## File Structure
file-change-logger/
├── file_logger.sh       ← Main script
├── README.md            ← This file
├── watched/             ← Folder being monitored
└── logs/
├── changes.log      ← All events logged here
└── alerts.log       ← Sensitive file alerts
---

## Linux Commands Used
mkdir, touch, find, echo, cat, grep, date, whoami, basename, read, sleep, cp, crontab, stat

---

## Course
CS336: Scripting Languages | Spring 2026 
