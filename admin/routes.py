
from flask import (
    Blueprint, render_template, redirect, url_for,
    session, request, flash, current_app, jsonify
)
from functools import wraps
import pymysql
from pymysql.cursors import DictCursor
from werkzeug.security import check_password_hash
from werkzeug.utils import secure_filename
import os

from config import DB_CONFIG


# =====================================================
# ADMIN BLUEPRINT
# =====================================================

admin_bp = Blueprint("admin", __name__)


# =====================================================
# DATABASE
# =====================================================

def get_db_connection():
    try:
        return pymysql.connect(**DB_CONFIG)
    except Exception as e:
        print("Admin DB Error:", e)
        return None


# =====================================================
# ADMIN LOGIN REQUIRED
# =====================================================

def admin_login_required(f):
    @wraps(f)
    def decorated_function(*args, **kwargs):
        if not session.get("admin_logged_in"):
            return redirect(url_for("admin.login"))
        return f(*args, **kwargs)
    return decorated_function


# =====================================================
# ADMIN LOGIN
# =====================================================


@admin_bp.route("/login", methods=["GET", "POST"])
def login():

    # Already logged in
    if session.get("admin_logged_in"):
        return redirect(url_for("admin.dashboard"))

    if request.method == "POST":

        username = request.form.get("username", "").strip()
        password = request.form.get("password", "")

        # Validate input
        if not username or not password:
            flash("Username and password are required.", "danger")
            return render_template("admin/login.html")

        # Database connection
        conn = get_db_connection()

        if not conn:
            flash("Database connection failed.", "danger")
            return render_template("admin/login.html")

        cursor = None

        try:
            cursor = conn.cursor(DictCursor)

            cursor.execute("""
                SELECT id, username, password
                FROM admin_users
                WHERE username = %s
                LIMIT 1
            """, (username,))

            admin_user = cursor.fetchone()

            # Check username and password
            if (
                admin_user
                and check_password_hash(
                    admin_user["password"],
                    password
                )
            ):

                # Clear previous session
                session.clear()

                # Store admin session
                session["admin_logged_in"] = True
                session["admin_id"] = admin_user["id"]
                session["admin_username"] = admin_user["username"]

                flash("Admin login successful!", "success")

                return redirect(url_for("admin.dashboard"))

            else:
                flash("Invalid username or password.", "danger")

        except Exception as e:
            print("Admin Login Error:", e)
            flash("Login error. Please try again.", "danger")

        finally:
            if cursor:
                cursor.close()

            conn.close()

    return render_template("admin/login.html")

# =====================================================
# DASHBOARD
# =====================================================

@admin_bp.route("/")
@admin_login_required
def dashboard():

    conn = get_db_connection()

    stats = {
        "products": 0,
        "users": 0,
        "orders": 0,
        "revenue": 0
    }

    tables = []
    orders_list = []
    products_list = []

    if conn:

        cursor = conn.cursor()

        try:
            cursor.execute("SELECT COUNT(*) FROM products")
            stats["products"] = cursor.fetchone()[0]
        except Exception as e:
            print("Products Stats Error:", e)

        try:
            cursor.execute("SELECT COUNT(*) FROM users")
            stats["users"] = cursor.fetchone()[0]
        except Exception as e:
            print("Users Stats Error:", e)

        try:
            cursor.execute("SELECT COUNT(*) FROM orders")
            stats["orders"] = cursor.fetchone()[0]
        except Exception as e:
            print("Orders Stats Error:", e)

        try:
            cursor.execute("SELECT SUM(total_amount) FROM orders")
            result = cursor.fetchone()[0]
            stats["revenue"] = float(result) if result else 0
        except Exception as e:
            print("Revenue Stats Error:", e)

        try:
            cursor.execute("SHOW TABLES")
            all_tables = cursor.fetchall()

            for table in all_tables:
                table_name = table[0]

                try:
                    cursor.execute(
                        f"SELECT COUNT(*) FROM `{table_name}`"
                    )
                    count = cursor.fetchone()[0]
                except Exception:
                    count = 0

                tables.append({
                    "name": table_name,
                    "count": count
                })

        except Exception as e:
            print("Tables Error:", e)

        cursor.close()

        try:
            cur2 = conn.cursor(DictCursor)

            cur2.execute("""
                SELECT
                    o.id,
                    u.username,
                    o.total_amount,
                    o.status,
                    o.order_date
                FROM orders o
                LEFT JOIN users u ON o.user_id = u.id
                ORDER BY o.order_date DESC
                LIMIT 6
            """)

            orders_list = cur2.fetchall()
            cur2.close()

        except Exception as e:
            print("Recent Orders Error:", e)

        try:
            cur3 = conn.cursor(DictCursor)

            cur3.execute("""
                SELECT
                    p.*,
                    c.name AS category_name
                FROM products p
                LEFT JOIN categories c ON p.category = c.id
                ORDER BY p.id DESC
                LIMIT 5
            """)

            products_list = cur3.fetchall()
            cur3.close()

        except Exception as e:
            print("Recent Products Error:", e)

        conn.close()

    pending = sum(
        1 for order in orders_list
        if order.get("status") == "Pending"
    )

    return render_template(
        "admin/dashboard.html",
        stats=stats,
        tables=tables,
        orders=orders_list,
        products=products_list,
        pending_orders=pending
    )


