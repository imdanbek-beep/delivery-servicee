-- =====================================================
-- CASE 07: DELIVERY SERVICE MANAGEMENT SYSTEM (Жеткізу қызметі)
-- Автор: Tussupbayeva Dana
-- СУБД: PostgreSQL
-- Описание: городская курьерская и экспресс-доставка
-- =====================================================


-- =====================================================
-- 1. СОЗДАНИЕ ТАБЛИЦ (13 обязательных сущностей)
-- =====================================================

-- 1.1 Зоны доставки
CREATE TABLE delivery_zones (
    zone_id     SERIAL PRIMARY KEY,
    zone_name   VARCHAR(50) NOT NULL,
    city        VARCHAR(50) NOT NULL,
    center_lat  NUMERIC(9,6),
    center_lon  NUMERIC(9,6),
    radius_km   NUMERIC(5,1)
);

-- 1.2 Тарифы доставки (цена зависит от зоны)
CREATE TABLE delivery_prices (
    price_id      SERIAL PRIMARY KEY,
    zone_id       INT NOT NULL REFERENCES delivery_zones(zone_id),
    base_price    NUMERIC(8,2) NOT NULL,   -- базовая цена, тенге
    price_per_km  NUMERIC(8,2) NOT NULL,   -- цена за 1 км
    express_extra NUMERIC(8,2) DEFAULT 0   -- надбавка за экспресс
);

-- 1.3 Клиенты
CREATE TABLE customers (
    customer_id   SERIAL PRIMARY KEY,
    full_name     VARCHAR(100) NOT NULL,
    phone         VARCHAR(20) NOT NULL UNIQUE,
    email         VARCHAR(100),
    registered_at DATE DEFAULT CURRENT_DATE
);

-- 1.4 Адреса клиентов
CREATE TABLE customer_addresses (
    address_id  SERIAL PRIMARY KEY,
    customer_id INT NOT NULL REFERENCES customers(customer_id),
    zone_id     INT NOT NULL REFERENCES delivery_zones(zone_id),
    street      VARCHAR(100) NOT NULL,
    house       VARCHAR(10) NOT NULL,
    latitude    NUMERIC(9,6),
    longitude   NUMERIC(9,6)
);

-- 1.5 Транспорт
CREATE TABLE vehicles (
    vehicle_id   SERIAL PRIMARY KEY,
    vehicle_type VARCHAR(30) NOT NULL,     -- bike, scooter, car, van
    plate_number VARCHAR(15),
    capacity_kg  NUMERIC(6,1)
);

-- 1.6 Курьеры
CREATE TABLE couriers (
    courier_id SERIAL PRIMARY KEY,
    full_name  VARCHAR(100) NOT NULL,
    phone      VARCHAR(20) NOT NULL UNIQUE,
    vehicle_id INT REFERENCES vehicles(vehicle_id),
    rating     NUMERIC(2,1) DEFAULT 5.0,
    status     VARCHAR(20) DEFAULT 'free'  -- free, busy, off
);

-- 1.7 Смены курьеров
CREATE TABLE courier_shifts (
    shift_id   SERIAL PRIMARY KEY,
    courier_id INT NOT NULL REFERENCES couriers(courier_id),
    zone_id    INT NOT NULL REFERENCES delivery_zones(zone_id),
    shift_date DATE NOT NULL,
    start_time TIME NOT NULL,
    end_time   TIME NOT NULL
);

-- 1.8 Заказы
CREATE TABLE orders (
    order_id      SERIAL PRIMARY KEY,
    customer_id   INT NOT NULL REFERENCES customers(customer_id),
    address_id    INT NOT NULL REFERENCES customer_addresses(address_id),
    order_date    TIMESTAMP NOT NULL,
    description   VARCHAR(200),
    weight_kg     NUMERIC(5,1),
    delivery_type VARCHAR(10) NOT NULL,    -- city / express
    status        VARCHAR(20) NOT NULL,    -- new, assigned, in_transit, delivered
    total_price   NUMERIC(10,2)
);

-- 1.9 Доставки (какой курьер везёт какой заказ)
CREATE TABLE deliveries (
    delivery_id  SERIAL PRIMARY KEY,
    order_id     INT NOT NULL REFERENCES orders(order_id),
    courier_id   INT NOT NULL REFERENCES couriers(courier_id),
    assigned_at  TIMESTAMP NOT NULL,
    delivered_at TIMESTAMP,
    distance_km  NUMERIC(5,1),
    status       VARCHAR(20) NOT NULL
);

