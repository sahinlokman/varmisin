# Varmısın Yokmusun - iOS Oyunu

Klasik televizyon formatına dayanan mobil kutu açma oyunu. Swift ve SpriteKit ile geliştirilmiştir.

## 🎮 Oyun Hakkında

"Varmısın Yokmusun" oyununda oyuncular 26 kutu arasından bir kutu seçer ve her turda diğer kutuları açarak kendi kutularındaki para değerini tahmin etmeye çalışır. Her turdan sonra Banka bir teklif sunar ve oyuncu bu teklifi kabul edip oyunu bitirebilir ya da devam edebilir.

## 📋 Özellikler

### Temel Oyun Mekanikleri
- **26 Kutu Sistemi**: Her kutuda 1 TL ile 2.000.000 TL arası rastgele para değerleri
- **Tur Tabanlı Oynanış**: Her turda belirli sayıda kutu açılır (6-5-4-3-2-1-1-1-1)
- **Banka Teklifi**: Her tur sonrası dinamik hesaplanan teklifler
- **VARIM/YOKUM Kararı**: Teklifi kabul et veya devam et
- **Son Kutu Değişimi**: Son 2 kutuda oyuncu kutusunu değiştirebilir

### Görsel Özellikler
- Modern ve şık kullanıcı arayüzü
- Akıcı animasyonlar ve geçişler
- Para değerleri paneli (sol: küçük değerler, sağ: büyük değerler)
- Kutu açılma animasyonları
- Konfeti efektleri
- Banka teklif ekranı animasyonları

### Teknik Özellikler
- Swift 5+ ile yazılmış
- SpriteKit framework kullanımı
- Mobil dokunmatik kontroller
- Portrait (dikey) mod desteği
- Optimizasyon ve performans

## 🎯 Nasıl Oynanır

### 1. Başlangıç
- Oyun açılır, "BAŞLA" butonuna basın
- 26 kutu karşınıza çıkacak

### 2. Kutu Seçimi
- 1-26 arası bir kutu seçin (bu sizin ana kutunuz olacak)
- Bu kutu oyun boyunca kapalı kalacak

### 3. Tur Oynanışı
- İlk turda 6 kutu açmanız gerekiyor
- Her açılan kutudaki para değeri görünür
- Açılan değerler listeden çizilir

### 4. Banka Teklifi
- Her turdan sonra Banka size bir teklif yapar
- **VARIM**: Teklifi kabul edersiniz, oyun biter
- **YOKUM**: Teklifi reddedersiniz, bir sonraki tura geçersiniz

### 5. Son Karar
- Son 2 kutu kaldığında kutunuzu değiştirebilirsiniz
- Değiştirmezseniz kendi kutunuzu açarsınız

### 6. Sonuç
- Kazancınız ekranda gösterilir
- Yeniden oynayabilir veya sonuçları paylaşabilirsiniz

## 💰 Para Değerleri

Oyunda toplam 26 farklı para değeri bulunur:

**Küçük Değerler:**
- ₺1, ₺2, ₺5, ₺10, ₺25, ₺50, ₺75, ₺100
- ₺200, ₺300, ₺400, ₺500, ₺750, ₺1K

**Büyük Değerler:**
- ₺2.5K, ₺5K, ₺10K, ₺25K, ₺50K
- ₺75K, ₺100K, ₺250K, ₺500K, ₺750K
- ₺1M, ₺2M

## 🧠 Banka Teklif Formülü

Banka'nın teklifi şu şekilde hesaplanır:

```swift
ortalama = toplam(kalan_değerler) / kalan_kutu_sayısı
riskFaktörü = 0.6 + (rastgele 0.0-0.2)
turBonusu = tur_sayısı * 0.02
teklif = ortalama * (riskFaktörü + turBonusu)
```

- İlk turlarda teklifler daha düşük (%60-80 arası)
- Tur ilerledikçe teklifler biraz daha iyi olur
- Kalan kutulardaki ortalama değere bağlıdır

## 📱 Kurulum

### Xcode ile Çalıştırma

1. Xcode'u açın (15.0 veya üzeri)
2. "Create a new Xcode project" seçin
3. iOS > App seçin
4. Proje ayarları:
   - Product Name: `VarmisinYokmusun`
   - Interface: `Storyboard`
   - Language: `Swift`
5. Proje klasörüne tüm Swift dosyalarını ekleyin:
   - `Models.swift`
   - `GameScene.swift`
   - `GameViewController.swift`
   - `AppDelegate.swift`
