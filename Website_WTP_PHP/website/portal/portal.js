// Portal WTP. Token disimpan di tempat yang sama dengan LabTrack_Pro versi web
// (localStorage milik shared_preferences Flutter), jadi cukup satu kali login.
const TOKEN_KEY = 'flutter.labtrack_token';
const USER_KEY = 'flutter.labtrack_user';
const app = document.getElementById('app');
let me = null;

const UNITS = {
  pimpinan: 'Pimpinan', admin: 'Admin', head_production: 'Head of Production',
  qc_rnd: 'QC-RnD', operator: 'Plant Operator', maintenance: 'Maintenance',
};
const ROLES = { superuser: 'Super User', admin: 'Admin', user: 'User', viewer: 'Viewer' };
const CATEGORIES = { sop: 'SOP', formulir: 'Formulir', msds: 'Lembar data keselamatan', laporan: 'Laporan', lainnya: 'Lainnya' };
const SECTIONS = { pimpinan: 'Pimpinan', administrasi: 'Administrasi', produksi: 'Produksi', maintenance: 'Maintenance' };

// ---------------------------------------------------------------- bantuan
/** Buat elemen. Teks selalu dipasang sebagai teks, bukan HTML. */
function h(tag, props = {}, ...children) {
  const el = document.createElement(tag);
  for (const [k, v] of Object.entries(props || {})) {
    if (v === null || v === undefined || v === false) continue;
    if (k.startsWith('on')) el.addEventListener(k.slice(2), v);
    else if (k === 'class') el.className = v;
    else if (k === 'value') el.value = v;
    else el.setAttribute(k, v === true ? '' : v);
  }
  el.append(...children.flat().filter((c) => c !== null && c !== undefined && c !== false));
  return el;
}

const read = (key) => { try { return JSON.parse(localStorage.getItem(key)); } catch { return null; } };
const token = () => read(TOKEN_KEY);
const date = (s) => (s ? new Date(`${s}T00:00:00Z`).toLocaleDateString('id-ID', { timeZone: 'UTC', day: 'numeric', month: 'long', year: 'numeric' }) : '');
const number = (n) => n.toLocaleString('id-ID', { minimumFractionDigits: 2, maximumFractionDigits: 2 });
const size = (b) => (b >= 1048576 ? `${(b / 1048576).toFixed(1).replace('.', ',')} MB` : `${Math.max(1, Math.round(b / 1024))} KB`);

async function api(path, { method = 'GET', json, file, blob } = {}) {
  let res;
  const sent = token();
  try {
    res = await fetch(`/api${path}`, {
      method,
      headers: {
        ...(sent ? { Authorization: `Bearer ${sent}` } : {}),
        ...(json ? { 'Content-Type': 'application/json' } : {}),
        ...(file ? { 'Content-Type': 'application/octet-stream' } : {}),
      },
      body: json ? JSON.stringify(json) : file,
    });
  } catch {
    throw new Error('Tidak dapat terhubung ke server');
  }
  if (res.ok) return res.status === 204 ? null : blob ? res.blob() : res.json();
  const body = await res.json().catch(() => ({}));
  if (res.status === 401 && me) logout('Sesi berakhir, silakan masuk kembali');
  throw new Error(body.message || `Terjadi kesalahan (${res.status})`);
}

function notify(text) {
  document.querySelector('.note')?.remove();
  const el = h('div', { class: 'note', role: 'status' }, text);
  document.body.append(el);
  setTimeout(() => el.remove(), 3500);
}

function field(label, name, { options, hint, ...attrs } = {}) {
  const input = options
    ? h('select', { name }, Object.entries(options).map(([v, t]) => h('option', { value: v, selected: v === (attrs.value ?? '') }, t)))
    : h('input', { name, ...attrs });
  return h('label', { class: 'field' }, label, input, hint && h('small', {}, hint));
}

/** Dialog berisi formulir. save(data, form) boleh melempar Error untuk menampilkan pesan. */
function openForm({ title, intro, fields = [], submit = 'Simpan', danger, save, done }) {
  const error = h('p', { class: 'error', role: 'alert' });
  const ok = h('button', { class: `btn ${danger ? 'danger' : 'primary'}` }, submit);
  const form = h('form', {
    onsubmit: async (e) => {
      e.preventDefault();
      ok.disabled = true;
      error.textContent = '';
      try {
        await save(Object.fromEntries(new FormData(form)), form);
        dialog.close();
        if (me) { notify(done); await route(); }
      } catch (err) {
        error.textContent = err.message;
      } finally {
        ok.disabled = false;
      }
    },
  }, h('h2', { id: 'judul-dialog' }, title), intro && h('p', {}, intro), fields, error,
  h('div', { class: 'buttons' }, h('button', { class: 'btn', type: 'button', onclick: () => dialog.close() }, 'Batal'), ok));
  const dialog = h('dialog', { 'aria-labelledby': 'judul-dialog', onclose: () => dialog.remove() }, form);
  document.body.append(dialog);
  dialog.showModal();
}

