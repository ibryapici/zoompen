# 🖌️ ZoomPen — macOS Ekran Yakınlaştırma ve Çizim Asistanı

ZoomPen; sunumlar, ekran kayıtları, çevrimiçi eğitimler ve canlı demolar sırasında ekranınızı anlık olarak dondurup yakınlaştırmanızı (Zoom) ve ekranın üzerine serbestçe çizim yapabilmenizi sağlayan, tamamen native **macOS (Sonoma ve üzeri)** işletim sistemleri için geliştirilmiş premium bir araçtır.

Uygulama, menü çubuğunda (MenuBar) sessizce çalışır ve tamamen Swift 6 + AppKit + SwiftUI entegrasyonu ile performans odaklı geliştirilmiştir.

---

## 🎨 Yeni Premium Tasarım ve Görsel Kimlik

Uygulama, macOS estetiğiyle tam uyumlu, şık bir kullanıcı deneyimi sunar:
* **Uygulama Simgesi:** macOS squircle tasarım diline uygun, koyu cam (glassmorphism) arka plan üzerinde parıldayan neon-mavi bir çizim kalemi ve halka detayına (`pencil.and.outline` stilinde) sahiptir.
* **Onboarding & İzin Arayüzü:** Uygulama ilk açıldığında çalışan izin kurulum ekranı, okunabilirliği artıran derin siyah yarı saydam bir arka plan (`Color(red: 0.08, green: 0.08, blue: 0.1)`) ve modern kart tasarımları ile donatılmıştır.

---

## 🚀 Temel Özellikler

- **Menü Bar Uygulaması (Agent App):** Dock üzerinde yer kaplamaz. Sağ üst köşedeki menü bar simgesi üzerinden kontrol edilir.
- **Global Kısayol Tuşları:** Arka planda çalışırken, herhangi bir uygulamada olsanız dahi tek tuş kombinasyonuyla çizim/zoom modunu tetikler.
- **Retina Ekran Desteği ve Freeze Screen:** Ekranı dondururken `ScreenCaptureKit` teknolojisinden yararlanarak ultra yüksek kalitede ekran görüntüsü alır.
- **Çizim Katmanı Araçları:**
  - **Kurşun Kalem (Pen):** Serbest çizimler için.
  - **Fosforlu Kalem (Highlighter):** Metinlerin üzerinden geçmek için yarı saydam sarı çizim.
  - **Ok İşareti (Arrow):** Belirli alanları işaret etmek için vektörel oklar çizer.
  - **Dikdörtgen (Rectangle):** Kutucuk içine alma işlemleri için.
- **Gelişmiş SwiftUI Toolbar:** Çizim yaparken ekranın alt tarafında beliren, modern hover efektlerine sahip şık kontrol paleti.
- **Masaüstüne Kaydetme (Retina Export):** Tek tıkla veya kısayolla tüm çizimlerinizi ve arka planı Masaüstüne PNG dosyası olarak kaydeder, ekran flaşı efekti ve macOS bildirimiyle size bildirir.

---

## 🔍 Zoom & Çizim Modu Etkileşim Detayları

Zoom modu (`Cmd + Option + Z`) aktifleştirildiğinde iki farklı aşamada çalışır:

### 1. Gezinme Modu (Panning Mode - Varsayılan)
* Mod aktifleştiğinde ekran dondurulur ve fare imlecinizin olduğu konum merkez alınarak **2.0x** yakınlaştırma yapılır.
* **Serbest Gezinme:** Fareyi hareket ettirdikçe yakınlaştırılmış ekran merkezi farenizi takip eder (Pan).
* **Ölçekleme (Dynamic Zoom):** Fare tekerleği (Scroll Wheel) veya trackpad kaydırma hareketini yukarı/aşağı yönlü kullanarak yakınlaştırma oranını **1.0x ile 5.0x** arasında dinamik olarak değiştirebilirsiniz.

### 2. Çizim Modu (Drawing Mode)
* Yakınlaştırılmış ekranda herhangi bir yere **Sol Tık (Left Click)** yapıp sürüklediğiniz anda odak kilitlenir ve çizim yapmaya başlarsınız.
* **Tekrar Gezinmeye Dönme:** Çiziminizi yaptıktan sonra ekranın başka bir yerine kaymak isterseniz **Sağ Tık (Right Click)** yapmanız yeterlidir. Çizim modu devre dışı kalacak ve zoom odağı yeniden farenizin hareketini takip etmeye başlayacaktır.
* **Çıkış:** Çizim veya gezinme modunu sonlandırmak için `ESC` tuşuna, menü bar simgesine veya sağ tık ile gezinmedeyken bir kez daha sağ tık yaparak çıkış yapabilirsiniz.

---

## ⌨️ Kontroller ve Kısayol Tuşları

