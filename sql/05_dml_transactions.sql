SET search_path TO sc, public;

-- D01: создание заказа и позиций в одной транзакции
BEGIN;
INSERT INTO sc.orders(device_id, employee_id, acceptance_date, planned_date, status, notes)
VALUES (1, 1, CURRENT_DATE, CURRENT_DATE + 7, 'accepted', 'Тестовый заказ D01')
RETURNING order_id;  -- Запомните ID (например, 51)

-- Подставьте полученный order_id (например, 51)
INSERT INTO sc.order_items(order_id, service_id, quantity, price_at_order)
VALUES (51, 1, 1, 500.00), (51, 2, 1, 4500.00);
COMMIT;

-- D02: изменение статуса и связанных с завершением полей
UPDATE sc.orders
SET status = 'completed', actual_date = CURRENT_DATE
WHERE order_id = 51;

-- D03: удаление тестовой записи (каскадно удалятся и позиции)
DELETE FROM sc.orders WHERE order_id = 51;

-- D04: изменение с ROLLBACK
BEGIN;
UPDATE sc.orders SET status = 'cancelled' WHERE order_id = 2;
SELECT status FROM sc.orders WHERE order_id = 2; -- внутри транзакции 'cancelled'
ROLLBACK;
SELECT status FROM sc.orders WHERE order_id = 2; -- снова 'completed'