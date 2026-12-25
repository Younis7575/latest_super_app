#!/bin/zsh
# Asks for the two passwords you chose in the hosting panel and stores everything the pipeline needs as GitHub secrets.
# Nothing you type is shown. Your new admin and demo logins are written to live-login.txt, which git ignores.
set -euo pipefail
cd "$(dirname "$0")/.."
repo=Younis7575/latest_super_app
login=../live-login.txt
ask() { local v; printf '%s' "$1 " >&2; read -r v; printf '%s' "${v:-$2}"; }
hide() { local v=''; while [ -z "$v" ]; do printf '%s' "$1 " >&2; read -rs v; echo >&2; done; printf '%s' "$v"; }
old() { [ -f "$login" ] && sed -n "s/^$1: //p" "$login" | head -1 || true; }
new() { LC_ALL=C openssl rand -base64 48 | tr -dc 'A-Za-z0-9' | cut -c1-"$1"; }

db=$(ask 'Database name [creati31_superapp]:' creati31_superapp)
dbuser=$(ask 'Database user [creati31_superapp]:' creati31_superapp)
dbpass=$(hide 'Database password:')
ftpuser=$(ask 'FTP user [superapp@creativeitpark.org]:' superapp@creativeitpark.org)
ftppass=$(hide 'FTP password:')
[[ "$dbpass$ftppass" == *[\"\\\ ]* ]] && { echo 'Please use passwords without spaces, quotes and backslashes.'; exit 1; }

echo 'Checking the FTP login...'
curl -sS --fail --ssl-reqd -K <(printf 'user = "%s:%s"\n' "$ftpuser" "$ftppass") --max-time 40 "ftp://creativeitpark.org/" | grep -q public_html \
  || { echo 'The FTP login does not work, or its folder is not /domains/superapp.creativeitpark.org.'; exit 1; }

admin=$(old 'Admin email'); admin=${admin:-admin@superapp.creativeitpark.org}
adminpass=$(old 'Admin password'); adminpass=${adminpass:-$(new 18)}
demopass=$(old 'Demo password'); demopass=${demopass:-$(new 12)}
appkey=$(old 'App key'); appkey=${appkey:-base64:$(openssl rand -base64 32)}
val() { sed -n "s/^$1=//p" .env | head -1; }

umask 077
cat > "$login" <<T
Admin panel: https://superapp.creativeitpark.org/admin
Admin email: $admin
Admin password: $adminpass
Demo password: $demopass
App key: $appkey
T
gh secret set LIVE_ENV -R $repo <<T
APP_NAME="Super App"
APP_ENV=production
APP_KEY=$appkey
APP_DEBUG=false
APP_URL=https://superapp.creativeitpark.org
APP_TIMEZONE=Asia/Karachi
LOG_CHANNEL=daily
LOG_LEVEL=warning
DB_CONNECTION=mysql
DB_HOST=localhost
DB_DATABASE=$db
DB_USERNAME=$dbuser
DB_PASSWORD="${dbpass//\$/\\\$}"
SESSION_DRIVER=database
SESSION_SECURE_COOKIE=true
CACHE_STORE=database
QUEUE_CONNECTION=sync
FILESYSTEM_DISK=local
MAIL_MAILER=log
ADMIN_EMAIL=$admin
ADMIN_PASSWORD=$adminpass
SEED_DEMO=true
DEMO_PASSWORD=$demopass
GEMINI_API_KEY=$(val GEMINI_API_KEY)
ZOOM_ACCOUNT_ID=$(val ZOOM_ACCOUNT_ID)
ZOOM_CLIENT_ID=$(val ZOOM_CLIENT_ID)
ZOOM_CLIENT_SECRET=$(val ZOOM_CLIENT_SECRET)
T
printf '%s' "$ftpuser" | gh secret set FTP_USERNAME -R $repo
printf '%s' "$ftppass" | gh secret set FTP_PASSWORD -R $repo
new 48 | tr -d '\n' | gh secret set DEPLOY_KEY -R $repo
[ -f storage/app/private/firebase.json ] && gh secret set FIREBASE_JSON -R $repo < storage/app/private/firebase.json
gh variable set LIVE -R $repo --body 1
gh workflow run deploy.yml -R $repo --ref main
echo "Done, the first deploy has started. Your logins are in $(cd ..; pwd)/live-login.txt"
