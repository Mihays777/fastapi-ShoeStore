import { money } from '../api.js'

export default function Price({ product }) {
  return (
    <div className="price">
      {product.final_price < product.price && <s>{money(product.price)}</s>}
      <strong>{money(product.final_price)}</strong>
    </div>
  )
}
