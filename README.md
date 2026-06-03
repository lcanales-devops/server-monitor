#  Linux Server Monitor

A Bash script that monitors a Linux server and generates a clean HTML report with system metrics, automated backups, and Git versioning.

## Features

- Collects server status: hostname, user, kernel, uptime
- Performance metrics: CPU, memory, and disk usage
- Lists the top 10 largest files on the system
- Lists the top 10 processes by CPU consumption
- Generates a structured HTML report
- Maintains a backup history of the last 10 reports
- Automated execution via cron job

## Project Structure
server-monitor/
├── monitor.sh       # Main script
├── reports/         # Current HTML report
└── backups/         # Last 10 HTML report backups

## Usage

```bash
chmod +x monitor.sh
./monitor.sh
```

## Cron Setup (every 2 hours)

```bash
crontab -e
```

Add this line:0 */2 * * * /absolute/path/to/monitor.sh >> /tmp/monitor.log 2>&1

## Sample Report Output

The script generates an HTML file named `<hostname>_<user>.html` containing:

| Section | Details |
|---|---|
| General Status | Hostname, user, kernel, uptime, date |
| Performance Metrics | CPU%, memory, disk usage |
| Top 10 Largest Files | Size and path |
| Top 10 CPU Processes | PID, user, CPU%, command |

## Tech Stack

- Bash 4.0+
- Standard Linux tools: `top`, `free`, `df`, `find`, `ps`, `awk`
- Git for report versioning

## Author

**Luciano Canales**  
[github.com/lcanales-devops](https://github.com/lcanales-devops)