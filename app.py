
from flask import (
    Flask, render_template, redirect, url_for,
    session, request, flash, jsonify
)

import pymysql
from pymysql.cursors import DictCursor
from werkzeug.security import generate_password_hash, check_password_hash
from functools import wraps
import sys
import os


# =====================================================
# PROJECT PATH
# =====================================================

BASE_DIR = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, BASE_DIR)


# =====================================================
# CONFIG
# =====================================================

from config import DB_CONFIG
from admin.routes import admin_bp


# =====================================================
# FLASK APP
# =====================================================

app = Flask(__name__)

app.secret_key = "miniamazon_secret_key_2024"


# =====================================================
# REGISTER ADMIN BLUEPRINT ONLY ONCE
# =====================================================

app.register_blueprint(
    admin_bp,
    url_prefix="/admin"
)


# =====================================================
# TEMPLATE FILTER
# =====================================================

@app.template_filter("float")
def to_float(value):
    try:
        return float(value or 0)
    except (ValueError, TypeError):
        return 0.0


# =====================================================
# DATABASE
# =====================================================

def get_db():
    try:
        return pymysql.connect(
            **DB_CONFIG,
            cursorclass=DictCursor
        )

    except Exception as e:
        print("DB Error:", e)
        return None


# =====================================================
# NORMALIZE PRODUCT
# =====================================================

def normalize_product(product):

    if product:
        product["price"] = float(product.get("price") or 0)
        product["discount"] = float(
            product.get("discount") or 0
        )

    return product


# =====================================================
# USER LOGIN REQUIRED
# =====================================================

def login_required(f):

    @wraps(f)
    def decorated(*args, **kwargs):

        if "user_id" not in session:
            flash("Please login first.", "warning")
            return redirect(url_for("login"))

        return f(*args, **kwargs)

    return decorated


# =====================================================
# CART COUNT
# =====================================================

def get_cart_count():

    if "user_id" not in session:
        return 0

    conn = get_db()

    if not conn:
        return 0

    try:
        cur = conn.cursor()

        cur.execute("""
            SELECT COALESCE(SUM(quantity), 0) AS cnt
            FROM cart_items
            WHERE user_id=%s
        """, (session["user_id"],))

        row = cur.fetchone()

        return int(row["cnt"]) if row else 0

    except Exception as e:
        print("Cart Count Error:", e)
        return 0

    finally:
        conn.close()


# =====================================================
# CART TOTALS
# =====================================================

def calc_cart_totals(cart_items):

    subtotal = 0.0
    total_discount = 0.0

    for item in cart_items:

        price = float(item.get("price") or 0)
        discount = float(item.get("discount") or 0)
        quantity = int(item.get("quantity") or 0)

        discount = max(0, min(discount, 100))

        final_price = price * (1 - discount / 100)

        subtotal += final_price * quantity

        total_discount += (
            price - final_price
        ) * quantity

    delivery = 0 if subtotal >= 499 else 49

    final_total = subtotal + delivery

    return (
        subtotal,
        total_discount,
        delivery,
        final_total
    )


# =====================================================
# REGISTER
# =====================================================

