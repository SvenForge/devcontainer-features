function parseBackendUrl(value) {
    if (!/^https?:\/\/[^/]/i.test(value) || /[\s\\?#]/.test(value)) {
        throw new Error("Expected an absolute HTTP(S) base URL.");
    }

    const url = new URL(value);
    if (url.username || url.password || /%2f|%5c/i.test(url.pathname)) {
        throw new Error("The base URL contains credentials or encoded path separators.");
    }
    return url;
}

function isWithinBackend(url, backend) {
    const basePath = backend.pathname.replace(/\/+$/, "");
    return url.origin === backend.origin &&
        (url.pathname === basePath || url.pathname.startsWith(basePath + "/"));
}

module.exports = { parseBackendUrl, isWithinBackend };
