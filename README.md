# Тестовое задание

## Описание

Это тестовое задание для демонстрации работы с базой данных MySQL и PHP.

## Структура файлов

- `import.php` — скрипт импорта данных в базу данных
- `init.sql` — SQL-скрипт для инициализации базы данных (создание таблиц и начальные данные)
- `requests.sql` — файл с запросами

## Как запустить

### 1. Клонировать репозиторий

```bash
git clone https://github.com/sofvlad/cdt-mysql-test.git
cd cdt-mysql-test
```

### 2. Запустить MySQL контейнер

```bash
docker run -d --name mysql -e MYSQL_ROOT_PASSWORD=root -e MYSQL_DATABASE=shop -p 3336:3306 -v $(pwd)/init.sql:/docker-entrypoint-initdb.d/init.sql mysql:8.0
```

### 3. Импортировать данные

```bash
php import.php
```

## Примечания

- Порт MySQL: `3336` (хост) -> `3306` (контейнер)
- Имя базы данных: `shop`
