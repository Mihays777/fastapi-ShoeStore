from datetime import date, timedelta
from decimal import ROUND_HALF_UP, Decimal

DISCOUNT_PERCENT = 25


def previous_month_bounds(today: date):
    """Первый день прошлого и первый день текущего календарного месяца."""
    current_start = today.replace(day=1)
    previous_start = (current_start - timedelta(days=1)).replace(day=1)
    return previous_start, current_start


def final_price(price, has_recent_orders: bool) -> float:
    """Скидка 25%, если в прошлом календарном месяце товар не заказывали."""
    value = Decimal(str(price))
    if not has_recent_orders:
        value = value * (100 - DISCOUNT_PERCENT) / 100
    return float(value.quantize(Decimal("0.01"), rounding=ROUND_HALF_UP))


def recently_ordered_ids(cursor, today: date) -> set:
    start, end = previous_month_bounds(today)
    cursor.execute(
        """
        SELECT DISTINCT s.product_id
        FROM order_item i
        JOIN customer_order o ON o.id = i.order_id
        JOIN stock_item s ON s.id = i.stock_item_id
        WHERE o.order_date >= %s AND o.order_date < %s
        """,
        (start.isoformat().replace("-", ""), end.isoformat().replace("-", "")),
    )
    return {row["product_id"] for row in cursor.fetchall()}
