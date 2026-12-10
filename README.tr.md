# Enyxma Hyprland (`v0.2.1`)

> **Dil / Language:** [English](./README.md) | **Türkçe**

Hyprland 0.56 ve üzeri sürümler için `hl.dsp.*` dağıtıcı API'sini kullanan, saf Lua ile yazılmış bağımsız, modüler ve NixOS Flake uyumlu pencere yöneticisi ekosistemi.

---

## Mimari Özellikler

- **Saf Lua Standardı:** Tüm yapılandırma Hyprland C++ Lua bağlayıcıları üzerinde çalışır. Harici eski yapılandırma dosyasına ihtiyaç duymaz.
- **Enyxma Shell Canlı Entegrasyonu:**
  - `~/.config/enyxma/settings.json` üzerinden varsayılan uçbirimi, dosya yöneticisini, `kbLayout` değerini ve tam ekran Otomatik HDR (`render.cm_auto_hdr`) ayarını anlık okur — `ENYXMA_KB_LAYOUT` ve `"us"` geri dönüşleriyle birlikte.
  - Oturum açılışında `~/.config/enyxma/hypridle.conf` dosyasını otomatik algılayarak Enyxma Ayarlar ile senkronize ekran kilidi ve DPMS yönetimi sağlar.
  - `hyprctl eval` ve `Utils.qs_ipc` üzerinden Enyxma Ayarlar 2.0 ve Enyxma Kit (`SUPER + K`) değişikliklerini yeniden başlatma olmadan uygular.
- **Nix Flake ve Modül Desteği:** Hem NixOS sistem modülü hem de Home Manager kullanıcı modülü sunar. Deklaratif kurulumu ve canlı geliştirme modunu destekler.
- **İzole İsim Alanı:** `enyxma.desktop.hyprland` isim alanı kullanılarak diğer harici Flake modülleriyle olası çakışmalar kökten engellenmiştir.
- **Otomatik Çakışma Denetimi:** Özel tarayıcı script ile kısayol tuş çakışmaları daha commit atılmadan yerel denetimle yakalanır.
- **Donanım Bağımsız:** Sabit ekran kartı yolu veya sabit çıkış adı içermez. Sanal makinede yazılım imlecine, fiziksel donanımda ise yüksek yenileme hızına otomatik uyum sağlar.
- **Akıllı Döşeme:** Dwindle split değeri ile pencerelerin üst üste binmesini önler, her yeni pencereyi sağa veya alta doğru akıllı spiral düzeninde açar.
- **Evrensel Uygulama Zinciri:** Sistemde kurulu uçbirim, dosya yöneticisi ve menüyü otomatik tespit eder. Eksik uygulama durumunda oturum çökmez.

---

## Dizin Yapısı

```text
.
├── configs/               # Statik yapılandırmalar (fastfetch, foot, hypridle, hyprlock, kitty, starship)
├── default.nix            # Bağımsız Nix paket tanımı
├── flake.nix              # Nix Flake giriş noktası ve modül çıktıları
├── home-module.nix        # Home Manager kullanıcı seviyesi modülü
├── Justfile               # Yönetim ve doğrulama komutları
├── LICENSE                # GPL-3.0-or-later lisans metni
├── nixos-module.nix       # NixOS sistem seviyesi masaüstü modülü
├── README.md              # Belgelendirme (İngilizce)
├── README.tr.md           # Belgelendirme (Türkçe)
├── hyprland.lua           # Ana giriş noktası ve güvenli modül yükleyici
├── lua
│   ├── core
│   │   ├── autostart.lua  # Arka plan servisleri, hypridle ve ortam değişkenleri
│   │   └── hardware.lua   # Donanım, ekran, dinamik klavye düzeni ve imleç
│   ├── lib
│   │   └── utils.lua      # Asenkron yardımcılar, settings.json okuyucu ve Utils.qs_ipc
│   ├── ui
│   │   └── theme.lua      # Renkler, yay eğrileri, animasyonlar ve dwindle
│   └── wm
│       ├── apps/          # Uygulama bazlı kurallar (tarayıcılar, geliştirici, oyun, medya, sistem)
│       ├── binds.lua      # Kısayollar, dinamik settings.json okuyucu ve pano
│       ├── events.lua     # GamingMode, Zen modu ve akıllı pencere olayları
│       └── rules.lua      # Pencere kuralları ve katman ayarları
└── scripts
    ├── brightness.sh      # Parlaklık yardımcısı
    ├── check-binds.py     # Otomatik kısayol çakışma denetleyicisi
    ├── codium-safe.sh     # Güvenli Codium sarmalayıcısı
    └── doctor.sh          # Salt-okunur bağımlılık ve oturum teşhis betiği
```

