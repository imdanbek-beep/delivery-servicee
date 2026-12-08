-- 4.1 Все клиенты
SELECT * FROM customers;

-- 4.2 Только имя и телефон курьеров
SELECT full_name, phone FROM couriers;

-- 4.3 Экспресс-заказы
SELECT * FROM orders WHERE delivery_type = 'express';

-- 4.4 Заказы дороже 1000 тенге, сначала дорогие
SELECT order_id, description, total_price
FROM orders
WHERE total_price > 1000
ORDER BY total_price DESC;

-- 4.5 Курьеры с рейтингом от 4.5 до 5
SELECT full_name, rating
FROM couriers
WHERE rating BETWEEN 4.5 AND 5.0;

-- 4.6 Заказы в статусах new и assigned
SELECT order_id, status FROM orders WHERE status IN ('new', 'assigned');

-- 4.7 Клиенты, у которых имя начинается на букву А
SELECT full_name FROM customers WHERE full_name LIKE 'А%';

-- 4.8 Клиенты без email
SELECT full_name, phone FROM customers WHERE email IS NULL;

-- 4.9 Три самых дорогих заказа
SELECT order_id, total_price FROM orders ORDER BY total_price DESC LIMIT 3;

-- 4.10 Неразрешённые проблемы доставки
SELECT * FROM delivery_issues WHERE resolved = FALSE;