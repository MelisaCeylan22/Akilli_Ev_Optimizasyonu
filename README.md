# Akıllı Evlerde Optimum Ön Isıtma Zamanı

Bu MATLAB ve Simulink projesi, ev boşken ısıtmayı ekonomi modunda tutup eve dönüşten önce konfor moduna geçmek için uygun saati hesaplar. Amaç, gün boyunca minimum iç sıcaklığı koruyarak ve saat 18.00’de hedef sıcaklığa ulaşarak enerji tüketimini en aza indirmektir.

## Model ve yöntem

Ev, tek bir iç sıcaklığa sahip ısıl kütle olarak modellenir.

~~~text
C · dT/dt = P · u − H · (T − T_dış)
~~~

- **C** evin ısıl kapasitesi, **H** ısı kaybı katsayısı, **P** ısıtıcı gücüdür. **u** ısıtıcının açık veya kapalı durumunu gösterir.
- MATLAB modeli 08.00–18.00 arasını 60 saniyelik adımlarla ileri Euler yöntemiyle çözer. Başlangıç iç sıcaklığı 21 °C’dir.
- Sabit zamanlayıcı varsayılan olarak 16.00’da konfor moduna geçer. Adaptif planlayıcı 08.00 ve 18.00 dahil, beşer dakika aralıklı 121 adayı tarar.
- Adaptif planlayıcı, bütün gün minimum sıcaklığı koruyan ve 18.00’de 21–22,1 °C aralığına ulaşan adaylar arasından en az enerji tüketeni seçer.

## Çalıştırma

MATLAB’da depo kök klasörünü açıp ana senaryoyu çalıştırın.

~~~matlab
cd MATLAB_Kodlari
ana_program
~~~

Farklı senaryoları denemek için [ana_program.m](MATLAB_Kodlari/ana_program.m) dosyasının başındaki dış sıcaklığı, ısı kaybı katsayısını, minimum sıcaklığı ve sabit geçiş saatini değiştirin.

| İşlem | Aynı MATLAB klasöründe çalıştırılacak komut |
| --- | --- |
| Soğuma ve ısınma deneylerinde analitik çözümü 60, 10 ve 1 saniyelik Euler adımlarıyla karşılaştırma | `model_dogrulama` |
| Beş dış sıcaklık ve beş yalıtım düzeyi için karar haritası üretme | `akilli_ev_karar_haritasi` |

Blok modelini incelemek için Simulink gerekir. [Simulink](Simulink) klasöründeki `akilli_ev_isitma_simulink.slx` modelini açabilir veya `simulink_ev_olustur.m` betiğini çalıştırarak modeli senaryo parametreleriyle güncelleyip simüle edebilirsiniz. Betik modeli aynı klasöre kaydeder.

## Örnek sonuçlar

Isı kaybı katsayısı 100 W/°C ve minimum iç sıcaklık 17 °C iken MATLAB modelinden elde edilen sonuçlar.

| Dış sıcaklık | Adaptif geçiş | Sabit plan (kWh) | Adaptif plan (kWh) | Sabit plan 18.00 hedefi |
| --- | --- | ---: | ---: | --- |
| 0 °C | 15.15 | 17,30 | 18,30 | Sağlanmadı |
| 5 °C | 16.00 | 13,20 | 13,20 | Sağlandı |
| 10 °C | 16.35 | 9,25 | 8,45 | Sağlandı |

![Dış sıcaklık ve ısı kaybına göre adaptif geçiş ve enerji sonuçlarını gösteren karar haritası](MATLAB_Kodlari/akilli_ev_karar_haritasi.png)

## Dosyalar

| Klasör | İçerik |
| --- | --- |
| [MATLAB_Kodlari](MATLAB_Kodlari) | Ana program, ısıl model, optimizasyon, model doğrulaması, karar haritası ve ilk deneyler |
| [Simulink](Simulink) | Simulink modelleri ve model oluşturma betiği |
| [Sunum_ve_Rapor](Sunum_ve_Rapor) | PowerPoint sunumu ve proje PDF’leri |
