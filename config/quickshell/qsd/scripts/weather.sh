#!/bin/sh
# qsd weather — prints "city|icon|temp|feels|humidity|wind"
city="$1"
if [ -n "$city" ]; then
  url="https://wttr.in/$city?format=%l|%c|%t|%f|%h|%w&lang=zh&m"
else
  url="https://wttr.in/?format=%l|%c|%t|%f|%h|%w&lang=zh&m"
fi
curl -fsSL --max-time 15 "$url" 2>/dev/null | head -1
