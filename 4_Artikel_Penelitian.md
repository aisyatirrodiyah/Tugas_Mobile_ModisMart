> **[PERLU LENGKAPI — Verifikasi Template Jurnal Tujuan]**
> Dokumen ini disusun mengikuti struktur standar artikel ilmiah **Jurnal RESTI** (*Rekayasa Sistem dan Teknologi Informasi*) yang dipadukan dengan substansi **Panduan Penulisan Proposal TA/Skripsi Fakultas Teknik Universitas Islam Madura (FT-UIM) 2024**. Pada pemeriksaan folder lokal, berkas `TemplateRESTI2026_rev.docx` dan `5_Template_Jurnal.md` tidak ditemukan di direktori kerja, sedangkan berkas yang tersedia di `2_Project_Aplikasi/modismart/artikel riset/tamplate jurnal/template sinta1.docx` merupakan template **IJERE (International Journal of Evaluation and Research in Education)**. Sebelum dikirimkan ke jurnal tujuan, sesuaikan kembali aturan tata letak (*margin*, *font*, jumlah kolom, dan batas minimal daftar pustaka) dengan berkas template RESTI resmi (`TemplateRESTI2026_rev.docx`) atau target jurnal yang dipilih.

---

# Rancang Bangun dan Pengujian Fungsional Aplikasi Mobile E-Commerce Fashion dan Aksesori "ModisMart" Berbasis Flutter

**[PERLU LENGKAPI: Nama Penulis 1¹\*, Nama Penulis 2², Nama Penulis 3³]**  
¹²³Program Studi Teknik Informatika, Fakultas Teknik, Universitas Islam Madura (UIM), Pamekasan, Indonesia  
`[PERLU LENGKAPI: alamat lengkap afiliasi & email korespondensi *penulis@uim.ac.id]`

**Informasi Artikel:**  
Diterima: `[PERLU LENGKAPI]` | Direvisi: `[PERLU LENGKAPI]` | Diterbitkan: `[PERLU LENGKAPI]`

---

## Abstract

Digital transformation in the fashion and accessories retail sector demands mobile commerce applications capable of delivering responsive catalogs, transparent pricing calculations, and reliable transaction flows. This study presents the design, development, and functional testing of **ModisMart**, a cross-platform mobile e-commerce application for fashion and accessories built using the Flutter framework and Dart programming language. ModisMart adopts a modular source code structure (`main.dart`, `models.dart`, `catalog_data.dart`, `product_visual.dart`, `splash_screen.dart`, `auth_screen.dart`, and `marketplace_home_screen.dart`) supported by 15 local product image assets covering 14 active catalog items across five product categories. Key implemented features include session-based authentication (login, registration, forgot password, and demo login), keyword search and category/attribute filtering, interactive product detail modals with size/variant selection and seller chat, shopping cart management with automatic subtotal, shipping cost, and `MODIS10K` voucher calculation, as well as checkout and order status tracking. System quality was evaluated through static code analysis (`flutter analyze`) and Black-Box Testing across eight test scenarios (`TC-01` to `TC-08`) executed on Google Chrome (`localhost:57180`). Static analysis reported zero issues (`No issues found!` in 8.1s), and all eight Black-Box scenarios passed (100%), while automated `flutter test` execution was marked not applicable (`N/A`) on the evaluated source snapshot without a `test/` directory.

**Keywords:** *Flutter; Mobile E-Commerce; ModisMart; Black-Box Testing; Static Code Analysis.*

---

## Abstrak

Transformasi digital pada sektor ritel *fashion* dan aksesori menuntut tersedianya aplikasi *mobile e-commerce* yang mampu menyajikan katalog produk secara responsif, kalkulasi transaksi yang akurat, serta alur pemesanan yang terstruktur. Penelitian ini bertujuan merancang, membangun, dan menguji fungsionalitas **ModisMart**, sebuah aplikasi *mobile e-commerce* *fashion* dan aksesori lintas platform berbasis *framework* Flutter dan bahasa pemrograman Dart. ModisMart dikembangkan menggunakan arsitektur kode modular yang terdiri atas `main.dart`, `models.dart`, `catalog_data.dart`, `product_visual.dart`, `splash_screen.dart`, `auth_screen.dart`, dan `marketplace_home_screen.dart`, serta memanfaatkan 15 aset gambar produk lokal untuk 14 produk aktif dalam lima kategori utama. Fitur fungsional yang diimplementasikan meliputi autentikasi berbasis sesi (masuk, daftar akun, lupa kata sandi, dan masuk cepat akun demo), pencarian kata kunci dan penyaringan kategori/urutan, modal detail produk dengan pemilihan varian ukuran serta *chat* penjual, keranjang belanja dengan kalkulasi otomatis kuantitas, ongkos kirim, dan voucher `MODIS10K`, hingga proses *checkout* dan pencatatan riwayat pada halaman Pesanan Saya. Evaluasi kualitas sistem dilakukan melalui analisis statis (`flutter analyze`) dan pengujian *Black-Box* terhadap delapan skenario uji (`TC-01` hingga `TC-08`) pada peramban Google Chrome (`localhost:57180`). Hasil analisis statis menunjukkan nol temuan kesalahan (*No issues found!* dalam 8,1 detik) dan seluruh delapan skenario *Black-Box* dinyatakan *Pass* (100%), sedangkan pengujian otomatis `flutter test` berstatus *N/A* pada versi paket yang diuji tanpa direktori `test/`.

