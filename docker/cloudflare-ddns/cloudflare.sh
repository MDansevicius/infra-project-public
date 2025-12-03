#!/bin/bash

auth_email="${CF_API_EMAIL}"
auth_method="${CF_AUTH_METHOD:-token}"
auth_key="${CF_API_KEY}"
zone_identifier="${CF_ZONE_ID}"
record_name="${CF_RECORD}"
ttl="${CF_TTL:-3600}"
proxy="${CF_PROXY:-true}"
sitename="${CF_SITENAME:-}"
slackchannel="${CF_SLACK_CHANNEL:-}"
slackuri="${CF_SLACK_URI:-}"
discorduri="${CF_DISCORD_URI:-}"

REGEX_IPV4="^(0*(1?[0-9]{1,2}|2([0-4][0-9]|5[0-5]))\.){3}0*(1?[0-9]{1,2}|2([0-4][0-9]|5[0-5]))$"
IP_SERVICES=(
  "https://api.ipify.org"
  "https://ipv4.icanhazip.com"
  "https://ipinfo.io/ip"
)

for service in "${IP_SERVICES[@]}"; do
  RAW_IP=$(curl -s "$service")
  if [[ $RAW_IP =~ $REGEX_IPV4 ]]; then
    CURRENT_IP=$BASH_REMATCH
    logger -s "DDNS: Fetched IP $CURRENT_IP"
    break
  fi
done

if [[ -z "$CURRENT_IP" ]]; then
  logger -s "DDNS: Failed to find a valid IP."
  exit 2
fi

if [[ "${auth_method}" == "global" ]]; then
  auth_header="X-Auth-Key:"
else
  auth_header="Authorization: Bearer"
fi

record=$(curl -s -X GET \
  "https://api.cloudflare.com/client/v4/zones/$zone_identifier/dns_records?type=A&name=$record_name" \
  -H "X-Auth-Email: $auth_email" \
  -H "$auth_header $auth_key" \
  -H "Content-Type: application/json")

if [[ $record == *"\"count\":0"* ]]; then
  logger -s "DDNS: Record does not exist (${record_name})."
  exit 1
fi

old_ip=$(echo "$record" | sed -E 's/.*"content":"(([0-9]{1,3}\.){3}[0-9]{1,3})".*/\1/')

if [[ $CURRENT_IP == "$old_ip" ]]; then
  logger "DDNS: No change ($CURRENT_IP)"
  exit 0
fi

record_identifier=$(echo "$record" | sed -E 's/.*"id":"([A-Za-z0-9_]+)".*/\1/')

update=$(curl -s -X PATCH \
  "https://api.cloudflare.com/client/v4/zones/$zone_identifier/dns_records/$record_identifier" \
  -H "X-Auth-Email: $auth_email" \
  -H "$auth_header $auth_key" \
  -H "Content-Type: application/json" \
  --data "{\"type\":\"A\",\"name\":\"$record_name\",\"content\":\"$CURRENT_IP\",\"ttl\":$ttl,\"proxied\":${proxy}}")

if [[ $update == *"\"success\":false"* ]]; then
  logger -s "DDNS: Update failed ($CURRENT_IP)"
  exit 1
fi

logger "DDNS: Updated to $CURRENT_IP"
exit 0