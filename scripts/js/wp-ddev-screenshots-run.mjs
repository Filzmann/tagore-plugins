// Runner: loggt sich in die DDEV-WordPress-Instanz ein und erstellt alle
// Screenshots aus der Shotlist (FLZ_WP_SHOTS) nach FLZ_WP_OUT.
import { readFile } from 'node:fs/promises';
import { join } from 'node:path';
import { CdpClient, createPage, makeApi, wpLogin, sleep } from './wp-ddev-screenshots.mjs';

const required = ['FLZ_CDP_PORT', 'FLZ_WP_BASE_URL', 'FLZ_WP_USER', 'FLZ_WP_PASSWORD', 'FLZ_WP_SHOTS', 'FLZ_WP_OUT'];
for (const name of required) {
    if (!process.env[name]) throw new Error(`${name} fehlt.`);
}

const port = Number(process.env.FLZ_CDP_PORT);
const baseUrl = process.env.FLZ_WP_BASE_URL.replace(/\/$/, '');
const shots = JSON.parse(await readFile(process.env.FLZ_WP_SHOTS, 'utf8'));

const target = await createPage(port);
const cdp = new CdpClient(target.webSocketDebuggerUrl);
await cdp.connect();
const api = makeApi(cdp);

try {
    await api.setViewport(1440, 900);
    await wpLogin(api, baseUrl, process.env.FLZ_WP_USER, process.env.FLZ_WP_PASSWORD);
    console.log('WordPress-Login: OK');
    for (const shot of shots) {
        if (shot.width || shot.height) await api.setViewport(shot.width || 1440, shot.height || 900);
        await api.navigate(shot.url.startsWith('http') ? shot.url : `${baseUrl}${shot.url}`);
        await sleep(shot.settleMs ?? 600);
        const file = join(process.env.FLZ_WP_OUT, `${shot.name}.png`);
        await api.screenshot(file);
        console.log(`Screenshot: ${shot.name}.png (${shot.url})`);
        await api.setViewport(1440, 900);
    }
    console.log('Alle Screenshots erstellt.');
} finally {
    cdp.close();
}