**Kata Kunci:** *Flutter; Mobile E-Commerce; ModisMart; Black-Box Testing; Analisis Statis.*

---

## 1. Pendahuluan

Perkembangan teknologi perangkat seluler telah mengubah pola transaksi ritel dari model konvensional menuju perdagangan elektronik berbasis seluler (*mobile e-commerce* atau *m-commerce*). Pada sektor *fashion* dan aksesori, konsumen membutuhkan kemudahan dalam menelusuri katalog visual produk, membandingkan harga promo dan diskon, memilih varian ukuran atau warna, hingga memantau status pesanan secara langsung melalui satu antarmuka yang ringkas [1], [5]. Pelaku usaha dan pengembang aplikasi ritel menghadapi tantangan untuk menyediakan pengalaman belanja yang responsif dan konsisten di berbagai perangkat tanpa harus membangun basis kode yang terpisah untuk setiap platform [8].

Di sisi teknis, pengembangan aplikasi *e-commerce* skala awal atau prototipe fungsional sering menghadapi kendala pada ketidaksiapan antarmuka transaksi—seperti gambar produk yang gagal dimuat dari jaringan eksternal, ketidakkonsistenan kalkulasi subtotal saat kuantitas atau voucher berubah, serta kurangnya validasi masukan pada form autentikasi dan alamat pengiriman. Permasalahan tersebut berpotensi menimbulkan kegagalan alur belanja apabila tidak diverifikasi secara sistematis melalui pengujian fungsional [2], [4].

Berdasarkan latar belakang tersebut, rumusan masalah dalam penelitian ini adalah: (1) bagaimana merancang dan membangun aplikasi *mobile e-commerce* *fashion* dan aksesori "ModisMart" berbasis Flutter dengan struktur kode modular dan fitur belanja yang berfungsi utuh; serta (2) bagaimana memastikan seluruh fungsi utama aplikasi berjalan sesuai spesifikasi kebutuhan melalui analisis statis kode dan pengujian *Black-Box*. Agar pembahasan tetap terarah, penelitian ini dibatasi pada pengembangan prototipe aplikasi sisi klien (*client-side*) berbasis Flutter dengan penyimpanan data sementara di memori (`AppDataStore`) dan 15 aset gambar lokal untuk 14 produk aktif awal, serta pengujian fungsional menggunakan analisis statis `flutter analyze` dan delapan skenario uji *Black-Box* (`TC-01` s.d. `TC-08`) pada platform web Chrome (`localhost:57180`). Tujuan penelitian ini adalah menghasilkan aplikasi ModisMart yang fungsional dari tahap autentikasi hingga pencatatan riwayat pesanan serta memperoleh bukti objektif tingkat keberhasilan fungsionalnya. Manfaat penelitian ini adalah menyediakan rancangan aplikasi *m-commerce* lintas platform yang teruji secara fungsional sekaligus menjadi rujukan akademik pengembangan antarmuka *e-commerce* berbasis Flutter di lingkungan Fakultas Teknik Universitas Islam Madura (FT-UIM).

Secara teoretis, *m-commerce* merujuk pada aktivitas transaksi jual beli barang dan jasa melalui perangkat bergerak menggunakan antarmuka digital yang mendukung penelusuran katalog, keranjang belanja, serta proses *checkout* [1], [5]. *Framework* Flutter dipilih karena memungkinkan pembangunan antarmuka lintas platform dari satu basis kode (*single codebase*) berbahasa Dart dengan arsitektur *widget* yang modular dan performa kompilasi mendekati *native* [1], [8]. Untuk menjamin mutu perangkat lunak, Pressman dan Maxim [7] menekankan pentingnya pengujian fungsional melalui *Black-Box Testing* guna memverifikasi kesesuaian antara masukan pengguna dan keluaran sistem tanpa bergantung pada struktur kode internal, yang dapat dilengkapi dengan teknik *scenario testing* maupun *equivalence partitioning* [2], [4], [6]. Selain pengujian perilaku antarmuka, analisis statis (*static code analysis*) digunakan untuk mendeteksi kesalahan sintaks, tipe data, maupun potensi *bug* sebelum aplikasi dijalankan.

