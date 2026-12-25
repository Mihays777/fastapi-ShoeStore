import { useEffect, useState } from 'react'
import { useNavigate, useParams } from 'react-router-dom'
import { api } from '../api.js'
import { useDialog } from '../components/Dialog.jsx'
import Page from '../components/Page.jsx'
import Price from '../components/Price.jsx'
import ProductImage from '../components/ProductImage.jsx'
import { useStore } from '../components/Store.jsx'

export default function Product() {
  const { id } = useParams()
  const { cart, setCart } = useStore()
  const dialog = useDialog()
  const navigate = useNavigate()
  const [product, setProduct] = useState(null)
  const [stockItemId, setStockItemId] = useState('')
  const [quantity, setQuantity] = useState('1')

  useEffect(() => {
    api(`/products/${id}`).then(setProduct).catch(async (error) => {
      await dialog.error(error.message)
      navigate('/')
    })
  }, [id])

  if (!product) {
    return <Page title="Просмотр товара" back="/">Загрузка…</Page>
  }

  const available = product.sizes.filter((size) => size.quantity > 0)
  const selected = available.find((size) => String(size.stock_item_id) === stockItemId)

  const changeQuantity = (event) => {
    const value = event.target.value
    if (!/^\d{0,4}$/.test(value)) {
      dialog.error('Количество — целое число. Введите только цифры.')
      return
    }
    setQuantity(value)
  }

  const addToCart = async () => {
    if (!selected) {
      dialog.error('Выберите размер из списка.')
      return
    }
    const existing = cart.find((line) => line.stock_item_id === selected.stock_item_id)
    const total = Number(quantity) + (existing?.quantity || 0)
    if (Number(quantity) < 1 || total > selected.quantity) {
      const inCart = existing ? ` В заказе уже ${existing.quantity}.` : ''
      dialog.error(`Можно заказать от 1 до ${selected.quantity} пар этого размера.${inCart} Исправьте количество.`)
      return
    }
    const line = {
      stock_item_id: selected.stock_item_id,
      name: product.name,
      manufacturer: product.manufacturer,
      size: selected.size,
      price: product.final_price,
      max: selected.quantity,
      quantity: total,
    }
    setCart([...cart.filter((entry) => entry.stock_item_id !== line.stock_item_id), line])
    await dialog.info('Товар добавлен в заказ. Перейдите в «Мой заказ», чтобы подтвердить его.')
  }

  return (
    <Page title="Просмотр товара" back="/">
      <div className="details">
        <ProductImage image={product.image} name={product.name} />
        <div>
          <h2>{product.manufacturer} | {product.name}</h2>
          <p><b>Производство:</b> {product.manufacturer}</p>
          <p><b>Наименование:</b> {product.name}</p>
          <p><b>Категория:</b> {product.category}, {product.subcategory}</p>
          <Price product={product} />
          <p><b>Состав:</b> {product.composition}</p>
          <p><b>Описание:</b> {product.description}</p>
          <p><b>Размерный ряд:</b> {product.sizes.map((size) => size.size).join(', ') || 'нет данных'}</p>
          <p><b>Доступные для заказа:</b> {available.map((size) => size.size).join(', ') || 'нет в наличии'}</p>
          <div className="filters">
            <select value={stockItemId} onChange={(event) => setStockItemId(event.target.value)}>
              <option value="">Выберите размер</option>
              {available.map((size) => (
                <option key={size.stock_item_id} value={size.stock_item_id}>
                  {size.size} (доступно {size.quantity})
                </option>
              ))}
            </select>
            <input aria-label="Количество пар" inputMode="numeric" value={quantity} onChange={changeQuantity} />
            <button className="accent" onClick={addToCart} disabled={!available.length}>Добавить в заказ</button>
            <button onClick={() => navigate('/cart')}>Мой заказ ({cart.length})</button>
          </div>
        </div>
      </div>
    </Page>
  )
}
