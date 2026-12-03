# ⛽ FuelStation DB — база данных сети АЗС

Учебная база данных для сети автозаправочных станций на **Microsoft SQL Server**.
Хранит информацию о заправках, видах топлива, сотрудниках, клиентах и продажах.

Простая схема из **5 таблиц** — легко читается, быстро разворачивается, подходит для курсовых, лабораторных и пет-проектов.

---

## 📋 Содержание

- [Возможности](#-возможности)
- [Схема базы данных](#-схема-базы-данных)
- [Структура таблиц](#-структура-таблиц)
- [Установка](#-установка)
- [Примеры запросов](#-примеры-запросов)
- [Технологии](#-технологии)
- [Лицензия](#-лицензия)

---

## 🚀 Возможности

- Учёт АЗС и их адресов
- Справочник видов топлива с ценами (АИ-92, АИ-95, АИ-98, ДТ)
- Сотрудники с привязкой к конкретной заправке
- Клиенты (для программы лояльности)
- Продажи/чеки с указанием литров, суммы, даты и способа оплаты
- Готовые SQL-запросы для отчётов: выручка по АЗС, объём проданного топлива, топ клиентов

---

## 🗂 Схема базы данных

```mermaid
erDiagram
    STATIONS ||--o{ EMPLOYEES : "работает в"
    STATIONS ||--o{ SALES     : "продажа на"
    EMPLOYEES ||--o{ SALES    : "оформляет"
    CLIENTS  ||--o{ SALES     : "покупает"
    FUEL_TYPES ||--o{ SALES   : "вид топлива"

    CLIENTS {
        int client_id PK
        nvarchar full_name
        nvarchar phone
    }
    FUEL_TYPES {
        int fuel_id PK
        nvarchar name
        decimal price
    }
    STATIONS {
        int station_id PK
        nvarchar name
        nvarchar address
    }
    EMPLOYEES {
        int employee_id PK
        int station_id FK
        nvarchar full_name
        nvarchar position
    }
    SALES {
        int sale_id PK
        int station_id FK
        int employee_id FK
        int client_id FK
        int fuel_id FK
        decimal liters
        decimal total
        datetime2 sale_date
    }
```

---

## 📊 Структура таблиц

### `clients` — клиенты
| Поле | Тип | Описание |
|------|-----|----------|
| `client_id` | INT, PK, IDENTITY | Идентификатор |
| `full_name` | NVARCHAR(100) | ФИО клиента |
| `phone` | NVARCHAR(20) | Телефон |

### `fuel_types` — виды топлива
| Поле | Тип | Описание |
|------|-----|----------|
| `fuel_id` | INT, PK, IDENTITY | Идентификатор |
| `name` | NVARCHAR(20) | Название (АИ-92, АИ-95, ДТ) |
| `price` | DECIMAL(8,2) | Цена за литр |

### `stations` — автозаправочные станции
| Поле | Тип | Описание |
|------|-----|----------|
| `station_id` | INT, PK, IDENTITY | Идентификатор |
| `name` | NVARCHAR(100) | Название АЗС |
| `address` | NVARCHAR(200) | Адрес |

### `employees` — сотрудники
| Поле | Тип | Описание |
|------|-----|----------|
| `employee_id` | INT, PK, IDENTITY | Идентификатор |
| `station_id` | INT, FK → stations | Где работает |
| `full_name` | NVARCHAR(100) | ФИО |
| `position` | NVARCHAR(50) | Должность |

### `sales` — продажи (чеки)
| Поле | Тип | Описание |
|------|-----|----------|
| `sale_id` | INT, PK, IDENTITY | Идентификатор |
| `station_id` | INT, FK → stations | АЗС |
| `employee_id` | INT, FK → employees | Кассир |
| `client_id` | INT, FK → clients, NULL | Клиент (может быть анонимным) |
| `fuel_id` | INT, FK → fuel_types | Вид топлива |
| `liters` | DECIMAL(8,2) | Объём, литров |
| `total` | DECIMAL(10,2) | Сумма чека, ₽ |
| `sale_date` | DATETIME2 | Дата/время продажи |

---

## ⚙ Установка

### Требования

- Microsoft SQL Server 2017 или новее
- SQL Server Management Studio (SSMS), Azure Data Studio или `sqlcmd`

### Быстрый старт

1. **Клонируйте репозиторий:**
   ```bash
   git clone https://github.com/your-username/fuel-station-db.git
   cd fuel-station-db
   ```

2. **Выполните скрипт** через SSMS (откройте `fuel_station.sql` → F5)  
   или из командной строки:
   ```bash
   sqlcmd -S localhost -U sa -P your_password -i fuel_station.sql
   ```

3. **Проверьте, что база создана:**
   ```sql
   USE FuelStation;
   SELECT * FROM stations;
   ```

Скрипт создаёт базу `FuelStation`, все таблицы, ограничения и наполняет её тестовыми данными (3 клиента, 4 вида топлива, 2 АЗС, 3 сотрудника, 5 продаж).

---

## 🔍 Примеры запросов

### Все продажи с расшифровкой
```sql
SELECT s.sale_id,
       st.name         AS station,
       e.full_name     AS employee,
       f.name          AS fuel,
       s.liters,
       s.total,
       s.sale_date
FROM sales s
JOIN stations   st ON st.station_id = s.station_id
JOIN employees  e  ON e.employee_id = s.employee_id
JOIN fuel_types f  ON f.fuel_id     = s.fuel_id
ORDER BY s.sale_date DESC;
```

### Выручка по каждой АЗС
```sql
SELECT st.name,
       SUM(s.total) AS revenue,
       COUNT(*)     AS checks
FROM sales s
JOIN stations st ON st.station_id = s.station_id
GROUP BY st.name;
```

### Объём проданного топлива по видам
```sql
SELECT f.name,
       SUM(s.liters) AS total_liters
FROM sales s
JOIN fuel_types f ON f.fuel_id = s.fuel_id
GROUP BY f.name;
```

### Топ клиентов по сумме покупок
```sql
SELECT c.full_name,
       SUM(s.total) AS spent
FROM clients c
JOIN sales s ON s.client_id = c.client_id
GROUP BY c.full_name
ORDER BY spent DESC;
```

---

## 🛠 Технологии

- **Microsoft SQL Server** (T-SQL)
- `IDENTITY(1,1)` для автоинкремента
- `DATETIME2` + `SYSDATETIME()` для меток времени
- `NVARCHAR` для корректного хранения кириллицы
- Внешние ключи (`FOREIGN KEY`) для целостности данных

---

## 📁 Структура репозитория

```
fuel-station-db/
├── README.md            # этот файл
├── fuel_station.sql     # полный скрипт: схема + данные
└── queries/
    └── reports.sql      # примеры аналитических запросов
```

---

## 🧩 Возможные расширения

- 👥 Программа лояльности с бонусными баллами
- 🛢 Учёт поставок топлива и остатков в резервуарах
- 🛒 Товары магазина при АЗС и склад
- 📅 Смены сотрудников
- 📈 История изменения цен

---

## 📄 Лицензия

Проект распространяется под лицензией **MIT** — используйте свободно в учебных и коммерческих целях.

---

## 🤝 Вклад

Pull request'ы приветствуются! Если нашли ошибку или хотите добавить новую сущность — создайте issue или пришлите PR.