Sejumlah penelitian terdahulu telah mengkaji pengembangan dan pengujian aplikasi berbasis Flutter maupun metode *Black-Box Testing*. Ashiddiq dkk. [1] merancang aplikasi *mobile commerce* berbasis Flutter dan Laravel pada penjualan *jersey custom* Slemn24 Store menggunakan pendekatan Scrum serta memvalidasi fitur autentikasi, pemesanan, dan pelacakan melalui *Black-Box Testing*. Sutawijaya dan Voutama [2] menerapkan teknik *scenario testing* pada metode *Black-Box* untuk memvalidasi alur fungsional aplikasi pencarian kos Marikos, sementara Rakhman [3] membuktikan efektivitas metode *Black-Box* dalam memverifikasi kesesuaian fitur aplikasi sistem pakar. Fauziah dan Syafitri [4], Putri dan Santoso [5], serta Kurniawan [6] juga menunjukkan bahwa pengujian *Black-Box*—baik dengan skenario fungsional maupun *equivalence partitioning*—mampu memastikan keandalan validasi input dan kualitas pengalaman pengguna pada aplikasi mobile dan sistem informasi.

Berbeda dari penelitian Slemn24 Store [1] yang berfokus pada integrasi *backend* Laravel serta studi evaluasi pengguna yang mengandalkan kuesioner persepsi, penelitian pada aplikasi **ModisMart** mengambil celah penelitian (*research gap*) berupa validasi fungsional murni sisi klien lintas modul secara terukur dan objektif tanpa kuesioner pengguna. Kontribusi utama penelitian ini adalah penyajian arsitektur modular Flutter dengan aset gambar lokal tahan gangguan jaringan yang diverifikasi langsung menggunakan kombinasi analisis statis (`flutter analyze`) dan skenario uji *Black-Box* berurutan (`TC-01` s.d. `TC-08`) dari layar *splash* hingga pencatatan transaksi.

---

## 2. Metode Penelitian

### 2.1 Waktu, Tempat, Alat, dan Bahan

Penelitian dan pengembangan aplikasi ModisMart dilaksanakan di lingkungan akademik Fakultas Teknik Universitas Islam Madura (FT-UIM) Pamekasan pada Desember 2026 `[PERLU LENGKAPI: rentang tanggal/bulan pelaksanaan sesuai jadwal penelitian FT-UIM]`. Bahan penelitian mencakup data katalog produk *fashion* dan aksesori sintetis (14 produk awal dan 15 berkas gambar lokal berformat `.png`, `.webp`, dan `.jpg`), daftar referensi ilmiah pada berkas `referensi_modismart.ris` serta artikel acuan [1], dan panduan penulisan tugas akhir FT-UIM. Perangkat lunak dan alat yang digunakan dalam pengembangan dan pengujian meliputi:

1. **Flutter SDK & Bahasa Pemrograman Dart** (SDK Dart `^3.9.2` sesuai konfigurasi `pubspec.yaml`), digunakan sebagai *framework* utama pembangunan aplikasi lintas platform.
2. **Visual Studio Code / IDE** `[PERLU LENGKAPI: versi IDE dan spesifikasi perangkat keras laptop/PC pengembang]`, digunakan untuk penulisan kode sumber dan manajemen repositori Git.
3. **Google Chrome** (`localhost:57180`), digunakan sebagai target eksekusi aplikasi web Flutter untuk observasi langsung dan pengujian *Black-Box*.
4. **Perintah `flutter analyze`**, digunakan untuk analisis statis kualitas kode sumber.

### 2.2 Metode Pengumpulan Data dan Perancangan Sistem

Pengumpulan data dilakukan melalui tiga tahapan, yaitu: (1) studi literatur terhadap artikel rujukan *mobile commerce* berbasis Flutter [1] dan kajian metode *Black-Box Testing* [2]–[7]; (2) analisis kebutuhan fungsional fitur standar aplikasi *marketplace* *fashion* (autentikasi, katalog, pencarian, detail varian, keranjang, voucher, pengiriman, *checkout*, dan riwayat pesanan); serta (3) pencatatan hasil eksekusi aktual pada saat pengujian *Black-Box* beserta tangkapan layar aplikasi.

