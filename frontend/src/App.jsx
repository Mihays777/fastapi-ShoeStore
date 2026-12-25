import { Navigate, Route, Routes } from 'react-router-dom'
import { DialogProvider } from './components/Dialog.jsx'
import { StoreProvider, useStore } from './components/Store.jsx'
import Cart from './pages/Cart.jsx'
import Catalog from './pages/Catalog.jsx'
import Login from './pages/Login.jsx'
import Order from './pages/Order.jsx'
import Orders from './pages/Orders.jsx'
import Product from './pages/Product.jsx'

function Guard({ staff, children }) {
  const { session, isStaff } = useStore()
  if (!session) {
    return <Navigate to="/login" />
  }
  return staff && !isStaff ? <Navigate to="/" /> : children
}

export default function App() {
  return (
    <StoreProvider>
      <DialogProvider>
        <Routes>
          <Route path="/" element={<Catalog />} />
          <Route path="/login" element={<Login />} />
          <Route path="/products/:id" element={<Guard><Product /></Guard>} />
          <Route path="/cart" element={<Guard><Cart /></Guard>} />
          <Route path="/orders" element={<Guard staff><Orders /></Guard>} />
          <Route path="/orders/:id" element={<Guard staff><Order /></Guard>} />
          <Route path="*" element={<Navigate to="/" />} />
        </Routes>
      </DialogProvider>
    </StoreProvider>
  )
}
