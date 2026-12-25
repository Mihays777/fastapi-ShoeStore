import { useState } from 'react'
import { useNavigate } from 'react-router-dom'
import { api } from '../api.js'
import { useDialog } from '../components/Dialog.jsx'
import Page from '../components/Page.jsx'
import { useStore } from '../components/Store.jsx'

export default function Login() {
  const [value, setValue] = useState('')
  const { login } = useStore()
  const dialog = useDialog()
  const navigate = useNavigate()

  const handleSubmit = async (event) => {
    event.preventDefault()
    if (!/^[A-Za-z0-9_.]{3,50}$/.test(value.trim())) {
      dialog.error('Логин — от 3 до 50 латинских букв, цифр, точек или «_».')
      return
    }
    try {
      login(await api('/login', { method: 'POST', body: { login: value.trim() } }))
      navigate('/')
    } catch (error) {
      dialog.error(error.message)
    }
  }

  return (
    <Page title="Авторизация" back="/">
      <form className="panel" onSubmit={handleSubmit}>
        <label>
          Логин
          <input value={value} onChange={(event) => setValue(event.target.value)} placeholder="" maxLength={50} />
        </label>
        <button className="accent" type="submit">Войти</button>
      </form>
    </Page>
  )
}