---

## Kısayol Referansı

### Uygulamalar ve Sistem

| Tuş | İşlev |
| :--- | :--- |
| SUPER + Return | Varsayılan uçbirimi çalıştır |
| SUPER + Q | Aktif pencereyi kapat |
| SUPER + SHIFT + Q | Pencereyi zorla sonlandır |
| SUPER + E | Varsayılan dosya yöneticisini aç |
| SUPER + Y | Yazi dosya yöneticisini uçbirimde aç |
| SUPER + R | Uygulama başlatıcısını aç |
| SUPER + W | Web tarayıcısını aç |
| SUPER + L | Ekranı kilitle |
| SUPER + I | Enyxma Ayarlar 2.0 penceresini aç veya kapat |
| SUPER + K | Enyxma Kit — kısayollar, komutlar ve geliştirici araçlarını aç veya kapat |
| SUPER + T | Gotham ve Dinamik tema arasında geçiş yap |
| SUPER + SHIFT + T | Duvar kağıdı galerisini aç |
| SUPER + S | Yerel AI yan panelini aç veya kapat |
| SUPER + SHIFT + V | Pano geçmişi menüsünü aç |
| SUPER + SHIFT + R | Hyprland yapılandırmasını yeniden yükle |
| SUPER + SHIFT + E | Oturumdan çıkış yap |
| SUPER + N | Enyxma Bildirim Merkezini aç veya kapat |
| SUPER + D | Enyxma Kontrol Merkezini aç veya kapat |
| SUPER + B | Enyxma Üst Durum Çubuğunu aç veya kapat |
| SUPER + Boşluk | Enyxma Omni Launcher arama menüsünü aç |
| SUPER + ALT + Boşluk | Başlatıcı menüsünü aç |

### Ekran Görüntüsü

| Tuş | İşlev |
| :--- | :--- |
| Print | Tam ekran görüntüsü al ve panoya kopyala |
| SHIFT + Print | Seçilen alan görüntüsü ve düzenleme moduna gir |
| SUPER + SHIFT + S | Enyxma Shot ekran alma ve Mockup stüdyosuna gir |
| SUPER + ALT + S | Tam ekran görüntüsünü doğrudan dosyaya kaydet |
| SUPER + Print | Enyxma Shot ekran alma stüdyosunu aç |

### Pencere Yönetimi

| Tuş | İşlev |
| :--- | :--- |
| SUPER + F | Tam ekran durumunu değiştir |
| SUPER + SHIFT + F | En büyük boyuta getir |
| SUPER + V | Yüzen pencere durumunu değiştir |
| SUPER + P | Sahte döşeme durumuna geç |
| SUPER + SHIFT + P | Aktif pencereyi sabitle |
| SUPER + J | Bölünme yönünü değiştir |
| SUPER + G | Gaming Modu — Blur ve Animasyonları Anında Kapat |
| SUPER + SHIFT + G | Sekme grubunu aç veya kapat |
| ALT + Tab | Önceki çalışma alanına odaklan |
| ALT + SHIFT + Tab | Önceki dolu çalışma alanına odaklan (`e-1`) |
| SUPER + C | Pencereyi ekranda ortala |

### Yön Tuşları ile Odak ve Boyut

| Tuş | İşlev |
| :--- | :--- |
| SUPER + Yön Tuşları | Pencere odağını değiştir |
| SUPER + SHIFT + Yön Tuşları | Pencereyi o yöne taşı |
| SUPER + CTRL + Yön Tuşları | Pencerelerin yerini değiştir |
| SUPER + SHIFT + CTRL + Yön Tuşları | Pencereyi o yönde boyutlandır |

### Çoklu Ekran

| Tuş | İşlev |
| :--- | :--- |
| SUPER + virgül | Önceki monitöre odaklan |
| SUPER + nokta | Sonraki monitöre odaklan |
| SUPER + SHIFT + virgül | Pencereyi önceki monitöre taşı |
| SUPER + SHIFT + nokta | Pencereyi sonraki monitöre taşı |

### Çalışma Alanları

| Tuş | İşlev |
| :--- | :--- |
| SUPER + 1..9, 0 | Belirtilen çalışma alanına geç |
| SUPER + SHIFT + 1..9, 0 | Pencereyi çalışma alanına taşı |
| SUPER + M | Özel çalışma alanını (`magic`) aç veya kapat |
| SUPER + SHIFT + M | Pencereyi özel çalışma alanına (`magic`) gönder |
| SUPER + ALT + R | Enyxma Record panelini aç veya kapat |
| SUPER + CTRL + R | Ekran kaydını başlat veya durdur |
| SUPER + CTRL + P | Ekran kaydını duraklat veya sürdür |
| SUPER + ALT + BackSpace | Replay tamponunu kaydet |
| SUPER + Fare Tekerleği | Çalışma alanları arasında sırayla gez |

