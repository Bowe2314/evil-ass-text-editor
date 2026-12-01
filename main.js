const { BrowserWindow, app, ipcMain, dialog, shell } = require('electron')
const path = require('path');
const fs = require('fs').promises;

const createWindow = () => {
    const win = new BrowserWindow({
        width: 800,
        height: 600,
        webPreferences: {
            preload: path.join(__dirname, 'preload.js'),
        },
        titleBarStyle: 'hidden',
        titleBarOverlay: {
            color: '#ffffff00',
            symbolColor: '#ffffff',
            height: 30
        },
    })

    win.loadFile("index.html")
    win.setMenu(null)
};

app.whenReady().then(() => {
    createWindow()
});

app.on('window-all-closed', () => {
    if (process.platform !== 'darwin') app.quit()
})

ipcMain.handle('dialog:openFile', async () => {
    const { canceled, filePaths } = await dialog.showOpenDialog({
        properties: ['openFile'],
        filters: [
            { name: 'text files', extensions: ['txt'] }
        ]
    });

    if (canceled || filePaths.length === 0) {
        return null;
    }

    const filePath = filePaths[0];

    try {
        const file = await fs.readFile(filePath);

        return {
            filePath,
            content: file.toString()
        };
    } catch (error) {
        console.error('Failed to open text file:', error);
    }
});

ipcMain.handle('dialog:saveFile', async () => {
    const { canceled, filePath } = await dialog.showSaveDialog({
        filters: [
            { name: 'text files', extensions: ['txt'] }
        ]
    });

    if (canceled || !filePath) {
        return null;
    }

    const content = await getViewerContent(
        BrowserWindow.getFocusedWindow()
    );

    await fs.writeFile(filePath, content);

    return { filePath };
});

async function getViewerContent(browserWindow) {
    if (!browserWindow || browserWindow.isDestroyed()) {
        throw new Error("BrowserWindow is unavailable");
    }

    const content = await browserWindow.webContents.executeJavaScript(
        `document.getElementById('viewer')?.value ?? ''`
    );

    return content;
}

ipcMain.handle('dialog:openGithub', async () => {
    const { shell } = require('electron');
    await shell.openExternal('https://github.com/Bowe2314/evil-ass-text-editor');
});

ipcMain.handle('dialog:openFolder', async () => {
    const folderPath = path.join(app.getPath('documents'), 'EATE-themes');

    await fs.mkdir(folderPath, { recursive: true });

    const errorMessage = await shell.openPath(folderPath);
    if (errorMessage) {
        throw new Error(errorMessage);
    }
});