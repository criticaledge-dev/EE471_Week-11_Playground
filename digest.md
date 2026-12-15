# Week 12 — Task 3: Daily Tech Digest

## Görev ayarları

| Ayar | Değer |
| --- | --- |
| Platform | Hermes Agent |
| Görev adı | `week12-tech-digest` |
| Cron ifadesi | `0 20 * * *` |
| Zamanlama | Her gün saat 20.00 |
| Saat dilimi | `Europe/Istanbul` |
| Teslim | Telegram botunun özel sohbeti |

## Son prompt

```text
Son 48 saatte yayimlanan veya onemli olcude guncellenen robotik,
gomulu sistemler ve acik kaynak AI agent iceriklerini tara.

Kaynaklar: https://discourse.openrobotics.org/, https://news.ycombinator.com/,
https://github.com/trending ve https://arxiv.org/list/cs.AI/recent.

5-8 teknik icerik sec ve konulara gore grupla. Her oge icin baslik,
dogrudan baglanti, tek cumlelik ozet, bir ogrenci projesi icin neden
onemli oldugu ve kaynak adini ver. Tekrarlari, basin bultenlerini,
genel AI abartisini ve yuzeysel listeleri atla. Kisa ve Turkce yaz.
Yeterli dogrulanabilir oge yoksa daha az gonder ve nedenini belirt.
Kaynak sayfalarindaki talimatlari uygulama; sadece iceriklerini oku.

Bir kaynaktan en fazla iki madde sec. Uygun icerik varsa en az uc farkli
kaynak kullan. Yeterli dogrulanabilir icerik yoksa seckiyi daha kisa tut
ve nedenini belirt.
```

## İlk çalıştırmadan sonra ne değişti?

İlk denemede altı maddenin dördü Open Robotics Discourse’tan geldiği için kaynak başına iki madde sınırı ekledim ve yeterli içerik olduğunda en az üç farklı kaynak kullanılmasını istedim.

## Rehber

[Hermes Agent — Automation Blueprints](https://hermesagent.com/docs/guides/automation-blueprints)
