import { useEffect, useState } from 'react'
import { Link } from 'react-router-dom'
import { api } from '../api.js'
import { useDialog } from '../components/Dialog.jsx'
import Page from '../components/Page.jsx'
import Price from '../components/Price.jsx'
import ProductImage from '../components/ProductImage.jsx'
import { useStore } from '../components/Store.jsx'

const ALL = 'Все категории'

export default function Catalog() {
  const { session } = useStore()
  const dialog = useDialog()
  const [products, setProducts] = useState([])
  // параметры хранятся в sessionStorage, чтобы не теряться при переходе к товару и обратно
  const [filters, setFilters] = useState(
    () => JSON.parse(sessionStorage.getItem('filters') || 'null') || { search: '', category: ALL, sort: '' },
  )

  useEffect(() => {
    api('/products').then(setProducts).catch((error) => dialog.error(error.message))
  }, [])

  useEffect(() => {
    sessionStorage.setItem('filters', JSON.stringify(filters))
  }, [filters])

  const change = (key) => (event) => setFilters({ ...filters, [key]: event.target.value })

  let visible = products
  if (session) {
    const text = filters.search.trim().toLowerCase()
    visible = products.filter((product) => {
      const matchesText = `${product.name} ${product.description}`.toLowerCase().includes(text)
      const matchesCategory = filters.category === ALL || product.category === filters.category
      return matchesText && matchesCategory
    })
    if (filters.sort) {
      const direction = filters.sort === 'asc' ? 1 : -1
      visible.sort((a, b) => (a.final_price - b.final_price) * direction)
    }
  }

  const categories = [...new Set(products.map((product) => product.category))].sort()

  return (
    <Page title="Каталог обуви">
      {session && (
        <div className="filters">
          <input
            type="search"
            maxLength={100}
            placeholder="Поиск по наименованию и описанию"
            value={filters.search}
            onChange={change('search')}
          />
          <select value={filters.category} onChange={change('category')}>
            <option>{ALL}</option>
            {categories.map((category) => <option key={category}>{category}</option>)}
          </select>
          <select value={filters.sort} onChange={change('sort')}>
            <option value="">Без сортировки</option>
            <option value="asc">Сначала дешёвые</option>
            <option value="desc">Сначала дорогие</option>
          </select>
        </div>
      )}
      {products.length > 0 && visible.length === 0 && <p>Ничего не найдено. Измените поиск или категорию.</p>}
      {visible.map((product) => {
        const className = product.total_quantity <= 3 ? 'card low' : 'card'
        const content = (
          <>
            <ProductImage image={product.image} name={product.name} />
            <div className="card-info">
              <h2>{product.manufacturer} | {product.name}</h2>
              <p>{product.category}</p>
              <p>Количество: {product.total_quantity > 5 ? 'много' : 'мало'}</p>
              <p className="small">{product.composition}</p>
            </div>
            <Price product={product} />
          </>
        )
        return session ? (
          <Link key={product.id} className={className} to={`/products/${product.id}`}>{content}</Link>
        ) : (
          <div key={product.id} className={className}>{content}</div>
        )
      })}
    </Page>
  )
}
