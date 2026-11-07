#!/bin/bash -x

# 1. Останавливаем и удаляем старый контейнер, если он есть
docker stop nginx-cont
docker rm nginx-cont

# 2. Собираем новый образ
docker build -t devops/nginx-server ./nginx

# 3. Создаем и запускаем новый контейнер
docker run -d --name nginx-cont -p 54321:80 \
    --restart unless-stopped \
    devops/nginx-server

# 4. Проверяем результат
echo "=== Список контейнеров ==="
docker ps -a
sleep 3
echo "=== Проверка через curl ==="
curl 127.0.0.1:54321
echo "=== Логи контейнера ==="
docker logs -n 5 nginx-cont