import { useEffect } from 'react'
import { Link, useNavigate } from 'react-router-dom'
import { useDialog } from './Dialog.jsx'
import { useStore } from './Store.jsx'

export default function Page({ title, back, children }) {
  const { session, cart, logout, isStaff } = useStore()
  const dialog = useDialog()
  const navigate = useNavigate()

  useEffect(() => {
    document.title = `${title} — Чудо Обувь`
  }, [title])

  const handleLogout = async () => {
    if (cart.length && !(await dialog.confirm('Неподтверждённый заказ будет удалён. Выйти?'))) {
      return
    }
    logout()
    navigate('/')
  }

  return (
    <>
      <header>
        <Link to="/">
          <img className="logo" src="/logo.png" alt="Чудо Обувь" />
        </Link>
        <nav>
          <Link to="/">Каталог</Link>
          {session && <Link to="/cart">Мой заказ ({cart.length})</Link>}
          {isStaff && <Link to="/orders">Заказы</Link>}
        </nav>
        <div className="user">
          {session ? (
            <>
              <b>{session.full_name}</b>
              <span>{session.role}</span>
              <button onClick={handleLogout}>Выйти</button>
            </>
          ) : (
            <Link className="button accent" to="/login">Войти</Link>
          )}
        </div>
      </header>
      <main>
        {back && <button onClick={() => navigate(back)}>← Назад</button>}
        <h1>{title}</h1>
        {children}
      </main>
    </>
  )
}