const heading = (title, text, ...actions) => h('div', { class: 'head' },
  h('div', {}, h('h1', {}, title), text && h('p', {}, text)), actions);

// ---------------------------------------------------------------- login
function showLogin(message = '') {
  me = null;
  document.querySelectorAll('dialog').forEach((d) => d.close());
  document.title = 'Masuk, Portal WTP';
  const error = h('p', { class: 'error', role: 'alert' }, message);
  const button = h('button', { class: 'btn primary' }, 'Masuk');
  const form = h('form', {
    onsubmit: async (e) => {
      e.preventDefault();
      button.disabled = true;
      error.textContent = '';
      try {
        const res = await api('/auth/login', { method: 'POST', json: Object.fromEntries(new FormData(form)) });
        localStorage.setItem(TOKEN_KEY, JSON.stringify(res.token));
        localStorage.setItem(USER_KEY, JSON.stringify(JSON.stringify(res.user)));
        await start();
      } catch (err) {
        error.textContent = err.message;
        button.disabled = false;
      }
    },
  },
  h('img', { src: '/assets/logo.png', alt: 'Bintan Resort Cakrawala' }),
  h('h1', {}, 'Masuk ke Portal WTP'),
  field('Email', 'email', { type: 'email', autocomplete: 'username', required: true }),
  field('Password', 'password', { type: 'password', autocomplete: 'current-password', required: true }),
  error, button,
  h('p', {}, 'Lupa password? Hubungi Super User. ', h('a', { href: '/' }, 'Kembali ke halaman depan')));
  app.replaceChildren(h('div', { class: 'login' }, form));
}

function logout(message) {
  localStorage.removeItem(TOKEN_KEY);
  localStorage.removeItem(USER_KEY);
  showLogin(message);
}

// Keluar atau ganti akun dari dalam LabTrack_Pro ikut berlaku di portal.
// key = null berarti seluruh penyimpanan dihapus.
window.addEventListener('storage', (e) => {
  if (e.key !== TOKEN_KEY && e.key !== null) return;
  if (!token()) { if (me) showLogin(); } else start();
});

// ---------------------------------------------------------------- dashboard
async function dashboard() {
  const d = await api('/dashboard');
  const now = d.shifts.find((s) => s.current);
  const hour = (n) => `${String(n).padStart(2, '0')}:00`;
  const todo = [];
  if (!now.samples) todo.push([`${now.label} belum mengisi data`, 'LabTrack_Pro', 'labtrack']);
  if (d.minutes_since_last > 150) {
    const hours = Math.floor(d.minutes_since_last / 60);
    todo.push([`Sampel terakhir ${hours >= 48 ? `${Math.floor(hours / 24)} hari` : `${hours} jam`} yang lalu`, 'LabTrack_Pro', 'labtrack']);
  }
  if (d.personnel.vacant) todo.push([`${d.personnel.vacant} dari ${d.personnel.total} posisi masih kosong`, 'Struktur dan Personel', 'struktur']);

  return [
    heading('Dashboard', new Date(`${d.today}T00:00:00Z`).toLocaleDateString('id-ID', { timeZone: 'UTC', weekday: 'long', day: 'numeric', month: 'long', year: 'numeric' }),
      h('button', { class: 'btn primary', onclick: () => { location.hash = 'labtrack'; } }, 'Buka LabTrack_Pro')),
    h('section', { class: 'panel shifts', 'aria-label': 'Shift hari ini' }, d.shifts.map((s) => h('div', { class: s.current ? 'now' : '' },
      `${s.label}, ${hour(s.start)}-${hour(s.start + 8)}`, h('strong', {}, `${s.samples} sampel`),
      s.current ? 'Sedang berjalan' : s.start < now.start ? 'Selesai' : 'Berikutnya'))),
    h('div', { class: 'cols' },
      h('section', { class: 'panel wide' },
        h('h2', {}, 'Final water terbaru'),
        d.latest
          ? [h('p', {}, `Sampel ${date(d.latest.date)} pukul ${d.latest.time} WIB`),
            h('table', {},
              h('thead', {}, h('tr', {}, h('th', { scope: 'col' }, 'Parameter'), h('th', { scope: 'col', class: 'num' }, 'Hasil'), h('th', { scope: 'col', class: 'num' }, 'Rentang input'))),
              h('tbody', {}, d.latest.values.map((v) => h('tr', {},
                h('th', { scope: 'row' }, v.unit ? `${v.label} (${v.unit})` : v.label),
                h('td', { class: 'num' }, v.value === null ? h('span', { class: 'off' }, 'Tidak diuji') : h('strong', {}, number(v.value))),
                h('td', { class: 'num' }, `${number(v.min)}-${number(v.max)}`)))))]
          : h('p', {}, 'Belum ada data. Hasil akan tampil setelah operator mengisi LabTrack_Pro.')),
      h('section', { class: 'panel slim' },
        h('h2', {}, 'Perlu perhatian'),
        todo.length
          ? h('ul', { class: 'todo' }, todo.map(([text, menu, link]) => h('li', {}, h('strong', {}, text), h('br'), h('a', { href: `#${link}` }, menu))))
          : h('p', {}, 'Tidak ada. Semua data sudah terisi.'))),
  ];
}

