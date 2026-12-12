# Taşınabilir Claude Code (Windows)

Claude Code'u bir USB belleğe veya harici diske kuran **tek dosyalık** kurulum.
Sürücüyü taktığın her Windows bilgisayarda Claude Code **kendi hesabınla** açılır.
Program, ayarlar ve giriş bilgisi sürücüde durur; bilgisayara kurulum yapılmaz.
Sürücüyü çıkarınca o bilgisayarda hesabın ve ayarların kalmaz.

> **Resmi bir Anthropic ürünü değildir.** Bu repo Claude Code programını içermez;
> kurulum onu Anthropic'in resmi sunucusundan indirir.

## Kurulum

1. `Claude-Tasinabilir-Kurulum.bat` dosyasını indir
   (dosyayı açıp sağ üstteki **Download raw file** düğmesine bas ya da **Releases** bölümünden al).
2. USB belleği / harici diski tak.
3. Dosyaya çift tıkla. Windows uyarı verirse **Daha fazla bilgi → Yine de çalıştır**.
4. Listeden sürücünün harfini yaz. Kurulum `<sürücü>:\ClaudeTasinabilir` klasörüne yapılır.
   Disk biçimlendirilmez, sürücüdeki diğer dosyalara dokunulmaz.
5. **(Önerilir) Giriş yapmadan önce** sürücüyü BitLocker ile şifrele:
   Dosya Gezgini → sürücüye sağ tık → **BitLocker'ı aç** → **Parola kullan**.
   Kurtarma anahtarını aynı sürücüye değil, başka bir yere kaydet.
6. `ClaudeTasinabilir\Baslat.bat` dosyasına çift tıkla, `/login` yaz ve
   **Claude account with subscription** seçeneğini seç.

## Gereksinimler

- 64-bit Windows 10 / 11 ve internet bağlantısı
- Sürücüde yaklaşık 1,5 GB boş yer
- Claude Code kullanabilen bir Claude hesabı (ör. Pro veya Max)
- BitLocker'ı **açmak** için Windows Pro (şifreli sürücü Home sürümlerde de açılır)

## Kurulum ne yapar?

- Claude Code'u `downloads.claude.ai` adresinden indirir; **SHA256** sağlama toplamını
  ve **Anthropic dijital imzasını** doğrular.
- PortableGit'i `github.com/git-for-windows` sayfasından indirir; SHA256 ve imzayı doğrular.
- `Baslat.bat`, `Guncelle.bat`, `BENIOKU.txt` ve yardımcı dosyaları yazar.
- Tekrar çalıştırılırsa programı ve başlatıcıları yeniler; **giriş bilgine ve ayarlarına dokunmaz**.

`Baslat.bat` her açılışta:

- Claude'un ev klasörünü, ayarlarını ve geçici dosyalarını sürücüye yönlendirir,
- bilgisayarda tanımlı API anahtarlarını / başka sağlayıcı ayarlarını yok sayar
  (Claude her zaman senin hesabınla çalışır),
- otomatik güncellemeyi kapatır (güncellemek için `Guncelle.bat`),
- Claude'un hangi klasörde çalışacağını sorar (bir klasörü `Baslat.bat`'ın üstüne sürükleyip bırakmak da olur).

## Klasör yapısı

| Klasör / dosya | İçerik |
|---|---|
| `Baslat.bat` | Claude Code'u açar |
| `Guncelle.bat` | Claude Code'u resmi kaynaktan günceller |
| `bin\` | Claude Code programı |
| `git\` | Taşınabilir Git (Claude'un komut çalıştırabilmesi için) |
| `home\` | Ayarlar ve **giriş bilgisi** |
| `calisma\` | Varsayılan çalışma klasörü |
| `temp\` | Geçici dosyalar (Claude kapanınca silinir) |
| `araclar\` | Başlatıcının yardımcı dosyaları |

## Güvenlik ve gizlilik

- Giriş bilgin sürücüde durur. Sürücüyü kaybedersen ya da başkasına verirsen hesabın
  kullanılabilir; bu yüzden **BitLocker ile şifrele** ve girişli sürücünü kimseye verme.
- Başkasının bilgisayarında giriş yaparken giriş bağlantısını tarayıcının **gizli penceresinde** aç.
- Claude, seçtiğin klasördeki dosyaları okuyabilir ve senin onayınla değiştirebilir.
  Bu değişiklikler o bilgisayarda kalır.
- Windows, takılan USB'ler ve çalışan programlar hakkında kendi küçük sistem kayıtlarını tutar.
- Kurulum internetten program indirip çalıştırdığı için bazı antivirüsler onu yanlışlıkla
  işaretleyebilir. Kodun tamamı açık: dosyayı Not Defteri ile açıp okuyabilirsin.

## Sorun giderme

- **Kurulum uzun sürüyor:** Git adımı binlerce küçük dosya yazar; yavaş USB belleklerde
  10–30 dakika sürebilir. Kurulum penceresindeki ilerleme çubuğu yüzdeyi, hızı ve kalan
  tahmini süreyi gösterir. USB 3 bellek ya da harici SSD çok daha hızlıdır. Dosyalar hız için
  önce bilgisayarın geçici klasörüne indirilip açılır, sonra sürücüye kopyalanır; geçici
  dosyalar kurulum sonunda silinir.
- **Kurulum yarıda kesildi:** Dosyayı tekrar çalıştır. Biten kısımlar atlanır, yarım kalan Git
  otomatik olarak silinip yeniden kurulur; giriş bilgin ve ayarların korunur.

## Gelişmiş

Belirli bir klasöre kurmak için:

```
Claude-Tasinabilir-Kurulum.bat "E:\BaskaKlasor"
```

## Lisans

[MIT](LICENSE). Claude Code'un kullanım koşulları Anthropic'e, Git for Windows'un lisansı
kendi projesine aittir; bu repo ikisini de içermez, yalnızca resmi kaynaklardan indirir.
