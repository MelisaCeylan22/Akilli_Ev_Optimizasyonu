
function opt = optimizasyon(T_dis, H, T_min)

% ADIM 14.2 - OPTIMUM ON ISITMA PLANLAYICISI
%
% Girisler:
% T_dis : Dis ortam sicakligi (C)
% H     : Isi kaybi katsayisi (W/C)
% T_min : Bos evin minimum sicakligi (C)
%
% Cikti:
% opt   : Optimizasyon sonuclarini tutan yapi

% 1. ADAY GECIS ZAMANLARI
% Saat 08.00 - 18.00 arasi, 5'er dakika

adaylar = 0:5:600;

n = length(adaylar);

% 2. SONUC DIZILERI
enerjiler = NaN(1,n);
son_sicakliklar = NaN(1,n);
uygun = false(1,n);

% 3. TUM ADAYLARI DENE
for k = 1:n

    gecis_dakika = adaylar(k);

    % Ev simulasyonunu calistir
    sonuc = ev_simulasyonu( ...
        T_dis, H, gecis_dakika, T_min);

    % Sonuclari kaydet
    enerjiler(k) = sonuc.enerji;

    son_sicakliklar(k) = sonuc.son_sicaklik;

    % Iki kosul birlikte saglanmali
    uygun(k) = sonuc.minimum_saglandi && ...
        sonuc.hedef_saglandi;

end

% 4. UYGUN COZUMLERI BUL
uygun_indeksler = find(uygun);

opt.bulundu = false;

% 5. EN DUSUK ENERJILI COZUMU SEC
if ~isempty(uygun_indeksler)

    [~, konum] = min(enerjiler(uygun_indeksler));

    en_iyi_indeks = uygun_indeksler(konum);

    opt.bulundu = true;

    opt.gecis_dakika = adaylar(en_iyi_indeks);

    % En iyi plani yeniden hesapla
    opt.sonuc = ev_simulasyonu( ...
        T_dis, H, opt.gecis_dakika, T_min);

else

    opt.gecis_dakika = NaN;
    opt.sonuc = [];

end

% 6. TUM DENEY SONUCLARINI SAKLA
opt.adaylar = adaylar;
opt.enerjiler = enerjiler;
opt.son_sicakliklar = son_sicakliklar;
opt.uygun = uygun;

opt.uygun_sayisi = sum(uygun);

end
