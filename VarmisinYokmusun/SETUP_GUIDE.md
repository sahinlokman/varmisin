# Varmısın Yokmusun - Xcode Kurulum Rehberi

Bu rehber, oyunu Xcode'da sıfırdan kurmanız için adım adım yönergeler içerir.

## 📋 Gereksinimler

- macOS 12.0 veya üzeri
- Xcode 15.0 veya üzeri
- iOS 14.0+ destekli cihaz veya simülatör

## 🚀 Hızlı Kurulum (5 Dakika)

### Adım 1: Yeni Xcode Projesi Oluştur

1. Xcode'u açın
2. **File > New > Project** (veya ⇧⌘N)
3. **iOS** sekmesinden **App** seçin
4. **Next**

### Adım 2: Proje Ayarları

Aşağıdaki bilgileri girin:

- **Product Name**: `VarmisinYokmusun`
- **Team**: (yoksa None seçin)
- **Organization Identifier**: `com.yourname` (veya kendi domain'iniz)
- **Bundle Identifier**: Otomatik oluşacak
- **Interface**: **Storyboard**
- **Language**: **Swift**
- **Storage**: Core Data işaretlemeyin
- **Include Tests**: İsteğe bağlı

**Next** ve kaydetmek istediğiniz konumu seçin.

### Adım 3: Dosyaları Projeye Ekle

1. Finder'da proje klasörünü aç (masaüstündeki `varmisin yokmusun` klasörü)
2. Xcode'da sol panel'deki proje gezginine (Project Navigator) sağ tıkla
3. **Add Files to "VarmisinYokmusun"...** seçin
4. Şu dosyaları seçin:
   - `Models.swift`
   - `GameScene.swift`
   - `GameViewController.swift`
5. **Options** kısmında:
   - ✅ **Copy items if needed** işaretle
   - ✅ **Create groups** seçili olsun
   - ✅ Target'ın seçili olduğundan emin ol
6. **Add** butonuna bas

### Adım 4: AppDelegate.swift Güncelle

Xcode'un oluşturduğu `AppDelegate.swift` dosyasını sil ve bizim `AppDelegate.swift` dosyamızı ekle (Adım 3'teki gibi).

Alternatif olarak, var olan dosyayı bizim içerikle değiştir.

### Adım 5: ViewController'ı Ayarla

1. **Main.storyboard** dosyasını aç
2. Sahne üzerindeki **View Controller**'ı seç
3. Sağ panel'de **Identity Inspector** (⌥⌘3) seçin
4. **Custom Class** bölümünde:
   - **Class**: `GameViewController` yaz
   - Otomatik tamamlama ile seçilmeli

### Adım 6: SKView Ekle

1. Hala **Main.storyboard** içindeyken
2. **View Controller Scene** içindeki ana **View**'i seç
3. **Library** (⇧⌘L) aç
4. **"View"** ara ve bir **UIView** sürükle
5. View'i ekranın tamamına yay (tüm kenarları 0 margin olacak şekilde)
6. Bu view'i seçili tutarken:
   - **Identity Inspector** (⌥⌘3) aç
   - **Class** kısmına `SKView` yaz
7. Auto Layout constraints ekle:
   - View'i seç
   - Alttaki **Add New Constraints** butonuna bas
   - Her 4 kenarı da 0 yap (top, bottom, leading, trailing)
   - **Add 4 Constraints**

### Adım 7: Info.plist Güncelle

1. Proje gezgininde **Info.plist** dosyasını aç
2. Sağ tıkla > **Open As** > **Source Code**
3. İçeriği bizim `Info.plist` dosyasındaki içerikle değiştir

Veya manuel olarak ekle:
- **Status bar is initially hidden**: `YES`
- **Supported interface orientations**: Sadece `Portrait` bırak

### Adım 8: Çalıştır!

1. Simülatör seç (iPhone 14 Pro önerilir)
2. **Product > Run** (veya ⌘R)
3. Oyun başlamalı! 🎉

## 🔧 Olası Sorunlar ve Çözümleri

### Hata: "Use of undeclared type 'SKView'"

**Çözüm**:
- `GameViewController.swift` dosyasının en üstünde `import SpriteKit` olduğundan emin olun

### Hata: "Thread 1: signal SIGABRT"

**Çözüm**:
- Storyboard bağlantılarını kontrol edin
- View Controller'ın class'ı doğru atanmış mı?
- SKView doğru eklenmiş mi?

### Ekran Boş Görünüyor

**Çözüm**:
- Main.storyboard'da SKView eklenmiş mi kontrol edin
- SKView'in constraints'leri doğru mu?
- GameViewController class'ı atanmış mı?

### Dosyalar Target'a Ekli Değil

