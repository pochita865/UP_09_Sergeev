SET search_path TO sc, public;

-- I01: составной индекс под Q01
CREATE INDEX idx_orders_status_received ON sc.orders(status, acceptance_date);
-- I02: индекс под Q08
CREATE INDEX idx_orders_status_planned ON sc.orders(status, planned_date);
-- I03: составной индекс под выборку по устройству
CREATE INDEX idx_orders_device_received ON sc.orders(device_id, acceptance_date DESC);

ANALYZE sc.orders;