
function sonuc = ev_simulasyonu(T_dis, H, gecis_dakika, T_min)

% EV SIMULASYONU
% Girisler:
% T_dis        : Dis ortam sicakligi (C)
% H            : Isi kaybi katsayisi (W/C)
% gecis_dakika : 08.00'den itibaren gecen dakika
% T_min        : Bos ev icin minimum sicaklik (C)

% 1. EV PARAMETRELERI
P = 3000;            % Isitici gucu (W)
C = 3000000;         % Isil kapasite (J/C)
T_baslangic = 21;    % Saat 08.00 sicakligi

% 2. ZAMAN AYARLARI
dt = 60;             % 1 dakika
toplam_adim = 600;   % 08.00 - 18.00

zaman = 0:toplam_adim;
saat = 8 + zaman/60;

% 3. TERMOSTAT SINIRLARI
T_eko_alt = T_min + 0.2;
T_eko_ust = T_min + 0.8;

T_konfor_alt = 20;
T_konfor_ust = 22;

% 4. DEGISKENLER
T = zeros(1,toplam_adim+1);
T(1) = T_baslangic;

durum = zeros(1,toplam_adim);
isitici_acik = false;

% 5. EVIN SICAKLIK SIMULASYONU
for i = 1:toplam_adim

    % Hangi modda calisacagimizi belirle
    if (i-1) < gecis_dakika

        alt = T_eko_alt;
        ust = T_eko_ust;

    else

        alt = T_konfor_alt;
        ust = T_konfor_ust;

    end

    % Termostat kontrolu
    if T(i) <= alt
        isitici_acik = true;

    elseif T(i) >= ust
        isitici_acik = false;
    end

    durum(i) = double(isitici_acik);

    % Isi kaybi
    isi_kaybi = H * (T(i)-T_dis);

    % Net isitma gucu
    net_guc = P*durum(i)-isi_kaybi;

    % Bir sonraki dakikanin sicakligi
    T(i+1) = T(i) + (net_guc/C)*dt;

end

% 6. ENERJI TUKETIMI
enerji = sum(durum)*(P/1000)*(dt/3600);

% 7. KOSULLARIN KONTROLU
minimum_saglandi = min(T) >= T_min;

hedef_saglandi = T(end) >= 21 && T(end) <= 22.1;

% 8. SONUCLARI ANA PROGRAMA GONDER
sonuc.saat = saat;
sonuc.sicaklik = T;
sonuc.isitici_durumu = durum;

sonuc.enerji = enerji;
sonuc.son_sicaklik = T(end);
sonuc.minimum_sicaklik = min(T);

sonuc.minimum_saglandi = minimum_saglandi;
sonuc.hedef_saglandi = hedef_saglandi;

end