-- 1.10 История статусов доставки
CREATE TABLE delivery_status_history (
    history_id  SERIAL PRIMARY KEY,
    delivery_id INT NOT NULL REFERENCES deliveries(delivery_id),
    status      VARCHAR(20) NOT NULL,
    changed_at  TIMESTAMP NOT NULL
);

-- 1.11 Платежи
CREATE TABLE payments (
    payment_id SERIAL PRIMARY KEY,
    order_id   INT NOT NULL REFERENCES orders(order_id),
    amount     NUMERIC(10,2) NOT NULL,
    method     VARCHAR(20) NOT NULL,       -- card, cash, kaspi
    status     VARCHAR(20) NOT NULL,       -- paid, pending
    paid_at    TIMESTAMP
);

-- 1.12 Отзывы клиентов (рейтинг)
CREATE TABLE customer_feedback (
    feedback_id SERIAL PRIMARY KEY,
    order_id    INT NOT NULL REFERENCES orders(order_id),
    courier_id  INT NOT NULL REFERENCES couriers(courier_id),
    rating      INT NOT NULL CHECK (rating BETWEEN 1 AND 5),
    comment     VARCHAR(200),
    created_at  TIMESTAMP DEFAULT NOW()
);

-- 1.13 Проблемы при доставке
CREATE TABLE delivery_issues (
    issue_id    SERIAL PRIMARY KEY,
    delivery_id INT NOT NULL REFERENCES deliveries(delivery_id),
    issue_type  VARCHAR(30) NOT NULL,      -- delay, wrong_address, damaged
    description VARCHAR(200),
    created_at  TIMESTAMP DEFAULT NOW(),
    resolved    BOOLEAN DEFAULT FALSE
);


-- =====================================================
-- 2. ЗАПОЛНЕНИЕ ТАБЛИЦ ДАННЫМИ
-- =====================================================

INSERT INTO delivery_zones (zone_id, zone_name, city, center_lat, center_lon, radius_km) VALUES
(1, 'Центр',          'Алматы', 43.238949, 76.889709, 5.0),
(2, 'Медеуский',      'Алматы', 43.230000, 76.960000, 6.0),
(3, 'Алатауский',     'Алматы', 43.280000, 76.850000, 8.0),
(4, 'Есильский',      'Астана', 51.128200, 71.430400, 7.0);

INSERT INTO delivery_prices (price_id, zone_id, base_price, price_per_km, express_extra) VALUES
(1, 1, 500.00, 100.00, 500.00),
(2, 2, 600.00, 120.00, 600.00),
(3, 3, 700.00, 130.00, 700.00),
(4, 4, 600.00, 110.00, 500.00);

INSERT INTO customers (customer_id, full_name, phone, email, registered_at) VALUES
(1, 'Аскар Нургалиев',   '+77011112233', 'askar@mail.kz',  '2026-01-10'),
(2, 'Мадина Сейтова',    '+77022223344', 'madina@mail.kz', '2026-02-15'),
(3, 'Данияр Ахметов',    '+77033334455', 'daniyar@mail.kz','2026-03-05'),
(4, 'Айгерим Бекова',    '+77044445566', 'aigerim@mail.kz','2026-04-20'),
(5, 'Ерлан Жумабаев',    '+77055556677', NULL,             '2026-05-12'),
(6, 'Томирис Касымова',  '+77066667788', 'tomiris@mail.kz','2026-06-01');

INSERT INTO customer_addresses (address_id, customer_id, zone_id, street, house, latitude, longitude) VALUES
(1, 1, 1, 'Абая',          '25',  43.240100, 76.915200),
(2, 2, 2, 'Жандосова',     '58',  43.225500, 76.935800),
(3, 3, 3, 'Рыскулова',     '102', 43.275300, 76.842100),
(4, 4, 1, 'Достык',        '14',  43.238000, 76.957000),
(5, 5, 4, 'Кабанбай батыра','7',  51.130500, 71.428900),
(6, 6, 2, 'Аль-Фараби',    '77',  43.218000, 76.928000);

INSERT INTO vehicles (vehicle_id, vehicle_type, plate_number, capacity_kg) VALUES
(1, 'bike',    NULL,       10.0),
(2, 'scooter', '123ABC02', 20.0),
(3, 'car',     '456DEF02', 150.0),
(4, 'van',     '789GHI02', 800.0);

INSERT INTO couriers (courier_id, full_name, phone, vehicle_id, rating, status) VALUES
(1, 'Нурлан Оспанов',    '+77071000001', 1, 4.8, 'free'),
(2, 'Бауыржан Тлеуов',   '+77071000002', 2, 4.5, 'busy'),
(3, 'Жандос Алимов',     '+77071000003', 3, 4.9, 'busy'),
(4, 'Серик Мукашев',     '+77071000004', 4, 4.2, 'free');

