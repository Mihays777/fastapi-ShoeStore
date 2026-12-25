import {useEffect, useState} from 'react'
import axios from 'axios'
import ProductCard from '../components/ProductCard'

export default function Products() {
  const [products, setProducts] = useState([])
  const [sort, setSort] = useState('name_asc')
  const [field, order] = sort.split('_')
  const hasAccess = localStorage.getItem('role') == 3 ? false : true

  useEffect(() => {
    axios.get('/api/products/', {
      params: {field, order},
      headers: {"token": localStorage.getItem("token")}
    })
    .then((res) => setProducts(res.data))
  }, [sort])
  
  return (
  <div>
    <h1>Products</h1>
    { hasAccess &&
    <>
    <label>Сортировка</label>
    <select value={sort} onChange={(e) => setSort(e.target.value)}>
      <option value="name_asc">От А до Я</option>
      <option value="name_desc">От Я до А</option>
      <option value="price_asc">От меньшей цены</option>
      <option value="price_desc">От большей цены</option>
    </select>
    </>
    }
    {products.map((p) => (
      <ProductCard product={p} />
    ))}
  </div>
  )
}