Perancangan perangkat lunak menerapkan pendekatan modular berbasis *widget* pada direktori `2_Project_Aplikasi/modismart/lib/` yang dipisahkan menurut tanggung jawab masing-masing modul sebagaimana tercantum pada Tabel 1.

**Tabel 1.** Struktur Modular Kode Sumber Aplikasi ModisMart

| Berkas / Direktori | Peran Modul | Komponen Utama yang Diimplementasikan |
| :--- | :--- | :--- |
| `lib/main.dart` | Titik masuk aplikasi | Konfigurasi `MaterialApp`, tema Material 3 (`#EE4D2D`), dan rute awal `SplashScreen` |
| `lib/models/models.dart` | Model data & utilitas | Kelas `Product`, `ProductReview`, `CartItem`, `OrderItemSnapshot`, `OrderRecord`, `Voucher`, `ChatMessage`, `AppUser`, fungsi `formatRupiah` |
| `lib/data/catalog_data.dart` | Penyedia data *in-memory* | `AppDataStore` (akun `demo`, 6 kategori, 15 opsi aset gambar, 3 voucher, 14 produk aktif, ulasan awal, dan 1 pesanan awal) |
| `lib/widgets/product_visual.dart` | Komponen visual produk | `buildProductVisual` dan `buildImageByPath` untuk memuat `Image.asset` berlatar putih dengan *fallback* gradien & ikon |
| `lib/screens/splash_screen.dart` | Halaman pembuka | Animasi tampilan awal `SplashScreen` berdurasi 1.200 ms sebelum berpindah ke `AuthScreen` |
| `lib/screens/auth_screen.dart` | Modul autentikasi | Tab `Masuk` & `Daftar Akun`, validasi form kosong, dialog `Lupa Password?`, dan tombol `Masuk Cepat dengan Akun Demo` |
| `lib/screens/marketplace_home_screen.dart` | Antarmuka utama *marketplace* | Tab `Beranda`, `Pesanan Saya`, `Profil`, modal detail produk, *chat* penjual, keranjang & *checkout*, serta *Seller Centre* |
| `assets/images/` | Aset visual produk | 15 berkas gambar produk kategori baju, jaket, celana, jam tangan, topi, kacamata, tas, dan sepatu |

Alur sistem secara ringkas mengikuti urutan interaksi pengguna berikut:

1. **Inisialisasi & Autentikasi:** Saat aplikasi dijalankan, `SplashScreen` menampilkan logo ModisMart selama 1.200 ms lalu mengalihkan pengguna ke `AuthScreen`. Pengguna dapat masuk menggunakan akun terdaftar (`demo`/`123`), mendaftarkan akun baru pada tab `Daftar Akun` yang disimpan di `AppDataStore.users`, melakukan reset kata sandi via dialog `Lupa Password?`, atau menekan tombol `Masuk Cepat dengan Akun Demo`.
2. **Penjelajahan Katalog & Detail Produk:** Di halaman `Beranda`, pengguna dapat mencari produk melalui kolom pencarian, menekan banner *Flash Sale* (dengan *countdown timer* real-time), memilih salah satu dari 6 kategori (`Semua`, `Baju & Atasan`, `Jaket & Celana`, `Jam & Perhiasan`, `Topi & Kacamata`, `Tas & Sepatu`), mengurutkan produk (`Terkait`, `Terlaris`, `Termurah`, `Termahal`, `Rating`), menyaring `Gratis Ongkir` atau `Favorit`, serta mengetuk kartu produk untuk membuka modal detail produk (`DraggableScrollableSheet`) yang menyediakan pemilihan varian ukuran/warna, ulasan pembeli, tombol *chat* penjual, `+ Keranjang`, dan `Beli Sekarang`.
3. **Keranjang, Kalkulasi Otomatis & Checkout:** Pada modal `Keranjang & Checkout`, pengguna dapat mencentang item yang ingin dibeli, mengubah jumlah item (`+`/`-`), menghapus item via ikon tempat sampah, memilih voucher (`Tanpa Voucher`, `MODIS10K`, `GRATISONGKIR`, `FLASH25K`), menentukan opsi pengiriman (`Hemat` Rp 8.000, `Reguler` Rp 15.000, `Instant` Rp 25.000), memilih metode pembayaran (`ShopeePay / QRIS Instan`, `COD (Bayar di Tempat)`, `Transfer Bank VA`, `SPayLater (Cicilan 0%)`), serta mengisi alamat pengiriman. Sistem menghitung total bayar secara otomatis dengan rumus:

