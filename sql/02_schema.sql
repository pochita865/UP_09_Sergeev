CREATE SCHEMA IF NOT EXISTS sc;
SET search_path TO sc, public;

-- 1. Клиенты
CREATE TABLE sc.clients (
    client_id   SERIAL PRIMARY KEY,
    full_name   VARCHAR(150) NOT NULL,
    phone       VARCHAR(30)  NOT NULL UNIQUE,
    email       VARCHAR(150) UNIQUE,
    created_at  TIMESTAMP    NOT NULL DEFAULT NOW()
);

-- 2. Сотрудники
CREATE TABLE sc.employees (
    employee_id SERIAL PRIMARY KEY,
    full_name   VARCHAR(150) NOT NULL,
    position    VARCHAR(100) NOT NULL,
    phone       VARCHAR(30),
    hired_at    DATE NOT NULL DEFAULT CURRENT_DATE
);

-- 3. Устройства
CREATE TABLE sc.devices (
    device_id     SERIAL PRIMARY KEY,
    client_id     INT NOT NULL REFERENCES sc.clients(client_id) ON DELETE CASCADE,
    model_name    VARCHAR(100) NOT NULL,
    serial_number VARCHAR(100) NOT NULL UNIQUE,
    device_type   VARCHAR(50)  NOT NULL
);

-- 4. Услуги
CREATE TABLE sc.services (
    service_id    SERIAL PRIMARY KEY,
    name          VARCHAR(150) NOT NULL UNIQUE,
    current_price NUMERIC(10,2) NOT NULL CHECK (current_price > 0)
);

-- 5. Заказы
CREATE TABLE sc.orders (
    order_id        SERIAL PRIMARY KEY,
    device_id       INT NOT NULL REFERENCES sc.devices(device_id) ON DELETE RESTRICT,
    employee_id     INT REFERENCES sc.employees(employee_id) ON DELETE SET NULL,
    acceptance_date DATE NOT NULL DEFAULT CURRENT_DATE,
    planned_date    DATE,
    actual_date     DATE,
    status          VARCHAR(20) NOT NULL DEFAULT 'accepted' 
                    CHECK (status IN ('accepted','in_progress','completed','cancelled')),
    notes           TEXT,
    CONSTRAINT chk_planned_date CHECK (planned_date IS NULL OR planned_date >= acceptance_date),
    CONSTRAINT chk_actual_date  CHECK (actual_date  IS NULL OR actual_date  >= acceptance_date),
    CONSTRAINT chk_completed_has_date CHECK (status <> 'completed' OR actual_date IS NOT NULL)
);

-- 6. Позиции заказов (M:N)
CREATE TABLE sc.order_items (
    order_item_id   SERIAL PRIMARY KEY,
    order_id        INT NOT NULL REFERENCES sc.orders(order_id) ON DELETE CASCADE,
    service_id      INT NOT NULL REFERENCES sc.services(service_id) ON DELETE RESTRICT,
    quantity        INT NOT NULL DEFAULT 1 CHECK (quantity > 0),
    price_at_order  NUMERIC(10,2) NOT NULL CHECK (price_at_order >= 0),
    UNIQUE (order_id, service_id)
);

-- Базовые индексы на внешние ключи
CREATE INDEX idx_devices_client   ON sc.devices(client_id);
CREATE INDEX idx_orders_device    ON sc.orders(device_id);
CREATE INDEX idx_orders_employee  ON sc.orders(employee_id);
CREATE INDEX idx_items_order      ON sc.order_items(order_id);
CREATE INDEX idx_items_service    ON sc.order_items(service_id);