// ---------------------------------------------------------------- struktur
async function structure() {
  const { data } = await api('/personnel');
  const edit = me.access.manageStructure;
  const vacant = data.filter((p) => !p.name).length;

  const personForm = (p) => openForm({
    title: p.id ? 'Ubah posisi' : 'Tambah posisi',
    fields: [
      field('Bagian', 'section', { options: SECTIONS, value: p.section }),
      field('Tim atau regu', 'team', { value: p.team, maxlength: 60, hint: 'Kosongkan untuk pimpinan bagian. Contoh: Group A' }),
      field('Jabatan', 'position', { value: p.position, required: true, maxlength: 80 }),
      field('Nama', 'name', { value: p.name || '', maxlength: 100, hint: 'Kosongkan jika posisi belum terisi' }),
    ],
    save: (json) => api(p.id ? `/personnel/${p.id}` : '/personnel', { method: p.id ? 'PUT' : 'POST', json }),
    done: 'Struktur sudah disimpan',
  });
  const removeForm = (p) => openForm({
    title: 'Hapus posisi ini?', intro: `${p.position}${p.team ? `, ${p.team}` : ''}: ${p.name || 'posisi kosong'}. Posisi hilang dari struktur.`,
    submit: 'Hapus', danger: true, save: () => api(`/personnel/${p.id}`, { method: 'DELETE' }), done: 'Posisi sudah dihapus',
  });
  const label = (p) => `${p.position} ${p.name || 'kosong'}`;
  const buttons = (p) => edit && h('span', {},
    h('button', { class: 'link', 'aria-label': `Ubah ${label(p)}`, onclick: () => personForm(p) }, 'Ubah'),
    h('button', { class: 'link', 'aria-label': `Hapus ${label(p)}`, onclick: () => removeForm(p) }, 'Hapus'));
  const who = (p) => (p.name ? p.name : h('span', { class: 'vacant' }, 'Posisi kosong'));

  const section = (key) => {
    const rows = data.filter((p) => p.section === key);
    const teams = [...new Set(rows.map((p) => p.team))];
    return h('section', { class: 'panel half' }, h('h2', {}, SECTIONS[key]), teams.map((t) => h('div', { class: 'team' },
      t && h('h3', {}, t),
      rows.filter((p) => p.team === t).map((p) => h('div', { class: 'person' }, h('span', { class: 'role' }, p.position), h('span', { class: 'who' }, who(p)), buttons(p))))));
  };

  return [
    heading('Struktur dan Personel', `${data.length} posisi: ${data.length - vacant} terisi, ${vacant} kosong`,
      edit && h('button', { class: 'btn primary', onclick: () => personForm({ section: 'produksi', team: '', position: '' }) }, 'Tambah posisi')),
    h('div', { class: 'leaders' }, data.filter((p) => p.section === 'pimpinan' || p.section === 'administrasi').map((p) => h('div', {},
      p.position, h('strong', {}, p.name || 'Posisi kosong'), buttons(p)))),
    h('div', { class: 'cols' }, section('produksi'), section('maintenance')),
  ];
}

