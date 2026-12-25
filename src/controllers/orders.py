from datetime import date

from fastapi import APIRouter, Depends, HTTPException
from pydantic import BaseModel, Field

from .auth import ADMIN, MANAGER, admin_user, current_user, staff_user
from db import get_cursor
from .pricing import final_price, recently_ordered_ids

router = APIRouter(prefix="/api/orders", tags=["orders"])


class OrderLine(BaseModel):
    stock_item_id: int
    quantity: int = Field(gt=0)


class OrderCreate(BaseModel):
    items: list[OrderLine] = Field(min_length=1)
    client_id: int | None = None


class OrderUpdate(BaseModel):
    order_date: date


def reserve_item(cursor, order_id: int, line: OrderLine, recent_ids: set):
    """Списывает пары со склада и добавляет позицию в заказ."""
    cursor.execute(
        """
        SELECT s.product_id, s.quantity, p.price, p.name
        FROM stock_item s
        JOIN product p ON p.id = s.product_id
        WHERE s.id = %s
        """,
        (line.stock_item_id,),
    )
    stock = cursor.fetchone()
    if not stock:
        raise HTTPException(404, "Выбранный размер больше не продаётся. Удалите его из заказа.")
    cursor.execute(
        "UPDATE stock_item SET quantity = quantity - %s WHERE id = %s AND quantity >= %s",
        (line.quantity, line.stock_item_id, line.quantity),
    )
    if cursor.rowcount == 0:
        raise HTTPException(409, f"Недостаточно пар «{stock['name']}»: доступно {stock['quantity']}. Уменьшите количество.")
    price = final_price(stock["price"], stock["product_id"] in recent_ids)
    cursor.execute(
        "INSERT INTO order_item (order_id, stock_item_id, quantity, unit_price) VALUES (%s, %s, %s, %s)",
        (order_id, line.stock_item_id, line.quantity, price),
    )


@router.post("", status_code=201)
def create_order(body: OrderCreate, user=Depends(current_user)):
    client_id = user["id"]
    if body.client_id and body.client_id != user["id"]:
        if user["role"] not in (ADMIN, MANAGER):
            raise HTTPException(403, "Оформить заказ на другого клиента может только сотрудник.")
        client_id = body.client_id
    ids = [line.stock_item_id for line in body.items]
    if len(ids) != len(set(ids)):
        raise HTTPException(422, "Одна и та же позиция указана дважды. Объедините количество.")
    with get_cursor() as cursor:
        cursor.execute("SELECT id FROM app_user WHERE id = %s", (client_id,))
        if not cursor.fetchone():
            raise HTTPException(404, "Клиент не найден. Выберите клиента из списка.")
        # скидка определяется до добавления нового заказа
        recent_ids = recently_ordered_ids(cursor, date.today())
        cursor.execute(
            "INSERT INTO customer_order (order_date, user_id) OUTPUT INSERTED.id VALUES (%s, %s)",
            (date.today().strftime("%Y%m%d"), client_id),
        )
        order_id = cursor.fetchone()["id"]
        for line in body.items:
            reserve_item(cursor, order_id, line, recent_ids)
    return {"id": order_id}


@router.get("")
def get_orders(user=Depends(staff_user)):
    with get_cursor() as cursor:
        cursor.execute(
            """
            SELECT o.id, o.order_date, u.last_name, u.first_name, u.middle_name
            FROM customer_order o
            JOIN app_user u ON u.id = o.user_id
            ORDER BY o.order_date DESC, o.id DESC
            """
        )
        return [
            {
                "id": row["id"],
                "order_date": str(row["order_date"])[:10],
                "client": f"{row['last_name']} {row['first_name']} {row['middle_name']}",
            }
            for row in cursor.fetchall()
        ]


def load_order(cursor, order_id: int):
    cursor.execute(
        """
        SELECT o.id, o.order_date, u.last_name, u.first_name, u.middle_name
        FROM customer_order o
        JOIN app_user u ON u.id = o.user_id
        WHERE o.id = %s
        """,
        (order_id,),
    )
    order = cursor.fetchone()
    if not order:
        raise HTTPException(404, "Заказ не найден. Возможно, его уже удалили.")
    cursor.execute(
        """
        SELECT i.id, i.stock_item_id, p.name, m.name AS manufacturer, z.value AS size,
               i.quantity, i.unit_price
        FROM order_item i
        JOIN stock_item s ON s.id = i.stock_item_id
        JOIN product p ON p.id = s.product_id
        JOIN manufacturer m ON m.id = p.manufacturer_id
        JOIN shoe_size z ON z.id = s.size_id
        WHERE i.order_id = %s
        ORDER BY i.id
        """,
        (order_id,),
    )
    items = [
        {**item, "size": float(item["size"]), "unit_price": float(item["unit_price"])}
        for item in cursor.fetchall()
    ]
    return {
        "id": order["id"],
        "order_date": str(order["order_date"])[:10],
        "client": f"{order['last_name']} {order['first_name']} {order['middle_name']}",
        "items": items,
        "total": round(sum(item["unit_price"] * item["quantity"] for item in items), 2),
    }


def return_to_stock(cursor, stock_item_id: int, quantity: int):
    cursor.execute("UPDATE stock_item SET quantity = quantity + %s WHERE id = %s", (quantity, stock_item_id))


@router.get("/{order_id}")
def get_order(order_id: int, user=Depends(staff_user)):
    with get_cursor() as cursor:
        return load_order(cursor, order_id)


@router.delete("/{order_id}", status_code=204)
def delete_order(order_id: int, user=Depends(staff_user)):
    with get_cursor() as cursor:
        for item in load_order(cursor, order_id)["items"]:
            return_to_stock(cursor, item["stock_item_id"], item["quantity"])
        cursor.execute("DELETE FROM customer_order WHERE id = %s", (order_id,))


@router.patch("/{order_id}")
def update_order(order_id: int, body: OrderUpdate, user=Depends(admin_user)):
    if body.order_date > date.today() or body.order_date.year < 2000:
        raise HTTPException(422, "Дата заказа должна быть не раньше 2000 года и не позже сегодняшней.")
    with get_cursor() as cursor:
        load_order(cursor, order_id)
        cursor.execute(
            "UPDATE customer_order SET order_date = %s WHERE id = %s",
            (body.order_date.strftime("%Y%m%d"), order_id),
        )
        return load_order(cursor, order_id)


@router.delete("/{order_id}/items/{item_id}")
def delete_order_item(order_id: int, item_id: int, user=Depends(admin_user)):
    with get_cursor() as cursor:
        items = load_order(cursor, order_id)["items"]
        item = next((entry for entry in items if entry["id"] == item_id), None)
        if not item:
            raise HTTPException(404, "Позиция не найдена. Обновите страницу.")
        if len(items) == 1:
            raise HTTPException(409, "Это единственная позиция. Чтобы убрать её, удалите заказ целиком.")
        return_to_stock(cursor, item["stock_item_id"], item["quantity"])
        cursor.execute("DELETE FROM order_item WHERE id = %s", (item_id,))
        return load_order(cursor, order_id)
