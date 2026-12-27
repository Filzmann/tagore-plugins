// Wiederverwendbarer CDP-Client fuer WordPress-DDEV-Screenshots.
// Dependency-free (Node >= 22: globales fetch + WebSocket), orientiert am
// Parent-Baustein br-nextcloud-apps/scripts/js/cdp-browser.mjs.
// Nutzung: scripts/wp-ddev-screenshot.sh <shotlist.json>
// Env: FLZ_CDP_PORT, FLZ_WP_BASE_URL, FLZ_WP_USER, FLZ_WP_PASSWORD,
//      FLZ_WP_SHOTS (JSON: [{name, url, width?, height?, fullPage?}]),
//      FLZ_WP_OUT (Ausgabeverzeichnis).

export class CdpClient {
    constructor(webSocketDebuggerUrl) {
        this.nextId = 1;
        this.pending = new Map();
        this.socket = new WebSocket(webSocketDebuggerUrl);
    }

    async connect() {
        await new Promise((resolve, reject) => {
            this.socket.addEventListener('open', resolve, { once: true });
            this.socket.addEventListener('error', reject, { once: true });
        });
        this.socket.addEventListener('message', event => {
            const message = JSON.parse(String(event.data));
            if (!message.id || !this.pending.has(message.id)) return;
            const { resolve, reject } = this.pending.get(message.id);
            this.pending.delete(message.id);
            if (message.error) reject(new Error(`${message.error.message} (${message.error.code})`));
            else resolve(message.result || {});
        });
    }

    call(method, params = {}) {
        const id = this.nextId++;
        return new Promise((resolve, reject) => {
            this.pending.set(id, { resolve, reject });
            this.socket.send(JSON.stringify({ id, method, params }));
        });
    }

    close() {
        this.socket.close();
    }
}

export const sleep = ms => new Promise(resolve => setTimeout(resolve, ms));

export async function createPage(port) {
    const response = await fetch(`http://127.0.0.1:${port}/json/new?about%3Ablank`, { method: 'PUT' });
    if (!response.ok) throw new Error(`Chrome-Ziel konnte nicht angelegt werden: HTTP ${response.status}`);
    return response.json();
}

export function makeApi(cdp) {
    const evaluate = async expression => {
        const result = await cdp.call('Runtime.evaluate', { expression, awaitPromise: true, returnByValue: true });
        if (result.exceptionDetails) {
            throw new Error(result.exceptionDetails.exception?.description || result.exceptionDetails.text || 'JS fehlgeschlagen.');
        }
        return result.result?.value;
    };
    const waitFor = async (expression, label, timeout = 20000) => {
        const deadline = Date.now() + timeout;
        for (;;) {
            if (await evaluate(expression)) return;
            if (Date.now() > deadline) throw new Error(`Timeout: ${label}`);
            await sleep(150);
        }
    };
    const navigate = async url => {
        await cdp.call('Page.navigate', { url });
        await waitFor('document.readyState === "complete"', `Navigation nach ${url}`);
        await sleep(400);
    };
    const screenshot = async (path, fullPage = false) => {
        const params = { format: 'png' };
        if (fullPage) {
            const { result } = await cdp.call('Runtime.evaluate', {
                expression: 'JSON.stringify({ w: document.documentElement.scrollWidth, h: document.documentElement.scrollHeight })',
                returnByValue: true,
            });
            const { w, h } = JSON.parse(result.value);
            params.captureBeyondViewport = true;
            params.clip = { x: 0, y: 0, width: w, height: h, scale: 1 };
        }
        const { data } = await cdp.call('Page.captureScreenshot', params);
        const { writeFile } = await import('node:fs/promises');
        await writeFile(path, Buffer.from(data, 'base64'));
    };
    const setViewport = async (width, height) => {
        await cdp.call('Emulation.setDeviceMetricsOverride', { width, height, deviceScaleFactor: 1, mobile: false });
    };
    return { evaluate, waitFor, navigate, screenshot, setViewport };
}

// Login gegen wp-login.php (Formular-POST ueber fetch, Cookies bleiben im Profil).
export async function wpLogin(api, baseUrl, user, password) {
    await api.navigate(`${baseUrl}/wp-login.php`);
    const result = await api.evaluate(`(async () => {
        const response = await fetch('/wp-login.php', {
            method: 'POST',
            credentials: 'include',
            headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
            body: new URLSearchParams({
                log: ${JSON.stringify(user)},
                pwd: ${JSON.stringify(password)},
                'wp-submit': 'Anmelden',
                redirect_to: '/wp-admin/',
                testcookie: '1'
            }).toString(),
            redirect: 'follow'
        });
        return { url: response.url, status: response.status };
    })()`);
    await api.navigate(`${baseUrl}/wp-admin/`);
    await api.waitFor(`location.pathname.startsWith('/wp-admin') && !location.pathname.includes('wp-login')`, 'WordPress-Login', 20000);
    return result;
}