INSERT INTO courier_shifts (shift_id, courier_id, zone_id, shift_date, start_time, end_time) VALUES
(1, 1, 1, '2026-11-20', '09:00', '18:00'),
(2, 2, 2, '2026-11-20', '10:00', '19:00'),
(3, 3, 3, '2026-11-21', '08:00', '17:00'),
(4, 1, 1, '2026-11-21', '09:00', '18:00'),
(5, 4, 4, '2026-11-22', '09:00', '18:00'),
(6, 2, 2, '2026-11-23', '12:00', '21:00');

INSERT INTO orders (order_id, customer_id, address_id, order_date, description, weight_kg, delivery_type, status, total_price) VALUES
(1, 1, 1, '2026-11-20 10:00', 'Документы',    0.5, 'express', 'delivered',  1500.00),
(2, 2, 2, '2026-11-20 12:30', 'Одежда',       2.0, 'city',    'delivered',  1000.00),
(3, 3, 3, '2026-11-21 09:15', 'Электроника',  3.5, 'express', 'delivered',  2200.00),
(4, 4, 4, '2026-11-21 14:00', 'Подарок',      1.2, 'city',    'delivered',   900.00),
(5, 5, 5, '2026-11-22 11:00', 'Книги',        4.0, 'city',    'delivered',  1100.00),
(6, 1, 1, '2026-11-23 16:45', 'Цветы',        1.0, 'express', 'in_transit', 1800.00),
(7, 6, 6, '2026-11-24 10:20', 'Продукты',     5.0, 'city',    'assigned',   1200.00),
(8, 2, 2, '2026-11-25 18:00', 'Документы',    0.3, 'express', 'new',        1400.00);

INSERT INTO deliveries (delivery_id, order_id, courier_id, assigned_at, delivered_at, distance_km, status) VALUES
(1, 1, 1, '2026-11-20 10:05', '2026-11-20 10:40', 6.5, 'delivered'),
(2, 2, 2, '2026-11-20 12:40', '2026-11-20 13:50', 4.0, 'delivered'),
(3, 3, 3, '2026-11-21 09:20', '2026-11-21 10:05', 9.0, 'delivered'),
(4, 4, 1, '2026-11-21 14:10', '2026-11-21 15:20', 3.5, 'delivered'),
(5, 5, 4, '2026-11-22 11:10', '2026-11-22 12:30', 7.0, 'delivered'),
(6, 6, 2, '2026-11-23 16:50', NULL,               5.0, 'in_transit'),
(7, 7, 3, '2026-11-24 10:30', NULL,               8.0, 'assigned');

INSERT INTO delivery_status_history (history_id, delivery_id, status, changed_at) VALUES
(1,  1, 'assigned',   '2026-11-20 10:05'),
(2,  1, 'in_transit', '2026-11-20 10:15'),
(3,  1, 'delivered',  '2026-11-20 10:40'),
(4,  2, 'assigned',   '2026-11-20 12:40'),
(5,  2, 'in_transit', '2026-11-20 12:55'),
(6,  2, 'delivered',  '2026-11-20 13:50'),
(7,  3, 'assigned',   '2026-11-21 09:20'),
(8,  3, 'in_transit', '2026-11-21 09:30'),
(9,  3, 'delivered',  '2026-11-21 10:05'),
(10, 4, 'assigned',   '2026-11-21 14:10'),
(11, 4, 'in_transit', '2026-11-21 14:25'),
(12, 4, 'delivered',  '2026-11-21 15:20'),
(13, 5, 'assigned',   '2026-11-22 11:10'),
(14, 5, 'in_transit', '2026-11-22 11:30'),
(15, 5, 'delivered',  '2026-11-22 12:30'),
(16, 6, 'assigned',   '2026-11-23 16:50'),
(17, 6, 'in_transit', '2026-11-23 17:00'),
(18, 7, 'assigned',   '2026-11-24 10:30');

INSERT INTO payments (payment_id, order_id, amount, method, status, paid_at) VALUES
(1, 1, 1500.00, 'card',  'paid',    '2026-11-20 10:01'),
(2, 2, 1000.00, 'cash',  'paid',    '2026-11-20 13:50'),
(3, 3, 2200.00, 'kaspi', 'paid',    '2026-11-21 09:16'),
(4, 4,  900.00, 'cash',  'paid',    '2026-11-21 15:20'),
(5, 5, 1100.00, 'kaspi', 'paid',    '2026-11-22 11:01'),
(6, 6, 1800.00, 'card',  'paid',    '2026-11-23 16:46'),
(7, 7, 1200.00, 'cash',  'pending', NULL);

