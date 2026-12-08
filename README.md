# Case 07: Delivery Service Management System (Жеткізу қызметі)

Учебный проект по базам данных. Система управления службой доставки: городская курьерская и экспресс-доставка.

**Автор:** Tussupbayeva Dana
**СУБД:** PostgreSQL (pgAdmin 4)

## Описание

База данных хранит информацию о клиентах, заказах, курьерах и доставках. С её помощью можно принимать заказы, назначать курьеров, считать цену доставки по зоне, обновлять статусы и собирать оценки от клиентов.

## Таблицы (13)

| Таблица | Что хранит |
|---|---|
| customers | клиенты |
| customer_addresses | адреса клиентов |
| couriers | курьеры |
| vehicles | транспорт курьеров |
| delivery_zones | зоны доставки |
| orders | заказы |
| deliveries | доставки (какой курьер везёт какой заказ) |
| delivery_status_history | история статусов доставки |
| delivery_prices | тарифы по зонам |
| payments | платежи |
| courier_shifts | смены курьеров |
| customer_feedback | отзывы и оценки |
| delivery_issues | проблемы при доставке |

## Бизнес-функции

- Приём заказа (`INSERT` в `orders`)
- Назначение курьера (`INSERT` в `deliveries`, `UPDATE` статуса курьера)
- Расчёт цены по зоне: базовая цена + километры × цена за км + надбавка за экспресс
- Обновление статуса доставки и запись в историю статусов
- Сбор рейтинга: отзыв клиента и обновление рейтинга курьера

## Файлы

| Файл | Содержание |
|---|---|
| `01_create_database.sql` | создание базы `delivery_service` |
| `02_create_tables.sql` | создание таблиц (`CREATE TABLE`) |
| `03_insert_data.sql` | тестовые данные (`INSERT`) |
| `04_business_functions.sql` | бизнес-функции (`INSERT`, `UPDATE`, `DELETE`) |
| `05_select_queries.sql` | простые запросы `SELECT` (`WHERE`, `ORDER BY`, `LIKE`, `BETWEEN`, `IN`, `LIMIT`) |
| `06_aggregates.sql` | агрегатные функции (`COUNT`, `SUM`, `AVG`, `MIN`, `MAX`) и `GROUP BY`, `HAVING` |
| `00_full_script.sql` | весь код одним файлом |

## Как запустить

1. Открыть pgAdmin и выполнить `01_create_database.sql`.
2. Подключиться к базе `delivery_service` (правая кнопка на базе, затем Query Tool).
3. Выполнить по порядку файлы `02`, `03`, `04`, `05`, `06`.

Если база или таблицы уже существуют, сначала нужно их удалить, иначе будет ошибка «уже существует».

## Что использовано

- `CREATE TABLE`, `PRIMARY KEY`, `FOREIGN KEY`, `CHECK`, `UNIQUE`, `DEFAULT`
- `INSERT`, `UPDATE`, `DELETE`
- `SELECT`, `WHERE`, `ORDER BY`, `LIMIT`, `LIKE`, `BETWEEN`, `IN`, `IS NULL`
- `COUNT`, `SUM`, `AVG`, `MIN`, `MAX`, `GROUP BY`, `HAVING`