@app.route("/register", methods=["GET", "POST"])
def register():

    if "user_id" in session:
        return redirect(url_for("home"))

    if request.method == "POST":

        first_name = request.form.get("first_name", "").strip()
        last_name = request.form.get("last_name", "").strip()
        username = request.form.get("username", "").strip()
        email = request.form.get("email", "").strip()
        password = request.form.get("password", "")
        confirm = request.form.get("confirm_password", "")

        if not all([
            first_name, last_name, username,
            email, password
        ]):
            flash("All fields are required.", "danger")
            return render_template("auth/register.html")

        if password != confirm:
            flash("Passwords do not match.", "danger")
            return render_template("auth/register.html")

        if len(password) < 8:
            flash(
                "Password must be at least 8 characters.",
                "danger"
            )
            return render_template("auth/register.html")

        hashed = generate_password_hash(password)

        conn = get_db()

        if not conn:
            flash("Database connection failed.", "danger")
            return render_template("auth/register.html")

        cur = conn.cursor()

        try:
            cur.execute("""
                INSERT INTO users
                (
                    first_name,
                    last_name,
                    username,
                    email,
                    password
                )
                VALUES (%s, %s, %s, %s, %s)
            """, (
                first_name,
                last_name,
                username,
                email,
                hashed
            ))

            conn.commit()

            flash(
                "Account created! Please login.",
                "success"
            )

            return redirect(url_for("login"))

        except pymysql.err.IntegrityError:
            conn.rollback()
            flash(
                "Email or username already exists.",
                "danger"
            )

        except Exception as e:
            conn.rollback()
            print("Register Error:", e)
            flash("Registration failed.", "danger")

        finally:
            cur.close()
            conn.close()

    return render_template("auth/register.html")


# =====================================================
# USER LOGIN
# =====================================================

@app.route("/login", methods=["GET", "POST"])
def login():

    if "user_id" in session:
        return redirect(url_for("home"))

    if request.method == "POST":

        email = request.form.get("email", "").strip()
        password = request.form.get("password", "")

        if not email or not password:
            flash("Email and password are required.", "danger")
            return render_template("auth/login.html")

        conn = get_db()

        if not conn:
            flash("Database connection failed.", "danger")
            return render_template("auth/login.html")

        cur = conn.cursor()

        try:
            cur.execute(
                "SELECT * FROM users WHERE email=%s",
                (email,)
            )

            user = cur.fetchone()

            if user and check_password_hash(
                user["password"],
                password
            ):

                session.clear()

                session["user_id"] = user["id"]
                session["username"] = user["username"]
                session["email"] = user["email"]

                flash("Login successful!", "success")

                return redirect(url_for("home"))

            flash(
                "Invalid email or password.",
                "danger"
            )

        except Exception as e:
            print("User Login Error:", e)
            flash("Login failed.", "danger")

        finally:
            cur.close()
            conn.close()

    return render_template("auth/login.html")


# =====================================================
# USER LOGOUT
# =====================================================

@app.route("/logout")
def logout():

    session.pop("user_id", None)
    session.pop("username", None)
    session.pop("email", None)

    flash("You have been logged out.", "success")

    return redirect(url_for("login"))


# =====================================================
# HOME
# =====================================================

@app.route("/")
@login_required
def home():

    conn = get_db()

    featured = []
    categories = []

    if conn:

        cur = conn.cursor()

        try:
            cur.execute("""
                SELECT
                    p.*,
                    c.name AS category_name
                FROM products p
                LEFT JOIN categories c ON p.category = c.id
                ORDER BY p.id DESC
                LIMIT 8
            """)

            featured = [
                normalize_product(p)
                for p in cur.fetchall()
            ]

        except Exception as e:
            print("Home Products Error:", e)

        try:
            cur.execute("""
                SELECT *
                FROM categories
                LIMIT 8
            """)

            categories = cur.fetchall()

        except Exception as e:
            print("Home Categories Error:", e)

        finally:
            cur.close()
            conn.close()

    return render_template(
        "home.html",
        featured=featured,
        categories=categories,
        cart_count=get_cart_count()
    )


# =====================================================
# ABOUT
# =====================================================

@app.route("/about")
def about():
    return render_template("about.html")


# =====================================================
# CONTACT
# =====================================================

@app.route("/contact", methods=["GET", "POST"])
def contact():

    if request.method == "POST":

        first_name = request.form.get("first_name", "").strip()
        email = request.form.get("email", "").strip()
        message = request.form.get("message", "").strip()

        if not all([first_name, email, message]):
            flash(
                "Please fill in all required fields.",
                "danger"
            )
            return render_template("contact.html")

        flash(
            "Thank you! Your message has been sent.",
            "success"
        )

        return redirect(url_for("contact"))

    return render_template("contact.html")


