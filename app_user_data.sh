#!/bin/bash

sleep 20

cd /home/ubuntu
cd nodejs2-sparta-test-app-2025/app

export DB_HOST=mongodb://${db_ip}:27017/posts

sudo npm install
node seeds/seed.js
pm2 start app.js
