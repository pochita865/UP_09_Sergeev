SET search_path TO sc, public;

CREATE INDEX idx_orders_status_received ON sc.orders(status, acceptance_date);
CREATE INDEX idx_orders_status_planned  ON sc.orders(status, planned_date);
CREATE INDEX idx_orders_device_received ON sc.orders(device_id, acceptance_date DESC);

ANALYZE sc.orders;