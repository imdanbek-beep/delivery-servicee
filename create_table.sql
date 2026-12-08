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