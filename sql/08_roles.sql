-- Создание ролей
CREATE ROLE sc_operator_sergeev LOGIN PASSWORD NULL;
CREATE ROLE sc_observer_sergeev LOGIN PASSWORD NULL;

GRANT CONNECT ON DATABASE service_center_db TO sc_operator_sergeev, sc_observer_sergeev;
GRANT USAGE ON SCHEMA sc TO sc_operator_sergeev, sc_observer_sergeev;

-- Только чтение
GRANT SELECT ON ALL TABLES IN SCHEMA sc TO sc_observer_sergeev;

-- Чтение + добавление/изменение
GRANT SELECT ON ALL TABLES IN SCHEMA sc TO sc_operator_sergeev;
GRANT INSERT, UPDATE ON sc.orders, sc.order_items TO sc_operator_sergeev;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA sc TO sc_operator_sergeev;

-- Очистка прав PUBLIC
REVOKE ALL ON SCHEMA sc FROM PUBLIC;
REVOKE ALL ON ALL TABLES IN SCHEMA sc FROM PUBLIC;
REVOKE ALL ON ALL SEQUENCES IN SCHEMA sc FROM PUBLIC;