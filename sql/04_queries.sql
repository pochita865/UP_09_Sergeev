SET search_path TO sc, public;

-- Q01: активные заказы за заданный период с сортировкой по дате
SELECT order_id, acceptance_date, status
FROM sc.orders
WHERE status IN ('accepted','in_progress')
  AND acceptance_date BETWEEN DATE '2026-02-01' AND DATE '2026-03-31'
ORDER BY acceptance_date;

-- Q02: поиск клиента или устройства по части наименования
SELECT client_id, full_name, phone FROM sc.clients WHERE full_name ILIKE '%иван%';
SELECT device_id, model_name, serial_number FROM sc.devices WHERE model_name ILIKE '%iphone%';

-- Q03: заказы с данными клиента, устройства и сотрудника (JOIN 3+ таблиц)
SELECT o.order_id, c.full_name AS client, d.model_name AS device, 
       e.full_name AS employee, o.status, o.acceptance_date
FROM sc.orders o
JOIN sc.devices  d ON d.device_id  = o.device_id
JOIN sc.clients  c ON c.client_id  = d.client_id
LEFT JOIN sc.employees e ON e.employee_id = o.employee_id
ORDER BY o.order_id;

-- Q04: все клиенты, включая тех, у кого нет заказов, с количеством заказов
SELECT c.client_id, c.full_name, COUNT(o.order_id) AS orders_count
FROM sc.clients c
LEFT JOIN sc.devices d ON d.client_id = c.client_id
LEFT JOIN sc.orders  o ON o.device_id = d.device_id
GROUP BY c.client_id, c.full_name
ORDER BY orders_count DESC, c.client_id;

-- Q05: стоимость каждого заказа с учетом количества и цены
SELECT o.order_id, SUM(oi.quantity * oi.price_at_order) AS total_cost
FROM sc.orders o
JOIN sc.order_items oi ON oi.order_id = o.order_id
GROUP BY o.order_id
ORDER BY o.order_id;

-- Q06: сотрудники, обработавшие не менее 10 завершенных заказов
SELECT e.employee_id, e.full_name, COUNT(*) AS completed_orders
FROM sc.employees e
JOIN sc.orders o ON o.employee_id = e.employee_id
WHERE o.status = 'completed'
GROUP BY e.employee_id, e.full_name
HAVING COUNT(*) >= 10
ORDER BY completed_orders DESC;

-- Q07: заказы, стоимость которых превышает среднюю стоимость
WITH totals AS (
    SELECT order_id, SUM(quantity * price_at_order) AS total
    FROM sc.order_items
    GROUP BY order_id
)
SELECT order_id, total FROM totals
WHERE total > (SELECT AVG(total) FROM totals)
ORDER BY total DESC;

-- Q08: просроченные незавершенные заказы
SELECT order_id, device_id, planned_date, status
FROM sc.orders
WHERE planned_date < CURRENT_DATE
  AND status IN ('accepted','in_progress')
ORDER BY planned_date;

-- Q09: наиболее востребованные услуги (LIMIT)
SELECT s.name, COUNT(*) AS usage_count
FROM sc.order_items oi
JOIN sc.services s ON s.service_id = oi.service_id
GROUP BY s.name ORDER BY usage_count DESC LIMIT 5;

-- Q10: сводка за месяц (май 2026) через CTE
WITH order_totals AS (
    SELECT oi.order_id, SUM(oi.quantity * oi.price_at_order) AS total
    FROM sc.order_items oi
    GROUP BY oi.order_id
)
SELECT o.status, COUNT(*) AS cnt,
       SUM(CASE WHEN o.status = 'completed' THEN ot.total ELSE 0 END) AS completed_total
FROM sc.orders o
LEFT JOIN order_totals ot ON ot.order_id = o.order_id
WHERE o.acceptance_date >= DATE '2026-05-01' 
  AND o.acceptance_date <  DATE '2026-06-01'
GROUP BY o.status
ORDER BY o.status;