const root = document.querySelector(':root');

// Initialize styles from localStorage
document.addEventListener('DOMContentLoaded', () => {
    // Load theme
    const savedTheme = localStorage.getItem('theme') || 'dark';
    document.getElementById('theme-select').value = savedTheme;
    SetStyleByName(savedTheme);

    // Load font size
    const savedFontSize = localStorage.getItem('font-size') || '12';
    document.getElementById('font-size-select').value = savedFontSize;
    SetFontSize(savedFontSize);
});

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

document.getElementById('github-btn').addEventListener('click', async () => {
    const result = await window.electronAPI.openGithub();

    if (result) {
        console.log('Opened Github');
    }
});

document.getElementById('close-settings-btn').addEventListener('click', () => {
    document.getElementById('settings-panel').style.display = 'none';
});

document.getElementById('settings-btn').addEventListener('click', () => {
    if (document.getElementById('settings-panel').style.display === 'block') {
        document.getElementById('settings-panel').style.display = 'none';
    } else {
        document.getElementById('settings-panel').style.display = 'block';
    }
});

// TODO: Make these separate functions and add saving betweeen sesions

document.getElementById('theme-select').addEventListener('input', () => {
    SetStyleByName(document.getElementById('theme-select').value);
});

document.getElementById('font-size-select').addEventListener('input', (event) => {
    SetFontSize(event.target.value);
});

function SetFontSize(size) {
    document.getElementById('viewer').style.fontSize = size + 'px';
    localStorage.setItem('font-size', size);
}

function SetStyleByName(name) {
    if (name === 'dark') {
        root.style.setProperty('--primary-bg-color', 'rgb(20, 21, 23)');
        root.style.setProperty('--secondary-bg-color', 'rgb(38, 39, 41)');
        root.style.setProperty('--hover-bg-color', 'rgb(58, 59, 61)');
        root.style.setProperty('--primary-text-color', 'rgb(255, 255, 255)');
    } else {
        root.style.setProperty('--primary-bg-color', 'rgb(255, 255, 255)');
        root.style.setProperty('--secondary-bg-color', 'rgb(240, 240, 240)');
        root.style.setProperty('--hover-bg-color', 'rgb(220, 220, 220)');
        root.style.setProperty('--primary-text-color', 'rgb(0, 0, 0)');
    }
    localStorage.setItem('theme', name);
}

// Custom themes systems

document.getElementById('open-themes-btn').addEventListener('click', async () => {
    await window.electronAPI.openFolder();
});