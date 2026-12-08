-- Case 07: Delivery Service Management System
-- Автор: Tussupbayeva Dana
-- Агрегатные функции и группировка

-- =====================================================
-- 5. АГРЕГАТНЫЕ ФУНКЦИИ И ГРУППИРОВКА
-- =====================================================

-- 5.1 Общее количество заказов
SELECT COUNT(*) AS total_orders FROM orders;

-- 5.2 Сумма, средняя, минимальная и максимальная цена заказа
SELECT SUM(total_price) AS total_sum,
       AVG(total_price) AS avg_price,
       MIN(total_price) AS min_price,
       MAX(total_price) AS max_price
FROM orders;

-- 5.3 Количество заказов по статусам
SELECT status, COUNT(*) AS cnt
FROM orders
GROUP BY status;

-- 5.4 Количество заказов по типу доставки
SELECT delivery_type, COUNT(*) AS cnt, SUM(total_price) AS total
FROM orders
GROUP BY delivery_type;

-- 5.5 Сколько клиентов в каждой зоне (по адресам)
SELECT zone_id, COUNT(*) AS addresses_count
FROM customer_addresses
GROUP BY zone_id;

-- 5.6 Средняя оценка в отзывах
SELECT AVG(rating) AS avg_feedback FROM customer_feedback;

-- 5.7 Клиенты, сделавшие больше одного заказа
SELECT customer_id, COUNT(*) AS orders_count
FROM orders
GROUP BY customer_id
HAVING COUNT(*) > 1;

-- 5.8 Общая сумма оплаченных платежей по способам оплаты
SELECT method, SUM(amount) AS total_paid
FROM payments
WHERE status = 'paid'
GROUP BY method;