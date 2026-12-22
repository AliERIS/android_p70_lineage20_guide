# Lenovo P70-A (`p70` / MT6752) — LineageOS 20.0 (Android 13)

Lenovo P70-A (`p70` / `pisety` / MediaTek MT6752 64-bit) için **LineageOS 20.0 (Android 13 / `TQ3A.230901.001`)** kurulum, yama ve derleme rehberi.

> [!IMPORTANT]
> Bu port `lineage-20.0` (`lineage_p70-userdebug`) tabanlıdır. Linux 3.10.108 çekirdeği modern eBPF ve `IFA_FLAGS` netlink desteği içermediği için ağ yığını, Bluetooth, Audio/Camera1, Looper/Sensor uyumluluğu ve grafik katmanında yer alan platform yamalarının [`patches/`](patches/) üzerinden uygulanması gerekir.

## Ekran Görüntüleri

<table>
  <tr>
    <td align="center"><img src="screenshots/01-home.png" width="180" alt="Ana Ekran"/><br/><sub><b>Ana Ekran</b></sub></td>
    <td align="center"><img src="screenshots/02-quick-settings.png" width="180" alt="Hızlı Ayarlar"/><br/><sub><b>Hızlı Ayarlar</b></sub></td>
    <td align="center"><img src="screenshots/03-settings.png" width="180" alt="Ayarlar"/><br/><sub><b>Ayarlar</b></sub></td>
    <td align="center"><img src="screenshots/04-about-phone.png" width="180" alt="Telefon Hakkında"/><br/><sub><b>Telefon Hakkında</b></sub></td>
    <td align="center"><img src="screenshots/05-android-version.png" width="180" alt="Android 13"/><br/><sub><b>Android 13 / LineageOS 20</b></sub></td>
  </tr>
</table>

## Hazır Derlenmiş Dosyalar (Releases)

Kendi derlemenizi almak istemiyorsanız [**Releases**](../../releases) sayfasından hazır derlenmiş dosyaları indirebilirsiniz (`v20261222`):

| Dosya | Açıklama |
|---|---|
| `lineage-20.0-20261222-UNOFFICIAL-p70.zip` | TWRP üzerinden kurulabilir LineageOS 20.0 ROM paketi |
| `boot.img` | Çekirdek ve ramdisk içeren `boot` imajı |
| `lineage-20.0-20261222-UNOFFICIAL-p70.zip.sha256sum` | SHA-256 doğrulama özeti |

### TWRP Üzerinden Kurulum

1. İndirdiğiniz ZIP dosyasının bütünlüğünü doğrulayın:
   ```bash
   sha256sum -c lineage-20.0-20261222-UNOFFICIAL-p70.zip.sha256sum
   ```
2. Cihazda TWRP açın ve temiz kurulum için **Wipe > Format Data** (veya Wipe: `Dalvik / ART Cache`, `Cache`, `System`, `Data`) yapın.
3. ZIP paketini cihaza atıp kurun veya ADB Sideload kullanın:
   ```bash
   adb sideload lineage-20.0-20261222-UNOFFICIAL-p70.zip
   ```
4. İsteğe bağlı olarak Android 13 uyumlu GApps paketini flaslayın, ardından **Reboot System** seçin (ilk açılış birkaç dakika sürebilir).

## Durum ve Özellikler

- **Temel Sistem:** Android 13 (`TQ3A.230901.001`) / LineageOS `20-20261222-UNOFFICIAL-p70` (`ro.adb.secure=1`)
- **Çekirdek:** Linux `3.10.108` (`P70_pie_defconfig`)
- **Doğrulanan Bileşenler:**
  - Ekran & HWUI (Mali-T760 GPU, `FB_NO_YWRAP`, passthrough HWC2)
  - Wi-Fi (AIDL `wpa_supplicant`, Linux 3.10 için opsiyonel `IFA_FLAGS` ve eBPF geri dönüş yamaları ile DHCP & tam internet bağlantısı)
  - Bluetooth
  - Ses ve mikrofon
  - Kamera (ön/arka önizleme, fotoğraf çekimi ve MPEG4/AAC video kaydı — `Camera2`, `libshim_sensor`, `libutils::Thread` ve `libcam.utils.sensorlistener.so` Looper düzeltmeleri)
  - Sensörler
  - ADB & MTP USB bağlantısı, pil ve şarj yönetimi

