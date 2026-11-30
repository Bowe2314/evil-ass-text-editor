const js = require("@eslint/js");
const globals = require("globals");

module.exports = [
    js.configs.recommended,

    // Main process (and this config file): runs in Node.js (require, __dirname, process, ...)
    {
        files: ["main.js", "eslint.config.js"],
        languageOptions: {
            sourceType: "commonjs",
            globals: globals.node,
        },
    },

    // Preload script: has access to both Node-style require and the browser window
    {
        files: ["preload.js"],
        languageOptions: {
            sourceType: "commonjs",
            globals: { ...globals.node, ...globals.browser },
        },
    },

    // Renderer: runs in the browser page (document, window, alert, ...)
    {
        files: ["renderer.js"],
        languageOptions: {
            sourceType: "script",
            globals: {
                ...globals.browser,
                mDropdown: "readonly", // from node_modules/m-dropdown/standalone/m-dropdown.js
            },
        },
    },
];