**Çözüm**:
1. Dosyayı seç (ör. Models.swift)
2. Sağ panel **File Inspector** (⌥⌘1)
3. **Target Membership** kısmında projenizin ismini işaretle

### Kutuların Görüntüsü Bozuk

**Çözüm**:
- Simülatör boyutunu kontrol edin
- iPhone SE gibi küçük ekranlar için `boxSize` değerini azaltabilirsiniz
- GameScene.swift içinde `boxSize` değişkenini bulun

## 📱 Önerilen Test Cihazları

- ✅ iPhone 14 Pro (en iyi)
- ✅ iPhone 13
- ✅ iPhone SE (3rd gen) - en küçük test
- ✅ iPad (landscape desteği yok şimdilik)

## 🎨 Özelleştirme İpuçları

### Kutu Sayısını Değiştirme

`Models.swift` > `GameState` > `moneyValues` dizisini düzenleyin:

```swift
static let moneyValues: [Int] = [
    1, 5, 10, 50, 100, 500, 1000, 5000, 10000, 50000
] // Şimdi sadece 10 kutu
```

### Renkleri Değiştirme

`GameScene.swift` içinde renk tanımlarını arayın:

```swift
// Örnek: Kutu rengini değiştir
boxNode.color = SKColor.blue // Yerine istediğiniz rengi yazın
```

### Oyun Hızını Ayarlama

Animasyon sürelerini değiştirin:

```swift
// Örnek: Kutu açılma animasyonunu hızlandır
let rotate = SKAction.rotate(byAngle: .pi * 2, duration: 0.3) // 0.5'ten 0.3'e
```

## 🔊 Ses Efektleri Ekleme (Gelişmiş)

### 1. Ses Dosyalarını Ekle

1. Ses dosyalarınızı (`.mp3`, `.wav`) projeye sürükleyin
2. **Copy items if needed** işaretleyin

### 2. Ses Çalma Kodu

```swift
import AVFoundation

// Class içinde player tanımla
var audioPlayer: AVAudioPlayer?

// Ses çalma fonksiyonu
func playSound(named: String) {
    guard let url = Bundle.main.url(forResource: named, withExtension: "mp3") else { return }
    audioPlayer = try? AVAudioPlayer(contentsOf: url)
    audioPlayer?.play()
}

// Kullanım
playSound(named: "box_open") // box_open.mp3 çalar
```

### 3. Ses Çalma Yerleri

- Kutu açıldığında: `openBox()` fonksiyonunda
- Banka teklifi: `showBankOffer()` fonksiyonunda
- Oyun kazanma: `showGameOverScreen()` fonksiyonunda

## 🎯 Performans Optimizasyonu

### Memory Leak'leri Önleme

Closure'larda `[weak self]` kullanın:

```swift
DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
    self?.startRound()
}
```

### FPS İyileştirme

1. Debug view'leri kapat:
```swift
view.showsFPS = false
view.showsNodeCount = false
```

2. Gereksiz node'ları temizle:
```swift
// Kullanılmayan overlay'leri kaldır
oldOverlay?.removeFromParent()
oldOverlay = nil
```

## 🧪 Test Senaryoları

Oyunu test ederken deneyin:

1. **Hızlı Oynama**: Her kutuyu hızlıca aç, crash olmasın
2. **İlk Teklifi Kabul Et**: VARIM butonuna bas, düzgün bitsin
3. **Tüm Kutuları Aç**: Sona kadar oyna, final ekranı görünsün
4. **Kutu Değiştirme**: Son 2 kutuda değiştirmeyi dene
5. **Yeniden Başlat**: Birkaç kez oyunu yeniden başlat

## 📚 Ek Kaynaklar

- [SpriteKit Dokümantasyonu](https://developer.apple.com/documentation/spritekit)
- [Swift Programlama Dili](https://docs.swift.org/swift-book/)
- [iOS Human Interface Guidelines](https://developer.apple.com/design/human-interface-guidelines/)

## 🎓 Sonraki Adımlar

1. ✅ Oyunu çalıştırın
2. ✅ Temel oynanışı test edin
3. 🎨 Kendi temalarınızı ekleyin
4. 🔊 Ses efektleri entegre edin
5. 📊 İstatistik sistemi geliştirin
6. 🏆 GameCenter entegrasyonu yapın
7. 📱 App Store'a yayınlayın

## 💡 Yardıma mı İhtiyacınız Var?

Sorun yaşarsanız:

1. Clean Build Folder: **Product > Clean Build Folder** (⇧⌘K)
2. Derived Data'yı Sil: **Xcode > Preferences > Locations > Derived Data** klasörünü sil
3. Xcode'u yeniden başlat
4. Bilgisayarı yeniden başlat (son çare! 😄)

---

**İyi Kodlamalar! 🚀**
