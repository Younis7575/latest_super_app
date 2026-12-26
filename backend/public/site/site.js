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
    if (!r.ok) throw new Error(r.status >= 500 ? 'Something went wrong. Please try again.' : body.message || 'Something went wrong. Please try again.');
    return body;
}

function answer(form, text, bad = false) {
    const p = form.querySelector('.answer');
    if (p) { p.textContent = text; p.classList.toggle('bad', bad); }
}

async function submit(form) {
    const button = form.querySelector('button');
    button.disabled = true;
    answer(form, '');
    try {
        answer(form, (await send(form.dataset.send, form.dataset.method, Object.fromEntries(new FormData(form)))).message);
        form.reset();
    } catch (e) { answer(form, e instanceof TypeError ? 'No connection. Please try again.' : e.message, true); }
    button.disabled = false;
}

for (const form of $$('form[data-send]')) form.addEventListener('submit', e => { e.preventDefault(); submit(form); });

// The menu on small screens.
const burger = document.querySelector('.burger'), menu = document.getElementById('menu');
const toggle = open => { menu.classList.toggle('open', open); burger.setAttribute('aria-expanded', open); };
burger?.addEventListener('click', () => toggle(!menu.classList.contains('open')));
menu?.addEventListener('click', e => { if (e.target.closest('a')) toggle(false); });
document.addEventListener('keydown', e => { if (e.key === 'Escape' && menu?.classList.contains('open')) { toggle(false); burger.focus(); } });

// Arrows beside a row of screens; without them the row still moves by hand.
for (const group of $$('.group')) {
    const row = group.querySelector('.shots'), arrows = group.querySelector('.arrows');
    const look = () => {
        const end = row.scrollWidth - row.clientWidth;
        arrows.hidden = end < 8;
        arrows.children[0].disabled = row.scrollLeft < 8;
        arrows.children[1].disabled = row.scrollLeft > end - 8;
    };
    arrows.addEventListener('click', e => {
        const b = e.target.closest('[data-move]');
        if (b) row.scrollBy({left: b.dataset.move * row.clientWidth * .7, behavior: matchMedia('(prefers-reduced-motion: reduce)').matches ? 'auto' : 'smooth'});
    });
    row.addEventListener('scroll', look, {passive: true});
    new ResizeObserver(look).observe(row);
}