// ---------------------------------------------------------------- dokumen
const metaFields = (d = {}) => [
  field('Judul', 'title', { value: d.title || '', required: true, maxlength: 150 }),
  field('Kategori', 'category', { options: CATEGORIES, value: d.category || 'sop' }),
  field('Nomor dokumen', 'doc_number', { value: d.doc_number || '', maxlength: 50 }),
  field('Revisi', 'revision', { value: d.revision || '', maxlength: 20 }),
  field('Berlaku mulai', 'effective_date', { type: 'date', value: d.effective_date || '' }),
];
const fileField = () => field('File', 'file', { type: 'file', required: true, accept: '.pdf,.doc,.docx,.xls,.xlsx,.pptx,.jpg,.jpeg,.png', hint: 'PDF, Word, Excel, PowerPoint, JPG, atau PNG. Maksimal 15 MB.' });
function pickFile(form) {
  const file = form.elements.file.files[0];
  if (file.size > 15 * 1024 * 1024) throw new Error('File terlalu besar, maksimal 15 MB');
  return file;
}

async function documents() {
  const { data } = await api('/documents');
  const edit = me.access.manageDocuments;

  const add = () => openForm({
    title: 'Tambah dokumen', fields: [...metaFields(), fileField()], submit: 'Unggah', done: 'Dokumen sudah diunggah',
    save: ({ file: _, ...meta }, form) => {
      const file = pickFile(form);
      return api(`/documents?${new URLSearchParams({ ...meta, file_name: file.name })}`, { method: 'POST', file });
    },
  });
  const change = (d) => openForm({ title: 'Ubah keterangan', fields: metaFields(d), done: 'Dokumen sudah disimpan', save: (json) => api(`/documents/${d.id}`, { method: 'PUT', json }) });
  const replace = (d) => openForm({
    title: 'Ganti file', intro: `File lama "${d.file_name}" dihapus dan diganti file baru.`, fields: [fileField()], submit: 'Ganti file', done: 'File sudah diganti',
    save: (_, form) => {
      const file = pickFile(form);
      return api(`/documents/${d.id}/file?${new URLSearchParams({ file_name: file.name })}`, { method: 'PUT', file });
    },
  });
  const remove = (d) => openForm({ title: 'Hapus dokumen ini?', intro: `"${d.title}" beserta filenya dihapus dan tidak bisa dikembalikan.`, submit: 'Hapus', danger: true, done: 'Dokumen sudah dihapus', save: () => api(`/documents/${d.id}`, { method: 'DELETE' }) });
  const download = async (d) => {
    try {
      const url = URL.createObjectURL(await api(`/documents/${d.id}/file`, { blob: true }));
      h('a', { href: url, download: d.file_name }).click();
      setTimeout(() => URL.revokeObjectURL(url), 60000);
    } catch (err) { if (me) notify(err.message); }
  };

  const body = h('tbody');
  const fill = (q) => {
    const words = q.trim().toLowerCase();
    const rows = data.filter((d) => `${d.title} ${d.doc_number} ${CATEGORIES[d.category]}`.toLowerCase().includes(words));
    body.replaceChildren(...rows.map((d) => h('tr', {},
      h('th', { scope: 'row' }, d.title, h('span', { class: 'sub' }, [d.doc_number, d.revision && `Revisi ${d.revision}`].filter(Boolean).join(', '))),
      h('td', {}, CATEGORIES[d.category]),
      h('td', {}, d.effective_date ? `Berlaku ${date(d.effective_date)}` : h('span', { class: 'off' }, 'Tanpa tanggal')),
      h('td', { class: 'actions' },
        h('button', { class: 'link', 'aria-label': `Unduh ${d.title}`, onclick: () => download(d) }, `Unduh (${size(d.size_bytes)})`),
        edit && [
          h('button', { class: 'link', 'aria-label': `Ubah ${d.title}`, onclick: () => change(d) }, 'Ubah'),
          h('button', { class: 'link', 'aria-label': `Ganti file ${d.title}`, onclick: () => replace(d) }, 'Ganti file'),
          h('button', { class: 'link', 'aria-label': `Hapus ${d.title}`, onclick: () => remove(d) }, 'Hapus')]))));
    if (!rows.length) body.append(h('tr', {}, h('td', { colspan: 4 }, 'Tidak ada dokumen yang cocok.')));
  };
  fill('');

  return [
    heading('Dokumen dan SOP', 'Prosedur dan formulir yang berlaku', edit && h('button', { class: 'btn primary', onclick: add }, 'Tambah dokumen')),
    data.length
      ? h('section', { class: 'panel' }, field('Cari dokumen', 'cari', { type: 'search', oninput: (e) => fill(e.target.value) }),
        h('div', { class: 'scroll' }, h('table', { class: 'stack' },
          h('thead', {}, h('tr', {}, ['Dokumen', 'Kategori', 'Berlaku'].map((t) => h('th', { scope: 'col' }, t)), h('td', {}))), body)))
      : h('section', { class: 'panel' }, h('p', {}, edit ? 'Belum ada dokumen. Mulai dengan mengunggah SOP pertama.' : 'Belum ada dokumen yang diunggah Admin.')),
  ];
}

