const status = document.querySelector('#status');
const buttons = Array.from(document.querySelectorAll('button[data-action]'));
const base = 'sh /data/adb/modules/pad5_pogo_keyboard/control.sh ';
const allowed = new Set(['on', 'off', 'auto-on', 'auto-off', 'status']);
let counter = 0;
let busy = false;
function run(action) {
    if (!allowed.has(action)) throw new Error('未知操作');
    if (!window.ksu || typeof window.ksu.exec !== 'function') {
        throw new Error('请从 KernelSU 管理器的模块页面打开。');
    }
    return new Promise((resolve, reject) => {
        const name = 'pad5_callback_' + Date.now() + '_' + counter++;
        const timer = setTimeout(() => {
            delete window[name];
            reject(new Error('等待 KernelSU 响应超时'));
        }, 12000);
        window[name] = (errno, stdout, stderr) => {
            clearTimeout(timer);
            delete window[name];
            if (Number(errno) === 0) resolve(String(stdout || '').trim());
            else reject(new Error(String(stderr || stdout || '执行失败').trim()));
        };
        try {
            window.ksu.exec(base + action, '{}', name);
        } catch (error) {
            clearTimeout(timer);
            delete window[name];
            reject(error);
        }
    });
}
async function update(action) {
    if (busy) return;
    busy = true;
    buttons.forEach(button => { button.disabled = true; });
    try {
        const result = action === 'status' ? '' : await run(action);
        const summary = await run('status');
        status.textContent = action === 'on' || action === 'off' ? result + '\n\n' + summary : summary;
    } catch (error) {
        status.textContent = error.message;
    } finally {
        busy = false;
        buttons.forEach(button => { button.disabled = false; });
    }
}
buttons.forEach(button => button.addEventListener('click', () => update(button.dataset.action)));
update('status');
