# Panduan Persiapan & Build Custom Kernel Gaming 4.19 via GitHub Actions

> **Status:** Tahap Persiapan (HP **belum disentuh / belum di-flash**).  
> **Target ROM:** `Project Infinity-X 4.3 Vanilla` (Android 17 / Linux `4.19.325`) untuk Poco X3 GT (`chopin`).

---

## 1. Apa Saja yang Sudah Disiapkan di Direktori Ini?

Seluruh bahan persiapan berada di folder **`10_Custom_Kernel_419/`** dan **`08_Boot_Recovery_Images/`**:

| File | Fungsi | Perlu Di-upload ke GitHub? |
|---|---|---|
| `10_Custom_Kernel_419/.github/workflows/build-chopin-419.yml` | Workflow **GitHub Actions** lengkap (Ubuntu 24.04 + AOSP Clang 20 `r547379` + SukiSU-Ultra + Gaming Tuning + AnyKernel3 packaging) | **YA** |
| `10_Custom_Kernel_419/configs/chopin_gaming.conf` | Daftar config tuning gaming (aktifkan `HZ=300`, `LTO`, `ZRAM`, `BBR3/BBR`, driver wajib `NT36xxx`/`Mali r32p1`/`FPSGO`; matikan overhead `SCHED_DEBUG`, `SCHEDSTATS`, `MTK_SCHED_TRACERS`, `FTRACE`) | **YA** |
| `10_Custom_Kernel_419/scripts/apply_gaming_tuning.sh` | Script otomatis untuk menerapkan `chopin_gaming.conf` secara aman lewat `scripts/config` bawaan kernel | **YA** |
| `10_Custom_Kernel_419/anykernel/anykernel.sh` | Script **AnyKernel3** khusus `chopin` A/B (mempertahankan ramdisk & Recovery Android 17 Infinity-X 4.3) | **YA** |
| `10_Custom_Kernel_419/reference/dtb_evergarden_4.19.dtb` | DTB `4.19` asli (`213,850 B`, SHA256 `05d3c9e9d789bf84`) hasil ekstrak dari `Project Infinity-X 4.3` agar 100% cocok dengan `dtbo` 4.19 bawaan ROM | **YA** |
| `10_Custom_Kernel_419/reference/evergarden_4.19.325.config` | Seluruh `IKCONFIG` asli (`5,977` baris) dari kernel bawaan `4.19.325-Evergarden` sebagai patokan diff | **YA** (kecil, ~150 KB) |
| `10_Custom_Kernel_419/scripts/make_test_boot.sh` | Helper lokal di Mac untuk membungkus `Image.gz` hasil build ke `test_boot_gaming.img` (uji aman RAM-only via `fastboot boot`) | Opsional (hanya dipakai di Mac) |
| `08_Boot_Recovery_Images/boot-infinity-4.3-stock-4.19.img` | **`boot.img` 128 MB asli** hasil ekstrak `payload.bin` Infinity-X 4.3 — wajib untuk install ROM & backup recovery nanti | **JANGAN** (file 128 MB, simpan lokal di Mac saja!) |

---

## 2. Catatan Teknis Jujur Soal Source Code `4.19` (PENTING!)

