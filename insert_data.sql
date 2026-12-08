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