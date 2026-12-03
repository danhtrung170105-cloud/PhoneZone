#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
private=user-service/src/main/resources/privateKey.pem
public=user-service/src/main/resources/publicKey.pem
if [ -e "$private" ] || [ -e "$public" ]; then
  echo "JWT keys already exist. Move them aside before generating a new pair." >&2
  exit 1
fi
umask 077
openssl genpkey -algorithm RSA -pkeyopt rsa_keygen_bits:2048 -out "$private"
openssl pkey -in "$private" -pubout -out "$public"
for service in ai-service api-gateway order-service payment-service product-service; do
  cp "$public" "$service/src/main/resources/publicKey.pem"
done
echo "Generated local JWT keys. These files are excluded from Git."
