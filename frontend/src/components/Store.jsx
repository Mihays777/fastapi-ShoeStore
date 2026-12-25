import { createContext, useContext, useEffect, useState } from 'react'

const StoreContext = createContext(null)

export const useStore = () => useContext(StoreContext)

const read = (key, fallback) => JSON.parse(localStorage.getItem(key) || 'null') ?? fallback

export function StoreProvider({ children }) {
  const [session, setSession] = useState(() => read('session', null))
  const [cart, setCart] = useState(() => read('cart', []))

  useEffect(() => {
    localStorage.setItem('cart', JSON.stringify(cart))
  }, [cart])

  const login = (data) => {
    localStorage.setItem('session', JSON.stringify(data))
    setSession(data)
  }

  const logout = () => {
    localStorage.removeItem('session')
    setSession(null)
    setCart([])
  }

  const isAdmin = session?.role === 'Администратор'
  const isStaff = isAdmin || session?.role === 'Менеджер'

  return (
    <StoreContext.Provider value={{ session, cart, setCart, login, logout, isAdmin, isStaff }}>
      {children}
    </StoreContext.Provider>
  )
}
