import os
from datetime import date, datetime
from decimal import Decimal
from flask import Flask, jsonify, request
import mysql.connector

app = Flask(__name__, static_folder=".", static_url_path="")

DB_CONFIG = {
    "host": os.environ.get("DB_HOST", "localhost"),
    "user": os.environ.get("DB_USER", "root"),
    "password": os.environ.get("DB_PASSWORD", ""),
    "database": os.environ.get("DB_NAME", "tiny_time"),
}


def get_db():
    return mysql.connector.connect(**DB_CONFIG)


def clean(rows):
    if isinstance(rows, list):
        return [clean(r) for r in rows]
    if isinstance(rows, dict):
        return {k: clean(v) for k, v in rows.items()}
    if isinstance(rows, Decimal):
        return float(rows)
    if isinstance(rows, (date, datetime)):
        return rows.isoformat()
    return rows


@app.errorhandler(mysql.connector.Error)
def handle_sql_error(err):
    return jsonify({"error": err.msg}), 400


@app.get("/")
def home():
    return app.send_static_file("index.html")


@app.get("/api/products")
def list_products():
    q = request.args.get("q", "").strip()
    cat = request.args.get("category", "").strip()
    max_price = request.args.get("maxPrice", type=float)
    sort = request.args.get("sort", "name")
    show_all = request.args.get("all") == "1"

    order_by = {
        "price_asc": "price ASC, name ASC",
        "price_desc": "price DESC, name ASC",
    }.get(sort, "name ASC")

    sql = """
        SELECT productId, name, category, description, price, cost, stock, imageUrl, active
          FROM Product
         WHERE (%s OR active = TRUE)
           AND (%s = '' OR name LIKE CONCAT('%', %s, '%') OR description LIKE CONCAT('%', %s, '%'))
           AND (%s = '' OR category = %s)
           AND (%s IS NULL OR price <= %s)
         ORDER BY """ + order_by

    with get_db() as db:
        cur = db.cursor(dictionary=True)
        cur.execute(sql, (show_all, q, q, q, cat, cat, max_price, max_price))
        return jsonify(clean(cur.fetchall()))


@app.post("/api/products")
def add_product():
    d = request.get_json()
    with get_db() as db:
        cur = db.cursor()
        cur.execute(
            """INSERT INTO Product (name, category, description, price, cost, stock, imageUrl, adminId)
               VALUES (%s, %s, %s, %s, %s, %s, NULL, %s)""",
            (d["name"], d["category"], d.get("description") or None, d["price"], d["cost"], d["stock"], 1),
        )
        db.commit()
        return jsonify({"productId": cur.lastrowid}), 201


@app.post("/api/products/<int:pid>/shipment")
def receive_shipment(pid):
    qty = request.get_json().get("quantity")
    with get_db() as db:
        cur = db.cursor()
        cur.callproc("sp_receive_shipment", [pid, qty])
        db.commit()
        return jsonify({"ok": True})


@app.get("/api/customers/<int:cid>")
def get_customer(cid):
    with get_db() as db:
        cur = db.cursor(dictionary=True)
        cur.execute(
            """SELECT c.customerId, c.name, c.street, c.city, c.state, c.zip, c.kind,
                      h.maritalStatus, h.gender, h.age, h.income,
                      b.businessCategory, b.grossIncome
                 FROM Customer c
                 LEFT JOIN Home h ON h.customerId = c.customerId
                 LEFT JOIN Business b ON b.customerId = c.customerId
                WHERE c.customerId = %s""",
            (cid,),
        )
        cust = cur.fetchone()
        if not cust:
            return jsonify({"error": "Customer not found."}), 404

        cur.execute(
            """SELECT ot.orderId, ot.orderDate, ot.itemCount, ot.orderTotal,
                      sp.name AS salesperson, pay.method AS paymentMethod, pay.status AS paymentStatus
                 FROM v_order_totals ot
                 JOIN Salesperson sp ON sp.salespersonId = ot.salespersonId
                 LEFT JOIN Payment pay ON pay.orderId = ot.orderId
                WHERE ot.customerId = %s
                ORDER BY ot.orderDate DESC, ot.orderId DESC""",
            (cid,),
        )
        orders = cur.fetchall()
        for o in orders:
            cur.execute(
                """SELECT productName, quantity, unitPrice
                     FROM v_transaction_detail
                    WHERE orderId = %s ORDER BY productName""",
                (o["orderId"],),
            )
            o["items"] = cur.fetchall()

        return jsonify(clean({"customer": cust, "orders": orders}))


@app.post("/api/customers")
def register_customer():
    d = request.get_json()
    args = [
        d["name"], d["street"], d["city"], d["state"], d["zip"], d["kind"],
        d.get("maritalStatus"), d.get("gender"), d.get("age"), d.get("income"),
        d.get("businessCategory"), d.get("grossIncome"), 0,
    ]
    with get_db() as db:
        cur = db.cursor()
        res = cur.callproc("sp_register_customer", args)
        db.commit()
        return jsonify({"customerId": res[12]}), 201


@app.get("/api/cart/<int:cid>")
def get_cart(cid):
    with get_db() as db:
        cur = db.cursor(dictionary=True)
        cur.execute(
            """SELECT p.productId, p.name, p.price, p.stock, ci.quantity,
                      ci.quantity * p.price AS lineTotal
                 FROM Cart c
                 JOIN CartItem ci ON ci.cartId = c.cartId
                 JOIN Product p ON p.productId = ci.productId
                WHERE c.customerId = %s
                ORDER BY p.name""",
            (cid,),
        )
        return jsonify(clean(cur.fetchall()))