# =====================================================
# DEALS
# =====================================================

@app.route("/deals")
@login_required
def deals():

    conn = get_db()

    products = []
    categories = []

    if conn:

        cur = conn.cursor()

        try:
            cur.execute("""
                SELECT
                    p.*,
                    c.name AS category_name
                FROM products p
                LEFT JOIN categories c ON p.category = c.id
                ORDER BY p.discount DESC, p.id DESC
            """)

            products = [
                normalize_product(p)
                for p in cur.fetchall()
            ]

        except Exception as e:
            print("Deals Products Error:", e)

        try:
            cur.execute("""
                SELECT
                    c.*,
                    COUNT(p.id) AS product_count
                FROM categories c
                LEFT JOIN products p ON p.category = c.id
                GROUP BY c.id
                ORDER BY c.name
                LIMIT 8
            """)

            categories = cur.fetchall()

        except Exception as e:
            print("Deals Categories Error:", e)

        finally:
            cur.close()
            conn.close()

    return render_template(
        "deals.html",
        products=products,
        categories=categories,
        cart_count=get_cart_count()
    )


# =====================================================
# PRODUCT DETAIL
# =====================================================

@app.route("/product/<int:product_id>")
@login_required
def product_detail(product_id):

    conn = get_db()

    if not conn:
        flash("Database error.", "danger")
        return redirect(url_for("deals"))

    cur = conn.cursor()

    product = None
    related = []

    try:
        cur.execute("""
            SELECT
                p.*,
                c.name AS category_name
            FROM products p
            LEFT JOIN categories c ON p.category = c.id
            WHERE p.id=%s
        """, (product_id,))

        product = normalize_product(cur.fetchone())

        if product:
            cur.execute("""
                SELECT
                    p.*,
                    c.name AS category_name
                FROM products p
                LEFT JOIN categories c ON p.category = c.id
                WHERE p.category=%s
                AND p.id != %s
                ORDER BY RAND()
                LIMIT 4
            """, (
                product["category"],
                product_id
            ))

            related = [
                normalize_product(p)
                for p in cur.fetchall()
            ]

    except Exception as e:
        print("Product Detail Error:", e)

    finally:
        cur.close()
        conn.close()

    if not product:
        flash("Product not found.", "danger")
        return redirect(url_for("deals"))

    return render_template(
        "product_detail.html",
        product=product,
        related=related,
        cart_count=get_cart_count()
    )


# =====================================================
# CART
# =====================================================

@app.route("/cart")
@login_required
def cart():

    conn = get_db()
    cart_items = []

    if conn:
        cur = conn.cursor()

        try:
            cur.execute("""
                SELECT
                    ci.id,
                    ci.quantity,
                    p.id AS product_id,
                    p.name,
                    p.price,
                    p.discount,
                    p.image_url,
                    c.name AS category_name
                FROM cart_items ci
                JOIN products p ON ci.product_id = p.id
                LEFT JOIN categories c ON p.category = c.id
                WHERE ci.user_id=%s
                ORDER BY ci.id DESC
            """, (session["user_id"],))

            cart_items = [
                normalize_product(p)
                for p in cur.fetchall()
            ]

        except Exception as e:
            print("Cart Error:", e)

        finally:
            cur.close()
            conn.close()

    subtotal, total_discount, delivery, final_total = (
        calc_cart_totals(cart_items)
    )

    return render_template(
        "cart.html",
        cart_items=cart_items,
        subtotal=subtotal,
        total_discount=total_discount,
        delivery=delivery,
        final_total=final_total,
        cart_count=get_cart_count()
    )


# =====================================================
# ADD TO CART
# =====================================================

