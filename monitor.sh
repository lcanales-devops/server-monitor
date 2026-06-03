#!/bin/bash
# =========================================
# Script:      monitor.sh
# Author:      Luciano Canales
# GitHub:      github.com/lcanales-devops
# Date:        2026-05-31
# Version:     1.0
#
# Description:
#   Basic Linux server monitoring tool.
#   Collects key system metrics and generates
#   an HTML report with execution history.
#
# Usage:
#   ./monitor.sh
#
# Parameters:
#   None
#
# Output:
#   HTML report saved to reports/
#
# Requirements:
#   - bash 4.0+
#   - Standard Linux tools: top, free, df,
#     find, ps, awk, date
#
# Cron setup (every 2 hours):
#   0 */2 * * * /absolute/path/monitor.sh >> /tmp/monitor.log 2>&1
# =========================================


# =========================================
# SERVER DATA COLLECTION
# =========================================

# --- General status ---
HOSTNAME=$(hostname)
CURRENT_USER=$(whoami)
DATE_NOW=$(date "+%Y-%m-%d %H:%M:%S")
UPTIME=$(uptime -p)
KERNEL=$(uname -r)

# --- Performance metrics ---
CPU_USAGE=$(top -bn1 | grep "Cpu(s)" | awk '{print $2}')
MEM_TOTAL=$(free -h | awk '/^Mem:/{print $2}')
MEM_USED=$(free -h | awk '/^Mem:/{print $3}')
MEM_FREE=$(free -h | awk '/^Mem:/{print $4}')
DISK_USAGE=$(df -h / | awk 'NR==2{print $5}')
DISK_FREE=$(df -h / | awk 'NR==2{print $4}')

# --- Top 10 largest files (search in /home) ---
TOP_FILES=$(find /home -type f -exec du -h {} + 2>/dev/null | sort -rh | head -10)

# --- Top 10 processes by CPU usage ---
TOP_PROCESSES=$(ps aux --sort=-%cpu | awk 'NR==1 || NR<=11' | head -11)

# --- Report file naming convention: <hostname>_<user>.html ---
REPORT_NAME="${HOSTNAME}_${CURRENT_USER}.html"
REPORT_PATH="$HOME/monitor_server/reports/$REPORT_NAME"


# =========================================
# BACKUP SYSTEM
# =========================================

# If a previous report exists, back it up before overwriting
if [ -f "$REPORT_PATH" ]; then
    SUFFIX=$(date "+%Y%m%d_%H%M%S")
    BACKUP_NAME="${HOSTNAME}_${CURRENT_USER}_${SUFFIX}.bak.html"
    cp "$REPORT_PATH" "$HOME/monitor_server/backups/$BACKUP_NAME"
    echo "[INFO] Backup created: $BACKUP_NAME"
fi

# Keep only the 10 most recent backups, delete older ones
TOTAL_BACKUPS=$(ls -1 "$HOME/monitor_server/backups/" 2>/dev/null | wc -l)
if [ "$TOTAL_BACKUPS" -gt 10 ]; then
    ls -1t "$HOME/monitor_server/backups/" | tail -n +11 | while read -r OLD_BACKUP; do
        rm "$HOME/monitor_server/backups/$OLD_BACKUP"
        echo "[INFO] Old backup removed: $OLD_BACKUP"
    done
fi


# =========================================
# HTML REPORT GENERATION
# =========================================

# Clear previous report content
> "$REPORT_PATH"

# --- HTML header ---
echo "<!DOCTYPE html>" >> "$REPORT_PATH"
echo "<html lang='en'>" >> "$REPORT_PATH"
echo "<head>" >> "$REPORT_PATH"
echo "  <meta charset='UTF-8'>" >> "$REPORT_PATH"
echo "  <title>Server Monitor - $HOSTNAME</title>" >> "$REPORT_PATH"
echo "  <style>" >> "$REPORT_PATH"
echo "    body { font-family: Arial, sans-serif; margin: 20px; background: #f4f4f4; }" >> "$REPORT_PATH"
echo "    h1 { color: #2c3e50; }" >> "$REPORT_PATH"
echo "    h2 { color: #34495e; border-bottom: 2px solid #3498db; }" >> "$REPORT_PATH"
echo "    table { border-collapse: collapse; width: 100%; background: white; }" >> "$REPORT_PATH"
echo "    th { background: #3498db; color: white; padding: 8px; }" >> "$REPORT_PATH"
echo "    td { padding: 8px; border: 1px solid #ddd; }" >> "$REPORT_PATH"
echo "    tr:nth-child(even) { background: #f2f2f2; }" >> "$REPORT_PATH"
echo "  </style>" >> "$REPORT_PATH"
echo "</head>" >> "$REPORT_PATH"
echo "<body>" >> "$REPORT_PATH"

