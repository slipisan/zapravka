CREATE DATABASE zapravka;
GO
USE zapravka;
GO

-- Удаляем в правильном порядке (если запускаем повторно)
IF OBJECT_ID('dbo.sales',      'U') IS NOT NULL DROP TABLE dbo.sales;
IF OBJECT_ID('dbo.employees',  'U') IS NOT NULL DROP TABLE dbo.employees;
IF OBJECT_ID('dbo.stations',   'U') IS NOT NULL DROP TABLE dbo.stations;
IF OBJECT_ID('dbo.fuel_types', 'U') IS NOT NULL DROP TABLE dbo.fuel_types;
IF OBJECT_ID('dbo.clients',    'U') IS NOT NULL DROP TABLE dbo.clients;
GO

-- Клиенты
CREATE TABLE clients (
    client_id    INT IDENTITY(1,1) PRIMARY KEY,
    full_name    NVARCHAR(100) NOT NULL,
    phone        NVARCHAR(20)
);
GO

-- Виды топлива
CREATE TABLE fuel_types (
    fuel_id      INT IDENTITY(1,1) PRIMARY KEY,
    name         NVARCHAR(20) NOT NULL,     -- АИ-92, АИ-95, ДТ
    price        DECIMAL(8,2) NOT NULL      -- цена за литр
);
GO

-- Заправки (АЗС)
CREATE TABLE stations (
    station_id   INT IDENTITY(1,1) PRIMARY KEY,
    name         NVARCHAR(100) NOT NULL,
    address      NVARCHAR(200) NOT NULL
);
GO

-- Сотрудники
CREATE TABLE employees (
    employee_id  INT IDENTITY(1,1) PRIMARY KEY,
    station_id   INT NOT NULL,
    full_name    NVARCHAR(100) NOT NULL,
    position     NVARCHAR(50),
    CONSTRAINT FK_employees_stations
        FOREIGN KEY (station_id) REFERENCES stations(station_id)
);
GO

-- Продажи (чеки)
CREATE TABLE sales (
    sale_id      INT IDENTITY(1,1) PRIMARY KEY,
    station_id   INT NOT NULL,
    employee_id  INT NOT NULL,
    client_id    INT NULL,
    fuel_id      INT NOT NULL,
    liters       DECIMAL(8,2)  NOT NULL,
    total        DECIMAL(10,2) NOT NULL,
    sale_date    DATETIME2 DEFAULT SYSDATETIME(),
    CONSTRAINT FK_sales_stations  FOREIGN KEY (station_id)  REFERENCES stations(station_id),
    CONSTRAINT FK_sales_employees FOREIGN KEY (employee_id) REFERENCES employees(employee_id),
    CONSTRAINT FK_sales_clients   FOREIGN KEY (client_id)   REFERENCES clients(client_id),
    CONSTRAINT FK_sales_fuel      FOREIGN KEY (fuel_id)     REFERENCES fuel_types(fuel_id)
);
GO
INSERT INTO clients (full_name, phone) VALUES
(N'Карманов Степан',  N'+79001112233'),
(N'Карманов Степан', N'+79002223344'),
(N'Карманов Степан', N'+79003334455');
GO

INSERT INTO fuel_types (name, price) VALUES
(N'АИ-92', 52.30),
(N'АИ-95', 57.80),
(N'АИ-98', 65.40),
(N'ДТ',    62.10);
GO

INSERT INTO stations (name, address) VALUES
(N'АЗС №1', N'ул. Ленина, 45'),
(N'АЗС №2', N'пр. Мира, 120');
GO

INSERT INTO employees (station_id, full_name, position) VALUES
(1, N'Карманов Степан', N'кассир'),
(1, N'Карманов Степан',  N'оператор'),
(2, N'Карманов Степан', N'кассир');
GO

INSERT INTO sales (station_id, employee_id, client_id, fuel_id, liters, total) VALUES
(1, 1, 1,    1, 40.00, 2092.00),
(1, 1, 2,    2, 30.00, 1734.00),
(1, 2, NULL, 1, 20.00, 1046.00),
(2, 3, 3,    2, 50.00, 2890.00),
(2, 3, NULL, 4, 35.00, 2173.50);
GO
SELECT s.sale_id, st.name AS station, e.full_name AS employee,
       f.name AS fuel, s.liters, s.total, s.sale_date
FROM sales s
JOIN stations   st ON st.station_id = s.station_id
JOIN employees  e  ON e.employee_id = s.employee_id
JOIN fuel_types f  ON f.fuel_id     = s.fuel_id
ORDER BY s.sale_date DESC;
SELECT st.name, SUM(s.total) AS revenue, COUNT(*) AS checks
FROM sales s
JOIN stations st ON st.station_id = s.station_id
GROUP BY st.name;
SELECT f.name, SUM(s.liters) AS total_liters
FROM sales s
JOIN fuel_types f ON f.fuel_id = s.fuel_id
GROUP BY f.name;
SELECT c.full_name, SUM(s.total) AS spent
FROM clients c
JOIN sales s ON s.client_id = c.client_id
GROUP BY c.full_name
ORDER BY spent DESC;