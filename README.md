# ETH Wallet (O‘quv namuna)

O‘quv / portfolio maqsadidagi **namuna** kriptohamyon ilovasi (Flutter).
Bu ilova haqiqiy kriptovalyuta, haqiqiy pul yoki bank kartasi bilan **ishlamaydi**.
Barcha balans, karta va amallar — faqat telefon xotirasida saqlanadigan namuna ma’lumotlar.

## Imkoniyatlar
- Ro‘yxatdan o‘tish (ism, familiya, telefon) — passport yoki hujjat so‘ralmaydi
- Asosiy ekran: ETH tangasini bosib namuna ETH yig‘ish (tap-to-earn)
- Pul yechish: summa va karta tanlash, PIN-kod bilan tasdiqlash (namuna PIN: 7275)
- Kartalar: namuna kartalar qo‘shish/o‘chirish (faqat oxirgi 4 raqam ko‘rsatiladi)
- Profil: statistika va oxirgi amallar tarixi
- To‘liq o‘zbek tilida, binafsha dizayn

## Texnologiyalar
Flutter · Dart · Material 3 · shared_preferences (lokal xotira)

## APK yig‘ish
GitHub Actions avtomatik yig‘adi va **Releases** bo‘limiga joylaydi
(`.github/workflows/build.yml`). Platforma papkalari (`android/`) yig‘ish
vaqtida `flutter create` bilan hosil qilinadi.

Mahalliy yig‘ish uchun:
```
flutter create --org uz.nodirdev --platforms=android .
flutter pub get
flutter build apk --release
```
