#!/usr/bin/env bash

set -euo pipefail

DB_HOST="${DB_HOST:-127.0.0.1}"
DB_PORT="${DB_PORT:-3306}"
DB_DATABASE="${DB_DATABASE:-genbo}"
DB_USERNAME="${DB_USERNAME:-root}"
DB_PASSWORD="${DB_PASSWORD:-}"

export DB_HOST DB_PORT DB_DATABASE DB_USERNAME DB_PASSWORD

php -r '
$host = getenv("DB_HOST") ?: "127.0.0.1";
$port = getenv("DB_PORT") ?: "3306";
$database = getenv("DB_DATABASE") ?: "genbo";
$username = getenv("DB_USERNAME") ?: "root";
$password = getenv("DB_PASSWORD") ?: "";

$dsn = sprintf("mysql:host=%s;port=%s;charset=utf8mb4", $host, $port);
$pdo = new PDO($dsn, $username, $password, [
    PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
]);
$quotedDatabase = sprintf("`%s`", str_replace("`", "``", $database));
$sql = sprintf(
    "CREATE DATABASE IF NOT EXISTS %s CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci",
    $quotedDatabase
);
$pdo->exec($sql);
echo "Database ensured: {$database}\n";
'

php artisan config:clear
php artisan migrate