6. `Info.plist` dosyasını güncelleyin
7. Main.storyboard'da:
   - ViewController'ı seçin
   - Identity Inspector'dan Class'ı `GameViewController` yapın
   - SKView ekleyin ve full screen yapın
8. Simülatör veya gerçek cihazda çalıştırın (⌘R)

### Gereksinimler

- **Xcode**: 15.0 veya üzeri
- **iOS Deployment Target**: 14.0 veya üzeri
- **Swift**: 5.5 veya üzeri
- **Cihaz**: iPhone/iPad (Portrait mod)

## 🎨 Özelleştirme

### Renk Temaları
`GameScene.swift` içindeki renk değerlerini değiştirerek tema özelleştirebilirsiniz:

```swift
// Arka plan rengi
SKColor(red: 0.1, green: 0.15, blue: 0.25, alpha: 1.0)

// Kutu rengi
SKColor(red: 0.8, green: 0.6, blue: 0.2, alpha: 1.0)

// Altın renk
SKColor(red: 1.0, green: 0.84, blue: 0.0, alpha: 1.0)
```

### Para Değerleri
`Models.swift` içinde `GameState.moneyValues` dizisini değiştirerek para değerlerini özelleştirebilirsiniz.

### Tur Kutu Sayıları
`Models.swift` içinde `GameState.boxesPerRound` dizisini değiştirerek her turdaki kutu sayılarını ayarlayabilirsiniz.

## 🚀 Geliştirme Fikirleri

### Planlanan Özellikler
- [ ] Ses efektleri ve müzik
- [ ] Vibrasyon feedback
- [ ] Farklı oyun modları (hızlı oyun, zorluk seviyeleri)
- [ ] Günlük görevler ve başarımlar
- [ ] Liderlik tablosu (GameCenter entegrasyonu)
- [ ] İstatistik ekranı (en yüksek kazanç, ortalama kazanç vb.)
- [ ] Tema dükkânı (farklı kutu tasarımları)
- [ ] Çoklu dil desteği

### Eklenebilecek Özellikler
- **Ses Sistemi**: AVFoundation kullanarak ses efektleri
- **Haptik Feedback**: UIImpactFeedbackGenerator ile dokunmatik titreşim
- **GameCenter**: Liderlik tablosu ve başarımlar
- **CloudKit**: Oyuncu verilerini bulutta saklama
- **StoreKit**: Uygulama içi satın alımlar (tema paketleri)
- **Social Sharing**: Kazançları sosyal medyada paylaşma

## 📝 Dosya Yapısı

```
VarmisinYokmusun/
├── Models.swift              # Veri modelleri (Box, GameState, MoneyValue)
├── GameScene.swift           # Ana oyun mantığı ve UI
├── GameViewController.swift  # SpriteKit sahne kontrolcüsü
├── AppDelegate.swift         # Uygulama yaşam döngüsü
├── Info.plist               # Uygulama konfigürasyonu
└── README.md                # Bu dosya
```

## 🎓 Öğrenme Kaynakları

Bu proje ile öğrenebileceğiniz konular:
- SpriteKit framework kullanımı
- iOS oyun geliştirme temelleri
- Touch event handling
- Animation ve gesture'lar
- MVC (Model-View-Controller) pattern
- Swift protokolleri ve delegates
- Rastgele sayı üretimi ve oyun matematiği

## 🐛 Bilinen Sorunlar

- iOS 13 ve altında bazı animasyon sorunları olabilir
- iPad landscape modunda düzen bozuklukları mevcut (şimdilik sadece portrait destekleniyor)

## 🤝 Katkıda Bulunma

Bu proje açık kaynak değildir ancak eğitim amaçlı kullanılabilir. Geliştirmeler için:

1. Projeyi fork edin
2. Yeni bir branch oluşturun (`feature/yeniOzellik`)
3. Değişikliklerinizi commit edin
4. Branch'inizi push edin
5. Pull request oluşturun

## 📄 Lisans

Bu proje eğitim amaçlı oluşturulmuştur. Ticari kullanım için izin gereklidir.

## 👤 Geliştirici

Claude AI ile geliştirilmiştir.

## 📞 İletişim

Sorularınız veya önerileriniz için:
- GitHub Issues açabilirsiniz
- Pull request gönderebilirsiniz

---

**Not**: Bu oyun, popüler televizyon programı "Deal or No Deal" (Türkiye'deki adıyla "Varmısın Yokmusun") formatından esinlenilerek eğitim amaçlı geliştirilmiştir. Ticari kullanım için ilgili telif haklarına saygı gösterilmelidir.

## 🎉 İyi Oyunlar!

Oyunun tadını çıkarın ve büyük ödülü kazanmaya çalışın! 🎰💰
