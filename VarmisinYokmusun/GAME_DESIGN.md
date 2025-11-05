# Varmısın Yokmusun - Oyun Tasarım Dökümanı

## 🎯 Oyun Konsepti

"Varmısın Yokmusun", risk yönetimi ve şans unsurunun birleştiği bir kutu açma oyunudur. Oyuncular, belirsizlik altında stratejik kararlar vererek en yüksek kazancı elde etmeye çalışır.

## 🎲 Temel Mekanikler

### 1. Şans (Luck) - %60
- Kutu seçimi tamamen rastgeledir
- Para değerleri rastgele dağıtılır
- Hangi kutuları açtığınız sonucu etkiler
- İlk seçiminiz oyunun kaderini belirler

### 2. Strateji (Strategy) - %30
- Banka teklifini değerlendirme
- Risk alma/çekimserlik dengesi
- Açılan değerlere göre tahmin yapma
- Matematiksel olasılık hesabı

### 3. Psikoloji (Psychology) - %10
- Hırs vs. güvenli oynama
- "Daha fazla kazanabilirim" hissi
- Kayıp korkusu (loss aversion)
- Duygusal karar verme

## 📊 Oyun Dengesi

### Para Değerleri Dağılımı

**Düşük Değerler (1-1000 TL)**: 8 kutu
- Oyuncuyu rahatsız eder
- Açılması avantajdır

**Orta Değerler (2.5K-100K TL)**: 10 kutu
- Dengeli değerler
- Ortalamayı etkiler

**Yüksek Değerler (250K-2M TL)**: 8 kutu
- Oyuncuyu heyecanlandırır
- Korunması istenir

### Tur Dengesi

```
Tur 1: 6 kutu aç  → İlk büyük eliminasyon
Tur 2: 5 kutu aç  → Durum netleşiyor
Tur 3: 4 kutu aç  → Orta aşama
Tur 4: 3 kutu aç  → Kritik kararlar
Tur 5: 2 kutu aç  → Son düzlük
Tur 6-9: 1'er kutu → Maksimum gerilim
```

**Tasarım Mantığı**:
- İlk turlarda hızlı oynanış
- Son turlarda yavaş ve stratejik
- Her tur sonrası karar noktası
- Toplam 9 teklif sunulabilir

## 🏦 Banka Teklif Sistemi

### Formül Tasarımı

```
Base Offer = AVG(kalan_değerler) * Risk_Factor
Risk_Factor = 0.6 + random(0.0, 0.2) + (tur * 0.02)
Final Offer = Base Offer (yuvarla)
```

### Risk Faktörü Aralıkları

**İlk Turlar (1-3)**:
- Risk: 0.60 - 0.80
- Mantık: Banka tutucu, oyuncu umutlu

**Orta Turlar (4-6)**:
- Risk: 0.66 - 0.86
- Mantık: Dengeli teklifler

**Son Turlar (7-9)**:
- Risk: 0.72 - 0.92
- Mantık: Banka daha cömert

### Örnek Senaryo

```
Kalan kutular: 100, 500, 1000, 5000, 10000, 50000
Ortalama: 11.100 TL
Tur 1: 11.100 * 0.65 = 7.215 TL
Tur 3: 11.100 * 0.71 = 7.881 TL
Tur 5: 11.100 * 0.77 = 8.547 TL
```

## 🎮 Kullanıcı Deneyimi (UX)

### Oyun Akışı

```
[Açılış Ekranı]
     ↓
[Başla Butonu]
     ↓
[26 Kutu Görünür] → 0.03s * 26 = 0.78s animasyon
     ↓
[Oyuncu Kutu Seçer] → Altın renge döner
     ↓
[Tur Başlar] → "6 kutu aç" mesajı
     ↓
[Oyuncu Kutular Açar]
     ↓
[Her Kutu] → Dönme animasyonu + değer gösterimi
     ↓
[Tur Biter] → 0.8s bekleme
     ↓
[Banka Teklifi] → Karartma efekti + telefon
     ↓
[VARIM/YOKUM] → Karar zamanı
     ↓
[VARIM] → Oyun biter
[YOKUM] → Yeni tur
     ↓
[Son 2 Kutu] → Değiştirme teklifi
     ↓
[Final] → Oyuncu kutusu açılır
     ↓
[Sonuç Ekranı] → Konfeti + kazanç
     ↓
[Yeniden Oyna / Paylaş]
```

### Zamanlama (Timing)

- **Kutu açma**: 0.5s
- **Tur arası**: 0.8s
- **Banka teklifi açılış**: 0.4s
- **Karar süresi**: Sınırsız
- **Final animasyonu**: 1.2s
- **Konfeti**: 2-4s

## 🎨 Görsel Tasarım

### Renk Paleti

**Ana Renkler**:
- Arka Plan: `#1A2640` (Koyu lacivert)
- Kutu: `#CCA352` (Bronz)
- Oyuncu Kutusu: `#FFD700` (Altın)
- Açık Kutu: `#4D4D4D` (Gri)

**Buton Renkleri**:
- Başla/YOKUM: `#33CC66` (Yeşil)
- VARIM: `#33CC66` (Yeşil)
- Reddet: `#E64C4C` (Kırmızı)
- Yeniden Oyna: `#33CC66` (Yeşil)
- Paylaş: `#4D79E6` (Mavi)

**Aksan Renkleri**:
- Altın: `#FFD700`
- Kırmızı: `#E64C4C`
- Yeşil: `#33CC66`