# =====================================================
# PRODUCTS
# =====================================================

@admin_bp.route("/products")
@admin_login_required
def products():

    conn = get_db_connection()
    products_list = []
    categories_list = []

    if conn:
        cursor = conn.cursor(DictCursor)

        try:
            cursor.execute("""
                SELECT
                    p.id,
                    p.name,
                    p.price,
                    p.discount,
                    p.image_url,
                    p.description,
                    c.name AS category_name,
                    s.subcat_name AS subcategory_name
                FROM products p
                LEFT JOIN categories c ON p.category = c.id
                LEFT JOIN subcategories s ON p.subcategory = s.id
                ORDER BY p.id DESC
            """)

            products_list = cursor.fetchall()

            cursor.execute("""
                SELECT id, name
                FROM categories
                ORDER BY name
            """)

            categories_list = cursor.fetchall()

        except Exception as e:
            print("Products Page Error:", e)

        finally:
            cursor.close()
            conn.close()

    return render_template(
        "admin/products.html",
        products=products_list,
        categories=categories_list
    )


# =====================================================
# ADD PRODUCT
# =====================================================

@admin_bp.route("/products/add", methods=["GET", "POST"])
@admin_login_required
def add_product():

    categories = []
    subcategories = []

    conn = get_db_connection()

    if conn:
        cursor = conn.cursor(DictCursor)

        try:
            cursor.execute("""
                SELECT id, name
                FROM categories
                ORDER BY name
            """)
            categories = cursor.fetchall()

            cursor.execute("""
                SELECT id, subcat_name, category_id
                FROM subcategories
                ORDER BY subcat_name
            """)
            subcategories = cursor.fetchall()

        except Exception as e:
            print("Add Product Categories Error:", e)

        finally:
            cursor.close()
            conn.close()

    if request.method == "POST":

        name = request.form.get("name", "").strip()
        category = request.form.get("category") or None
        subcategory = request.form.get("subcategory") or None
        price = request.form.get("price")
        discount = request.form.get("discount") or 0
        description = request.form.get("description", "").strip()

        image_file = request.files.get("image_file")
        image_filename = None

        image_url_ext = request.form.get(
            "image_url_ext", ""
        ).strip()

        if image_file and image_file.filename:
            filename = secure_filename(image_file.filename)

            upload_folder = os.path.join(
                current_app.root_path,
                "static",
                "uploads"
            )

            os.makedirs(upload_folder, exist_ok=True)

            image_file.save(
                os.path.join(upload_folder, filename)
            )

            image_filename = filename

        elif image_url_ext:
            image_filename = image_url_ext

        conn = get_db_connection()

        if not conn:
            flash("Database connection failed!", "danger")
            return redirect(url_for("admin.add_product"))

        cursor = conn.cursor()

        try:
            cursor.execute("""
                INSERT INTO products
                (
                    name,
                    category,
                    subcategory,
                    price,
                    discount,
                    description,
                    image_url
                )
                VALUES (%s, %s, %s, %s, %s, %s, %s)
            """, (
                name,
                category,
                subcategory,
                price,
                discount,
                description,
                image_filename
            ))

            conn.commit()
            flash("Product added successfully!", "success")

        except Exception as e:
            conn.rollback()
            print("Add Product Error:", e)
            flash(f"Product add failed: {e}", "danger")

        finally:
            cursor.close()
            conn.close()

        return redirect(url_for("admin.products"))

    return render_template(
        "admin/add_product.html",
        categories=categories,
        subcategories=subcategories,
        product=None
    )


# =====================================================
# EDIT PRODUCT
# =====================================================

