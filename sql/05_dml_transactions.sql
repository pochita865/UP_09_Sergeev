SET search_path TO sc, public;

-- D01: создание заказа и позиций в одной транзакции
BEGIN;

INSERT INTO sc.orders(device_id, employee_id, acceptance_date, planned_date, status, notes)
VALUES (1, 1, CURRENT_DATE, CURRENT_DATE + 7, 'accepted', 'Тестовый заказ D01')
RETURNING order_id;

INSERT INTO sc.order_items(order_id, service_id, quantity, price_at_order)
SELECT order_id, 1, 1, 500.00 FROM sc.orders WHERE notes = 'Тестовый заказ D01'
UNION ALL
SELECT order_id, 2, 1, 4500.00 FROM sc.orders WHERE notes = 'Тестовый заказ D01';

COMMIT;

-- D02: изменение статуса и связанных с завершением полей
UPDATE sc.orders
SET status = 'completed', actual_date = CURRENT_DATE
WHERE notes = 'Тестовый заказ D01';

-- D03: удаление тестовой записи (каскадно удалятся и позиции)
DELETE FROM sc.orders WHERE notes = 'Тестовый заказ D01';

-- D04: изменение с ROLLBACK
BEGIN;
UPDATE sc.orders SET status = 'cancelled' WHERE order_id = 2;
SELECT status FROM sc.orders WHERE order_id = 2; -- cancelled
ROLLBACK;
SELECT status FROM sc.orders WHERE order_id = 2; -- completed