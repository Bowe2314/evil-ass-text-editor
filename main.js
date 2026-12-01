const { BrowserWindow, app, ipcMain, dialog, shell } = require('electron')
const path = require('path');
const fs = require('fs').promises;
const key = "U3VwZXJTZWNyZXRFdmlsS2V5VGhpbmd5VGhhdElzVmVyeVNlY3JldEFuZEV2aWxBTkRTaG91bGROb3RCZVNoYXJlZFdpdGhBbnlvbmVPckFueXRoaW5nMTIzIUAjJCVeJiooKV8rSmVzdFRoZUJlc3RLZXlFdmVySWFtTm90S2lkZGluZ1RoaXNJc1RoZUJlc3RLZXlFdmVyQW5kWW91U2hvdWxkVG90YWxseVVzZUl0SWZZb3VXYW50VG9CZUV2aWxBbmRTZWNyZXRpdmVBbmRTdHVmZjEyMzQ1Njc4OTAhQCMkJV4mKigpXys="
const crypto = require('crypto');

const MAGIC = Buffer.from('EVIL');
const VERSION = 1;

const MASTER_PASSWORD = key;

function deriveKey(salt) {
    return crypto.pbkdf2Sync(
        MASTER_PASSWORD,
        salt,
        100000,
        32,
        'sha256'
    );
}

function encryptEvil(content) {
    const salt = crypto.randomBytes(32);
    const iv = crypto.randomBytes(16);
    const metadata = crypto.randomBytes(24);

    const encryptionKey = deriveKey(salt);

    const cipher = crypto.createCipheriv(
        'aes-256-cbc',
        encryptionKey,
        iv
    );

    const encrypted = Buffer.concat([
        cipher.update(Buffer.from(content, 'utf8')),
        cipher.final()
    ]);

    // Split ciphertext into chunks.
    const chunks = [];
    const chunkSize = 32;

    for (let i = 0; i < encrypted.length; i += chunkSize) {
        chunks.push(encrypted.subarray(i, i + chunkSize));
    }

    // Shuffle chunks.
    const order = chunks.map((_, i) => i);

    for (let i = order.length - 1; i > 0; i--) {
        const j = crypto.randomInt(i + 1);
        [order[i], order[j]] = [order[j], order[i]];
    }

    const shuffledChunks = order.map(index => chunks[index]);

    const chunkData = Buffer.concat(
        shuffledChunks.map(chunk => {
            const length = Buffer.alloc(4);
            length.writeUInt32BE(chunk.length);
            return Buffer.concat([length, chunk]);
        })
    );

    const orderBuffer = Buffer.alloc(order.length * 4);

    order.forEach((value, i) => {
        orderBuffer.writeUInt32BE(value, i * 4);
    });

    const header = Buffer.concat([
        MAGIC,
        Buffer.from([VERSION]),
        metadata,
        salt,
        iv
    ]);

    const count = Buffer.alloc(4);
    count.writeUInt32BE(chunks.length);

    const body = Buffer.concat([
        header,
        count,
        orderBuffer,
        chunkData
    ]);

    const hash = crypto
        .createHash('sha256')
        .update(body)
        .digest();

    return Buffer.concat([body, hash]);
}

function decryptEvil(file) {
    const minimumSize = 4 + 1 + 24 + 32 + 16 + 4 + 32;

    if (file.length < minimumSize) {
        throw new Error('Invalid EVIL file');
    }

    const body = file.subarray(0, -32);
    const storedHash = file.subarray(-32);

    const calculatedHash = crypto
        .createHash('sha256')
        .update(body)
        .digest();

    if (!crypto.timingSafeEqual(storedHash, calculatedHash)) {
        throw new Error('File corrupted or modified');
    }

    let offset = 0;

    const magic = body.subarray(offset, offset + 4);
    offset += 4;

    if (!magic.equals(MAGIC)) {
        throw new Error('Not an EVIL file');
    }

    const version = body.readUInt8(offset++);
    if (version !== VERSION) {
        throw new Error('Unsupported EVIL version');
    }

    offset += 24; // Metadata

    const salt = body.subarray(offset, offset + 32);
    offset += 32;

    const iv = body.subarray(offset, offset + 16);
    offset += 16;

    const chunkCount = body.readUInt32BE(offset);
    offset += 4;

    if (chunkCount === 0 || chunkCount > 100000) {
        throw new Error('Invalid chunk count');
    }

    if (offset + chunkCount * 4 > body.length) {
        throw new Error('Invalid chunk index');
    }

    const order = [];

    for (let i = 0; i < chunkCount; i++) {
        order.push(body.readUInt32BE(offset));
        offset += 4;
    }

    const chunks = [];

    for (let i = 0; i < chunkCount; i++) {
        if (offset + 4 > body.length) {
            throw new Error('Invalid chunk');
        }

        const length = body.readUInt32BE(offset);
        offset += 4;

        if (length === 0 || offset + length > body.length) {
            throw new Error('Invalid chunk length');
        }

        chunks.push(body.subarray(offset, offset + length));
        offset += length;
    }

    if (offset !== body.length) {
        throw new Error('Unexpected trailing data');
    }

    const originalChunks = new Array(chunkCount);
    const seen = new Set();

    for (let i = 0; i < chunkCount; i++) {
        const originalIndex = order[i];

        if (originalIndex >= chunkCount || seen.has(originalIndex)) {
            throw new Error('Invalid chunk ordering');
        }

        seen.add(originalIndex);
        originalChunks[originalIndex] = chunks[i];
    }

    const encrypted = Buffer.concat(originalChunks);

    const decipher = crypto.createDecipheriv(
        'aes-256-cbc',
        deriveKey(salt),
        iv
    );

    return Buffer.concat([
        decipher.update(encrypted),
        decipher.final()
    ]).toString('utf8');
}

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
            { name: 'EVIL files', extensions: ['evil'] }
        ]
    });

    if (canceled || filePaths.length === 0) {
        return null;
    }

    const filePath = filePaths[0];

    try {
        const file = await fs.readFile(filePath);
        const decryptedContent = decryptEvil(file);

        return {
            filePath,
            content: decryptedContent
        };
    } catch (error) {
        console.error('Failed to open EVIL file:', error);
    }
});

ipcMain.handle('dialog:saveFile', async () => {
    const { canceled, filePath } = await dialog.showSaveDialog({
        filters: [
            { name: 'EVIL files', extensions: ['evil'] }
        ]
    });

    if (canceled || !filePath) {
        return null;
    }

    const content = await getViewerContent(
        BrowserWindow.getFocusedWindow()
    );

    const encrypted = encryptEvil(content);

    await fs.writeFile(filePath, encrypted);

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