| Eylem | Kısayol Tuşu | Açıklama |
| :--- | :--- | :--- |
| **Sadece Çizim Modu** | `Option + Command + D` | Ekranı dondurmadan, doğrudan geçerli ekranda çizim yapmayı başlatır. |
| **Zoom + Çizim Modu** | `Option + Command + Z` | Ekranı dondurur, imleç konumuna yakınlaşır ve çizim/gezinme modunu açar. |
| **Moddan Çıkış** | `ESC` ya da farenin `Sağ Tık`ı | Çizim/Zoom modunu kapatır ve normal sistem kullanımına döner. |
| **Geri Al (Undo)** | `Command + Z` | Son çizilen çizgiyi veya şekli geri alır. |
| **Tümünü Temizle** | `C` | Ekrandaki tüm çizimleri anında temizler. |
| **Masaüstüne Kaydet** | `Command + S` | Çizimlerinizle birlikte ekran görüntüsünü `Masaüstü/ZoomPen-Tarih.png` olarak kaydeder. |
| **Renk Değiştirme** | `1`, `2`, `3`, `4`, `5` | Sırasıyla Kırmızı, Mavi, Yeşil, Sarı, Beyaz renklere hızlı geçiş sağlar. |
| **Kalınlık Değiştirme** | `[` ve `]` | Çizim kaleminin kalınlığını artırır veya azaltır. |

---

## 📁 Proje Dosya Yapısı

* **`project.yml`**: Projenin `XcodeGen` şablon yapılandırma dosyası.
* **`ZoomPen/Info.plist`**: Uygulama izin açıklamaları ve menü bar arkası çalışma (agent) ayarları.
* **`ZoomPen/main.swift`**: macOS uygulamasının giriş noktası.
* **`ZoomPen/AppDelegate.swift`**: Menü bar simgesini oluşturan, kısayolları dinleyen ana uygulama yaşam döngüsü yöneticisi.
* **`ZoomPen/PermissionsManager.swift`**: macOS güvenlik izinlerini sorgulayan ve doğrulayan yardımcı sınıf.
* **`ZoomPen/OnboardingView.swift`**: Kullanıcıyı yönlendiren, izinlerin aktiflik durumunu dinamik olarak denetleyen arayüz.
* **`ZoomPen/AppModeManager.swift`**: `.idle`, `.drawing` ve `.zoomed` modları arasındaki geçişleri yöneten ana makine.
* **`ZoomPen/Zoom/ScreenshotHelper.swift`**: Ekran görüntüsü alan `ScreenCaptureKit` implementasyonu.
* **`ZoomPen/Drawing/`**
  * `Stroke.swift`: Çizgilerin rengini, koordinatlarını ve kalınlığını saklayan veri modeli.
  * `DrawingView.swift`: Fare hareketlerini işleyen, zoom transformasyonunu yapan ve çizimleri çizen ana AppKit Canvas bileşeni.
  * `OverlayWindow.swift`: Ekranın en üstünde açılan tam ekran şeffaf çizim penceresi.
* **`ZoomPen/UI/DrawingOverlayView.swift`**: Ekranın altındaki SwiftUI çizim kontrol araç çubuğu (Toolbar).
* **`ZoomPen/Export/Exporter.swift`**: Yapılan çizimleri ekran görüntüsüyle birleştirerek Masaüstüne kaydeden dışa aktarıcı.
* **`ZoomPen/Assets.xcassets/`**: Yeni premium uygulama ikonlarını (`AppIcon`) barındıran Asset kataloğu.

---

## 🛠️ Kurulum ve Derleme Kılavuzu

Proje, **XcodeGen** kullanılarak yönetilmektedir. Xcode projesini üretmek ve derlemek için:

```bash
# 1. XcodeGen ile .xcodeproj dosyasını oluşturun (Yoksa: brew install xcodegen)
xcodegen

# 2. Projeyi derleyin (Derleme çıktıları 'build' klasörüne yazılır)
xcodebuild -project ZoomPen.xcodeproj -scheme ZoomPen -configuration Debug -derivedDataPath build build

# 3. Uygulamayı Uygulamalar klasörüne kopyalayın
cp -R build/Build/Products/Debug/ZoomPen.app /Applications/

# 4. Uygulamayı çalıştırın
open /Applications/ZoomPen.app
```

---

## ⚠️ İzinler ve Güvenlik Ayarları (Sorun Giderme)

ZoomPen, global kısayolları algılamak ve ekranı yakınlaştırmak için macOS güvenlik katmanında **üç kritik izne** ihtiyaç duyar:

1. **Ekran Kaydı (Screen Recording):** `ScreenCaptureKit` ile ekranı dondurup yakınlaştırmak için zorunludur.
2. **Erişilebilirlik (Accessibility):** Kısayol tuşlarını her ekranda yakalamak ve çizim modunu tetiklemek için gereklidir.
3. **Giriş İzleme (Input Monitoring):** Klavyeden basılan global kısayol tuşlarının (Cmd+Opt+Z/D) her uygulamada arka planda güvenle yakalanabilmesini sağlar.

### Sistem Ayarlarında İkonun Boş Görünmesi (macOS Cache Sorunu)
Eğer macOS Sistem Ayarları -> Gizlilik ve Güvenlik altındaki izin listelerinde ZoomPen simgesi varsayılan boş ızgara olarak görünüyorsa, macOS ikon önbelleğini temizlemek için terminalde şu komutu çalıştırabilirsiniz:
```bash
sudo find /private/var/folders/ -name com.apple.dock.iconcache -exec rm {} \; 2>/dev/null; sudo find /private/var/folders/ -name com.apple.iconservices -exec rm -rf {} \; 2>/dev/null; killall Dock Finder
```
Alternatif olarak, ilgili izin listesinden uygulamayı eksi (`-`) butonuyla silip uygulamayı yeniden başlatarak tekrar eklenmesini sağlamak önbelleği anında temizleyecektir.
