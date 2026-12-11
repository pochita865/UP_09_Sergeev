SET search_path TO sc, public;

INSERT INTO sc.orders(device_id, employee_id, acceptance_date, planned_date, actual_date, status)
SELECT
    (1 + (g % 30))::int, 
    (1 + (g % 5))::int,
    DATE '2024-01-01' + (g % 700),
    DATE '2024-01-01' + (g % 700) + 7,
    CASE WHEN g % 3 = 0 OR g % 4 = 0 THEN DATE '2024-01-01' + (g % 700) + 5 ELSE NULL END,
    CASE g % 4 WHEN 0 THEN 'completed' WHEN 1 THEN 'in_progress' WHEN 2 THEN 'accepted' ELSE 'cancelled' END
FROM generate_series(1, 10000) AS g;

INSERT INTO sc.order_items(order_id, service_id, quantity, price_at_order)
SELECT o.order_id, (1 + (o.order_id % 10))::int, 1 + (o.order_id % 3),
       (SELECT current_price FROM sc.services s WHERE s.service_id = (1 + (o.order_id % 10)))
FROM sc.orders o
WHERE o.order_id > 50;

ANALYZE sc.orders;
ANALYZE sc.order_items;