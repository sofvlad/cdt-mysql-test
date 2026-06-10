SET NAMES utf8mb4;
SET CHARACTER SET utf8mb4;

DROP DATABASE IF EXISTS shop;
CREATE DATABASE shop CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE shop;

CREATE TABLE clients (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(255) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE merchandise (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    price DECIMAL(10, 2) NOT NULL -- Для рассчёта суммы заказов
) ENGINE=InnoDB;

CREATE TABLE orders (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    item_id INT UNSIGNED NOT NULL,
    customer_id INT UNSIGNED NOT NULL,
    comment TEXT,
    status ENUM('new', 'complete') NOT NULL DEFAULT 'new',
    order_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_orders_item
        FOREIGN KEY (item_id) REFERENCES merchandise(id)
            ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_orders_customer
        FOREIGN KEY (customer_id) REFERENCES clients(id)
            ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Используется в запросе A - фильтр по дате + клиент
CREATE INDEX idx_orders_customer_date ON orders(customer_id, order_date);
-- Позволяет выполнить запрос B БЕЗ обращения к таблице orders
CREATE INDEX idx_orders_customer_covering ON orders(customer_id, id);
-- Используется в запросах D - фильтр по status
CREATE INDEX idx_orders_item_status ON orders(item_id, status);
--  Ускоряет оба JOIN в одном индексе в запросе C (можно убрать, если запрос C не очень частый и нагруженный)
CREATE INDEX idx_orders_customer_item ON orders(customer_id, item_id);

INSERT INTO clients (id, name) VALUES
    (1, 'Иван'),
    (2, 'Петр'),
    (3, 'Сергей'),
    (4, 'Анна'),
    (5, 'Василий'),
    (6, 'Мария'),
    (7, 'Михаил'),
    (8, 'Владимир'),
    (9, 'Андрей'),
    (10, 'Степан'),
    (11, 'Александр'),
    (12, 'Антон'),
    (13, 'Валерия'),
    (14, 'Светлана'),
    (15, 'Илья'),
    (16, 'Дмитрий'),
    (17, 'Екатерина'),
    (18, 'Николай'),
    (19, 'Ольга'),
    (20, 'Татьяна'),
    (21, 'Юрий'),
    (22, 'Кирилл'),
    (23, 'Евгений'),
    (24, 'Артур'),
    (25, 'Глеб'),
    (26, 'Роман'),
    (27, 'Денис'),
    (28, 'Максим'),
    (29, 'Игорь'),
    (30, 'Павел'),
    (31, 'Леонид'),
    (32, 'Яна'),
    (33, 'Алина'),
    (34, 'Вероника'),
    (35, 'Ксения'),
    (36, 'Полина'),
    (37, 'Дарья'),
    (38, 'Виктория'),
    (39, 'Наталья'),
    (40, 'Людмила'),
    (41, 'Григорий'),
    (42, 'Станислав'),
    (43, 'Олег'),
    (44, 'Виктор'),
    (45, 'Руслан'),
    (46, 'Тимур'),
    (47, 'Захар'),
    (48, 'Матвей'),
    (49, 'Фёдор'),
    (50, 'Борис');

INSERT INTO merchandise (id, name, price) VALUES
    (1, 'Книга', 500.00),
    (2, 'Стол', 7000.00),
    (3, 'Ноутбук', 85000.00),
    (4, 'Спорттовар', 2500.00),
    (5, 'Смартфон', 60000.00),
    (6, 'Наушники', 8000.00),
    (7, 'Клавиатура', 3000.00),
    (8, 'Мышь', 1500.00),
    (9, 'Монитор', 20000.00),
    (10, 'Принтер', 12000.00);

INSERT INTO orders (item_id, customer_id, status, order_date) VALUES
    (1, 1, 'new', '2026-06-10 00:00:00'),
    (2, 2, 'complete', '2026-06-02 00:00:00'),
    (10, 3, 'new', '2026-06-09 00:00:00'),
    (1, 3, 'complete', '2026-06-08 00:00:00'),
    (4, 4, 'complete', '2026-06-04 00:00:00'),
    (2, 11, 'complete', '2026-06-10 12:00:00'),
    (3, 11, 'complete', '2026-06-10 12:00:00'),
    (2, 12, 'new', '2026-06-08 09:00:00'),
    (1, 13, 'complete', '2026-05-25 14:00:00'),
    (7, 14, 'new', '2026-06-09 16:00:00'),
    (8, 15, 'complete', '2026-06-02 11:00:00'),
    (9, 16, 'complete', '2026-06-08 18:00:00'),
    (6, 18, 'complete', '2026-06-08 13:00:00'),
    (4, 19, 'complete', '2026-05-30 15:00:00'),
    (3, 20, 'new', '2026-06-10 12:00:00'),
    (7, 20, 'new', '2026-06-09 11:00:00'),
    (2, 22, 'complete', '2026-06-03 19:00:00'),
    (1, 23, 'new', '2026-06-09 10:30:00'),
    (9, 16, 'complete', '2026-06-02 18:00:00'),
    (5, 16, 'complete', '2026-06-04 18:00:00'),
    (9, 16, 'complete', '2026-06-08 18:00:00'),
    (7, 24, 'complete', '2026-06-01 09:45:00'),
    (9, 25, 'complete', '2026-05-29 20:00:00'),
    (6, 27, 'complete', '2026-06-02 16:20:00'),
    (4, 28, 'complete', '2026-06-05 11:10:00'),
    (8, 29, 'new', '2026-06-09 13:00:00'),
    (4, 30, 'complete', '2026-06-01 08:00:00'),
    (2, 32, 'new', '2026-06-10 09:15:00'),
    (1, 33, 'complete', '2026-06-08 12:45:00'),
    (7, 34, 'complete', '2026-06-06 17:30:00'),
    (9, 35, 'new', '2026-06-09 18:00:00'),
    (6, 37, 'complete', '2026-06-02 22:00:00'),
    (4, 38, 'new', '2026-06-10 06:30:00'),
    (8, 39, 'complete', '2026-05-27 15:00:00');