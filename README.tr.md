# Enyxma Hyprland

> **Dil:** [English](./README.md) | **Türkçe**

Hyprland 0.56+ için yerleşik `hl.dsp.*` API'si üzerine kurulu saf Lua pencere yöneticisi yapılandırması.

## Kurulum

### NixOS Flake

`flake.nix` girdisi:

```nix
inputs.enyxma-hyprland.url = "git+https://codeberg.org/enyxma/hyprland";
```

NixOS modülü:

```nix
imports = [ inputs.enyxma-hyprland.nixosModules.default ];
enyxma.desktop.hyprland.enable = true;
```

Home Manager modülü:

```nix
imports = [ inputs.enyxma-hyprland.homeManagerModules.default ];
enyxma.desktop.hyprland = {
  enable = true;
  # İsteğe bağlı: uçbirim/kabuk ayarlarını başka yerde yönetiyorsanız kapatın (ör. enyxma.terminal)
  # terminal.enable = false;
  # Canlı geliştirme için yerel dizin:
  # sourcePath = "/yol/enyxma/hyprland";
};
```

### Diğer Linux Dağıtımları

Doğrudan klonlandığında Enyxma Hyprland yalnızca `~/.config/hypr/` dizinini yönetir ve varsa `~/.config/enyxma/settings.json` dosyasını okur. Nix Home Manager modülü ise isteğe bağlı kabuk ve uçbirim varsayılanları da kurar (`terminal.enable = false` ile kapatılabilir).

```bash
git clone https://codeberg.org/enyxma/hyprland ~/.config/hypr && \
  cd ~/.config/hypr && \
  ./scripts/doctor.sh
```

`scripts/doctor.sh` salt-okunur çalışır; eksik araçları ve neyin çalışmayacağını listeler.

## Mimari

- **Saf Lua:** Eski `.conf` köprüsü olmadan doğrudan Hyprland Lua API'si üzerinde çalışır.
- **Canlı Ayar Senkronu:** Varsayılan uçbirim, dosya yöneticisi, `kbLayout` ve tam ekran Otomatik HDR ayarlarını `~/.config/enyxma/settings.json` dosyasından okur.
- **Donanım Bağımsız:** Sabit ekran kartı veya monitör adı içermez; sanal makine ve yüksek yenileme hızlı ekranlara otomatik uyar.
- **Çakışma Denetimi:** `scripts/check-binds.py` çift tanımlı kısayolları commit öncesi yakalar.

## Bağımlılıklar

| Araç | Düzey | Eksikse ne olur |
| :--- | :--- | :--- |
| `Hyprland` 0.56+ | Zorunlu | Oturum `hyprland.lua` dosyasını yükleyemez |
| `hyprctl` | Zorunlu | Yeniden yükleme ve canlı ayarlar çalışmaz |
| `lua` | İsteğe bağlı | Yalnızca `just check` sözdizimi testi için gerekir |
| `kitty` veya `foot` | İsteğe bağlı | `SUPER + Return` tepki vermez |
| `hyprlock`, `hypridle` | İsteğe bağlı | Ekran kilidi ve boşta kalma zamanlayıcısı işlemez |
| `wpctl`, `brightnessctl`, `playerctl` | İsteğe bağlı | Ses, parlaklık ve medya tuşları işlemez |
| `wl-copy`, `cliphist`, `notify-send` | İsteğe bağlı | Pano geçmişi ve masaüstü bildirimleri devre dışı kalır |
| `enyxma-shell-ipc`, `enyxma-record` | İsteğe bağlı | Kabuk panelleri ve kayıt kısayolları tepki vermez |

## Kısayollar

### Uygulamalar ve Kabuk

| Tuş | İşlev |
| :--- | :--- |
| `SUPER + Return` | Varsayılan uçbirim |
| `SUPER + Q` / `SUPER + SHIFT + Q` | Pencereyi kapat / zorla sonlandır |
| `SUPER + E` / `SUPER + Y` | Dosya yöneticisi / Yazi |
| `SUPER + Boşluk` | Enyxma Omni Launcher |
| `SUPER + Tab` | Çalışma alanı ve pencere kuşbakışı |
| `SUPER + I` | Enyxma Ayarlar |
| `SUPER + K` | Enyxma Kit |
| `SUPER + T` / `SUPER + SHIFT + T` | Tema değiştir / duvar kağıdı galerisi |
| `SUPER + N` / `SUPER + D` / `SUPER + B` | Bildirimler / Kontrol Merkezi / Üst Çubuk |
| `SUPER + L` / `SUPER + SHIFT + E` | Ekranı kilitle / oturum menüsü |
| `SUPER + SHIFT + V` | Pano geçmişi |
| `SUPER + SHIFT + R` | Hyprland yapılandırmasını yenile |

### Pencere, Ekran ve Kayıt

| Tuş | İşlev |
| :--- | :--- |
| `SUPER + F` / `SUPER + SHIFT + F` | Tam ekran / en büyük boyut |
| `SUPER + V` / `SUPER + P` / `SUPER + SHIFT + P` | Yüzen pencere / sahte döşeme / sabitle |
| `SUPER + G` / `SUPER + ALT + G` | Oyun Modu sahnesi / Sahne Modu değiştir (Çalışma · Oyun · Odak · Sinema) |
| `SUPER + SHIFT + G` | Sekme grubu |
| `SUPER + 1..9, 0` / `SUPER + SHIFT + 1..9, 0` | Çalışma alanına geç / pencere taşı |
| `SUPER + M` / `SUPER + SHIFT + M` | `magic` çalışma alanını aç / pencere gönder |
| `SUPER + Yön` / `SHIFT` / `CTRL` | Odakla / taşı / yer değiştir |
| `SUPER + Virgül` / `Nokta` | Önceki / sonraki monitör |
| `Print` / `SUPER + SHIFT + S` | Ekran görüntüsü / Enyxma Shot stüdyosu |
| `SUPER + SHIFT + O` | Enyxma Lens — OCR, çeviri, QR ve renk yakalayıcı |
| `SUPER + ALT + T` | Anlık Ekran Çevirisi — Enyxma Lens |
| `SUPER + ALT + R` / `SUPER + CTRL + R` | Kayıt paneli / kaydı başlat-durdur |
| `SUPER + CTRL + P` / `SUPER + ALT + BackSpace` | Kaydı duraklat / anlık tekrarı kaydet |

## Geliştirme

```bash
just doctor    # Salt-okunur bağımlılık denetimi
just check     # Lua, Nix ve kısayol çakışma doğrulaması
just reload    # Aktif Hyprland oturumunu yenile
```

## Lisans

GPL-3.0-or-later — [LICENSE](./LICENSE)
