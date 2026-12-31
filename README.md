# MPL Esports Manager — Android prototype

Prototype awal game manajemen esports Mobile Legends dengan UI 2D dan arena 3D sederhana.

## Dibutuhkan
- Godot Engine 4.3 atau lebih baru
- Android export templates Godot
- Android SDK + JDK untuk build APK

## Menjalankan
1. Ekstrak ZIP.
2. Buka Godot Project Manager.
3. Import `project.godot`.
4. Tekan Play.

## Export Android
1. Pasang Android build template dan konfigurasi SDK/JDK di Editor Settings.
2. Buka Project > Export, tambah preset Android.
3. Atur package name, misalnya `com.studio.mplesportsmanager`.
4. Export APK untuk pengujian.

## Fitur prototype
- UI 2D responsif untuk navigasi sentuh.
- Arena esports 3D sederhana sebagai latar.
- Pilih tim, kompetisi, simulasi pertandingan, jadwal, klasemen.
- MPL, MDL, M Series, MSC, ESL dan kompetisi custom.

## Catatan aset dan lisensi
Nama tim digunakan sebagai data contoh. Logo resmi, nama pemain, hero, skin, dan aset Mobile Legends tidak disertakan. Tambahkan hanya aset yang kamu miliki atau yang penggunaannya telah mendapat izin/berlisensi. Versi ini menggunakan arena generik, bukan aset resmi turnamen atau game Moonton.

## Status
Ini adalah fondasi prototype, belum game komersial penuh. Nama pemain pada menu roster masih placeholder/contoh dan belum merupakan data resmi terverifikasi. Database roster aktif dan historis per tim/musim, fitur transfer pemain yang sebenarnya, draft pick hero, save/load, kalender detail, dan pertandingan MOBA 3D interaktif perlu dikembangkan pada tahap berikutnya.


## Database roster MPL ID
- File database: `data/mpl_id_rosters.json`
- Struktur menyimpan season, tahun, tim, IGN, nama asli, role, status roster, riwayat transfer, status verifikasi, dan URL sumber.
- Seed awal mencakup roster yang dapat diverifikasi dari halaman season MPL ID S1, S2, S17, dan S18, plus sebagian season lain masih perlu diisi.
- `real_name: null` sengaja berarti nama asli belum diverifikasi. Jangan mengisi berdasarkan tebakan.
- Sumber roster season: Liquipedia season pages (tautan per record di JSON). Cocokkan dengan pengumuman resmi tim/Moonton sebelum menandai lengkap.


## Coach, assistant coach, analyst, manager & portraits
- Menu `Pilih Coach & Staff` ditambahkan.
- Seed staf MPL ID Season 18 dimasukkan dengan sumber roster/pengumuman tim.
- Data pemain dan staf memiliki `portrait_url`, `portrait_source`, dan `portrait_status`.
- Foto nyata belum dibundel otomatis; sistem tidak menggunakan foto acak atau potret AI sebagai pengganti. Tambahkan foto asli yang sumber dan hak penggunaannya jelas, lalu isi field portrait.
- Riwayat staff musim lain masih perlu verifikasi per season.


## Arena MLBB dan slot item
- Gambar peta yang dikirim pengguna disimpan sebagai `assets/mlbb_battle_map_reference.jpg` dan ditampilkan pada menu `Arena Match`.
- Menu Arena Match menyediakan kerangka line-up dua tim (EXP, Jungler, Mid, Gold, Roam) dan enam slot item per pemain.
- Slot masih kosong sampai data pembelian item pertandingan diimplementasikan.
- `data/mlbb_asset_registry.json` adalah registri aset hero/item. Daftarnya sengaja kosong: belum ada gambar/nama hero atau item resmi yang diimpor dan diverifikasi.
- Jangan menganggap kerangka slot sebagai bukti bahwa ikon item, foto hero, animasi hero, atau simulasi MOBA sudah selesai.
- Untuk memenuhi target akurasi 100%, setiap hero dan item harus dicocokkan dengan data dalam game dan aset yang sumber serta hak penggunaannya jelas.


### Pilihan tampilan hero
- Hero cukup ditampilkan sebagai gambar/portrait statis yang sesuai dengan hero asli di MLBB.
- Animasi hero tidak diperlukan.
- Nama hero tetap harus sama persis dengan nama dalam game, dan gambar harus diverifikasi.