INSERT INTO customer_feedback (feedback_id, order_id, courier_id, rating, comment, created_at) VALUES
(1, 1, 1, 5, 'Очень быстро',            '2026-11-20 11:00'),
(2, 2, 2, 3, 'Немного опоздал',         '2026-11-20 14:10'),
(3, 3, 3, 5, 'Всё отлично',             '2026-11-21 10:30'),
(4, 4, 1, 4, 'Хорошо',                  '2026-11-21 15:40'),
(5, 5, 4, 4, 'Нормально, но долго',     '2026-11-22 13:00');

INSERT INTO delivery_issues (issue_id, delivery_id, issue_type, description, created_at, resolved) VALUES
(1, 2, 'delay',         'Пробки на Жандосова',          '2026-11-20 13:20', TRUE),
(2, 5, 'wrong_address', 'Клиент указал неверный подъезд','2026-11-22 12:00', TRUE),
(3, 6, 'delay',         'Курьер задерживается',         '2026-11-23 17:40', FALSE);


-- =====================================================
-- 3. БИЗНЕС-ФУНКЦИИ
-- =====================================================

-- 3.1 Тапсырыс қабылдау: принятие нового заказа
INSERT INTO orders (order_id, customer_id, address_id, order_date, description, weight_kg, delivery_type, status, total_price)
VALUES (9, 3, 3, '2026-11-26 09:00', 'Ноутбук', 2.5, 'express', 'new', 0);

-- 3.2 Курьер тағайындау: назначение курьера на заказ 9
INSERT INTO deliveries (delivery_id, order_id, courier_id, assigned_at, distance_km, status)
VALUES (8, 9, 1, '2026-11-26 09:05', 6.0, 'assigned');

UPDATE couriers SET status = 'busy' WHERE courier_id = 1;
UPDATE orders   SET status = 'assigned' WHERE order_id = 9;

-- 3.3 Баға есептеу (GPS-аймақ бойынша): цена = база + км * цена за км + экспресс
-- для заказа 9 (зона 3, 6 км, экспресс)
UPDATE orders
SET total_price = 700 + 6.0 * 130 + 700
WHERE order_id = 9;

-- 3.4 Жеткізу статусын жаңарту: обновление статуса доставки
UPDATE deliveries SET status = 'in_transit' WHERE delivery_id = 8;
UPDATE orders     SET status = 'in_transit' WHERE order_id = 9;

INSERT INTO delivery_status_history (history_id, delivery_id, status, changed_at) VALUES
(19, 8, 'assigned',   '2026-11-26 09:05'),
(20, 8, 'in_transit', '2026-11-26 09:20');

-- 3.5 Рейтинг жинау: клиент оставляет отзыв, обновляем рейтинг курьера
INSERT INTO customer_feedback (feedback_id, order_id, courier_id, rating, comment)
VALUES (6, 1, 1, 5, 'Спасибо!');

UPDATE couriers
SET rating = 4.9
WHERE courier_id = 1;

-- 3.6 Удаление: убираем тестовую запись
DELETE FROM delivery_issues WHERE issue_id = 3 AND resolved = FALSE;


-- =====================================================
-- 4. ПРОСТЫЕ ЗАПРОСЫ SELECT
-- =====================================================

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


-- =====================================================
-- 6. ЗАПРОСЫ С JOIN
-- =====================================================

-- 6.1 Заказы с именем клиента
SELECT o.order_id, c.full_name, o.description, o.total_price
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id;

-- 6.2 Доставки с именем курьера
SELECT d.delivery_id, d.order_id, c.full_name AS courier, d.status
FROM deliveries d
JOIN couriers c ON d.courier_id = c.courier_id;

-- 6.3 Курьеры и их транспорт
SELECT c.full_name, v.vehicle_type, v.plate_number
FROM couriers c
JOIN vehicles v ON c.vehicle_id = v.vehicle_id;

-- 6.4 Адреса клиентов с названием зоны
SELECT cu.full_name, a.street, a.house, z.zone_name, z.city
FROM customer_addresses a
JOIN customers cu ON a.customer_id = cu.customer_id
JOIN delivery_zones z ON a.zone_id = z.zone_id;

-- 6.5 Все заказы, даже если доставка ещё не назначена (LEFT JOIN)
SELECT o.order_id, o.status, d.courier_id
FROM orders o
LEFT JOIN deliveries d ON o.order_id = d.order_id;

