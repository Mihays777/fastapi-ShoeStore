export async function api(path, { method = 'GET', body } = {}) {
  const session = JSON.parse(localStorage.getItem('session') || 'null')
  const headers = {}
  if (session) {
    headers.token = session.token
  }
  if (body) {
    headers['Content-Type'] = 'application/json'
  }
  let response
  try {
    response = await fetch(`/api${path}`, { method, headers, body: body && JSON.stringify(body) })
  } catch {
    throw new Error('Нет связи с сервером. Запустите backend и повторите действие.')
  }
  if (response.status === 204) {
    return null
  }
  const data = await response.json().catch(() => null)
  if (!response.ok) {
    const detail = typeof data?.detail === 'string' ? data.detail : null
    throw new Error(detail || 'Не удалось выполнить действие. Проверьте, что backend запущен.')
  }
  return data
}

export const money = (value) => `${value.toLocaleString('ru-RU', { maximumFractionDigits: 2 })} ₽`

export const formatDate = (value) => value.split('-').reverse().join('.')
