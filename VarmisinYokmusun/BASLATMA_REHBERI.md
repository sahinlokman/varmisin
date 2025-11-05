# 🚀 Oyunu Çalıştırma Rehberi - BAŞLANGIÇ

## Önce Kontrol Edin

✅ Mac bilgisayarınız var mı?
✅ Xcode yüklü mü? (yoksa App Store'dan indirin)

---

## ADIM ADIM KURULUM

### 1️⃣ Xcode'u Açın

- Spotlight'ı açın (⌘ + Space)
- "Xcode" yazın
- Enter'a basın

Xcode yoksa:
- App Store'u açın
- "Xcode" arayın
- "Get" (İndir) butonuna basın (büyük dosya, 30-60 dakika sürebilir)

---

### 2️⃣ Yeni Proje Oluşturun

Xcode açıldıktan sonra:

1. **"Create New Project"** butonuna tıklayın
   - VEYA: Menüden **File → New → Project...** (⇧⌘N)

2. Şablon seçimi ekranı gelecek:
   - Üstte **iOS** sekmesinin seçili olduğundan emin olun
   - **"App"** şablonunu seçin (mavi uygulama ikonu)
   - **Next** butonuna tıklayın

---

### 3️⃣ Proje Ayarlarını Yapın

Açılan pencerede şu bilgileri girin:

```
Product Name: VarmisinYokmusun
Team: None (boş bırakın)
Organization Identifier: com.benimadim
Bundle Identifier: (otomatik oluşacak)
Interface: Storyboard  ⚠️ ÖNEMLİ!
Language: Swift
```

**ÇOK ÖNEMLİ**:
- ✅ **Interface**: Mutlaka **"Storyboard"** seçin (SwiftUI DEĞİL!)
- ✅ **Language**: "Swift" seçili olsun
- ❌ **Use Core Data**: İşaretlemeyin
- ❌ **Include Tests**: İşaretlemeyin (opsiyonel)

**Next** butonuna tıklayın.

---

### 4️⃣ Kaydetme Konumu Seçin

- Masaüstünü seçin (Desktop)
- **"Create"** butonuna basın

Xcode şimdi boş bir proje oluşturacak.

---

### 5️⃣ Dosyaları Projeye Ekleyin

Şimdi oyun dosyalarını ekleyeceğiz:

#### A) Sol Panelde Proje İsmine Sağ Tıklayın

- Sol tarafta "VarmisinYokmusun" (klasör ikonu) var
- Üzerine SAĞ TIKLAYIN
- **"Add Files to 'VarmisinYokmusun'..."** seçin

#### B) Masaüstündeki Oyun Dosyalarını Seçin

Şu klasöre gidin:
```
Desktop → varmisin yokmusun
```

Şu dosyaları seçin (⌘ tuşuna basılı tutarak birden fazla seçin):
- ✅ Models.swift
- ✅ GameScene.swift
- ✅ GameViewController.swift

**ÖNEMLİ**: Altta "Options" kısmında:
- ✅ "Copy items if needed" MUTLAKA İŞARETLİ olsun
- ✅ "Add to targets: VarmisinYokmusun" MUTLAKA İŞARETLİ olsun

**Add** butonuna basın.

---

### 6️⃣ AppDelegate'i Değiştirin

Sol panelde "AppDelegate.swift" dosyasını bulun ve tıklayın.

**TÜM İÇERİĞİ SİLİN** ve yerine şunu kopyalayın:

```swift
import UIKit

@main
class AppDelegate: UIResponder, UIApplicationDelegate {

    var window: UIWindow?

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        return true
    }

    func applicationWillResignActive(_ application: UIApplication) {
    }

    func applicationDidEnterBackground(_ application: UIApplication) {
    }

    func applicationWillEnterForeground(_ application: UIApplication) {
    }

    func applicationDidBecomeActive(_ application: UIApplication) {
    }
}
```

**⌘S** ile kaydedin.

---

### 7️⃣ Storyboard Ayarlarını Yapın

#### A) Main.storyboard'u Açın

Sol panelde **Main.storyboard** dosyasına çift tıklayın.

#### B) View Controller'ı Seçin

- Ortadaki beyaz ekranın üstünde "View Controller" yazıyor
- Ona tıklayın (mavi renk alması lazım)

#### C) Class Değiştirin

Sağ tarafta (Identity Inspector):
- Sağ üst köşede üçüncü ikon (kimlik kartı gibi)
- VEYA menüden: **View → Inspectors → Identity** (⌥⌘3)

"Custom Class" bölümünde:
- **Class**: "GameViewController" yazın
- Yazmaya başlayınca otomatik tamamlayacak
- Module: (VarmisinYokmusun - otomatik gelecek)

---

### 8️⃣ SKView Ekleyin

Hala Main.storyboard içindeyken:

#### A) View Ekleyin

1. Sağ üstte **"+"** butonuna tıklayın (Library)
   - VEYA: **⇧⌘L** tuşlarına basın

2. Arama kutusuna **"view"** yazın

3. **"View"** (gri kutu ikonu) öğesini sürükleyin
   - Ortadaki beyaz ekrana bırakın

#### B) View'i Tam Ekran Yapın

View'i seçili tutarken:

1. Sağ üstte cetvel ikonu (Size Inspector - ⌥⌘5)
2. Frame değerlerini şöyle ayarlayın:
   - X: 0
   - Y: 0
   - Width: 414
   - Height: 896

#### C) View'in Class'ını Değiştirin

View'i seçili tutarken:

1. Sağ tarafta Identity Inspector (⌥⌘3)
2. **Class**: "SKView" yazın

#### D) Constraints Ekleyin (Auto Layout)

1. View'i seçin
2. Sağ alt köşede üç ikon var
3. İkinci ikona tıklayın (Add New Constraints - çerçeve ikonu)
4. Her 4 kenardan da **0** yazın:
   - Top: 0
   - Bottom: 0
   - Leading: 0
   - Trailing: 0
5. **"Add 4 Constraints"** butonuna basın

---

### 9️⃣ ÇALIŞTIRIN! 🎉

Artık hazır! Oyunu başlatın:

1. Üstte cihaz seçiciyi açın (iPhone 15 Pro yazıyor)
2. Bir iPhone simülatör seçin:
   - **iPhone 15 Pro** (önerilir)
   - veya iPhone 14 Pro
   - veya iPhone 13

3. Sol üstteki **▶️ (Play/Run)** butonuna basın
   - VEYA: **⌘R** tuşlarına basın

Simülatör açılacak ve oyun başlayacak! ⏱️ (ilk açılış 1-2 dakika sürebilir)

---

## 🎮 Oyunu Oynamak

Simülatör açıldığında:

1. **BAŞLA** butonuna tıklayın
2. 1-26 arası bir kutu seçin (sizin kutunuz)
3. Her turda istenen sayıda kutu açın
4. Banka teklifi geldiğinde:
   - **VARIM**: Teklifi kabul et, oyunu bitir
   - **YOKUM**: Devam et
5. Son 2 kutuda kutunuzu değiştirebilirsiniz
6. Kazancınızı görün! 💰

---

## ❗ Sorun mu Var?

### Hata: "No such module 'SpriteKit'"

**Çözüm**: GameViewController.swift dosyasının en üstünde şu satır var mı?
```swift
import SpriteKit
```

---

### Hata: "Thread 1: signal SIGABRT"

**Çözüm**:
1. Main.storyboard'u kontrol edin
2. View Controller'ın Class'ı "GameViewController" mi?
3. SKView eklenmiş mi?
4. Menüden: **Product → Clean Build Folder** (⇧⌘K)
5. Tekrar çalıştırın (⌘R)

---

### Ekran Boş / Siyah

**Çözüm**:
1. Main.storyboard'da SKView var mı?
2. SKView'in Class'ı doğru mu?
3. Constraints eklenmiş mi?

---

### Dosyalar Görünmüyor

**Çözüm**:
1. Sol panelde dosyayı seçin (ör. Models.swift)
2. Sağ panelde File Inspector (⌥⌘1)
3. "Target Membership" altında:
   - ✅ "VarmisinYokmusun" işaretli olmalı

---

### Simülatör Çok Yavaş

**Çözüm**:
1. Küçük bir cihaz seçin (iPhone SE)
2. VEYA: Gerçek iPhone'unuzu bağlayın
3. VEYA: Mac'inizin performansını kontrol edin

---

## 🎯 Hızlı Klavye Kısayolları

- **⌘R**: Çalıştır (Run)
- **⌘B**: Derle (Build)
- **⇧⌘K**: Temizle (Clean)
- **⌘.**: Durdur (Stop)
- **⇧⌘L**: Library aç
- **⌥⌘3**: Identity Inspector

---

## 💡 İpuçları

1. **İlk Derleme Uzun Sürer**: 2-3 dakika normal
2. **Simülatör İlk Açılış**: 1-2 dakika bekleyin
3. **Gerçek Cihazda Test**: USB ile iPhone bağlayın, cihazı seçin
4. **Hata Olursa**: Clean Build Folder (⇧⌘K) yapın

---

## 🎊 Başarılı! Şimdi Ne Yapabilirim?

- 🎮 Oyunu oynayın ve test edin
- 🎨 Renkleri değiştirin (GameScene.swift)
- 💰 Para değerlerini düzenleyin (Models.swift)
- 📊 İstatistik ekleyin
- 🔊 Ses efektleri ekleyin

---

**Herhangi bir sorunuz varsa sormaktan çekinmeyin! 🚀**
