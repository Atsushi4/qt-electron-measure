const { app, BrowserWindow } = require('electron')

app.whenReady().then(() => {
  const win = new BrowserWindow({ width: 400, height: 300, title: 'Hello Measure' })
  win.setMenu(null)
  win.webContents.once('did-finish-load', async () => {
    await win.webContents.executeJavaScript(
      'new Promise(done => requestAnimationFrame(() => requestAnimationFrame(done)))')
    console.log('READY')
  })
  win.loadFile('index.html')
})

app.on('window-all-closed', () => app.quit())