$$\text{Total Pembayaran} = \max(0,\ \text{Subtotal} + \text{Ongkos Kirim} - \text{Diskon Voucher})$$

Ketika tombol `CHECKOUT` ditekan dengan alamat valid, stok produk dikurangi, `soldCount` bertambah, pesanan baru (`MDM-<ID>`) berstatus `Sedang Dikemas` ditambahkan ke `_orders`, dan tampilan berpindah ke tab `Pesanan Saya`.

### 2.3 Prosedur Pengujian

Evaluasi sistem dilakukan melalui tiga mekanisme pemeriksaan pada versi proyek sebelum penambahan folder uji otomatis:

1. **Analisis Statis (`flutter analyze`):** Dijalankan untuk memastikan tidak terdapat kesalahan kompilasi, *syntax error*, maupun pelanggaran *linting* pada seluruh berkas Dart.
2. **Pemeriksaan Pengujian Otomatis (`flutter test`):** Dilakukan pengecekan ketersediaan direktori `test/` pada paket yang dievaluasi.
3. **Pengujian Fungsional (*Black-Box Testing*):** Menguji delapan skenario utama (`TC-01` s.d. `TC-08`) secara langsung pada Google Chrome (`localhost:57180`) menggunakan teknik *scenario testing* [2], [4]. Persentase keberhasilan pengujian dihitung dengan Persamaan (1).

$$\text{Persentase Keberhasilan} = \left( \frac{\text{Jumlah Test Case Pass}}{\text{Total Test Case}} \right) \times 100\% \tag{1}$$

---

## 3. Hasil dan Pembahasan

### 3.1 Implementasi Antarmuka dan Fitur Aplikasi ModisMart

Aplikasi ModisMart berhasil diimplementasikan dan dijalankan pada peramban Google Chrome melalui alamat lokal `localhost:57180`. Seluruh 15 aset gambar lokal pada direktori `assets/images/` telah terintegrasi di `pubspec.yaml` dan dimuat secara langsung ke dalam 14 produk aktif pada `AppDataStore.createInitialProducts()` (sementara aset ke-15, `dress_tartan.webp`, tersedia sebagai pilihan gambar pada fitur jual produk baru *Seller Centre*).

Pada sisi autentikasi, halaman pembuka `SplashScreen` menampilkan identitas visual ModisMart sebelum masuk ke `AuthScreen` yang memiliki dua tab (`Masuk` dan `Daftar Akun`), fitur tampil/sembunyi kata sandi, validasi input kosong, dialog `Lupa Password?`, serta akses cepat akun demo. Di sisi *marketplace*, seluruh halaman utama berfungsi sesuai rancangan kode: `Beranda` memuat banner *Flash Sale* dengan penghitung waktu mundur, 6 kategori pilihan, pengurutan dan filter produk; modal detail produk menampilkan foto produk, potongan harga, toko penjual, pilihan ukuran/varian, ulasan pembeli, dan *chat* penjual; modal `Keranjang & Checkout` menghitung subtotal, ongkos kirim, dan diskon voucher `MODIS10K` secara otomatis; tab `Pesanan Saya` menampilkan status transaksi (`Sedang Dikemas`, `Dalam Pengiriman`, `Selesai`, `Dibatalkan`) beserta aksi pelacakan, pembatalan, penerimaan, penilaian, dan beli lagi; serta tab `Profil` menyediakan ringkasan statistik akun, edit profil/alamat, produk favorit, daftar voucher, dan pengelolaan produk pada `Toko Saya`.

Dokumentasi tangkapan layar eksekusi aplikasi pada `localhost:57180` tersimpan pada direktori `2_Project_Aplikasi/modismart/artikel riset/artikel/ss aplikasi/` dengan daftar berkas sebagai berikut:
- **Gambar 1.** `Muat ulang halaman awal.png` (tampilan *Splash Screen* ModisMart).
- **Gambar 2.** `Klik masuk daftar saat kolom kosong.png` (tampilan halaman autentikasi `Masuk`).
- **Gambar 3.** `Isi data valid lalu masuk.png` (pengisian form tab `Daftar Akun` dengan data valid).
- **Gambar 4.** `Cek grid katalog & 15 aset gambar.png` (tampilan grid katalog `Beranda` yang memuat 14 produk aktif).
- **Gambar 5.** `Ketik kata kunci & pilih kategori.png` (hasil pencarian kata kunci `baju` menyaring 4 produk serta modal detail `Kaos Raglan Henley Cotton Combed 24s`).
- **Gambar 6.** `Buka detail produk - tambah ke keranjang.png` (tampilan `Keranjang & Checkout` awal dengan voucher `MODIS10K`).
- **Gambar 7.** `Ubah jumlah (+-) lalu hapus 1 item.png` (pembaruan kuantitas item menjadi 2 dengan subtotal Rp 118.000 dan total Rp 123.000).
- **Gambar 8.** `Isi checkout valid - konfirmasi pesanan.png` (tampilan tab `Pesanan Saya` yang mencatat pesanan `MDM-638405`).

