#!/usr/bin/env bash
# Called by run.sh --check with fresh local accounts and a temporary cookie directory.
set -euo pipefail
work=${1:?Run bash demo/run.sh --check}
url=http://127.0.0.1:8088
senior=ajax_handler_senior_managers.php
scm=ajax_handler_supply_chain_managers.php
login() {
    local status
    status=$(curl -sS -c "$work/$1.cookies" -o /dev/null -w '%{http_code}' \
        --data-urlencode "username=$1" --data-urlencode "password=$2" "$url/index.php?page=do_login")
    test "$status" = 302
}
post() {
    curl -fsS -b "$work/$1.cookies" -d "$3" "$url/$2"
}
login "$DEMO_SENIOR_USERNAME" "$DEMO_SENIOR_PASSWORD"
login "$DEMO_SCM_USERNAME" "$DEMO_SCM_PASSWORD"
post senior "$senior" action=get_network_overview |
    jq -e '.success and .data.totalCompanies==4 and .data.totalConnections==4 and .data.avgNetworkHealth==80'
post senior "$senior" action=top_distributors_by_volume |
    jq -e '.success and .data[0].CompanyName=="Demo Transit" and .data[0].totalShipped==200'
post senior "$senior" action=distributors_by_delay |
    jq -e '.success and .data[0].AvgDelayDays==1'
post supply "$scm" action=alertsOngoingDisruptions |
    jq -e '.success and (.data.ongoingAlerts|length)==1 and .data.ongoingAlerts[0].Severity=="High"'
post supply "$scm" action=getDisruptionMetrics |
    jq -e '.success and .data=={"frequency":2,"openEvents":1,"avgResolutionDays":3}'
post supply "$scm" 'action=getDisruptionMetrics&start_date=2026-02-30' | jq -e '.success==false'
post supply "$scm" 'action=transactionsExamination&location=Toronto' |
    jq -e '.success and (.data.shipping|length)==3'
test "$(curl -sS -o /dev/null -w '%{http_code}' -b "$work/supply.cookies" -d action=get_network_overview "$url/$senior")" = 403
test "$(curl -sS -o /dev/null -w '%{http_code}' -b "$work/senior.cookies" -d action=getDisruptionMetrics "$url/$scm")" = 403
echo "Both dashboards match the synthetic shipment and disruption records."
