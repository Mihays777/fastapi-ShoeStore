import { createContext, useContext, useState } from 'react'

const DialogContext = createContext(null)

const KINDS = {
  error: { title: 'Ошибка', icon: '⛔' },
  warning: { title: 'Предупреждение', icon: '⚠️' },
  info: { title: 'Информация', icon: 'ℹ️' },
}

export const useDialog = () => useContext(DialogContext)

export function DialogProvider({ children }) {
  const [dialog, setDialog] = useState(null)

  const show = (kind, text) =>
    new Promise((resolve) => setDialog({ kind, text, resolve }))

  const close = (answer) => {
    dialog.resolve(answer)
    setDialog(null)
  }

  const actions = {
    error: (text) => show('error', text),
    info: (text) => show('info', text),
    confirm: (text) => show('warning', text),
  }

  return (
    <DialogContext.Provider value={actions}>
      {children}
      {dialog && (
        <div className="overlay">
          <div className="dialog" role="alertdialog">
            <h2>{KINDS[dialog.kind].title}</h2>
            <p>
              <span className="dialog-icon">{KINDS[dialog.kind].icon}</span>
              {dialog.text}
            </p>
            <div className="actions">
              <button className="accent" onClick={() => close(true)}>
                {dialog.kind === 'warning' ? 'Да, продолжить' : 'Понятно'}
              </button>
              {dialog.kind === 'warning' && <button onClick={() => close(false)}>Отмена</button>}
            </div>
          </div>
        </div>
      )}
    </DialogContext.Provider>
  )
}
