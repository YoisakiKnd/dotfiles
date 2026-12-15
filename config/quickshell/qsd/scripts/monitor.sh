#!/bin/sh
# qsd system metrics — emits one JSON object every 2s
# Optimized: caches slow queries (df, nmcli, nvidia-smi) when Dashboard is closed
pp=0
systemctl is-active --quiet power-profiles-daemon 2>/dev/null && pp=1

have_nvsmi=0
command -v nvidia-smi >/dev/null 2>&1 && have_nvsmi=1

rt_dir="${XDG_RUNTIME_DIR:-/tmp}"
dash_flag="$rt_dir/qsd-dashboard-open"

prev_total=0; prev_idle=0; have_prev=0
prev_iface=""
disk_used=0; disk_total=0
net_ssid=""
gpu_temp=-1; gpu_util=-1; gpu_mem_used=-1; gpu_mem_total=-1
tick=0

while :; do
  # CPU usage (delta /proc/stat)
  set -- $(awk '/^cpu /{printf "%d %d", $2+$3+$4+$5+$6+$7+$8, $5+$6}' /proc/stat)
  total=$1; idle=$2
  if [ "$have_prev" = 0 ]; then cpu=0; have_prev=1; else
    dt=$((total - prev_total)); di=$((idle - prev_idle))
    if [ "$dt" -gt 0 ]; then cpu=$(( (100 * (dt - di) + dt / 2) / dt )); else cpu=0; fi
  fi
  prev_total=$total; prev_idle=$idle

  # Memory (kB)
  set -- $(awk '/^MemTotal:/{t=$2} /^MemAvailable:/{a=$2} /^SwapTotal:/{st=$2} /^SwapFree:/{sf=$2} END{printf "%d %d %d %d", t, a, st, sf}' /proc/meminfo)
  mem_total=$1; mem_avail=$2; swap_total=$3; swap_free=$4

  # Temps / fans from hwmon
  cpu_temp=-1; fan1=-1; fan2=-1
  for h in /sys/class/hwmon/hwmon*; do
    [ -r "$h/name" ] || continue
    read name < "$h/name" 2>/dev/null || continue
    case "$name" in
      k10temp|zenpower)
        read t < "$h/temp1_input" 2>/dev/null && [ -n "$t" ] && cpu_temp=$((t / 1000)) ;;
      asus)
        read f < "$h/fan1_input" 2>/dev/null && [ -n "$f" ] && fan1=$f
        read f < "$h/fan2_input" 2>/dev/null && [ -n "$f" ] && fan2=$f ;;
    esac
  done

  # NVIDIA GPU: sample every 2s when Dashboard is open, else every 30s (15 ticks)
  if [ "$have_nvsmi" = 1 ]; then
    if [ "$tick" -eq 0 ] || [ -f "$dash_flag" ] || [ $((tick % 15)) -eq 0 ]; then
      set -- $(nvidia-smi --query-gpu=temperature.gpu,utilization.gpu,memory.used,memory.total --format=csv,noheader,nounits 2>/dev/null | tr ',' ' ')
      if [ $# -ge 4 ]; then gpu_temp=$1; gpu_util=$2; gpu_mem_used=$3; gpu_mem_total=$4; fi
    fi
  fi

  # Disk /home (kB): every 30s (15 ticks)
  if [ "$tick" -eq 0 ] || [ $((tick % 15)) -eq 0 ]; then
    set -- $(df -Pk /home 2>/dev/null | awk 'NR==2{printf "%d %d", $3, $2}')
    disk_used=${1:-0}; disk_total=${2:-0}
  fi

  # Network cumulative bytes
  set -- $(awk 'NR>2{gsub(":","",$1); if($1!="lo"){rx+=$2; tx+=$10}} END{printf "%d %d", rx, tx}' /proc/net/dev)
  net_rx=${1:-0}; net_tx=${2:-0}

  # Battery fallback via sysfs
  bat_pct=-1; bat_status=""; bat_hours=-1
  for d in /sys/class/power_supply/BAT*; do
    [ -d "$d" ] || continue
    read bat_pct < "$d/capacity" 2>/dev/null || bat_pct=-1
    read bat_status < "$d/status" 2>/dev/null || bat_status=""
    p=""; e=""
    [ -r "$d/power_now" ] && read p < "$d/power_now" 2>/dev/null
    [ -r "$d/energy_now" ] && read e < "$d/energy_now" 2>/dev/null
    case "$p" in ''|*[!0-9]*) p="" ;; esac
    case "$e" in ''|*[!0-9]*) e="" ;; esac
    if [ -n "$p" ] && [ -n "$e" ] && [ "$p" -gt 0 ]; then
      bat_hours=$(awk -v e="$e" -v p="$p" 'BEGIN{printf "%.1f", e / p}')
    fi
    break
  done

  # Default route interface + Wi-Fi SSID (query nmcli only on iface change or every 20s)
  net_iface=""
  while read ifc dest gw flags refcnt use metric mask mtu window irtt; do
    if [ "$dest" = "00000000" ]; then net_iface=$ifc; break; fi
  done < /proc/net/route
  case "$net_iface" in
    wl*)
      if [ "$net_iface" != "$prev_iface" ] || [ $((tick % 10)) -eq 0 ]; then
        net_ssid=$(nmcli -t -f GENERAL.CONNECTION dev show "$net_iface" 2>/dev/null | sed 's/^GENERAL.CONNECTION://' | tr -d '\"')
      fi
      ;;
    *)
      net_ssid=""
      ;;
  esac
  prev_iface="$net_iface"

  printf '{"cpu":%s,"cpuTemp":%s,"gpuTemp":%s,"gpuUtil":%s,"gpuMemUsed":%s,"gpuMemTotal":%s,"memTotal":%s,"memAvail":%s,"swapTotal":%s,"swapFree":%s,"diskUsed":%s,"diskTotal":%s,"netRx":%s,"netTx":%s,"fan1":%s,"fan2":%s,"batPct":%s,"batStatus":"%s","batHours":%s,"pp":%s,"netIface":"%s","netSsid":"%s"}\n' \
    "$cpu" "$cpu_temp" "$gpu_temp" "$gpu_util" "$gpu_mem_used" "$gpu_mem_total" \
    "$mem_total" "$mem_avail" "$swap_total" "$swap_free" "$disk_used" "$disk_total" \
    "$net_rx" "$net_tx" "$fan1" "$fan2" "$bat_pct" "$bat_status" "$bat_hours" "$pp" "$net_iface" "$net_ssid"

  tick=$((tick + 1))
  sleep 2
done