@admin_bp.route(
    "/products/edit/<int:product_id>",
    methods=["GET", "POST"]
)
@admin_login_required
def edit_product(product_id):

    conn = get_db_connection()

    if not conn:
        flash("Database connection failed!", "danger")
        return redirect(url_for("admin.products"))

    cursor = conn.cursor(DictCursor)

    try:
        cursor.execute(
            "SELECT * FROM products WHERE id=%s",
            (product_id,)
        )

        product = cursor.fetchone()

        if not product:
            flash("Product not found!", "danger")
            return redirect(url_for("admin.products"))

        cursor.execute("""
            SELECT id, name
            FROM categories
            ORDER BY name
        """)
        categories = cursor.fetchall()

        cursor.execute("""
            SELECT id, subcat_name, category_id
            FROM subcategories
            ORDER BY subcat_name
        """)
        subcategories = cursor.fetchall()

    except Exception as e:
        print("Edit Product Error:", e)
        flash("Unable to load product.", "danger")
        return redirect(url_for("admin.products"))

    finally:
        cursor.close()
        conn.close()

    if request.method == "POST":

        name = request.form.get("name", "").strip()
        category = request.form.get("category") or None
        subcategory = request.form.get("subcategory") or None
        price = request.form.get("price")
        discount = request.form.get("discount") or 0
        description = request.form.get("description", "").strip()

        image_file = request.files.get("image_file")
        image_filename = product.get("image_url")

        image_url_ext = request.form.get(
            "image_url_ext", ""
        ).strip()

        if image_file and image_file.filename:
            filename = secure_filename(image_file.filename)

            upload_folder = os.path.join(
                current_app.root_path,
                "static",
                "uploads"
            )

            os.makedirs(upload_folder, exist_ok=True)

            image_file.save(
                os.path.join(upload_folder, filename)
            )

            image_filename = filename

        elif image_url_ext:
            image_filename = image_url_ext

        conn = get_db_connection()

        if not conn:
            flash("Database connection failed!", "danger")
            return redirect(url_for("admin.products"))

        cursor = conn.cursor()

        try:
            cursor.execute("""
                UPDATE products
                SET
                    name=%s,
                    category=%s,
                    subcategory=%s,
                    price=%s,
                    discount=%s,
                    description=%s,
                    image_url=%s
                WHERE id=%s
            """, (
                name,
                category,
                subcategory,
                price,
                discount,
                description,
                image_filename,
                product_id
            ))

            conn.commit()
            flash("Product updated successfully!", "success")

        except Exception as e:
            conn.rollback()
            print("Update Product Error:", e)
            flash(f"Update failed: {e}", "danger")

        finally:
            cursor.close()
            conn.close()

        return redirect(url_for("admin.products"))

    return render_template(
        "admin/add_product.html",
        product=product,
        categories=categories,
        subcategories=subcategories
    )


# =====================================================
# DELETE PRODUCT
# =====================================================

@admin_bp.route(
    "/products/delete/<int:product_id>",
    methods=["POST"]
)
@admin_login_required
def delete_product(product_id):

    conn = get_db_connection()

    if not conn:
        flash("Database connection failed!", "danger")
        return redirect(url_for("admin.products"))

    cursor = conn.cursor()

    try:
        cursor.execute(
            "DELETE FROM products WHERE id=%s",
            (product_id,)
        )

        conn.commit()
        flash("Product deleted successfully!", "success")

    except Exception as e:
        conn.rollback()
        print("Delete Product Error:", e)
        flash(f"Delete failed: {e}", "danger")

    finally:
        cursor.close()
        conn.close()

    return redirect(url_for("admin.products"))


# =====================================================
# AJAX SUBCATEGORIES
# =====================================================

@admin_bp.route("/subcategories/<int:category_id>")
@admin_login_required
def get_subcategories(category_id):

    conn = get_db_connection()

    if not conn:
        return jsonify([]), 500

    cursor = conn.cursor(DictCursor)

    try:
        cursor.execute("""
            SELECT id, subcat_name
            FROM subcategories
            WHERE category_id=%s
            ORDER BY subcat_name
        """, (category_id,))

        subcategories = cursor.fetchall()

        return jsonify(subcategories)

    except Exception as e:
        print("Subcategory Error:", e)
        return jsonify([]), 500

    finally:
        cursor.close()
        conn.close()


# =====================================================
# USERS
# =====================================================

@admin_bp.route("/users")
@admin_login_required
def users():

    conn = get_db_connection()
    users_list = []

    if conn:
        cursor = conn.cursor(DictCursor)

        try:
            cursor.execute("""
                SELECT
                    u.id,
                    u.username,
                    u.email,
                    u.created_at,
                    COUNT(o.id) AS order_count,
                    COALESCE(SUM(o.total_amount), 0) AS total_spent
                FROM users u
                LEFT JOIN orders o ON o.user_id = u.id
                GROUP BY u.id
                ORDER BY u.created_at DESC
            """)

            users_list = cursor.fetchall()

        except Exception as e:
            print("Users Error:", e)

        finally:
            cursor.close()
            conn.close()

    return render_template(
        "admin/users.html",
        users=users_list
    )