### Fare İşlemleri

| Tuş | İşlev |
| :--- | :--- |
| SUPER + Fare Sol | Pencereyi sürükle |
| SUPER + Fare Sağ | Pencereyi boyutlandır |

---

## Kurulum ve Entegrasyon

Enyxma Hyprland bağımsız bir **Lego parçasıdır**: yalnızca `~/.config/hypr/` dizinini yönetir ve mevcutsa `~/.config/enyxma/settings.json` dosyasını okur; böylece hem tek başına hem de Enyxma Shell / Record ile çakışmadan çalışır.

### 1. Bağımsız Kurulum / Herhangi bir Linux Dağıtımı

Herhangi bir Linux dağıtımında doğrudan `~/.config/hypr` dizinine klonlayıp salt-okunur bağımlılık kontrolünü çalıştırın:

```bash
# 1. Depoyu klonlayın
git clone https://codeberg.org/enyxma/hyprland ~/.config/hypr
cd ~/.config/hypr

# 2. Zorunlu ve isteğe bağlı bağımlılıkları denetleyin (salt-okunur)
./scripts/doctor.sh
```

> **Not:** `scripts/doctor.sh` sisteminizde hiçbir değişiklik yapmaz. `[FAIL]` olarak görünen araçları kendi dağıtımınızın paket yöneticisiyle (`pacman`, `dnf`, `apt`, `nix`) kurun. İsteğe bağlı araçlar (`[WARN]`) eksik olsa bile oturum çökmeden çalışır.

### 2. Bağımlılıklar

| Araç | Düzey | Görev ve Eksiklik Durumu |
| :--- | :--- | :--- |
| `Hyprland` (0.56+) | **Zorunlu** | Yerleşik Lua API (`hl.dsp.*`) destekli pencere yöneticisi |
| `hyprctl` | **Zorunlu** | IPC kontrolü ve canlı yapılandırma yenileme |
| `lua` | **Zorunlu** | Lua sözdizimi doğrulaması (`just check`) |
| `kitty` veya `foot` | İsteğe Bağlı | Varsayılan uçbirim (`SUPER + Return`) |
| `hyprlock`, `hypridle` | İsteğe Bağlı | Ekran kilidi (`SUPER + L`) ve boşta kalma otomasyonu |
| `wpctl`, `brightnessctl`, `playerctl` | İsteğe Bağlı | Ses, parlaklık ve medya tuşları |
| `wl-copy`, `cliphist`, `notify-send` | İsteğe Bağlı | Pano geçmişi ve masaüstü bildirimleri |
| `enyxma-shell-ipc`, `enyxma-record` | İsteğe Bağlı | Enyxma Shell (`SUPER + I` / `SUPER + K`) ve ekran kaydedici kısayolları |

---

### 3. NixOS ve Flake Entegrasyonu

Ana sisteminizin `flake.nix` dosyasına girdi olarak ekleyin:

```nix
inputs = {
  enyxma-hyprland.url = "git+https://codeberg.org/enyxma/hyprland";
};
```

#### NixOS Sistem Modülü Olarak Kullanım

Sistem seviyesinde Hyprland, UWSM ve temel masaüstü araçlarını etkinleştirmek için:

```nix
imports = [
  inputs.enyxma-hyprland.nixosModules.default
];

enyxma.desktop.hyprland.enable = true;
```

#### Home Manager Kullanıcı Modülü Olarak Kullanım

Lua dosyalarını kullanıcı ev dizinine deklaratif olarak bağlamak için:

```nix
imports = [
  inputs.enyxma-hyprland.homeManagerModules.default
];

enyxma.desktop.hyprland = {
  enable = true;
  # Canlı geliştirme modu için yerel kaynak dizini:
  # sourcePath = "/home/kullanici/Projects/enyxma/hyprland";
};
```

---

## Yönetim Komutları

Depo içinde `just` aracıyla şu görevler çalıştırılabilir:

```bash
just doctor    # Salt-okunur bağımlılık ve oturum teşhisini çalıştırır
just check     # Lua, Nix ve kısayol çakışmalarını test eder
just reload    # Yerel Hyprland oturumunu tazeler
just sync      # Testleri çalıştırır ve depoya gönderir
```

---

## Lisans

GPL-3.0-or-later — Ayrıntılar için [LICENSE](./LICENSE) dosyasına bakın. Telif Hakkı © 2026 Enyxma OS Contributors.
