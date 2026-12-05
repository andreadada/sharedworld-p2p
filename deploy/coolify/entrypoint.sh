#!/bin/sh
set -eu
umask 077
: "${SW_PUBLIC_BASE_URL:?Set SW_PUBLIC_BASE_URL to the public HTTPS origin}"
case "$SW_PUBLIC_BASE_URL" in https://*) ;; *) echo "SW_PUBLIC_BASE_URL must use HTTPS" >&2; exit 1;; esac
: "${SW_ACTIVE_STORAGE_PROVIDER:=r2}"
export SW_ACTIVE_STORAGE_PROVIDER
case "$SW_ACTIVE_STORAGE_PROVIDER" in
  r2)
    if [ -n "${SW_GOOGLE_OAUTH_CLIENT_ID:-}" ] || [ -n "${SW_GOOGLE_OAUTH_CLIENT_SECRET:-}" ]; then
        : "${SW_GOOGLE_OAUTH_CLIENT_ID:?Google OAuth client ID required}"
        : "${SW_GOOGLE_OAUTH_CLIENT_SECRET:?Google OAuth client secret required}"
        : "${SW_GOOGLE_OAUTH_REDIRECT_URI:=${SW_PUBLIC_BASE_URL%/}/storage/google/callback}"
        export SW_GOOGLE_OAUTH_REDIRECT_URI
    fi ;;

  google-drive)
    : "${SW_GOOGLE_OAUTH_CLIENT_ID:?Google OAuth client ID required}"
    : "${SW_GOOGLE_OAUTH_CLIENT_SECRET:?Google OAuth client secret required}"
    : "${SW_GOOGLE_OAUTH_REDIRECT_URI:=${SW_PUBLIC_BASE_URL%/}/storage/google/callback}"
    export SW_GOOGLE_OAUTH_REDIRECT_URI ;;
  *) echo "Use r2 (local disk) or google-drive as the default; S3 is linked per world." >&2; exit 1 ;;
esac
for flag in SW_ALLOW_DEV_AUTH SW_ALLOW_DEV_GOOGLE_OAUTH SW_ALLOW_DEV_INSECURE_E4MC SW_TEST_ROUTES SW_DEV_PROFILE SW_INTEGRATION SW_ALLOW_INSECURE_S3_ENDPOINT; do
    eval "value=\${$flag:-false}"
    case "$value" in false|0|"") ;; *) echo "$flag must be disabled in production" >&2; exit 1;; esac
done
mkdir -p /data/blobs
if [ ! -s /data/master.key ]; then
    openssl rand -base64 32 > /data/master.key.tmp
    mv /data/master.key.tmp /data/master.key
fi
if [ -z "${SW_SIGNING_SECRET:-}" ]; then
    if [ ! -s /data/signing.secret ]; then
        openssl rand -hex 32 > /data/signing.secret.tmp
        mv /data/signing.secret.tmp /data/signing.secret
    fi
    SW_SIGNING_SECRET="$(cat /data/signing.secret)"
    export SW_SIGNING_SECRET
fi
export SW_MASTER_KEY_FILE=/data/master.key
exec /usr/local/bin/swcore "$@"