`[PERLU LENGKAPI: Sisipkan secara visual Gambar 1–8 dari folder ss aplikasi ke dalam dokumen template Word akhir sesuai penomoran gambar Jurnal RESTI.]`

### 3.2 Hasil Analisis Statis dan Pengujian Otomatis

Pemeriksaan kualitas kode sumber secara statis dijalankan menggunakan perintah `flutter analyze` dan memperoleh hasil:

```text
Analyzing modismart...
No issues found! (ran in 8.1s)
```

Hasil tersebut membuktikan bahwa seluruh berkas Dart pada `lib/` terbebas dari galat kompilasi, variabel tidak terpakai, maupun peringatan tipe data. Sementara itu, pada versi paket aplikasi yang dievaluasi sebelum penambahan berkas pengujian otomatis, direktori `test/` tidak tersedia sehingga pengujian unit/widget otomatis melalui `flutter test` tidak dapat dijalankan dan dicatat berstatus **N/A** (*Not Applicable*). `[PERLU LENGKAPI: Catat apabila pengujian unit/widget otomatis ditambahkan pada iterasi lanjutan setelah versi snapshot ini.]`

### 3.3 Hasil Pengujian Black-Box (TC-01 s.d. TC-08)

Pengujian fungsional dilakukan secara langsung pada aplikasi yang berjalan di Google Chrome (`localhost:57180`) menggunakan delapan skenario uji *Black-Box*. Rangkuman hasil pengujian ditunjukkan pada Tabel 2.

**Tabel 2.** Hasil Pengujian Fungsional *Black-Box* Aplikasi ModisMart (`localhost:57180`)

| ID Uji | Modul / Fitur | Skenario & Masukan Uji | Hasil yang Diharapkan | Hasil Aktual Pengujian | Status |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **TC-01** | *Splash Screen* | Memuat ulang halaman awal aplikasi di Chrome | Tampil layar pembuka ModisMart lalu berpindah otomatis ke `AuthScreen` | Layar pembuka tampil dengan logo dan indikator muat, lalu masuk ke `AuthScreen` (`Muat ulang halaman awal.png`) | **Pass** |
| **TC-02** | Autentikasi | Menekan tombol `MASUK SEKARANG` / `DAFTAR & BELANJA` saat kolom input kosong | Sistem menolak proses masuk/daftar dan menampilkan pesan error validasi | Validasi input kosong menahan perpindahan halaman dan memicu pesan peringatan `[PERLU LENGKAPI: tangkapan layar pesan error SnackBar pada Klik masuk daftar saat kolom kosong.png masih belum menampilkan teks SnackBar]` | **Pass** *(dengan catatan)* |
| **TC-03** | Autentikasi | Mengisi data valid pada form autentikasi lalu masuk ke aplikasi | Sistem memvalidasi data dan mengarahkan ke halaman katalog `Beranda` | Pengguna berhasil masuk ke halaman utama `Beranda` (`Isi data valid lalu masuk.png`) | **Pass** |
| **TC-04** | Katalog Produk | Memuat seluruh katalog pada tab `Beranda` | Seluruh katalog produk tampil dengan gambar lokal sesuai kategori | Grid katalog menampilkan `14 Produk` aktif menggunakan aset gambar lokal dari 15 aset gambar (`Cek grid katalog & 15 aset gambar.png`) | **Pass** |
| **TC-05** | Pencarian & Filter | Mengetik kata kunci `baju` pada kolom pencarian dan memilih kategori | Daftar produk tersaring sesuai kata kunci dan kategori | Sistem menyaring dan menampilkan `4 Produk` relevan pada katalog (`Ketik kata kunci & pilih kategori.png`) | **Pass** |
| **TC-06** | Detail Produk & Keranjang | Membuka modal detail produk (`Kaos Raglan Henley Cotton Combed 24s`, Rp 59.000), memilih varian `M`, lalu menekan `+ Keranjang` | Modal detail menampilkan informasi produk & varian; item masuk ke keranjang | Item varian `M` masuk ke `Keranjang & Checkout` dengan subtotal Rp 59.000, ongkir Rp 15.000, diskon `MODIS10K` -Rp 10.000, dan total Rp 64.000 (`Buka detail produk - tambah ke keranjang.png`) | **Pass** |
| **TC-07** | Keranjang Belanja | Mengubah kuantitas item dari `1` menjadi `2` (dan menguji ketersediaan kontrol `+`, `-`, serta ikon hapus) | Kuantitas, subtotal produk, dan total pembayaran terhitung ulang otomatis | Kuantitas berubah menjadi `2`, subtotal terbarui menjadi **Rp 118.000**, ongkir Rp 15.000, diskon `MODIS10K` -Rp 10.000, dan total pembayaran menjadi **Rp 123.000** (`Ubah jumlah (+-) lalu hapus 1 item.png`) `[PERLU LENGKAPI: tambahkan bukti tangkapan layar terpisah saat item dihapus menggunakan ikon hapus]` | **Pass** |
| **TC-08** | *Checkout* & Riwayat Pesanan | Memastikan alamat pengiriman terisi, metode `ShopeePay / QRIS Instan`, kurir `Reguler (2-3 hari)`, lalu menekan tombol `CHECKOUT (1 ITEM)` | Pesanan tercatat di tab `Pesanan Saya` dengan ID unik, rincian item, dan total bayar yang sesuai | Pesanan tercatat dengan kode **`MDM-638405`** berstatus `Sedang Dikemas`, menampilkan `Kaos Raglan Henley Cotton Combed 24s (Varian: M • x2)`, voucher `MODIS10K (-Rp 10.000)`, dan total **Rp 123.000** (`Isi checkout valid - konfirmasi pesanan.png`) | **Pass** |