// ---------------------------------------------------------------- akun
async function accounts() {
  const { data } = await api('/users');
  const unitOptions = { '': 'Belum diatur', ...UNITS };
  const common = (u = {}) => [
    field('Nama', 'name', { value: u.name || '', required: true, maxlength: 100 }),
    field('Unit kerja', 'unit', { options: unitOptions, value: u.unit || '', hint: 'Menentukan hak akses menu portal' }),
  ];
  const roleField = (value) => field('Role LabTrack_Pro', 'role', { options: ROLES, value, hint: 'User mengisi data, Viewer hanya melihat laporan' });
  const password = () => field('Password baru', 'password', { type: 'password', required: true, minlength: 8, autocomplete: 'new-password', hint: 'Minimal 8 karakter' });

  const add = () => openForm({
    title: 'Tambah akun', fields: [...common(), field('Email', 'email', { type: 'email', required: true, maxlength: 150 }), roleField('user'), password()],
    submit: 'Tambah', done: 'Akun sudah ditambahkan', save: (json) => api('/users', { method: 'POST', json }),
  });
  const change = (u) => openForm({
    title: 'Ubah akun', intro: u.email, done: 'Akun sudah disimpan',
    fields: u.id === me.id ? common(u) : [...common(u), roleField(u.role),
      field('Status', 'is_active', { options: { ya: 'Aktif', tidak: 'Nonaktif, tidak bisa masuk' }, value: u.is_active ? 'ya' : 'tidak' })],
    save: ({ is_active: s, ...json }) => api(`/users/${u.id}`, { method: 'PUT', json: s ? { ...json, is_active: s === 'ya' } : json }),
  });
  const reset = (u) => openForm({
    title: 'Ganti password', intro: `${u.name}, ${u.email}. ${u.id === me.id ? 'Anda perlu masuk lagi setelah ini.' : 'Akun ini perlu masuk lagi di semua perangkat.'}`,
    fields: [password()], submit: 'Ganti password', done: 'Password sudah diganti',
    save: async (json) => {
      await api(`/users/${u.id}/password`, { method: 'PUT', json });
      if (u.id === me.id) logout('Password sudah diganti, silakan masuk dengan password baru');
    },
  });

  return [
    heading('Akun dan Hak Akses', `${data.filter((u) => u.is_active).length} akun aktif`, h('button', { class: 'btn primary', onclick: add }, 'Tambah akun')),
    h('section', { class: 'panel' }, h('div', { class: 'scroll' }, h('table', { class: 'stack' },
      h('thead', {}, h('tr', {}, ['Nama', 'Unit kerja', 'Role LabTrack_Pro'].map((t) => h('th', { scope: 'col' }, t)), h('td', {}))),
      h('tbody', {}, data.map((u) => h('tr', { class: u.is_active ? '' : 'off' },
        h('th', { scope: 'row' }, u.name, h('span', { class: 'sub' }, u.email)),
        h('td', {}, u.unit ? UNITS[u.unit] : h('span', { class: 'off' }, 'Unit belum diatur')),
        h('td', {}, ROLES[u.role], u.is_active ? '' : ' (nonaktif)'),
        h('td', { class: 'actions' },
          h('button', { class: 'link', 'aria-label': `Ubah akun ${u.name}`, onclick: () => change(u) }, 'Ubah'),
          h('button', { class: 'link', 'aria-label': `Ganti password ${u.name}`, onclick: () => reset(u) }, 'Ganti password')))))))),
  ];
}

