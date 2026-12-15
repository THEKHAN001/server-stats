#!/usr/bin/env bash

echo "========================================="
echo "        SERVER PERFORMANCE STATS         "
echo "========================================="

# 1. Total CPU Usage (compare /proc/stat 1 second apart)
read -r _ user nice system idle iowait irq softirq steal _ < /proc/stat
total1=$((user + nice + system + idle + iowait + irq + softirq + steal))
idle1=$((idle + iowait))

sleep 1

read -r _ user nice system idle iowait irq softirq steal _ < /proc/stat
total2=$((user + nice + system + idle + iowait + irq + softirq + steal))
idle2=$((idle + iowait))

total_diff=$((total2 - total1))
idle_diff=$((idle2 - idle1))

cpu_usage=$(awk -v t="$total_diff" -v i="$idle_diff" 'BEGIN {
    if (t > 0) printf "%.2f", (1 - i / t) * 100
    else print "0.00"
}')
echo "Total CPU Usage: ${cpu_usage}%"
echo ""

# 2. Total Memory Usage
echo "--- Memory Usage ---"
free -m | awk '$1 == "Mem:" {
    used_pct = ($3 / $2) * 100
    free_pct = ($4 / $2) * 100
    printf "Total: %d MB | Used: %d MB (%.2f%%) | Free: %d MB (%.2f%%)\n", $2, $3, used_pct, $4, free_pct
}'
echo ""

# 3. Total Disk Usage
echo "--- Disk Usage ---"
df -h --total -x tmpfs -x devtmpfs | awk '$1 == "total" {
    printf "Total: %s | Used: %s (%s) | Free: %s\n", $2, $3, $5, $4
}'
echo ""

# 4. Top 5 Processes by CPU Usage
echo "--- Top 5 Processes by CPU ---"
ps -eo pid,comm,%cpu,%mem --sort=-%cpu | head -n 6
echo ""

# 5. Top 5 Processes by Memory Usage
echo "--- Top 5 Processes by Memory ---"
ps -eo pid,comm,%mem,%cpu --sort=-%mem | head -n 6
echo ""