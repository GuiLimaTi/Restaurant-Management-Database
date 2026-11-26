# Restaurant Management System: MySQL Database

A relational database for a restaurant's day-to-day operations: customers, staff, tables, the menu, orders and payments. It covers the full cycle, from **conceptual design (ER diagram)** to a **normalised MySQL implementation (3NF)**, **automation with a trigger and a stored procedure**, and **business reports** on a full year of transactions (2026).

The sample restaurant serves Brazilian food 🇧🇷: feijoada, picanha, pão de queijo, coxinha, brigadeiro and more.

Built with **MySQL 8 / MySQL Workbench** and **draw.io**.

## Highlights

- **7 related tables** with primary keys, foreign keys, `UNIQUE` and `CHECK` constraints
- **Normalised to Third Normal Form (3NF)**, with the many-to-many relationship between orders and menu items resolved by an associative table (`ORDER_ITEM`)
- **Trigger** (`trg_after_payment_insert`): sets an order's status to `Paid` as soon as its payment is recorded
- **Stored procedure** (`GenerateRestaurantData2026`): generates 488 realistic orders spread across 2026, with order items and matching payments
- **Data validation queries** that check every payment matches its order total (500 / 500 correct)
- **View** (`vw_top_7_selling_items`) and **reporting queries**: monthly transactions, customer spend per month, products sold per month, staff performance

| Table | Rows |
|---|---|
| `CUSTOMER` | 10 |
| `EMPLOYEE` | 5 |
| `DINING_TABLE` | 8 |
| `MENU_ITEM` | 12 |
| `RESTAURANT_ORDER` | 500 |
| `ORDER_ITEM` | 1,000 |
| `PAYMENT` | 500 |

## Database design

### Conceptual ER diagram

![Conceptual ER diagram](diagrams/conceptual_er_diagram.png)

### Relational model

![Relational model](diagrams/relational_model.png)

### Relationships

```mermaid
erDiagram
    CUSTOMER ||--o{ RESTAURANT_ORDER : places
    EMPLOYEE ||--o{ RESTAURANT_ORDER : handles
    DINING_TABLE ||--o{ RESTAURANT_ORDER : "assigned to"
    RESTAURANT_ORDER ||--|{ ORDER_ITEM : contains
    MENU_ITEM ||--o{ ORDER_ITEM : "appears in"
    RESTAURANT_ORDER ||--o| PAYMENT : has
```

| Relationship | Type | How it's implemented |
|---|---|---|
| Customer places orders | 1:N | `RESTAURANT_ORDER.CustomerID` → `CUSTOMER` |
| Employee handles orders | 1:N | `RESTAURANT_ORDER.EmployeeID` → `EMPLOYEE` |
| Table is assigned to orders | 1:N | `RESTAURANT_ORDER.TableID` → `DINING_TABLE` |
| Order contains menu items | M:N | `ORDER_ITEM` with composite key `(OrderID, MenuItemID)` |
| Order has one payment | 1:1 | `PAYMENT.OrderID` is a `UNIQUE` foreign key |

**Design decisions:**

- `ORDER_ITEM.UnitPriceAtOrder` stores the price *at the moment of the order*, so changing a menu price later doesn't rewrite past sales.
- `OrderTotal` is a **derived attribute**: it's calculated as `SUM(Quantity × UnitPriceAtOrder)` instead of being stored, which avoids inconsistent totals.
- `CHECK` constraints block negative prices, negative payments and zero quantities.

## Automation

**Trigger:** recording a payment automatically closes the order.

```sql
CREATE TRIGGER trg_after_payment_insert
AFTER INSERT ON PAYMENT
FOR EACH ROW
BEGIN
    UPDATE RESTAURANT_ORDER
    SET Status = 'Paid'
    WHERE OrderID = NEW.OrderID;
END
```

**Stored procedure:** `GenerateRestaurantData2026()` loops 488 times and, for each order, picks a customer, employee, table and two menu items, takes the current menu prices, then inserts the order, its items and a payment (card or cash) that matches the order total exactly. All dates fall between 1 January and 31 December 2026.

## Reports

| Report | SQL technique |
|---|---|
| Total transactions | `COUNT` |
| Most sold menu item | `JOIN` + `GROUP BY` + `ORDER BY` + `LIMIT` |
| Orders handled per employee | `GROUP BY` / `ORDER BY` |
| Customers whose name starts with "A" | `LIKE` pattern matching |
| Order details (customer + employee) | `JOIN` across three tables |
| Top 7 best-selling items | `CREATE VIEW` |
| Transactions per month | `MONTH()` + date filtering |
| Customer spend per month | `JOIN` + `SUM` + `GROUP BY` |
| Products sold per month | multi-table `JOIN` + `GROUP BY` |

**Top 7 best-selling items (view):**

![Top 7 selling items view](screenshots/top_7_selling_items_view.png)

<details>
<summary>More screenshots</summary>

**Transactions by month**

![Transactions by month](screenshots/transactions_by_month.png)

**Joining three tables**

![Join three tables](screenshots/join_three_tables.png)

**Trigger created**

![Trigger](screenshots/trigger.png)

</details>

## Project structure

```
Restaurant-Management-Database/
├── sql/
│   ├── restaurant_management.sql        # full script: schema, data, trigger, procedure, queries
│   └── restaurant_management_dump.sql   # MySQL dump of the finished database
├── diagrams/
│   ├── conceptual_er_diagram.png
│   ├── relational_model.png
│   └── restaurant_management_system.drawio   # editable source (draw.io)
└── screenshots/
```

## How to run

**Option 1: restore the finished database (fastest)**

```bash
git clone https://github.com/GuiLimaTi/Restaurant-Management-Database.git
cd Restaurant-Management-Database
mysql -u root -p < sql/restaurant_management_dump.sql
```

**Option 2: build it step by step**

Open `sql/restaurant_management.sql` in MySQL Workbench and run it section by section. It creates the database, the tables and the trigger, inserts the seed data, creates and calls the stored procedure, then runs the reports.

> The script is designed to run once on a fresh server. Running it again will fail at `CREATE DATABASE` because the database already exists, so drop it first with `DROP DATABASE restaurant_management;`.

## What I learned

- Turning business rules into entities, relationships and cardinalities
- Normalising a schema to 3NF and resolving many-to-many relationships
- Protecting data quality with keys and constraints instead of relying on the application
- Automating routine work with triggers and stored procedures
- Writing reporting queries with joins, aggregation, views and date functions

## Author

**Guilherme Lima**: [LinkedIn](https://linkedin.com/in/glimaalmeida) · [GitHub](https://github.com/GuiLimaTi)

*Built for the Introduction to Databases module of the Higher Diploma in Computing at the National College of Ireland. All restaurant data is fictional.*
