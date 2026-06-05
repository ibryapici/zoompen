# BRIEF.md — ZoomPen (macOS Ekran Zoom + Çizim Uygulaması)

> Presentify / ZoomIt tarzı, sunum ve ekran kaydı sırasında ekranı büyütüp üzerine
> serbest elle çizim yapabilen, çizimi resim olarak kaydedebilen native macOS uygulaması.

---

## 1. Ürün Özeti

**Ne yapar:**
- Global hotkey ile her an aktif olur (hangi uygulama önde olursa olsun)
- Tüm ekranı kaplayan şeffaf bir katman açar
- Sanal kalemle ekran üzerine serbest çizim yaptırır (renk/kalınlık seçimli)
- Ekranı dondurup büyütür (zoom) — ZoomIt mantığı
- "Kaydet" ile mevcut ekran + çizimleri PNG olarak diske yazar
- ESC / hotkey ile katmanı kapatır, çizimleri temizler

**Kim kullanır:** Sunum yapanlar, eğitmenler, ekran kaydı çekenler.

**Platform:** macOS 14+ (Sonoma ve üzeri). macOS 26 (Tahoe) uyumluluğu test edilmeli.

---

## 2. Teknoloji Yığını (Kesin)

| Katman          | Seçim                                   | Neden                                              |
|-----------------|------------------------------------------|----------------------------------------------------|
| Dil             | Swift 6                                  | Native, tek mantıklı seçim                         |
| UI çekirdek     | AppKit (`NSWindow`, `NSView`)            | Düşük seviye pencere kontrolü SwiftUI'de yok       |
| UI yardımcı     | SwiftUI (settings / toolbar)             | Ayar paneli gibi basit UI'lar için                 |
| Ekran yakalama  | ScreenCaptureKit (`SCScreenshotManager`) | `CGWindowListCreateImage` deprecated               |
| Olay yakalama   | `CGEventTap`                             | Global hotkey + mouse                              |
| Dağıtım         | Xcode app target (.app), notarized       | Doğrudan dağıtım / Mac App Store değil             |

**Electron / web KESİNLİKLE kullanılmaz** — şeffaf overlay, sistem geneli olay
yakalama ve gerçek zamanlı zoom düşük seviye API gerektirir.

---

## 3. Mimari — 3 Bileşen

### A) OverlayWindow (çizim katmanı)
```
NSWindow:
  styleMask    = .borderless
  backgroundColor = .clear
  isOpaque     = false
  hasShadow    = false
  level        = .statusBar üstü / CGWindowLevelForKey(.maximumWindow)
  collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
```
- Çizim modunda → mouse olaylarını yakalar
- Pasif modda → `ignoresMouseEvents = true` (altındaki uygulamaya click geçer)
- Çizimler `[Stroke]` modelinde tutulur; her stroke = `NSBezierPath` + renk + kalınlık
- `draw(_:)` içinde tüm stroke'lar render edilir

⚠️ **macOS 26.3 RC uyarısı:** `.borderless` + transparan pencerelerde click-through
davranışı değişti. Hedef sürümde mutlaka test et.

### B) ZoomController (ekran büyütme)
- Yaklaşım: **dondur-ve-büyüt** (canlı stream DEĞİL — daha basit, ZoomIt mantığı)
- Hotkey → `SCScreenshotManager` ile anlık ekran görüntüsü (`CGImage`) al
- Görüntüyü overlay'e tam ekran çiz, cursor merkezli ölçekle (scale + translate)
- Scroll wheel / +- ile zoom seviyesi, mouse ile pan
- Zoom aktifken çizim bu dondurulmuş görüntü üzerine yapılır

### C) Exporter (resim kaydetme)
- Render edilmiş overlay view → `NSBitmapImageRep`
- Veya: zoom `CGImage` + annotation katmanı compose → `NSImage`
- PNG (varsayılan) / JPEG olarak `~/Desktop` veya kullanıcı seçili klasöre yaz
- Dosya adı: `ZoomPen-YYYY-MM-DD-HHmmss.png`

---

