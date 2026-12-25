from datetime import date

from fastapi import APIRouter, HTTPException

from db import get_cursor
from .pricing import final_price, recently_ordered_ids

router = APIRouter(prefix="/api", tags=["catalog"])

PRODUCT_QUERY = """
    SELECT p.id, p.name, p.description, p.composition, p.image, p.price,
           c.name AS category, sc.name AS subcategory, m.name AS manufacturer,
           COALESCE((SELECT SUM(quantity) FROM stock_item WHERE product_id = p.id), 0) AS total_quantity
    FROM product p
    JOIN subcategory sc ON sc.id = p.subcategory_id
    JOIN category c ON c.id = sc.category_id
    JOIN manufacturer m ON m.id = p.manufacturer_id
"""


def to_card(row, recent_ids):
    price = float(row["price"])
    row["price"] = price
    row["final_price"] = final_price(price, row["id"] in recent_ids)
    return row


@router.get("/products")
def get_products():
    with get_cursor() as cursor:
        recent_ids = recently_ordered_ids(cursor, date.today())
        cursor.execute(PRODUCT_QUERY + " ORDER BY p.name")
        return [to_card(row, recent_ids) for row in cursor.fetchall()]


@router.get("/products/{product_id}")
def get_product(product_id: int):
    with get_cursor() as cursor:
        recent_ids = recently_ordered_ids(cursor, date.today())
        cursor.execute(PRODUCT_QUERY + " WHERE p.id = %s", (product_id,))
        row = cursor.fetchone()
        if not row:
            raise HTTPException(404, "Товар не найден. Вернитесь в каталог и выберите другой.")
        product = to_card(row, recent_ids)
        cursor.execute(
            """
            SELECT s.id AS stock_item_id, z.value AS size, s.quantity
            FROM stock_item s
            JOIN shoe_size z ON z.id = s.size_id
            WHERE s.product_id = %s
            ORDER BY z.value
            """,
            (product_id,),
        )
        product["sizes"] = [{**size, "size": float(size["size"])} for size in cursor.fetchall()]
        return product
