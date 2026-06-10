-- Запрос A: Клиенты без заказов за последние 7 дней
SELECT c.id, c.name
FROM clients c
WHERE NOT EXISTS (
    SELECT 1
    FROM orders o
    WHERE o.customer_id = c.id AND o.order_date >= NOW() - INTERVAL 7 DAY
);

-- Запрос B: Топ-5 клиентов по количеству заказов
SELECT c.id, c.name, COUNT(o.id) AS total_orders
FROM clients c
    JOIN orders o ON o.customer_id = c.id
GROUP BY c.id
ORDER BY total_orders DESC LIMIT 5;

-- Запрос C: Топ-10 клиентов по сумме заказов
SELECT c.id, c.name, SUM(m.price) AS total_sum
FROM clients c
    JOIN orders o ON o.customer_id = c.id
    JOIN merchandise m ON m.id = o.item_id
GROUP BY c.id
ORDER BY total_sum DESC LIMIT 10;

-- Запрос D: Товары без доставленных заказов
SELECT m.id, m.name
FROM merchandise m
WHERE NOT EXISTS (
    SELECT 1
    FROM orders o
    WHERE o.item_id = m.id AND o.status = 'complete'
);
