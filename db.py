from contextlib import contextmanager

import pymssql

SERVER = "127.0.0.1"
USER = "test"
PASSWORD = "12345"
DATABASE = "ChudoObuv"


@contextmanager
def get_cursor():
    """Курсор в одной транзакции: фиксация при успехе, откат при ошибке."""
    connection = pymssql.connect(SERVER, USER, PASSWORD, DATABASE, charset="UTF-8")
    try:
        yield connection.cursor(as_dict=True)
        connection.commit()
    except Exception:
        connection.rollback()
        raise
    finally:
        connection.close()