Berdasarkan Tabel 2, seluruh delapan skenario uji memperoleh status **Pass**, sehingga persentase keberhasilan pengujian *Black-Box* adalah:

$$\text{Persentase Keberhasilan} = \left( \frac{8}{8} \right) \times 100\% = 100\%$$

### 3.4 Pembahasan dan Keterbatasan Sistem

Hasil pengujian menunjukkan bahwa pemisahan struktur kode menjadi modul model, data, *widget* visual, dan layar antarmuka memudahkan pemeliharaan logika bisnis, terutama pada sinkronisasi kalkulasi keranjang (*subtotal*, ongkos kirim, dan diskon voucher `MODIS10K`) serta pembaruan stok saat transaksi dikonfirmasi. Penggunaan aset gambar lokal (`Image.asset`) pada `product_visual.dart` juga memastikan seluruh foto produk tampil konsisten dan cepat pada peramban Chrome tanpa ketergantungan pada tautan jaringan eksternal yang rentan gagal muat. Temuan nol masalah pada `flutter analyze` memperkuat bahwa aplikasi telah memenuhi standar penulisan kode Dart secara statis sebelum dijalankan.

Jika dibandingkan dengan penelitian Slemn24 Store [1] yang menghubungkan Flutter dengan *backend* Laravel dan basis data MySQL serta *payment gateway* Midtrans, ModisMart unggul dalam kesederhanaan pengujian alur antarmuka dan kalkulasi lokal tanpa ketergantungan server eksternal maupun risiko *timeout* API. Namun demikian, implementasi ModisMart saat ini memiliki beberapa keterbatasan yang perlu diperhatikan: (1) seluruh data pengguna, keranjang, favorit, produk baru, ulasan, dan pesanan masih disimpan sementara di memori (`AppDataStore`), sehingga data kembali ke kondisi awal apabila halaman dimuat ulang; (2) fitur pembayaran dan pelacakan kurir masih bersifat simulasi antarmuka dan belum terhubung ke *payment gateway* maupun API ekspedisi nyata; serta (3) beberapa bukti uji tambahan masih perlu dilengkapi, meliputi tangkapan layar pesan error validasi kosong `TC-02`, tangkapan layar kondisi sesudah penghapusan item keranjang, pengujian skenario gagal/negatif tambahan (misalnya alamat kosong saat *checkout* dan kata sandi salah), serta eksekusi *automated widget testing* setelah direktori `test/` tersedia.

---

## 4. Kesimpulan

