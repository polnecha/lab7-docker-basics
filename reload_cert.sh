#!/usr/bin/env bash
set -euo pipefail

project_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
cert_dir="$project_dir/certs"
container="nginx-https"

if [[ "$(sudo docker inspect -f '{{.State.Running}}' "$container")" != "true" ]]; then
    echo "Сначала запусти контейнер $container." >&2
    exit 1
fi

umask 077
temp_dir="$(mktemp -d "$cert_dir/.renew.XXXXXX")"
trap 'rm -rf -- "$temp_dir"' EXIT

echo "=== Создаём новый сертификат и ключ ==="
openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
    -keyout "$temp_dir/server.key" \
    -out "$temp_dir/server.crt" \
    -subj '/C=RU/ST=Moscow/L=Moscow/O=DevOps/CN=localhost' \
    -addext 'subjectAltName=DNS:localhost,IP:127.0.0.1'

mv -f -- "$temp_dir/server.key" "$cert_dir/server.key"
mv -f -- "$temp_dir/server.crt" "$cert_dir/server.crt"

echo "=== Проверяем конфигурацию Nginx ==="
sudo docker exec "$container" nginx -t

echo "=== Отправляем Nginx команду reload ==="
sudo docker exec "$container" nginx -s reload

openssl x509 -in "$cert_dir/server.crt" -noout -serial -dates