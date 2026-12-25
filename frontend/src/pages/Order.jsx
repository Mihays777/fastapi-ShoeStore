import { useEffect, useState } from 'react'
import { useNavigate, useParams } from 'react-router-dom'
import { api, formatDate, money } from '../api.js'
import { useDialog } from '../components/Dialog.jsx'
import Page from '../components/Page.jsx'
import { useStore } from '../components/Store.jsx'

export default function Order() {
  const { id } = useParams()
  const { isAdmin } = useStore()
  const dialog = useDialog()
  const navigate = useNavigate()
  const [order, setOrder] = useState(null)
  const [orderDate, setOrderDate] = useState('')

  const apply = (data) => {
    setOrder(data)
    setOrderDate(data.order_date)
  }

  useEffect(() => {
    api(`/orders/${id}`).then(apply).catch(async (error) => {
      await dialog.error(error.message)
      navigate('/orders')
    })
  }, [id])

  if (!order) {
    return <Page title="Состав заказа" back="/orders">Загрузка…</Page>
  }

  const send = async (path, options, message) => {
    try {
      apply(await api(path, options))
      await dialog.info(message)
    } catch (error) {
      dialog.error(error.message)
    }
  }

  const saveDate = () => {
    if (!orderDate) {
      dialog.error('Укажите дату заказа.')
      return
    }
    send(`/orders/${id}`, { method: 'PATCH', body: { order_date: orderDate } }, 'Дата заказа сохранена.')
  }

  const removeItem = async (item) => {
    if (await dialog.confirm(`Удалить «${item.name}» из заказа? Отменить удаление нельзя.`)) {
      send(`/orders/${id}/items/${item.id}`, { method: 'DELETE' }, 'Позиция удалена.')
    }
  }

  return (
    <Page title={`Состав заказа № ${order.id}`} back="/orders">
      <p><b>Клиент:</b> {order.client}</p>
      {isAdmin ? (
        <div className="filters">
          <label>
            Дата заказа{' '}
            <input type="date" value={orderDate} onChange={(event) => setOrderDate(event.target.value)} />
          </label>
          <button className="accent" onClick={saveDate}>Сохранить дату</button>
        </div>
      ) : (
        <p><b>Дата заказа:</b> {formatDate(order.order_date)}</p>
      )}
      <table>
        <thead>
          <tr><th>Товарная позиция</th><th>Размер</th><th>Количество</th><th>Цена за единицу</th>{isAdmin && <th></th>}</tr>
        </thead>
        <tbody>
          {order.items.map((item) => (
            <tr key={item.id}>
              <td>{item.name}, {item.manufacturer}</td>
              <td>{item.size}</td>
              <td>{item.quantity}</td>
              <td>{money(item.unit_price)}</td>
              {isAdmin && <td><button onClick={() => removeItem(item)}>Удалить</button></td>}
            </tr>
          ))}
        </tbody>
      </table>
      <p className="total">Итоговая сумма: {money(order.total)}</p>
    </Page>
  )
}
