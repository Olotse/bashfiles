#!/bin/bash
SMS_USER="{{USER}}"
SMS_PASS="{{PASS}}"
SMS_TOKEN="{{TOKEN}}"
STATE_FILE="/var/lib/smsnotify/smsnotify.state"
NET_STATE_FILE="/var/lib/smsnotify/network.state"
CHECK_HOST="152.228.163.1"
CHECK_INTERVAL=60

json_escape() {
  local s="$1"
  s="${s//\\/\\\\}"   # \  -> \\  (toujours en premier)
  s="${s//\"/\\\"}"   # "  -> \"
  s="${s//$'\n'/\\n}" # retour à la ligne -> \n
  s="${s//$'\r'/\\r}"
  s="${s//$'\t'/\\t}"
  printf '%s' "$s"
}

#send_sms() {
#  curl -G "https://smsapi.free-mobile.fr/sendmsg" \
#    --data-urlencode "user=$SMS_USER" \
#    --data-urlencode "pass=$SMS_PASS" \
#    --data-urlencode "msg=$1"
#}

send_sms() {
  local severity title message tag
  severity=$(json_escape "$1")
  title=$(json_escape "$2")
  message=$(json_escape "$3")
  tag=$(json_escape "$4")
  acktimeout=$(json_escape "$5")

  local data="{\"severity\": \"$severity\", \"title\": \"$title\", \"message\": \"$message\", \"tags\": [\"$tag\", \"$(hostname)\"], \"ack_timeout\": $acktimeout}"

  echo $data
  curl -sS -X POST https://api.devloader.fr/alerts/v1/events \
    -H "Authorization: Bearer $SMS_TOKEN" \
    -H "Content-Type: application/json" \
    -d "$data"
}