-- 6.6 Заказы, на которые ещё не назначен курьер
SELECT o.order_id, o.description
FROM orders o
LEFT JOIN deliveries d ON o.order_id = d.order_id
WHERE d.delivery_id IS NULL;

-- 6.7 Заказы и платежи
SELECT o.order_id, p.amount, p.method, p.status
FROM orders o
JOIN payments p ON o.order_id = p.order_id;

-- 6.8 Отзывы с именем курьера
SELECT cf.feedback_id, c.full_name AS courier, cf.rating, cf.comment
FROM customer_feedback cf
JOIN couriers c ON cf.courier_id = c.courier_id;

-- 6.9 Проблемы доставки с номером заказа и курьером
SELECT i.issue_id, i.issue_type, d.order_id, c.full_name AS courier
FROM delivery_issues i
JOIN deliveries d ON i.delivery_id = d.delivery_id
JOIN couriers c ON d.courier_id = c.courier_id;

-- 6.10 Расчёт цены доставки по тарифу зоны (база + км * цена за км)
SELECT o.order_id, z.zone_name, d.distance_km,
       p.base_price + d.distance_km * p.price_per_km AS calc_price
FROM orders o
JOIN deliveries d ON o.order_id = d.order_id
JOIN customer_addresses a ON o.address_id = a.address_id
JOIN delivery_zones z ON a.zone_id = z.zone_id
JOIN delivery_prices p ON z.zone_id = p.zone_id;


-- =====================================================
-- 7. АНАЛИТИКАЛЫҚ ЕСЕПТЕР (JOIN + GROUP BY)
-- =====================================================

-- 7.1 Орташа жеткізу уақыты: средняя время доставки (в минутах)
SELECT AVG(EXTRACT(EPOCH FROM (delivered_at - assigned_at)) / 60) AS avg_minutes
FROM deliveries
WHERE delivered_at IS NOT NULL;

-- 7.2 Средняя время доставки по каждому курьеру
SELECT c.full_name,
       COUNT(*) AS deliveries_count,
       AVG(EXTRACT(EPOCH FROM (d.delivered_at - d.assigned_at)) / 60) AS avg_minutes
FROM deliveries d
JOIN couriers c ON d.courier_id = c.courier_id
WHERE d.delivered_at IS NOT NULL
GROUP BY c.full_name;

-- 7.3 Ең белсенді курьерлер: самые активные курьеры (по числу доставок)
SELECT c.full_name, COUNT(d.delivery_id) AS deliveries_count
FROM couriers c
JOIN deliveries d ON c.courier_id = d.courier_id
GROUP BY c.full_name
ORDER BY deliveries_count DESC;

-- 7.4 Лучшие курьеры по среднему рейтингу из отзывов
SELECT c.full_name, AVG(cf.rating) AS avg_rating, COUNT(*) AS feedback_count
FROM customer_feedback cf
JOIN couriers c ON cf.courier_id = c.courier_id
GROUP BY c.full_name
ORDER BY avg_rating DESC;

-- 7.5 Кешіктірілген тапсырыстар пайызы: доля задержанных заказов
-- (задержка = доставка дольше 60 минут)
SELECT COUNT(*) AS total_delivered,
       SUM(CASE WHEN EXTRACT(EPOCH FROM (delivered_at - assigned_at)) / 60 > 60
                THEN 1 ELSE 0 END) AS delayed,
       ROUND(100.0 * SUM(CASE WHEN EXTRACT(EPOCH FROM (delivered_at - assigned_at)) / 60 > 60
                              THEN 1 ELSE 0 END) / COUNT(*), 1) AS delayed_percent
FROM deliveries
WHERE delivered_at IS NOT NULL;

-- 7.6 Аймақтық сұраныс: спрос по зонам (количество заказов и выручка)
SELECT z.zone_name, z.city,
       COUNT(o.order_id) AS orders_count,
       SUM(o.total_price) AS revenue
FROM orders o
JOIN customer_addresses a ON o.address_id = a.address_id
JOIN delivery_zones z ON a.zone_id = z.zone_id
GROUP BY z.zone_name, z.city
ORDER BY orders_count DESC;

-- 7.7 Выручка по способам оплаты (только оплаченные)
SELECT p.method, COUNT(*) AS payments_count, SUM(p.amount) AS total
FROM payments p
JOIN orders o ON p.order_id = o.order_id
WHERE p.status = 'paid'
GROUP BY p.method;

-- 7.8 Количество проблем по типам
SELECT issue_type, COUNT(*) AS cnt
FROM delivery_issues
GROUP BY issue_type;