@app.route("/cart/add", methods=["POST"])
@login_required
def cart_add():

    data = request.get_json(silent=True) or {}

    product_id = data.get("product_id")

    try:
        product_id = int(product_id)
        quantity = int(data.get("quantity", 1))
    except (TypeError, ValueError):
        return jsonify({
            "success": False,
            "message": "Invalid product or quantity."
        }), 400

    if product_id <= 0 or quantity < 1:
        return jsonify({
            "success": False,
            "message": "Invalid product or quantity."
        }), 400

    conn = get_db()

    if not conn:
        return jsonify({
            "success": False,
            "message": "Database error."
        }), 500

    cur = conn.cursor()

    try:
        cur.execute(
            "SELECT id FROM products WHERE id=%s",
            (product_id,)
        )

        if not cur.fetchone():
            return jsonify({
                "success": False,
                "message": "Product not found."
            }), 404

        cur.execute("""
            SELECT id, quantity
            FROM cart_items
            WHERE user_id=%s AND product_id=%s
        """, (
            session["user_id"],
            product_id
        ))

        existing = cur.fetchone()

        if existing:
            cur.execute("""
                UPDATE cart_items
                SET quantity=quantity+%s
                WHERE id=%s
            """, (
                quantity,
                existing["id"]
            ))

        else:
            cur.execute("""
                INSERT INTO cart_items
                (user_id, product_id, quantity)
                VALUES (%s, %s, %s)
            """, (
                session["user_id"],
                product_id,
                quantity
            ))

        conn.commit()

        return jsonify({
            "success": True,
            "message": "Added to cart!",
            "cart_count": get_cart_count()
        })

    except Exception as e:
        conn.rollback()
        print("Cart Add Error:", e)

        return jsonify({
            "success": False,
            "message": "Unable to add product to cart."
        }), 500

    finally:
        cur.close()
        conn.close()


# =====================================================
# UPDATE CART
# =====================================================

@app.route("/cart/update", methods=["POST"])
@login_required
def cart_update():

    data = request.get_json(silent=True) or {}

    try:
        cart_id = int(data.get("cart_id"))
        delta = int(data.get("delta", 0))
    except (TypeError, ValueError):
        return jsonify({
            "success": False,
            "message": "Invalid cart data."
        }), 400

    if cart_id <= 0 or delta == 0:
        return jsonify({"success": False}), 400

    conn = get_db()

    if not conn:
        return jsonify({"success": False}), 500

    cur = conn.cursor()

    try:
        cur.execute("""
            SELECT id, quantity
            FROM cart_items
            WHERE id=%s AND user_id=%s
        """, (
            cart_id,
            session["user_id"]
        ))

        item = cur.fetchone()

        if not item:
            return jsonify({"success": False}), 404

        new_qty = int(item["quantity"]) + delta

        if new_qty <= 0:
            cur.execute("""
                DELETE FROM cart_items
                WHERE id=%s AND user_id=%s
            """, (
                cart_id,
                session["user_id"]
            ))

            conn.commit()

            return jsonify({
                "success": True,
                "remove": True,
                "cart_count": get_cart_count()
            })

        cur.execute("""
            UPDATE cart_items
            SET quantity=%s
            WHERE id=%s AND user_id=%s
        """, (
            new_qty,
            cart_id,
            session["user_id"]
        ))

        conn.commit()

        return jsonify({
            "success": True,
            "new_qty": new_qty,
            "cart_count": get_cart_count()
        })

    except Exception as e:
        conn.rollback()
        print("Cart Update Error:", e)

        return jsonify({"success": False}), 500

    finally:
        cur.close()
        conn.close()


# =====================================================
# REMOVE CART
# =====================================================