@app.post("/api/cart")
def add_to_cart():
    d = request.get_json()
    with get_db() as db:
        cur = db.cursor()
        cur.callproc("sp_add_to_cart", [d["customerId"], d["productId"], d.get("quantity", 1)])
        db.commit()
        return jsonify({"ok": True})


@app.put("/api/cart")
def set_cart_qty():
    d = request.get_json()
    with get_db() as db:
        cur = db.cursor()
        cur.callproc("sp_set_cart_quantity", [d["customerId"], d["productId"], d["quantity"]])
        db.commit()
        return jsonify({"ok": True})


@app.get("/api/salespersons")
def list_salespersons():
    with get_db() as db:
        cur = db.cursor(dictionary=True)
        cur.execute(
            """SELECT sp.salespersonId, sp.name, sp.jobTitle,
                      CONCAT(st.city, ', ', st.state) AS store, r.regionName
                 FROM Salesperson sp
                 JOIN Store st ON st.storeId = sp.storeId
                 JOIN Region r ON r.regionId = st.regionId
                ORDER BY r.regionName, st.city, sp.name"""
        )
        return jsonify(clean(cur.fetchall()))


@app.post("/api/checkout")
def checkout():
    d = request.get_json()
    with get_db() as db:
        cur = db.cursor()
        res = cur.callproc("sp_checkout", [d["customerId"], d["salespersonId"], d.get("paymentMethod", "card"), 0])
        db.commit()
        return jsonify({"orderId": res[3]}), 201


@app.get("/api/reports")
def get_reports():
    with get_db() as db:
        cur = db.cursor(dictionary=True)
        cur.execute("SELECT productName, category, unitsSold, revenue, profit FROM v_product_sales ORDER BY revenue DESC, productName")
        products = cur.fetchall()
        cur.execute("SELECT revenueRank, category, products, unitsSold, revenue, profit FROM v_category_sales ORDER BY revenueRank")
        categories = cur.fetchall()
        cur.execute("SELECT revenueRank, regionName, regionManager, stores, orders, unitsSold, revenue FROM v_region_sales ORDER BY revenueRank")
        regions = cur.fetchall()
        cur.execute("SELECT productId, productName, businessName, businessCategory, orders, unitsBought, amountSpent, rankForProduct FROM v_business_product_purchases ORDER BY productName, rankForProduct")
        business_purchases = cur.fetchall()
        cur.execute("""
            SELECT DATE_FORMAT(orderDate, '%Y-%m') AS month,
                   COUNT(DISTINCT orderId) AS orders,
                   SUM(lineRevenue) AS revenue,
                   SUM(lineProfit) AS profit
              FROM v_transaction_detail
             GROUP BY month
             ORDER BY month
        """)
        monthly = cur.fetchall()
        cur.execute("""
            SELECT sp.name, r.regionName,
                   COUNT(DISTINCT o.orderId) AS orders,
                   COALESCE(SUM(oi.quantity * oi.unitPrice), 0) AS revenue
              FROM Salesperson sp
              JOIN Store st ON st.storeId = sp.storeId
              JOIN Region r ON r.regionId = st.regionId
              LEFT JOIN Orders o ON o.salespersonId = sp.salespersonId
              LEFT JOIN OrderItem oi ON oi.orderId = o.orderId
             GROUP BY sp.salespersonId, sp.name, r.regionName
             ORDER BY revenue DESC, sp.name
        """)
        salespersons = cur.fetchall()
        return jsonify(clean({
            "products": products,
            "categories": categories,
            "regions": regions,
            "businessPurchases": business_purchases,
            "monthly": monthly,
            "salespersons": salespersons,
        }))
    
@app.patch("/api/products/<int:pid>")
def update_product(pid):
    d = request.get_json()
    fields, vals = [], []
    for col in ("price", "cost", "active"):
        if col in d:
            fields.append(f"{col} = %s")
            vals.append(d[col])
    if not fields:
        return jsonify({"error": "No fields to update."}), 400
    vals.append(pid)
    with get_db() as db:
        cur = db.cursor()
        cur.execute(f"UPDATE Product SET {', '.join(fields)} WHERE productId = %s", vals)
        db.commit()
        return jsonify({"ok": True})


@app.get("/api/payments/pending")
def pending_payments():
    with get_db() as db:
        cur = db.cursor(dictionary=True)
        cur.execute(
            """SELECT pay.orderId, o.orderDate, c.name AS customerName, pay.amount
                 FROM Payment pay
                 JOIN Orders o ON o.orderId = pay.orderId
                 JOIN Customer c ON c.customerId = o.customerId
                WHERE pay.method = 'invoice' AND pay.status = 'pending'
                ORDER BY o.orderDate, pay.orderId"""
        )
        return jsonify(clean(cur.fetchall()))


@app.post("/api/payments/<int:order_id>/pay")
def mark_invoice_paid(order_id):
    with get_db() as db:
        cur = db.cursor()
        cur.execute(
            "UPDATE Payment SET status = 'paid', paymentDate = NOW() WHERE orderId = %s AND method = 'invoice' AND status = 'pending'",
            (order_id,),
        )
        db.commit()
        return jsonify({"ok": True})


if __name__ == "__main__":
    app.run(debug=True)