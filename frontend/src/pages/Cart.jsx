import { useEffect, useState } from 'react'
import { Link, useNavigate } from 'react-router-dom'
import { api, money } from '../api.js'
import { useDialog } from '../components/Dialog.jsx'
import Page from '../components/Page.jsx'
import { useStore } from '../components/Store.jsx'

export default function Cart() {
  const { cart, setCart, isStaff } = useStore()
  const dialog = useDialog()
  const navigate = useNavigate()
  const [clients, setClients] = useState([])
  const [clientId, setClientId] = useState('')

  useEffect(() => {
    if (isStaff) {
      api('/clients').then(setClients).catch((error) => dialog.error(error.message))
    }
  }, [])

  const changeQuantity = (line) => (event) => {
    const value = Number(event.target.value)
    if (!Number.isInteger(value) || value < 1 || value > line.max) {
      dialog.error(`Количество — целое число от 1 до ${line.max}.`)
      return
    }
    setCart(cart.map((entry) => (entry === line ? { ...line, quantity: value } : entry)))
  }

  const remove = async (line) => {
    if (await dialog.confirm(`Убрать «${line.name}» из заказа?`)) {
      setCart(cart.filter((entry) => entry !== line))
    }
  }

  const cancel = async () => {
    if (await dialog.confirm('Отказаться от заказа? Все позиции будут удалены.')) {
      setCart([])
      navigate('/')
    }
  }

  const confirmOrder = async () => {
    if (isStaff && !clientId) {
      dialog.error('Выберите клиента, на которого оформляется заказ.')
      return
    }
    if (!(await dialog.confirm('Подтвердить заказ? Пары будут списаны со склада.'))) {
      return
    }
    try {
      const body = {
        client_id: clientId ? Number(clientId) : null,
        items: cart.map(({ stock_item_id, quantity }) => ({ stock_item_id, quantity })),
      }
      const order = await api('/orders', { method: 'POST', body })
      setCart([])
      await dialog.info(`Заказ № ${order.id} оформлен.`)
      navigate(isStaff ? '/orders' : '/')
    } catch (error) {
      dialog.error(error.message)
    }
  }

  const total = cart.reduce((sum, line) => sum + line.price * line.quantity, 0)

  return (
    <Page title="Мой заказ" back="/">
      {cart.length === 0 ? (
        <p>Заказ пуст. <Link to="/">Выберите товары в каталоге.</Link></p>
      ) : (
        <>
          <table>
            <thead>
              <tr><th>Товар</th><th>Размер</th><th>Количество</th><th>Цена</th><th></th></tr>
            </thead>
            <tbody>
              {cart.map((line) => (
                <tr key={line.stock_item_id}>
                  <td>{line.name}, {line.manufacturer}</td>
                  <td>{line.size}</td>
                  <td><input type="number" min="1" max={line.max} value={line.quantity} onChange={changeQuantity(line)} /></td>
                  <td>{money(line.price)}</td>
                  <td><button onClick={() => remove(line)}>Удалить</button></td>
                </tr>
              ))}
            </tbody>
          </table>
          <p className="total">Итого: {money(total)}</p>
          {isStaff && (
            <label>
              Клиент{' '}
              <select value={clientId} onChange={(event) => setClientId(event.target.value)}>
                <option value="">Выберите клиента</option>
                {clients.map((client) => <option key={client.id} value={client.id}>{client.full_name}</option>)}
              </select>
            </label>
          )}
          <div className="actions">
            <button className="accent" onClick={confirmOrder}>Подтвердить заказ</button>
            <button onClick={() => navigate('/')}>Добавить ещё</button>
            <button onClick={cancel}>Отказаться</button>
          </div>
        </>
      )}
    </Page>
  )
}
