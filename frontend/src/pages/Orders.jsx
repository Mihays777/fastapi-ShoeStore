import { useEffect, useState } from 'react'
import { Link, useNavigate } from 'react-router-dom'
import { api, formatDate } from '../api.js'
import { useDialog } from '../components/Dialog.jsx'
import Page from '../components/Page.jsx'

export default function Orders() {
  const dialog = useDialog()
  const navigate = useNavigate()
  const [orders, setOrders] = useState([])

  const load = () => api('/orders').then(setOrders).catch((error) => dialog.error(error.message))

  useEffect(() => {
    load()
  }, [])

  const remove = async (order) => {
    if (!(await dialog.confirm(`Удалить заказ № ${order.id}? Отменить удаление нельзя.`))) {
      return
    }
    try {
      await api(`/orders/${order.id}`, { method: 'DELETE' })
    } catch (error) {
      await dialog.error(error.message)
    }
    load()
  }

  return (
    <Page title="Список заказов" back="/">
      <p>Чтобы добавить заказ, выберите товары в каталоге и укажите клиента.</p>
      <button className="accent" onClick={() => navigate('/')}>Добавить заказ</button>
      <table>
        <thead>
          <tr><th>№</th><th>Дата заказа</th><th>ФИО клиента</th><th></th></tr>
        </thead>
        <tbody>
          {orders.map((order) => (
            <tr key={order.id}>
              <td><Link to={`/orders/${order.id}`}>{order.id}</Link></td>
              <td>{formatDate(order.order_date)}</td>
              <td>{order.client}</td>
              <td>
                <button onClick={() => navigate(`/orders/${order.id}`)}>Состав</button>{' '}
                <button onClick={() => remove(order)}>Удалить</button>
              </td>
            </tr>
          ))}
        </tbody>
      </table>
    </Page>
  )
}