@app.route("/cart/remove", methods=["POST"])
@login_required
def cart_remove():

    data = request.get_json(silent=True) or {}

    try:
        cart_id = int(data.get("cart_id"))
    except (TypeError, ValueError):
        return jsonify({"success": False}), 400

    conn = get_db()

    if not conn:
        return jsonify({"success": False}), 500

    cur = conn.cursor()

    try:
        cur.execute("""
            DELETE FROM cart_items
            WHERE id=%s AND user_id=%s
        """, (
            cart_id,
            session["user_id"]
        ))

        conn.commit()

        return jsonify({
            "success": True,
            "cart_count": get_cart_count()
        })

    except Exception as e:
        conn.rollback()
        print("Cart Remove Error:", e)
        return jsonify({"success": False}), 500

    finally:
        cur.close()
        conn.close()


# =====================================================
# CHECKOUT
# =====================================================

@app.route("/checkout", methods=["GET", "POST"])
@login_required
def checkout():

    conn = get_db()

    if not conn:
        flash("Database connection failed.", "danger")
        return redirect(url_for("cart"))

    cur = conn.cursor()

    try:
        cur.execute("""
            SELECT
                ci.id,
                ci.quantity,
                p.id AS product_id,
                p.name,
                p.price,
                p.discount,
                p.image_url,
                c.name AS category_name
            FROM cart_items ci
            JOIN products p ON ci.product_id = p.id
            LEFT JOIN categories c ON p.category = c.id
            WHERE ci.user_id=%s
        """, (session["user_id"],))

        cart_items = [
            normalize_product(p)
            for p in cur.fetchall()
        ]

    except Exception as e:
        print("Checkout Cart Error:", e)
        cur.close()
        conn.close()
        flash("Unable to load cart.", "danger")
        return redirect(url_for("cart"))

    if not cart_items:
        cur.close()
        conn.close()
        flash("Your cart is empty.", "danger")
        return redirect(url_for("cart"))

    subtotal, total_discount, delivery, final_total = (
        calc_cart_totals(cart_items)
    )

    if request.method == "POST":

        first_name = request.form.get("first_name", "").strip()
        last_name = request.form.get("last_name", "").strip()
        phone = request.form.get("phone", "").strip()
        address = request.form.get("address", "").strip()
        city = request.form.get("city", "").strip()
        state = request.form.get("state", "").strip()
        pincode = request.form.get("pincode", "").strip()

        if not all([
            first_name, phone, address,
            city, state, pincode
        ]):
            cur.close()
            conn.close()

            flash(
                "Please fill in all required fields.",
                "danger"
            )

            return render_template(
                "checkout.html",
                cart_items=cart_items,
                subtotal=subtotal,
                total_discount=total_discount,
                delivery=delivery,
                final_total=final_total
            )

        shipping_address = (
            f"{first_name} {last_name}, {address}, "
            f"{city}, {state} - {pincode}, Ph: {phone}"
        )

        try:
            cur.execute("""
                INSERT INTO orders
                (
                    user_id,
                    total_amount,
                    status,
                    shipping_address,
                    payment_method
                )
                VALUES (%s, %s, 'Pending', %s, 'cod')
            """, (
                session["user_id"],
                final_total,
                shipping_address
            ))

            order_id = cur.lastrowid

            for item in cart_items:

                price = float(item["price"])
                discount = float(item.get("discount") or 0)

                final_price = price * (1 - discount / 100)

                cur.execute("""
                    INSERT INTO order_items
                    (
                        order_id,
                        product_id,
                        quantity,
                        price,
                        discount,
                        subtotal
                    )
                    VALUES (%s, %s, %s, %s, %s, %s)
                """, (
                    order_id,
                    item["product_id"],
                    item["quantity"],
                    price,
                    discount,
                    final_price * item["quantity"]
                ))

            cur.execute("""
                DELETE FROM cart_items
                WHERE user_id=%s
            """, (session["user_id"],))

            conn.commit()

            return redirect(
                url_for("order_success", order_id=order_id)
            )

        except Exception as e:
            conn.rollback()
            print("Checkout Error:", e)

            flash("Order failed. Please try again.", "danger")

            return render_template(
                "checkout.html",
                cart_items=cart_items,
                subtotal=subtotal,
                total_discount=total_discount,
                delivery=delivery,
                final_total=final_total
            )

        finally:
            cur.close()
            conn.close()

    cur.close()
    conn.close()

    return render_template(
        "checkout.html",
        cart_items=cart_items,
        subtotal=subtotal,
        total_discount=total_discount,
        delivery=delivery,
        final_total=final_total
    )