# --- Page title ---
echo "  <h1>Server Monitor: $HOSTNAME</h1>" >> "$REPORT_PATH"
echo "  <p>Report generated: $DATE_NOW</p>" >> "$REPORT_PATH"

# --- General status table ---
echo "  <h2>General Status</h2>" >> "$REPORT_PATH"
echo "  <table>" >> "$REPORT_PATH"
echo "    <tr><th>Parameter</th><th>Value</th></tr>" >> "$REPORT_PATH"
echo "    <tr><td>Hostname</td><td>$HOSTNAME</td></tr>" >> "$REPORT_PATH"
echo "    <tr><td>User</td><td>$CURRENT_USER</td></tr>" >> "$REPORT_PATH"
echo "    <tr><td>Kernel</td><td>$KERNEL</td></tr>" >> "$REPORT_PATH"
echo "    <tr><td>Uptime</td><td>$UPTIME</td></tr>" >> "$REPORT_PATH"
echo "    <tr><td>Date & Time</td><td>$DATE_NOW</td></tr>" >> "$REPORT_PATH"
echo "  </table>" >> "$REPORT_PATH"

# --- Performance metrics table ---
echo "  <h2>Performance Metrics</h2>" >> "$REPORT_PATH"
echo "  <table>" >> "$REPORT_PATH"
echo "    <tr><th>Metric</th><th>Value</th></tr>" >> "$REPORT_PATH"
echo "    <tr><td>CPU Usage</td><td>$CPU_USAGE%</td></tr>" >> "$REPORT_PATH"
echo "    <tr><td>Total Memory</td><td>$MEM_TOTAL</td></tr>" >> "$REPORT_PATH"
echo "    <tr><td>Used Memory</td><td>$MEM_USED</td></tr>" >> "$REPORT_PATH"
echo "    <tr><td>Free Memory</td><td>$MEM_FREE</td></tr>" >> "$REPORT_PATH"
echo "    <tr><td>Disk Usage (/)</td><td>$DISK_USAGE</td></tr>" >> "$REPORT_PATH"
echo "    <tr><td>Free Disk (/)</td><td>$DISK_FREE</td></tr>" >> "$REPORT_PATH"
echo "  </table>" >> "$REPORT_PATH"

# --- Top 10 largest files table ---
echo "  <h2>Top 10 Largest Files</h2>" >> "$REPORT_PATH"
echo "  <table>" >> "$REPORT_PATH"
echo "    <tr><th>Size</th><th>Path</th></tr>" >> "$REPORT_PATH"
while IFS= read -r line; do
    SIZE=$(echo "$line" | awk '{print $1}')
    FILE_PATH=$(echo "$line" | awk '{print $2}')
    echo "    <tr><td>$SIZE</td><td>$FILE_PATH</td></tr>" >> "$REPORT_PATH"
done <<< "$TOP_FILES"
echo "  </table>" >> "$REPORT_PATH"

# --- Top 10 CPU processes table ---
echo "  <h2>Top 10 Processes by CPU Usage</h2>" >> "$REPORT_PATH"
echo "  <table>" >> "$REPORT_PATH"
echo "    <tr><th>PID</th><th>User</th><th>CPU%</th><th>Command</th></tr>" >> "$REPORT_PATH"
echo "$TOP_PROCESSES" | tail -n +2 | while IFS= read -r line; do
    PID=$(echo "$line" | awk '{print $2}')
    PROC_USER=$(echo "$line" | awk '{print $1}')
    CPU=$(echo "$line" | awk '{print $3}')
    CMD=$(echo "$line" | awk '{print $11}')
    echo "    <tr><td>$PID</td><td>$PROC_USER</td><td>$CPU%</td><td>$CMD</td></tr>" >> "$REPORT_PATH"
done
echo "  </table>" >> "$REPORT_PATH"

# --- HTML closing ---
echo "</body>" >> "$REPORT_PATH"
echo "</html>" >> "$REPORT_PATH"

echo "[INFO] Report generated: $REPORT_PATH"


# =========================================
# GIT VERSIONING
# =========================================
# NOTE: Credentials and remote repository details
# are intentionally omitted from this public version.
# In production, use environment variables or a
# credentials manager — never hardcode tokens in scripts.
#
# Example setup:
#   git remote add origin https://github.com/your-user/your-repo.git
#   git add <report_file>
#   git commit -m "Server report - $DATE_NOW"
#   git push origin main
# =========================================