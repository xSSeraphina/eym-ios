# EYM iOS kabuğu (ücretsiz yol)

Bu proje EYM web uygulamasını bir `WKWebView` içinde açan, **arka planda mikrofonu ve uzak sesleri yaşatan** küçük bir iOS kabuğudur.

## Neden kabuk?

Safari / "Ana Ekrana Ekle" (PWA) arka planda `getUserMedia` izini durdurur (WebKit bug 226620). Native uygulamada ise `Info.plist` → `UIBackgroundModes: audio` ile WKWebView mikrofonu arka planda ve ekran kapalıyken çalışır (WebKit bug 233419, Apple forum 689182, iOS 17.5.1+). Uygulama ayrıca sessiz PCM döngüsü + `AVAudioSession(.playAndRecord, .voiceChat/.default, [.mixWithOthers, .allowBluetooth])` ile PUBG sesini kesmeden ayakta kalır. `voiceChat` modu bazı iOS sürümlerinde `mixWithOthers` ile çakışırsa otomatik `default` moda düşer.

## Ücretsiz sınır (Apple gerçeği)

Apple Developer Program (yıllık ücretli) olmadan iPhone'a uygulama kurmanın tek yolu kendi Apple ID'nle **sideload**'dur:

1. İmzasız IPA'yı herkese açık sabit linkten indir: https://github.com/xSSeraphina/eym-ios/releases/latest/download/EYM.ipa (her push'ta yeniden derlenir).
2. PC'de **SideStore** (önerilen: kurulum sonrası cihaz içi otomatik yenileme) ya da **Sideloadly** ile Apple ID'nle imzala ve USB'den kur.
3. Ücretsiz Apple ID sertifikası **7 gün** geçerlidir. SideStore'un cihaz içi yenilemesini açarsan yeniden PC gerekmez; Sideloadly'de haftada bir PC'ye bağlanıp Refresh gerekir.

Bu adımlar Apple'ın ücretsiz hesap kuralıdır; web/CLI tarafında karşılığı yoktur. App Store / TestFlight yolu ücretsiz değildir.

## Gerçek cihaz testi (sahip için)

EYM uygulamasına gir → bir ses kanalına katıl → PUBG Mobile'a geç → kanaldaki kişi seni duymalı; kanaldan çıkınca ses anında kesilmeli. Bu makinede iPhone/Xcode olmadığı için bu son adım **DOĞRULANMADI**.

## Dosyalar

- `EYM/Info.plist` — mikrofon izni, `UIBackgroundModes: audio`, sürüm.
- `EYM/AudioKeepAlive.swift` — AVAudioSession + arka plan sessiz ses döngüsü.
- `EYM/ViewController.swift` — WKWebView, otomatik oynatma, audioSession Web API, APK düğmesini gizleme.
- `.github/workflows/build.yml` — macOS runner'da imzasız IPA derleme.
