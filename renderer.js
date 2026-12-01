document.querySelectorAll('#top-menu-bar .m-dropdown').forEach((dropdown) => {
    const toggleButton = dropdown.querySelector('[data-m-toggle="dropdown"]');
    const menu = dropdown.querySelector('.m-dropdown-menu');
    const isOpen = () => menu.classList.contains('m-open');

    dropdown.addEventListener('mouseenter', () => {
        if (!isOpen()) mDropdown.toggle(toggleButton);
    });

    dropdown.addEventListener('mouseleave', () => {
        if (isOpen()) mDropdown.toggle(toggleButton);
    });
    
    toggleButton.addEventListener('click', (event) => event.stopPropagation());
});

document.getElementById('open-file-btn').addEventListener('click', async () => {
    const result = await window.electronAPI.openFile();

    if (result) {
        console.log('Loaded file from:', result.filePath);
        document.getElementById('viewer').value = result.content;
    }
});

document.getElementById('save-file-btn').addEventListener('click', async () => {
    const result = await window.electronAPI.saveFile();

    if (result) {
        console.log('Saved file to:', result.filePath);
    }
});