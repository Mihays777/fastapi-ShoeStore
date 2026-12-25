from datetime import datetime, timedelta, timezone

from fastapi import APIRouter, Depends, Header, HTTPException
from jose import JWTError, jwt
from pydantic import BaseModel

from db import get_cursor

SECRET_KEY = "chudo_obuv_secret_key"
ALGORITHM = "HS256"
ADMIN = "Администратор"
MANAGER = "Менеджер"

router = APIRouter(prefix="/api", tags=["auth"])


class LoginRequest(BaseModel):
    login: str


def find_user(login: str):
    with get_cursor() as cursor:
        cursor.execute(
            """
            SELECT u.id, u.login, u.last_name, u.first_name, u.middle_name, r.name AS role
            FROM app_user u
            JOIN role r ON r.id = u.role_id
            WHERE u.login = %s
            """,
            (login,),
        )
        return cursor.fetchone()


@router.post("/login")
def login(body: LoginRequest):
    user = find_user(body.login.strip())
    if not user:
        raise HTTPException(401, "Пользователь с таким логином не найден. Проверьте раскладку и повторите ввод.")
    expires = datetime.now(timezone.utc) + timedelta(hours=8)
    token = jwt.encode({"sub": user["login"], "exp": expires}, SECRET_KEY, ALGORITHM)
    return {
        "token": token,
        "role": user["role"],
        "full_name": f"{user['last_name']} {user['first_name']} {user['middle_name']}",
    }


def current_user(token: str = Header("")):
    try:
        payload = jwt.decode(token, SECRET_KEY, algorithms=ALGORITHM)
    except JWTError:
        raise HTTPException(401, "Сеанс завершён. Войдите в систему заново.")
    user = find_user(payload.get("sub"))
    if not user:
        raise HTTPException(401, "Пользователь не найден. Войдите в систему заново.")
    return user


def staff_user(user=Depends(current_user)):
    if user["role"] not in (ADMIN, MANAGER):
        raise HTTPException(403, "Действие доступно только менеджеру и администратору.")
    return user


def admin_user(user=Depends(current_user)):
    if user["role"] != ADMIN:
        raise HTTPException(403, "Действие доступно только администратору.")
    return user


@router.get("/clients")
def get_clients(user=Depends(staff_user)):
    with get_cursor() as cursor:
        cursor.execute("SELECT id, last_name, first_name, middle_name FROM app_user ORDER BY last_name, first_name")
        return [
            {"id": row["id"], "full_name": f"{row['last_name']} {row['first_name']} {row['middle_name']}"}
            for row in cursor.fetchall()
        ]
