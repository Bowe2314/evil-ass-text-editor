const { contextBridge, ipcRenderer } = require('electron');

contextBridge.exposeInMainWorld('electronAPI', {
    openFile: () => ipcRenderer.invoke('dialog:openFile'),
    saveFile: () => ipcRenderer.invoke('dialog:saveFile'),
    openGithub: () => ipcRenderer.invoke('dialog:openGithub'),
    openFolder: () => ipcRenderer.invoke('dialog:openFolder'),
});