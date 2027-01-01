#!/usr/bin/env bash
# Launch one throwaway MySQL database and serve only the active app files.
set -euo pipefail
cd "$(dirname "$0")/.."
for tool in docker php curl; do command -v "$tool" >/dev/null || { echo "Missing $tool"; exit 1; }; done
php -r 'exit(extension_loaded("mysqli") ? 0 : 1);' || { echo "Enable PHP mysqli."; exit 1; }
mode=${1:-serve}
case "$mode" in
    serve) ;;
    --check) command -v jq >/dev/null ;;
    *) echo "Usage: bash demo/run.sh [--check]"; exit 2 ;;
esac

work=$(mktemp -d)
db=""
server=""
cleanup() {
    if [[ -n "$server" ]]; then kill "$server" 2>/dev/null || true; fi
    if [[ -n "$db" ]]; then docker rm -fv "$db" >/dev/null || true; fi
    rm -rf -- "$work"
}
trap cleanup EXIT
trap 'exit 130' INT TERM

secret() { php -r 'echo bin2hex(random_bytes(12));'; }
export MYSQL_DATABASE=group4_demo MYSQL_USER=demo
MYSQL_PASSWORD=$(secret)
export MYSQL_PASSWORD
db=$(docker run -d --publish 127.0.0.1::3306 -e MYSQL_RANDOM_ROOT_PASSWORD=yes \
    -e MYSQL_DATABASE -e MYSQL_USER -e MYSQL_PASSWORD mysql:8.4)
run_sql() {
    docker exec -i "$db" sh -c 'MYSQL_PWD="$MYSQL_PASSWORD" mysql --protocol=tcp -h127.0.0.1 -u"$MYSQL_USER" "$MYSQL_DATABASE"'
}
for attempt in {1..90}; do
    if run_sql <<< 'SELECT 1' >/dev/null 2>&1; then break; fi
    sleep 1
done
run_sql < demo/schema.sql
binding=$(docker port "$db" 3306/tcp)
export DB_PORT="${binding##*:}" DB_HOST=127.0.0.1 DB_NAME="$MYSQL_DATABASE" DB_USER="$MYSQL_USER" DB_PASSWORD="$MYSQL_PASSWORD"
export DEMO_SENIOR_USERNAME=senior DEMO_SCM_USERNAME=supply
DEMO_SENIOR_PASSWORD=$(secret)
DEMO_SCM_PASSWORD=$(secret)
export DEMO_SENIOR_PASSWORD DEMO_SCM_PASSWORD
mkdir "$work/site"
cp index.php script.js style.css config.php ajax_handler_*.php "$work/site/"
url=http://127.0.0.1:8088
php -S 127.0.0.1:8088 -t "$work/site" > "$work/php.log" 2>&1 &
server=$!
for attempt in {1..20}; do
    kill -0 "$server" 2>/dev/null || { echo "PHP did not start. Check port 8088."; exit 1; }
    if curl -fs "$url/index.php" >/dev/null; then break; fi
    sleep 0.5
done
kill -0 "$server"
if [[ "$mode" == --check ]]; then
    bash demo/check.sh "$work"
else
    printf 'Open %s/index.php\nSenior Manager: senior / %s\nSupply Chain Manager: supply / %s\n' \
        "$url" "$DEMO_SENIOR_PASSWORD" "$DEMO_SCM_PASSWORD"
    echo "Ctrl+C stops the web server and discards the demo database."
    wait "$server"
fi
