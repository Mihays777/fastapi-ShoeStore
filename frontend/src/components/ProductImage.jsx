export default function ProductImage({ image, name }) {
  const usePlaceholder = (event) => {
    event.currentTarget.onerror = null
    event.currentTarget.src = '/picture.png'
  }

  return (
    <img
      className="product-image"
      src={image ? `/api/images/${image}` : '/picture.png'}
      alt={name}
      onError={usePlaceholder}
    />
  )
}