# =====================================================
# DELETE USER
# =====================================================

@admin_bp.route(
    "/users/delete/<int:user_id>",
    methods=["POST"]
)
@admin_login_required
def delete_user(user_id):

    conn = get_db_connection()

    if not conn:
        flash("Database connection failed.", "danger")
        return redirect(url_for("admin.users"))

    cursor = conn.cursor()

    try:
        cursor.execute(
            "DELETE FROM cart_items WHERE user_id=%s",
            (user_id,)
        )

        cursor.execute("""
            DELETE FROM order_items
            WHERE order_id IN (
                SELECT id FROM orders WHERE user_id=%s
            )
        """, (user_id,))

        cursor.execute(
            "DELETE FROM orders WHERE user_id=%s",
            (user_id,)
        )

        cursor.execute(
            "DELETE FROM users WHERE id=%s",
            (user_id,)
        )

        conn.commit()

        flash("Customer deleted successfully.", "success")

    except Exception as e:
        conn.rollback()
        print("Delete User Error:", e)
        flash(f"Error deleting customer: {e}", "danger")

    finally:
        cursor.close()
        conn.close()

    return redirect(url_for("admin.users"))


# =====================================================
# ORDERS
# =====================================================

@admin_bp.route("/orders")
@admin_login_required
def orders():

    conn = get_db_connection()
    orders_list = []

    if conn:
        cursor = conn.cursor(DictCursor)

        try:
            cursor.execute("""
                SELECT
                    o.id,
                    o.user_id,
                    u.username,
                    o.total_amount,
                    o.status,
                    o.order_date,
                    o.shipping_address
                FROM orders o
                LEFT JOIN users u ON o.user_id = u.id
                ORDER BY o.order_date DESC
            """)

            orders_list = cursor.fetchall()

        except Exception as e:
            print("Orders Error:", e)

        finally:
            cursor.close()
            conn.close()

    return render_template(
        "admin/orders.html",
        orders=orders_list
    )


# =====================================================
# UPDATE ORDER STATUS
# =====================================================

@admin_bp.route(
    "/orders/update/<int:order_id>",
    methods=["POST"]
)
@admin_login_required
def update_order_status(order_id):

    new_status = request.form.get("status")

    allowed = [
        "Pending",
        "Processing",
        "Shipped",
        "Delivered",
        "Cancelled"
    ]

    if new_status not in allowed:
        flash("Invalid status value.", "danger")
        return redirect(url_for("admin.orders"))

    conn = get_db_connection()

    if not conn:
        flash("Database connection failed!", "danger")
        return redirect(url_for("admin.orders"))

    cursor = conn.cursor()

    try:
        cursor.execute("""
            UPDATE orders
            SET status=%s
            WHERE id=%s
        """, (new_status, order_id))

        conn.commit()

        flash(
            f"Order #{order_id} status updated to {new_status}.",
            "success"
        )

    except Exception as e:
        conn.rollback()
        print("Order Update Error:", e)
        flash("Order update failed.", "danger")

    finally:
        cursor.close()
        conn.close()

    return redirect(url_for("admin.orders"))


# =====================================================
# CATEGORIES
# =====================================================

@admin_bp.route("/categories")
@admin_login_required
def categories():

    conn = get_db_connection()

    cats_list = []
    subs_map = {}

    if conn:
        cursor = conn.cursor(DictCursor)

        try:
            cursor.execute("""
                SELECT
                    c.id,
                    c.name,
                    COUNT(DISTINCT p.id) AS product_count,
                    COUNT(DISTINCT s.id) AS subcat_count
                FROM categories c
                LEFT JOIN products p ON p.category = c.id
                LEFT JOIN subcategories s ON s.category_id = c.id
                GROUP BY c.id
                ORDER BY c.name
            """)

            cats_list = cursor.fetchall()

            cursor.execute("""
                SELECT id, subcat_name, category_id
                FROM subcategories
                ORDER BY subcat_name
            """)

            for row in cursor.fetchall():
                subs_map.setdefault(
                    row["category_id"], []
                ).append(row)

        except Exception as e:
            print("Categories Error:", e)

        finally:
            cursor.close()
            conn.close()

    return render_template(
        "admin/categories.html",
        categories=cats_list,
        subcategories_map=subs_map
    )


# =====================================================
# ADD CATEGORY
# =====================================================