### Tipografi

- **Başlık**: AvenirNext-Bold, 32-48pt
- **Gövde**: AvenirNext-Medium, 18-24pt
- **Kutu Numaraları**: AvenirNext-Bold, 24pt
- **Para Değerleri**: AvenirNext-Bold, 14-56pt

### Animasyonlar

**Kutu Açma**:
```swift
- Rotate: 360° (0.5s)
- Scale: 1.0 → 1.3 → 1.0 (0.5s)
- Color: Bronz → Gri
```

**Banka Teklifi**:
```swift
- Background: Fade in (0.3s)
- Box: Scale 0 → 1 (0.4s ease-out)
- Phone: Shake 3x (0.3s)
```

**Konfeti**:
```swift
- Position: Top → Bottom (2-4s)
- Rotation: 4 full rotations
- Random colors: Red, Yellow, Green, Blue, Purple
```

## 🧠 Oyuncu Psikolojisi

### Duygusal Yolculuk

1. **Heyecan** (Başlangıç)
   - "Hangi kutu büyük ödülü içeriyor?"
   - Umut ve merak

2. **Gerginlik** (İlk Turlar)
   - "Büyük değerler açıldı mı?"
   - Endişe ve dikkat

3. **Karar** (Banka Teklifi)
   - "Kabul mü, red mi?"
   - Çelişki ve düşünme

4. **Pişmanlık/Sevinç** (Sonuç)
   - "Doğru karar verdim mi?"
   - Tatmin veya hayal kırıklığı

### İkna Mekanizmaları

**Loss Aversion (Kayıp Korkusu)**:
- Banka teklifi "garantili para"
- Oyuncu kutusu "risk"
- İnsanlar kaybetmekten korkar

**FOMO (Fear of Missing Out)**:
- "Belki büyük ödül benim kutumda"
- Risk almayı teşvik eder

**Sunk Cost Fallacy**:
- "Buraya kadar geldim, devam etmeliyim"
- Oyunu uzatır

## 📈 İlerleme ve Motivasyon

### Replay Value (Tekrar Oynama)

1. **Rastgelelik**: Her oyun farklı
2. **"This time..." Faktörü**: "Bu sefer daha iyi karar veririm"
3. **Sosyal Paylaşım**: Arkadaşlarla rekabet
4. **Kişisel Rekor**: En yüksek kazanç

### Gelecekteki Özellikler

**Başarımlar (Achievements)**:
- 🏆 "Milyon Avcısı": 1M kazanın
- 🎯 "Risk Ustası": İlk teklifi reddedin ve daha fazla kazanın
- 💎 "Şanslı": İlk 3 turda tüm düşük değerleri açın
- 🧠 "Stratejist": Banka ortalamasının %90'ından fazla kazanın

**Günlük Görevler**:
- "3 oyun oyna"
- "Bir oyunda 100K+ kazanın"
- "Banka teklifini reddet"

**Liderlik Tablosu**:
- En yüksek tek kazanç
- En yüksek teklif
- En çok oyun
- En yüksek reddedilen teklif

## 🎯 Hedef Kitle

### Primer Hedef
- **Yaş**: 16-45
- **Cinsiyet**: Herkes
- **İlgi**: Strateji oyunları, şans oyunları, TV şovları
- **Platform**: iOS (iPhone/iPad)

### Kullanım Senaryoları
- ✅ Sırada beklerken (5 dakika)
- ✅ Yolculukta (10-15 dakika)
- ✅ Dinlenirken (30+ dakika)
- ✅ Arkadaşlarla yarışırken

## 💡 Öğrenme Eğrisi

### Yeni Oyuncu (İlk Oyun)
- Anlaşılır: ⭐⭐⭐⭐⭐ (5/5)
- Kurallar basit ve sezgisel
- Tutorial gereksiz

### Orta Seviye (5-10 Oyun)
- Strateji geliştirme başlar
- Olasılık hesapları
- Risk yönetimi öğrenilir

### Deneyimli (20+ Oyun)
- Banka algoritmalarını tahmin etme
- Optimal karar verme
- Duygusal kontrol

## 🔮 Gelecek Vizyonu

### Kısa Vade (1-2 Ay)
- ✅ Temel oyun tamamlandı
- 🔊 Ses efektleri ekleme
- 📊 İstatistik sayfası
- 🎨 Ek temalar

### Orta Vade (3-6 Ay)
- 🏆 GameCenter entegrasyonu
- 👥 Arkadaşlarla rekabet
- 💰 Farklı oyun modları
- 🌍 Çoklu dil desteği

### Uzun Vade (6-12 Ay)
- 🎮 Multiplayer mod
- 💎 Premium temalar ve özellikler
- 📱 Android versiyonu
- 🌟 Turnuva sistemi

## 📊 Başarı Metrikleri

### Temel KPI'lar
- **DAU** (Daily Active Users): Günlük aktif kullanıcı
- **Retention**: D1, D7, D30 elde tutma
- **Session Length**: Ortalama oturum süresi
- **Games per Session**: Oturum başına oyun

### Hedef Değerler
- Session Length: 8-12 dakika
- Games per Session: 2-3 oyun
- D1 Retention: %40+
- D7 Retention: %20+

---

**Tasarım Felsefesi**: *Basit kurallar, derin strateji, sonsuz eğlence.*

🎲 **Her oyun yeni bir hikaye!** 🎲
