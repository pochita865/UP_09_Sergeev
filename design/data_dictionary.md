# Словарь данных

## 1. clients (Клиенты)
| Имя поля | Тип данных | Ограничения | Описание |
|---|---|---|---|
| client_id | SERIAL | PRIMARY KEY | ID клиента |
| full_name | VARCHAR(150) | NOT NULL | ФИО |
| phone | VARCHAR(30) | NOT NULL, UNIQUE | Телефон |
| email | VARCHAR(150) | UNIQUE | Email |
| created_at | TIMESTAMP | DEFAULT NOW() | Дата создания |

## 2. employees (Сотрудники)
| Имя поля | Тип данных | Ограничения | Описание |
|---|---|---|---|
| employee_id | SERIAL | PRIMARY KEY | ID сотрудника |
| full_name | VARCHAR(150) | NOT NULL | ФИО |
| position | VARCHAR(100) | NOT NULL | Должность |
| phone | VARCHAR(30) | | Телефон |
| hired_at | DATE | DEFAULT CURRENT_DATE | Дата найма |

## 3. devices (Устройства)
| Имя поля | Тип данных | Ограничения | Описание |
|---|---|---|---|
| device_id | SERIAL | PRIMARY KEY | ID устройства |
| client_id | INT | NOT NULL, FK -> clients | Владелец |
| model_name | VARCHAR(100) | NOT NULL | Модель |
| serial_number | VARCHAR(100) | NOT NULL, UNIQUE | Серийный номер |
| device_type | VARCHAR(50) | NOT NULL | Тип устройства |

## 4. services (Услуги)
| Имя поля | Тип данных | Ограничения | Описание |
|---|---|---|---|
| service_id | SERIAL | PRIMARY KEY | ID услуги |
| name | VARCHAR(150) | NOT NULL, UNIQUE | Название |
| current_price | NUMERIC(10,2)| NOT NULL, CHECK > 0 | Текущая цена |

## 5. orders (Заказы)
| Имя поля | Тип данных | Ограничения | Описание |
|---|---|---|---|
| order_id | SERIAL | PRIMARY KEY | ID заказа |
| device_id | INT | NOT NULL, FK -> devices | Устройство |
| employee_id | INT | FK -> employees | Сотрудник |
| acceptance_date | DATE | NOT NULL, DEFAULT CURRENT_DATE | Дата приема |
| planned_date | DATE | CHECK >= acceptance_date | Плановая дата |
| actual_date | DATE | CHECK >= acceptance_date | Факт. дата завершения |
| status | VARCHAR(20) | CHECK IN (...) | Статус заказа |
| notes | TEXT | | Примечания |

## 6. order_items (Позиции заказов)
| Имя поля | Тип данных | Ограничения | Описание |
|---|---|---|---|
| order_item_id | SERIAL | PRIMARY KEY | ID позиции |
| order_id | INT | NOT NULL, FK -> orders | Заказ |
| service_id | INT | NOT NULL, FK -> services | Услуга |
| quantity | INT | NOT NULL, CHECK > 0 | Количество |
| price_at_order | NUMERIC(10,2)| NOT NULL, CHECK >= 0 | Цена на момент заказа |