# =====================================================
# ORDER SUCCESS
# =====================================================

@app.route("/order-success/<int:order_id>")
@login_required
def order_success(order_id):

    conn = get_db()
    order = None

    if conn:
        cur = conn.cursor()

        try:
            cur.execute("""
                SELECT *
                FROM orders
                WHERE id=%s AND user_id=%s
            """, (
                order_id,
                session["user_id"]
            ))

            order = cur.fetchone()

        except Exception as e:
            print("Order Success Error:", e)

        finally:
            cur.close()
            conn.close()

    if not order:
        return redirect(url_for("home"))

    return render_template(
        "order_success.html",
        order=order
    )


# =====================================================
# ORDER BILL
# =====================================================

@app.route("/order-bill/<int:order_id>")
@login_required
def order_bill(order_id):

    conn = get_db()

    order = None
    order_items = []

    if conn:
        cur = conn.cursor()

        try:
            cur.execute("""
                SELECT
                    o.*,
                    u.username,
                    u.email
                FROM orders o
                JOIN users u ON o.user_id = u.id
                WHERE o.id=%s AND o.user_id=%s
            """, (
                order_id,
                session["user_id"]
            ))

            order = cur.fetchone()

            if order:
                cur.execute("""
                    SELECT
                        oi.*,
                        p.name,
                        p.image_url,
                        c.name AS category_name
                    FROM order_items oi
                    JOIN products p ON oi.product_id = p.id
                    LEFT JOIN categories c ON p.category = c.id
                    WHERE oi.order_id=%s
                """, (order_id,))

                order_items = cur.fetchall()

        except Exception as e:
            print("Order Bill Error:", e)

        finally:
            cur.close()
            conn.close()

    if not order:
        flash("Order not found.", "danger")
        return redirect(url_for("my_orders"))

    subtotal = sum(
        float(item.get("subtotal", 0))
        for item in order_items
    )

    total_discount = sum(
        float(item.get("price", 0))
        * float(item.get("discount", 0) or 0) / 100
        * int(item.get("quantity", 1))
        for item in order_items
    )

    return render_template(
        "order_bill.html",
        order=order,
        order_items=order_items,
        subtotal=subtotal,
        total_discount=total_discount
    )


# =====================================================
# MY ORDERS
# =====================================================

@app.route("/my-orders")
@login_required
def my_orders():

    conn = get_db()
    orders = []

    if conn:
        cur = conn.cursor()

        try:
            cur.execute("""
                SELECT
                    o.*,
                    COUNT(oi.id) AS item_count
                FROM orders o
                LEFT JOIN order_items oi ON o.id = oi.order_id
                WHERE o.user_id=%s
                GROUP BY o.id
                ORDER BY o.order_date DESC
            """, (session["user_id"],))

            orders = cur.fetchall()

            for order in orders:

                cur.execute("""
                    SELECT
                        oi.quantity,
                        p.name,
                        p.image_url
                    FROM order_items oi
                    JOIN products p ON oi.product_id = p.id
                    WHERE oi.order_id=%s
                    LIMIT 4
                """, (order["id"],))

                order["products"] = cur.fetchall()

        except Exception as e:
            print("My Orders Error:", e)

        finally:
            cur.close()
            conn.close()

    return render_template(
        "my_orders.html",
        orders=orders,
        cart_count=get_cart_count()
    )


# =====================================================
# RUN APP
# =====================================================

if __name__ == "__main__":
    app.run(debug=True)