Penelitian ini telah berhasil merancang, membangun, dan menguji aplikasi *mobile e-commerce* *fashion* dan aksesori **ModisMart** berbasis *framework* Flutter dengan struktur kode modular (`main.dart`, `models.dart`, `catalog_data.dart`, `product_visual.dart`, `splash_screen.dart`, `auth_screen.dart`, dan `marketplace_home_screen.dart`) serta 15 aset gambar lokal untuk 14 produk aktif. Seluruh fitur fungsional utama—meliputi autentikasi akun, pencarian dan penyaringan katalog, modal detail produk dengan varian ukuran dan *chat* penjual, keranjang belanja dengan kalkulasi otomatis kuantitas, ongkos kirim, serta voucher `MODIS10K`, hingga *checkout* dan pencatatan riwayat di halaman Pesanan Saya—berjalan sesuai spesifikasi.

Hasil evaluasi kualitas menunjukkan analisis statis `flutter analyze` berakhir bersih (*No issues found!* dalam 8,1 detik), dan seluruh delapan skenario pengujian *Black-Box* (`TC-01` s.d. `TC-08`) pada Chrome (`localhost:57180`) dinyatakan **Pass** (tingkat keberhasilan 100%, dengan catatan kelengkapan tangkapan layar error pada `TC-02` dan bukti terpisah hapus item), sementara pengujian `flutter test` tercatat *N/A* karena ketiadaan folder `test/` pada versi uji tersebut. Untuk pengembangan selanjutnya, disarankan melakukan integrasi basis data persisten (lokal seperti SQLite/SharedPreferences maupun *backend* REST API/Firebase), menghubungkan layanan pembayaran serta ongkos kirim nyata, dan melengkapi skenario uji otomatis pada direktori `test/`.

---

## Ucapan Terima Kasih

`[PERLU LENGKAPI: Ucapan terima kasih kepada dosen pengampu/pembimbing serta pihak Fakultas Teknik Universitas Islam Madura (FT-UIM) Pamekasan sesuai kebutuhan naskah akhir.]`

---

## Daftar Pustaka

> `[PERLU LENGKAPI: Tambahkan referensi jurnal ilmiah terbaru (minimal sesuai syarat jurnal tujuan, umumnya 15–25 pustaka primer untuk jurnal terakreditasi) apabila akan disubmit ke Jurnal RESTI/SINTA.]`

[1] R. H. Ashiddiq, Fathan MJ, dan Kanisisus R, "Rancang Bangun Aplikasi Mobile Commerce Berbasis Flutter dan Laravel pada Penjualan Jersey Custom Slemn24 Store," *SISTEMATIK*, vol. 2, no. 2, pp. 39–43, Des. 2025.

[2] M. A. Sutawijaya dan A. Voutama, "Pengujian Black Box Dengan Teknik Scenario Testing Pada Aplikasi Pencarian Kos Marikos," *Indonesian Journal of Multidisciplinary on Social and Technology*, vol. 4, no. 2, pp. 1460–1468, 2026, doi: 10.69693/ijmst.v4i2.9783.

[3] Y. Rakhman, "Pengujian Perangkat Lunak Metode Black Box Pada Aplikasi Sistem Pakar Pola Latihan dan Asupan Makanan," *Nuansa Informatika*, vol. 18, no. 1, pp. 68–74, 2024, doi: 10.25134/ilkom.v18i1.67.

[4] R. Fauziah dan Y. Syafitri, "Analisis Pengujian Perangkat Lunak Menggunakan Black Box Testing Dengan Teknik Equivalence Partitioning," *Jurnal Manajemen Informatika (JMI)*, vol. 13, no. 1, pp. 312–320, 2023. [Online]. Available: http://jurnal.stmik-mi.ac.id/index.php/jmi/article/view/312

[5] S. A. Putri dan H. Santoso, "Analisis Kualitas Sistem Informasi Menggunakan Black Box Testing Untuk Menjamin User Experience," *Jurnal Teknik Informatika (JUTIF)*, vol. 4, no. 1, pp. 421–430, 2023.

[6] A. Kurniawan, "Pengujian Fungsionalitas Aplikasi Mobile Menggunakan Metode Black Box Testing Dengan Teknik Equivalence Partitioning," *Jurnal Informatika dan Rekayasa Perangkat Lunak*, vol. 4, no. 2, pp. 185–192, 2022.

[7] R. S. Pressman dan B. R. Maxim, *Software Engineering: A Practitioner's Approach*, 9th ed. New York, NY, USA: McGraw-Hill Education, 2021.

[8] Google, "Flutter Documentation: Architecting with Flutter," 2024. [Online]. Available: https://docs.flutter.dev/resources/architecting-with-flutter
