# Week 12 — Task 2: Daily Briefing Bot

## Görev ayarları

| Ayar | Değer |
| --- | --- |
| Platform | Hermes Agent |
| Arama sağlayıcısı | Firecrawl |
| Görev adı | `week12-morning-briefing` |
| Cron | `0 8 * * 1-5` |
| Zamanlama | Pazartesi–Cuma, saat 08:00 |
| Saat dilimi | `Europe/Istanbul` |
| Teslim | Task 1 Telegram botunun özel sohbeti |

## Son cron promptu

```text
Web aramasini kullanarak son 24 saatte AI agents ve open-source LLMs
hakkinda yayimlanan en onemli 3 haberi bul. Yeterli guvenilir sonuc
yoksa son 48 saate genislet ve bunu bultende belirt.

Her haber icin baslik, yayin tarihi, en fazla iki cumlelik Turkce ozet
ve dogrudan kaynak baglantisi ver. Ayni gelismeyi tekrarlama; mumkunse
birincil kaynak kullan. Kisa ve profesyonel yaz. Tarihini veya kaynagini
dogrulayamadigin haberi ekleme. Ucten az haber varsa bunu belirt.
```

## Doğrulama

1. İlk Telegram sohbet testinde Hermes, üç haber ve kaynak bağlantıları döndürdü.
2. Mevcut cron görevi Telegram’da Hermes’e normal mesajla elle tetikletildi. Bülten ayrı bir Telegram mesajı olarak ulaştı.

## Resmî rehber

[Hermes Agent — Daily Briefing Bot](https://hermesagent.com/docs/guides/daily-briefing-bot)