## 4. Sistem İzinleri (Onboarding'de iste)

| İzin             | Neden                                  | Ayar konumu                                    |
|------------------|----------------------------------------|------------------------------------------------|
| Screen Recording | Ekran görüntüsü / zoom için            | Privacy & Security > Screen Recording          |
| Accessibility    | Global hotkey + mouse (`CGEventTap`)   | Privacy & Security > Accessibility             |

- İlk açılışta izin durumunu kontrol et, eksikse açıklamalı yönlendirme göster
- `CGEventTap`: sadece dinleme yeterliyse `kCGEventTapOptionListenOnly` kullan
  (default mod, accessibility runtime'da kapatılırsa sistem girişini bloke edebilir)

---

## 5. Geliştirme Yol Haritası (Faz Sırası)

> Her faz bağımsız test edilebilir. Sıra önemli — çekirdek en zor kısım.

- **Faz 0 — İskelet:** Xcode app target, menubar (`NSStatusItem`) icon, izin kontrolü
- **Faz 1 — Overlay + Çizim:** Şeffaf tam-ekran pencere + freehand çizim (ÇEKİRDEK)
- **Faz 2 — Hotkey + Mod:** `CGEventTap` global hotkey, çizim modu aç/kapa, click-through geçişi
- **Faz 3 — Zoom:** `SCScreenshotManager` ile dondur-ve-büyüt, pan/zoom kontrolleri
- **Faz 4 — Export:** PNG kaydetme, dosya adı + konum
- **Faz 5 — Cila:** Renk/kalınlık paleti, ok/dikdörtgen şekilleri, ayarlar paneli, undo

---

## 6. Veri Modelleri (Çekirdek)

```swift
struct Stroke {
    var points: [CGPoint]      // ham noktalar (smoothing opsiyonel)
    var color: NSColor
    var width: CGFloat
    var tool: Tool             // .pen, .arrow, .rect, .highlighter
}

enum AppMode { case idle, drawing, zoomed }

struct ZoomState {
    var scale: CGFloat         // 1.0 = normal
    var center: CGPoint        // ekran koordinatı
    var frozenImage: CGImage?  // dondurulmuş ekran
}
```

---

## 7. Bilinen Tuzaklar / Karar Notları

- **Koordinat sistemi:** AppKit bottom-left origin; ScreenCaptureKit top-left origin
  → dönüşüm gerekir. (macshot CLAUDE.md bu çevrimi iyi belgeliyor.)
- **Çoklu monitör:** Her ekran için ayrı overlay penceresi veya birleşik frame kararı
- **Retina/scale:** Export'ta `backingScaleFactor` hesaba katılmalı, yoksa bulanık çıkar
- **Performans:** Canlı zoom yerine dondur-ve-büyüt → CPU/GPU yükü minimal

---

## 8. Referans Açık Kaynak Projeler

- **macshot** — github.com/sw33tLie/macshot
  Overlay/editor koordinat sistemi, ScreenCaptureKit entegrasyonu, çizim mimarisi belgeli
- **Capso** — awesomemacapp.com/app/capso
  Swift 6 + SwiftUI, 8 bağımsız SPM paketi, gömülebilir annotation editör
- **ZoomShot** — birebir hedef davranış: zoom + cursor spotlight + freehand drawing
- **sadopc/ScreenCapture** — github.com/sadopc/ScreenCapture
  Menubar app + annotation (ok/dikdörtgen/freehand/text) + multi-monitor örneği

---

## 9. AI Coding Agent Talimatları

- Tüm pencere/olay kodu AppKit; sadece settings/toolbar SwiftUI
- Deprecated API kullanma: `CGWindowListCreateImage` → `SCScreenshotManager`
- Her fazı ayrı, derlenebilir commit olarak ilerlet — büyük tek seferde yazma
- Koordinat dönüşümlerini her zaman yorum satırıyla açıkla (origin farkı tuzağı)
- İzin kontrollerini runtime'da yap, hardcode varsayma
- macOS sürüm uyumluluğu: `@available` ile guard, minimum 14.0