@admin_bp.route("/categories/add", methods=["POST"])
@admin_login_required
def add_category():

    name = request.form.get("name", "").strip()

    if not name:
        flash("Category name is required.", "danger")
        return redirect(url_for("admin.categories"))

    conn = get_db_connection()

    if conn:
        cursor = conn.cursor()

        try:
            cursor.execute(
                "INSERT INTO categories (name) VALUES (%s)",
                (name,)
            )

            conn.commit()
            flash(f"Category '{name}' added successfully!", "success")

        except Exception as e:
            conn.rollback()
            flash(f"Error: {e}", "danger")

        finally:
            cursor.close()
            conn.close()

    return redirect(url_for("admin.categories"))


# =====================================================
# EDIT CATEGORY
# =====================================================

@admin_bp.route(
    "/categories/edit/<int:cat_id>",
    methods=["POST"]
)
@admin_login_required
def edit_category(cat_id):

    name = request.form.get("name", "").strip()

    if not name:
        flash("Category name is required.", "danger")
        return redirect(url_for("admin.categories"))

    conn = get_db_connection()

    if conn:
        cursor = conn.cursor()

        try:
            cursor.execute("""
                UPDATE categories
                SET name=%s
                WHERE id=%s
            """, (name, cat_id))

            conn.commit()
            flash("Category updated successfully.", "success")

        except Exception as e:
            conn.rollback()
            flash(f"Error: {e}", "danger")

        finally:
            cursor.close()
            conn.close()

    return redirect(url_for("admin.categories"))


# =====================================================
# DELETE CATEGORY
# =====================================================

@admin_bp.route(
    "/categories/delete/<int:cat_id>",
    methods=["POST"]
)
@admin_login_required
def delete_category(cat_id):

    conn = get_db_connection()

    if not conn:
        flash("Database connection failed.", "danger")
        return redirect(url_for("admin.categories"))

    cursor = conn.cursor(DictCursor)

    try:
        cursor.execute("""
            SELECT COUNT(*) AS cnt
            FROM products
            WHERE category=%s
        """, (cat_id,))

        row = cursor.fetchone()

        if row and row["cnt"] > 0:
            flash(
                f"Cannot delete — {row['cnt']} products use this category.",
                "danger"
            )
            return redirect(url_for("admin.categories"))

        cursor.execute(
            "DELETE FROM categories WHERE id=%s",
            (cat_id,)
        )

        conn.commit()
        flash("Category deleted.", "success")

    except Exception as e:
        conn.rollback()
        flash(f"Category delete error: {e}", "danger")

    finally:
        cursor.close()
        conn.close()

    return redirect(url_for("admin.categories"))


# =====================================================
# ADD SUBCATEGORY
# =====================================================

@admin_bp.route("/subcategories/add", methods=["POST"])
@admin_login_required
def add_subcategory():

    name = request.form.get("name", "").strip()
    cat_id = request.form.get("category_id")

    if not name or not cat_id:
        flash(
            "Subcategory name and category are required.",
            "danger"
        )
        return redirect(url_for("admin.categories"))

    conn = get_db_connection()

    if conn:
        cursor = conn.cursor()

        try:
            cursor.execute("""
                INSERT INTO subcategories
                (subcat_name, category_id)
                VALUES (%s, %s)
            """, (name, cat_id))

            conn.commit()
            flash(f"Subcategory '{name}' added!", "success")

        except Exception as e:
            conn.rollback()
            flash(f"Error: {e}", "danger")

        finally:
            cursor.close()
            conn.close()

    return redirect(url_for("admin.categories"))


# =====================================================
# DELETE SUBCATEGORY
# =====================================================

@admin_bp.route(
    "/subcategories/delete/<int:sub_id>",
    methods=["POST"]
)
@admin_login_required
def delete_subcategory(sub_id):

    conn = get_db_connection()

    if conn:
        cursor = conn.cursor()

        try:
            cursor.execute(
                "DELETE FROM subcategories WHERE id=%s",
                (sub_id,)
            )

            conn.commit()
            flash("Subcategory deleted.", "success")

        except Exception as e:
            conn.rollback()
            flash(f"Delete error: {e}", "danger")

        finally:
            cursor.close()
            conn.close()

    return redirect(url_for("admin.categories"))


# =====================================================
# LOGOUT
# =====================================================

@admin_bp.route("/logout")
@admin_login_required
def logout():

    session.pop("admin_logged_in", None)
    session.pop("admin_id", None)
    session.pop("admin_username", None)

    flash("Logged out successfully!", "success")

    return redirect(url_for("admin.login"))
