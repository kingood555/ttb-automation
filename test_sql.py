"""Run SQL answers 6-8 against sample data in an in-memory SQLite database."""
import sqlite3

db = sqlite3.connect(":memory:")
# Older SQLite has no CONCAT, so add it; the queries stay as written in the answers.
db.create_function("CONCAT", -1, lambda *parts: "".join(str(p) for p in parts))
db.executescript("""
CREATE TABLE Customers (customer_id TEXT, first_name TEXT, last_name TEXT,
                        citizen_id TEXT, registered_date TEXT);
CREATE TABLE Products (product_id TEXT, product_name TEXT, customer_id TEXT);
INSERT INTO Customers VALUES
 ('001110001','Somchai','Jaidee','1100000000001','2022-01-01'),
 ('001110002','Somying','Dee','1100000000002','2022-12-31'),
 ('001110003','Anan','Suk','1100000000003','2021-12-31'),
 ('001110004','Malee','Thong','1100000000004','2023-01-01');
INSERT INTO Products VALUES
 ('P001','Savings Account','001110001'),
 ('P002','Credit Card','001110001'),
 ('P003','Home Loan','001110002');
""")

QUERIES = {
    "6. All product names": "SELECT product_name FROM Products",
    "7. Registered in 2022": """
        SELECT customer_id, CONCAT(first_name, ' ', last_name) AS name, citizen_id
        FROM Customers
        WHERE registered_date >= '2022-01-01' AND registered_date < '2023-01-01'""",
    "8. Products of customer 001110001": """
        SELECT p.product_id, p.product_name,
               CONCAT(c.first_name, ' ', c.last_name) AS customer_full_name, c.citizen_id
        FROM Customers c
        JOIN Products p ON p.customer_id = c.customer_id
        WHERE c.customer_id = '001110001'""",
}

for title, sql in QUERIES.items():
    cursor = db.execute(sql)
    print(f"\n{title}")
    print(" | ".join(column[0] for column in cursor.description))
    for row in cursor:
        print(" | ".join(row))