// ---------------------------------------------------------------- kontak
async function contact() {
  const { data } = await api('/site');
  return [
    heading('Kontak Halaman Depan', 'Tampil di bagian bawah halaman umum. Kolom kosong tidak ditampilkan.',
      h('button', {
        class: 'btn primary',
        onclick: () => openForm({
          title: 'Ubah kontak', done: 'Kontak sudah disimpan', save: (json) => api('/site', { method: 'PUT', json }),
          fields: [field('Alamat', 'alamat', { value: data.alamat, maxlength: 255 }), field('Telepon', 'telepon', { type: 'tel', value: data.telepon, maxlength: 50 }), field('Email', 'email', { type: 'email', value: data.email, maxlength: 150 })],
        }),
      }, 'Ubah kontak')),
    h('section', { class: 'panel' }, h('table', {}, h('tbody', {}, [['Alamat', data.alamat], ['Telepon', data.telepon], ['Email', data.email]].map(([k, v]) =>
      h('tr', {}, h('th', { scope: 'row' }, k), h('td', {}, v || h('span', { class: 'off' }, 'Belum diisi'))))))),
  ];
}

// ---------------------------------------------------------------- menu
const labtrack = async () => [h('iframe', { src: '/labtrack/', title: 'LabTrack_Pro' })];
const PAGES = {
  dashboard: { title: 'Dashboard', view: dashboard },
  labtrack: { title: 'LabTrack_Pro', group: 'Produksi: Plant Operator', view: labtrack, full: true },
  struktur: { title: 'Struktur dan Personel', group: 'Administrasi', view: structure },
  dokumen: { title: 'Dokumen dan SOP', group: 'Administrasi', view: documents },
  akun: { title: 'Akun dan Hak Akses', group: 'Pengaturan', view: accounts, need: 'manageAccounts' },
  kontak: { title: 'Kontak Halaman Depan', group: 'Pengaturan', view: contact, need: 'manageSite' },
};
const allowed = (p) => p && (!p.need || me.access[p.need]);

let turn = 0;
async function route() {
  if (!me) return;
  const mine = ++turn;
  const id = allowed(PAGES[location.hash.slice(1)]) ? location.hash.slice(1) : 'dashboard';
  const page = PAGES[id];
  document.title = `${page.title}, Portal WTP`;
  const main = document.querySelector('main');
  document.querySelectorAll('nav.side a').forEach((a) => {
    if (a.hash === `#${id}`) a.setAttribute('aria-current', 'page'); else a.removeAttribute('aria-current');
  });
  toggleMenu(false);
  let content;
  try {
    content = await page.view();
  } catch (err) {
    content = [heading(page.title), h('section', { class: 'panel' }, h('p', { class: 'error', role: 'alert' }, err.message), h('button', { class: 'btn', onclick: route }, 'Coba lagi'))];
  }
  if (mine !== turn || !me) return; // sudah pindah halaman atau keluar
  main.className = page.full ? 'full' : '';
  main.replaceChildren(...content);
}

function toggleMenu(open) {
  document.querySelector('nav.side')?.classList.toggle('open', open);
  document.querySelector('.burger')?.setAttribute('aria-expanded', String(open));
}

function showShell() {
  const groups = new Map();
  for (const [id, p] of Object.entries(PAGES).filter(([, page]) => allowed(page))) {
    groups.set(p.group || '', [...(groups.get(p.group || '') || []), [id, p]]);
  }
  app.replaceChildren(
    h('header', { class: 'top' },
      h('a', { class: 'brand', href: '#dashboard' }, h('img', { src: '/assets/logo.png', alt: 'Bintan Resort Cakrawala' }), 'Portal WTP'),
      h('div', { class: 'me' },
        h('span', { class: 'who-text' }, `${me.name}, ${me.unit ? UNITS[me.unit] : ROLES[me.role]}`),
        h('button', { class: 'link', onclick: () => logout() }, 'Keluar'),
        h('button', { class: 'btn burger', 'aria-expanded': 'false', onclick: (e) => toggleMenu(e.target.getAttribute('aria-expanded') !== 'true') }, 'Menu'))),
    h('div', { class: 'shell' },
      h('nav', { class: 'side', 'aria-label': 'Menu portal' }, [...groups].map(([name, items]) => [
        name && h('h2', {}, name), items.map(([id, p]) => h('a', { href: `#${id}` }, p.title))]).flat(2)),
      h('main', {}, h('p', {}, 'Memuat...'))));
}

async function start() {
  if (!token()) return showLogin();
  try {
    me = (await api('/auth/me')).user;
  } catch (err) {
    if (!me) return showLogin(token() && err.message.startsWith('Sesi') ? 'Sesi berakhir, silakan masuk kembali' : err.message);
    return undefined;
  }
  showShell();
  return route();
}

window.addEventListener('hashchange', () => {
  document.querySelector('.note')?.remove();
  route();
});
start();