Dari hasil pengecekan langsung ke GitHub publik per 15 Desember 2026:
1. **Source publik `4.19.325` khusus `chopin` yang aktif & lengkap** saat ini adalah **`Hwhmi/android-mt6891-4.19`** (branch `chopin-4.19`, punya `chopin_defconfig`, `NT36xxx`, `Mali Valhall r32p1`, `MTK_FPSGO_V3`, `SND_SOC_CS35L41_CHOPIN`, `EROFS`). Ini dipasang sebagai **default** di workflow GitHub Actions.
2. **Perbedaan yang wajib kamu ketahui dibanding `Evergarden 4.19.325` bawaan ROM:**
   - Source `Evergarden` (`vettel@ferrari`) belum ditemukan repo publiknya di GitHub — kemungkinan ada di grup/channel Telegram tempat kamu mengunduh ROM Infinity-X 4.3.
   - Di `Hwhmi/android-mt6891-4.19` saat ini belum ada backport **`CONFIG_BPF_LSM`**, **`BBR3`**, **`ZRAM_MULTI_COMP`**, dan **`SUSFS`** (baru ada `BBR` v1 + `westwood` + `KernelSU`/`SukiSU`).
   - **Solusi pintar yang sudah kami pasang di workflow:** Input **`kernel_repo`**, **`kernel_branch`**, dan **`defconfig`** bisa diganti langsung dari tampilan web GitHub Actions! Jadi kalau kamu punya link GitHub source `Evergarden` (atau source 4.19 lain dari maintainer `FIRENZA`), tinggal tempel URL-nya saat klik **Run workflow** — tanpa perlu ubah kode apa pun!

---

## 3. Langkah Upload & Menjalankan Build di GitHub Actions (Nanti Saat Siap)

> **Catatan:** Jangan jalankan `git push` atau flash apa pun dulu sebelum backup HP selesai. Bagian ini panduan untuk saat kamu siap menjalankan build di GitHub.

1. **Buat Repository Baru di GitHub:**
   - Login ke [github.com](https://github.com) -> klik **New Repository** (misal nama: `chopin-gaming-kernel-419`).
   - Pilih **Public** (gratis unlimited menit GitHub Actions) atau **Private** (gratis 2.000 menit/bulan).
2. **Upload Isi Folder `10_Custom_Kernel_419/` ke Repo Tersebut:**
   - Pastikan struktur root repo di GitHub berisi `.github/workflows/build-chopin-419.yml`, `configs/`, `scripts/`, `anykernel/`, dan `reference/` (total ukuran hanya ~400 KB!).
3. **Jalankan Build di Browser:**
   - Buka tab **Actions** -> pilih **Build Chopin Gaming Kernel 4.19** -> klik **Run workflow**.
   - Pilih parameter:
     - `kernel_repo`: biarkan default (`Hwhmi/android-mt6891-4.19`) **atau** ganti ke repo `Evergarden 4.19` jika kamu punya link-nya.
     - `hz_rate`: **`300`** (sweet spot responsif + adem untuk PUBGM Flash).
     - `lto_mode`: **`thin`** (compile ~10–15 menit, 98% performa Full LTO).
     - `use_sukisu`: **`true`**
     - `use_stock_dtb`: **`true`** (pakai DTB 4.19 asli Infinity-X 4.3 agar aman dengan `dtbo` bawaan ROM).
4. **Download Hasil Build:**
   - Setelah centang hijau, download Artifact **`chopin-gaming-kernel-4.19-...`** yang berisi:
     - `ChopinGaming-4.19-...-AnyKernel3.zip` (siap flash di Recovery)
     - `Image.gz` + `dtb` (untuk dibungkus jadi `test_boot_gaming.img` via `scripts/make_test_boot.sh`)
     - `final.config` (untuk audit config final sebelum diuji)

---

## 4. Urutan Aman yang Disarankan (Khusus HP Tanpa Tombol Volume)

1. **Backup seluruh data HP dulu** (SwiftBackup, foto/video, chat, file penting).
2. **Install dulu ROM `Project Infinity-X 4.3 Vanilla` + `NikGapps Core 17`** menggunakan **`08_Boot_Recovery_Images/boot-infinity-4.3-stock-4.19.img`** dan **kernel bawaan `Evergarden 4.19.325`** sebagai *baseline* stabil.
3. Tes **PUBGM Flash + 12 modul Chopin** di `Evergarden 4.19.325` dulu.
4. **Baru uji kernel custom hasil GitHub Actions** secara aman lewat **`fastboot boot test_boot_gaming.img`** (jalan sementara di RAM — kalau gagal boot, cukup tahan Power untuk restart dan HP otomatis kembali ke kernel `Evergarden` asli).