## Depo Yapısı (`lineage-20.0`)

| Yol (`los20/` içinde) | GitHub Deposu | Dal |
|---|---|---|
| `device/lenovo/p70` | [`AliERIS/android_device_lenovo_p70`](https://github.com/AliERIS/android_device_lenovo_p70/tree/lineage-20.0) | `lineage-20.0` |
| `vendor/lenovo/p70` | [`AliERIS/proprietary_vendor_lenovo_p70`](https://github.com/AliERIS/proprietary_vendor_lenovo_p70/tree/lineage-20.0) | `lineage-20.0` |
| `hardware/lenovo/p70` | [`AliERIS/android_hardware_lenovo_p70`](https://github.com/AliERIS/android_hardware_lenovo_p70/tree/lineage-20.0) | `lineage-20.0` |
| `kernel/lenovo/p70` | [`AliERIS/android_kernel_lenovo_pisety`](https://github.com/AliERIS/android_kernel_lenovo_pisety/tree/lineage-20.0) | `lineage-20.0` |

## Kaynaktan Derleme

### 1. Derleme Konteyneri (Opsiyonel)

Modern dağıtımlarda AOSP/LineageOS 20.0 araç zinciri gereksinimleri için [`Containerfile`](Containerfile) ve [`run-in-builder.sh`](run-in-builder.sh) kullanılabilir:

```bash
podman build -t los20-builder -f Containerfile .
```

### 2. LineageOS 20.0 Kaynağını ve P70 Depolarını Eşitleme

```bash
mkdir -p los20 && cd los20
repo init -u https://github.com/LineageOS/android.git -b lineage-20.0 --git-lfs
mkdir -p .repo/local_manifests
cp ../local_manifests/p70.xml .repo/local_manifests/
repo sync -c --no-clone-bundle --no-tags -j$(nproc)
cd ..
```

### 3. Platform Yamalarını Uygulama

[`patches/apply.sh`](patches/apply.sh) betiği [`patches/`](patches/) altındaki 27 LineageOS platform yamasını ve opsiyonel çekirdek yamasını (`kernel.patch`) sırayla uygular:

```bash
./patches/apply.sh los20
```

Yamaları geri almak için:

```bash
./patches/apply.sh los20 --revert
```

### 4. ROM Derleme

Konteyner kabuğunda (`./run-in-builder.sh` içinde) veya doğrudan derleme ortamında:

```bash
cd los20
source build/envsetup.sh
breakfast p70
m bacon
```

Derleme çıktıları `los20/out/target/product/p70/` dizininde (`lineage-20.0-*-UNOFFICIAL-p70.zip` ve `boot.img`) oluşacaktır.

## Öne Çıkan Platform Yamaları

- **Linux 3.10 eBPF & Netlink Uyumluluğu (`frameworks/libs/net`, `packages/modules/Connectivity`, `system/bpf`, `system/netd`):** eBPF desteklemeyen eski çekirdekte `system_server` / `libmeminfo` çökmelerini önler ve `RTM_NEWADDR`/`RTM_DELADDR` mesajlarında eksik `IFA_FLAGS` özniteliğini tolere eder.
- **Eski Kamera & Sensör İkili Uyumluluğu (`system/core`, `frameworks/av`, `vendor/lenovo/p70`, `device/lenovo/p70`):** Android 5 döneminden kalma `SensorManager` ve `Looper` nesne boyutu farklarını `libshim_sensor`, `mHoldSelf.force_set(this)` ve `libcam.utils.sensorlistener.so` yamasıyla çözer; `Camera2` varsayılan kamera olarak paketlenir.
- **Eski Grafik, RIL, BT & ADB Uyumluluğu (`hardware/interfaces`, `frameworks/native`, `packages/modules/Bluetooth`, `packages/modules/adb`, `bionic`, `build/soong`):** Mali-T760 HWComposer 2.1 passthrough geçişi, VNDK/LLNDK sembol uyumluluğu ve Linux 3.10 adbd desteği sağlar.

## Credits

- **LineageOS Project** (Android 13 / `lineage-20.0` platformu)
- **ccsysadmin** (`android_kernel_lenovo_pisety` çekirdek kaynağı)
- MediaTek `MT6752` ve Lenovo P70 / K3-Note (`aio_otfp`) açık kaynak topluluğu katkıcıları
