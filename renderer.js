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
