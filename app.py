import os

from flask import Flask, redirect, render_template, request, url_for
from sqlalchemy import create_engine, text


DATABASE_URL = os.getenv(
    "DATABASE_URL",
    "postgresql+psycopg2://masterfloor_user:masterfloor_password@localhost:5432/masterfloor",
)

app = Flask(__name__)
engine = create_engine(DATABASE_URL, future=True)


# Складской функционал временно отключен по запросу.
# def init_warehouse_tables() -> None:
#     with engine.begin() as conn:
#         conn.execute(text("CREATE TABLE IF NOT EXISTS materials (...)"))
#         conn.execute(text("CREATE TABLE IF NOT EXISTS material_movements (...)"))
#         conn.execute(text("CREATE TABLE IF NOT EXISTS product_movements (...)"))
#
# init_warehouse_tables()


def calculate_discount(total_sales: int) -> int:
    if total_sales >= 300000:
        return 15
    if total_sales >= 50000:
        return 10
    if total_sales >= 10000:
        return 5
    return 0


@app.get("/")
def index():
    with engine.connect() as conn:
        partners_count = conn.execute(text("SELECT COUNT(*) FROM partners")).scalar_one()
        products_count = conn.execute(text("SELECT COUNT(*) FROM products")).scalar_one()
        sales_count = conn.execute(text("SELECT COUNT(*) FROM partner_sales")).scalar_one()
        total_volume = conn.execute(
            text("SELECT COALESCE(SUM(quantity), 0) FROM partner_sales")
        ).scalar_one()

    stats = {
        "partners_count": partners_count,
        "products_count": products_count,
        "sales_count": sales_count,
        "total_volume": total_volume,
    }
    return render_template("index.html", stats=stats)


@app.get("/partners")
def partners():
    with engine.connect() as conn:
        rows = conn.execute(
            text(
                """
                SELECT id, partner_type, name, director_name, email, phone, legal_address, inn, rating
                FROM partners
                ORDER BY name
                """
            )
        ).mappings().all()

    partners_list = []
    with engine.connect() as conn:
        for row in rows:
            row_dict = dict(row)
            total_sales = conn.execute(
                text("SELECT COALESCE(SUM(quantity), 0) FROM partner_sales WHERE partner_id = :partner_id"),
                {"partner_id": row_dict["id"]},
            ).scalar_one()
            row_dict["total_sales"] = total_sales
            row_dict["discount"] = calculate_discount(total_sales)
            partners_list.append(row_dict)

    return render_template("partners.html", partners=partners_list)


@app.route("/partners/new", methods=["GET", "POST"])
def create_partner():
    if request.method == "POST":
        payload = {
            "partner_type": request.form["partner_type"].strip(),
            "name": request.form["name"].strip(),
            "director_name": request.form["director_name"].strip(),
            "email": request.form["email"].strip(),
            "phone": request.form["phone"].strip(),
            "legal_address": request.form["legal_address"].strip(),
            "inn": request.form["inn"].strip(),
            "rating": int(request.form["rating"]),
        }

        with engine.begin() as conn:
            conn.execute(
                text(
                    "SELECT setval('partners_id_seq', COALESCE((SELECT MAX(id) FROM partners), 1), true)"
                )
            )
            conn.execute(
                text(
                    """
                    INSERT INTO partners (
                        partner_type, name, director_name, email, phone, legal_address, inn, rating
                    )
                    VALUES (
                        :partner_type, :name, :director_name, :email, :phone, :legal_address, :inn, :rating
                    )
                    """
                ),
                payload,
            )

        return redirect(url_for("partners"))

    return render_template("partner_form.html")


@app.get("/products")
def products():
    with engine.connect() as conn:
        rows = conn.execute(
            text(
                """
                SELECT id, product_type_id, name, article, min_price
                FROM products
                ORDER BY name
                """
            )
        ).mappings().all()

    products_list = []
    with engine.connect() as conn:
        for row in rows:
            row_dict = dict(row)
            product_type = conn.execute(
                text("SELECT name FROM product_types WHERE id = :type_id"),
                {"type_id": row_dict["product_type_id"]},
            ).scalar_one()
            row_dict["product_type"] = product_type
            products_list.append(row_dict)

    return render_template("products.html", products=products_list)


# Складской функционал временно отключен по запросу.
# @app.get("/warehouse")
# def warehouse():
#     ...
#
# @app.post("/warehouse/material-move")
# def create_material_movement():
#     ...
#
# @app.post("/warehouse/product-move")
# def create_product_movement():
#     ...


if __name__ == "__main__":
    port = int(os.getenv("PORT", "5001"))
    app.run(host="0.0.0.0", port=port, debug=True)
