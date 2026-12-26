// Forms with data-send go to the server without leaving the page; everything else is plain HTML.
const $$ = (q, el = document) => [...el.querySelectorAll(q)];
const token = document.querySelector('meta[name=csrf-token]').content;

async function send(url, method, data) {
    const r = await fetch(url, {
        method, credentials: 'same-origin', body: data ? JSON.stringify(data) : undefined,
        headers: {Accept: 'application/json', 'Content-Type': 'application/json', 'X-CSRF-TOKEN': token},
    });
    const body = await r.json().catch(() => ({}));
    if (r.status === 419) throw new Error('This page was open for too long. Please load it again.');
    if (r.status === 429) throw new Error('That was too fast. Please wait a minute and try again.');
    if (r.status === 401) { location.href = '/login'; throw new Error('Please sign in'); }
    if (!r.ok) throw new Error(r.status >= 500 ? 'Something went wrong. Please try again.' : body.message || 'Something went wrong. Please try again.');
    return body;
}

function fields(form) {
    const data = {};
    for (const [k, v] of new FormData(form)) {
        // options[12]: a choice in group 12. The server needs only the choices.
        if (k.startsWith('options[')) (data.options ||= []).push(v);
        else if (v !== '') data[k] = v;
    }
    return data;
}

function answer(form, text, bad = false) {
    const p = form.querySelector('.answer');
    if (p) { p.textContent = text; p.classList.toggle('bad', bad); }
}

let hide;
function toast(text, link) {
    const t = document.getElementById('toast');
    t.textContent = text;
    if (link) { const a = document.createElement('a'); a.href = link[1]; a.textContent = link[0]; t.append(' ', a); }
    t.classList.add('on');
    clearTimeout(hide); hide = setTimeout(() => t.classList.remove('on'), 4000);
}

async function submit(form) {
    const button = form.querySelector('button:not([type=button])');
    if (button) button.disabled = true;
    answer(form, '');
    try {
        const body = await send(form.dataset.send, form.dataset.method, fields(form));
        const done = form.dataset.done;
        if (body.redirect) return void (location.href = body.redirect);
        if (done === 'reload') return void location.reload();
        if (done === 'basket') {
            const b = document.getElementById('basket');
            b.textContent = body.count; b.hidden = false;
            toast(body.message, ['Open basket', '/cart']);
        } else answer(form, body.message);
        if (done === 'clear') form.reset();
    } catch (e) { answer(form, e instanceof TypeError ? 'No connection. Please try again.' : e.message, true); }
    if (button) button.disabled = false;
}

for (const form of $$('form[data-send]')) {
    form.addEventListener('submit', e => {
        e.preventDefault();
        if (form.dataset.sure && !form.dataset.asked) {
            form.dataset.asked = '1';
            form.querySelector('button').textContent = form.dataset.sure;
            return;
        }
        if ('place' in form.dataset && !form.latitude.value) return answer(form, 'Please choose the place from the list, or use your position.', true);
        submit(form);
    });
    if ('auto' in form.dataset) {
        form.qty.addEventListener('change', () => form.reportValidity() && submit(form));
        form.querySelector('[data-remove]').addEventListener('click', () => { form.qty.value = 0; submit(form); });
    }
    if (form.dataset.bill) bill(form);
    if ('place' in form.dataset) place(form);
}

// The total under a checkout, worked out by the server after each change.
function bill(form) {
    const out = form.querySelector('.bill'), delivery = form.querySelector('[data-delivery]');
    let turn = 0;
    const row = (k, v, c = '') => {
        const d = document.createElement('div'); d.className = c;
        const a = document.createElement('dt'), b = document.createElement('dd');
        a.textContent = k; b.textContent = v; d.append(a, b); return d;
    };
    const load = async () => {
        if (delivery) delivery.hidden = form.how?.value === 'pickup';
        const mine = ++turn;
        try {
            const s = await send(form.dataset.bill, 'POST', fields(form));
            if (mine !== turn) return;
            out.replaceChildren(...Object.entries(s.rows).map(([k, v]) => row(k, v)), row('Total', s.total, 'total'));
            answer(form, '');
        } catch (e) { if (mine === turn) { out.replaceChildren(); answer(form, e.message, true); } }
    };
    form.addEventListener('change', load);
    load();
}

// Address search on OpenStreetMap data, through our own server.
function place(form) {
    const list = form.querySelector('.places'), field = form.address;
    let wait, turn = 0;
    const show = on => { list.hidden = !on; field.setAttribute('aria-expanded', on); };
    const use = p => {
        field.value = p.formatted_address.slice(0, 255);
        form.latitude.value = p.geometry.location.lat; form.longitude.value = p.geometry.location.lng;
        form.city.value = p.locality; form.state.value = p.administrative_area_level_1; form.country.value = p.country;
        show(false); answer(form, '');
    };
    field.addEventListener('input', () => {
        form.latitude.value = form.longitude.value = '';
        clearTimeout(wait);
        const text = field.value.trim();
        if (text.length < 3) return show(false);
        wait = setTimeout(async () => {
            const mine = ++turn;
            try {
                const {data} = await send('/api/geocoder/2/reserve?keyword=' + encodeURIComponent(text), 'GET');
                if (mine !== turn) return;
                list.replaceChildren(...data.map(p => {
                    const li = document.createElement('li'), b = document.createElement('button');
                    li.setAttribute('role', 'option'); b.type = 'button'; b.textContent = p.formatted_address;
                    b.addEventListener('click', () => use(p)); li.append(b); return li;
                }));
                show(data.length > 0);
                if (!data.length) answer(form, 'No place found. Try the name of the area.', true);
            } catch (e) { answer(form, e.message, true); }
        }, 400);
    });
    form.querySelector('[data-here]').addEventListener('click', () => {
        if (!navigator.geolocation) return answer(form, 'This browser does not know your position.', true);
        answer(form, 'Looking for your position...');
        navigator.geolocation.getCurrentPosition(async ({coords}) => {
            try {
                const {data} = await send(`/api/geocoder/forward?lat=${coords.latitude}&lng=${coords.longitude}`, 'GET');
                data[0] ? use(data[0]) : answer(form, 'No address found here. Please type it.', true);
            } catch (e) { answer(form, e.message, true); }
        }, () => answer(form, 'The browser did not give your position. Please type the address.', true), {timeout: 10000});
    });
}

for (const input of $$('[data-filter]')) {
    const items = $$(input.dataset.filter), none = document.querySelector('.none');
    input.addEventListener('input', () => {
        const text = input.value.trim().toLowerCase();
        items.forEach(i => i.hidden = !i.dataset.name.includes(text));
        none.hidden = items.some(i => !i.hidden);
    });
}

// An open order: show the next step as soon as the shop or the driver has made it.
const watch = document.querySelector('[data-watch]');
if (watch) setInterval(async () => {
    if (document.hidden) return;
    try { if ((await send(watch.dataset.watch, 'GET')).status !== watch.dataset.status) location.href = watch.dataset.watch; } catch {}
}, 20000);
