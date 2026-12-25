import logging
from pathlib import Path

import uvicorn
from fastapi import FastAPI, Request
from fastapi.responses import JSONResponse
from fastapi.staticfiles import StaticFiles

from src.controllers import auth, catalog, orders

app = FastAPI(title="Чудо Обувь", description="API заказа обуви")
app.mount("/api/images", StaticFiles(directory=Path(__file__).parent / "src" / "static" / "images"), name="images")
app.include_router(auth.router)
app.include_router(catalog.router)
app.include_router(orders.router)


@app.exception_handler(Exception)
async def handle_error(request: Request, error: Exception):
    logging.exception("Ошибка обработки запроса")
    message = "Ошибка сервера. Проверьте, что SQL Server запущен, и повторите действие."
    return JSONResponse({"detail": message}, status_code=500)


if __name__ == "__main__":
    uvicorn.run("main:app", host="0.0.0.0", port=8002, reload=True)
