// Foto tampil hanya jika file /assets/foto-wtp.jpg ada
const foto = document.getElementById('foto');
const tampilkan = () => { if (foto.naturalWidth) foto.hidden = false; };
if (foto.complete) tampilkan(); else foto.addEventListener('load', tampilkan);

// Kontak diisi Super User lewat portal
fetch('/api/site').then((r) => (r.ok ? r.json() : null)).then((res) => {
  if (!res) return;
  const isi = document.getElementById('kontak-isi');
  const { alamat, telepon, email } = res.data;
  const baris = (el) => { const d = document.createElement('div'); d.append(el); isi.append(d); };
  const tautan = (href, teks) => { const a = document.createElement('a'); a.href = href; a.textContent = teks; a.style.color = '#ffffff'; return a; };
  if (alamat) baris(alamat);
  if (telepon) baris(tautan(`tel:${telepon.replace(/[^+\d]/g, '')}`, telepon));
  if (email) baris(tautan(`mailto:${email}`, email));
  isi.hidden = !isi.childElementCount;
}).catch(() => {});
