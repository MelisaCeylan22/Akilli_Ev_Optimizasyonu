
% ADIM 8: Yalitimin Optimum Isitma Saatine Etkisi

clc;
clear;
close all;

% 1. EVIN OZELLIKLERI
T_dis = 5;
T_baslangic = 21;
P = 3000;
C = 3000000;

% 2. YALITIM SENARYOLARI
H_listesi = [70 100 130];

yalitim_isimleri = {'Iyi', 'Orta', 'Zayif'};

% 3. TERMOSTAT AYARLARI
T_alt = 20;
T_ust = 22;
T_hedef = 21;

% 4. ZAMAN AYARLARI
dt = 60;

saat_baslangic = 8;
saat_bitis = 18;

sure = (saat_bitis-saat_baslangic)*3600;

zaman = 0:dt:sure;
saat = saat_baslangic + zaman/3600;

% 5. ADAY BASLANGIC ZAMANLARI
baslamalar = 0:5:600;

% 6. SONUC DIZILERI
n = length(H_listesi);

opt_dakikalar = NaN(1,n);
opt_enerjiler = NaN(1,n);
opt_sicakliklar = NaN(1,n);

T_grafikler = NaN(n,length(zaman));

% 7. YALITIM SENARYOLARINI DENE
for s = 1:n

    H = H_listesi(s);

    en_iyi_enerji = Inf;

    % Tum baslangic saatlerini dene
    for k = 1:length(baslamalar)

        T = zeros(size(zaman));
        T(1) = T_baslangic;

        durum = zeros(size(zaman));
        isitici_acik = false;

        for i = 1:length(zaman)-1

            % Planlanan saatten once isitici kapali
            if zaman(i)/60 < baslamalar(k)

                isitici_acik = false;

            else

                % Termostat kontrolu
                if T(i) <= T_alt
                    isitici_acik = true;

                elseif T(i) >= T_ust
                    isitici_acik = false;
                end

            end

            durum(i) = double(isitici_acik);

            % Isi kaybi
            isi_kaybi = H*(T(i)-T_dis);

            % Net guc
            net_guc = P*durum(i)-isi_kaybi;

            % Yeni sicaklik
            T(i+1) = T(i)+(net_guc/C)*dt;

        end

        % Enerji tuketimi
        enerji = sum(durum(1:end-1)) ...
                 *(P/1000)*(dt/3600);

        % Hedef ve enerji kontrolu
        if T(end) >= T_hedef && ...
           T(end) <= T_ust+0.1 && ...
           enerji < en_iyi_enerji

            en_iyi_enerji = enerji;

            opt_dakikalar(s) = baslamalar(k);
            opt_enerjiler(s) = enerji;
            opt_sicakliklar(s) = T(end);

            T_grafikler(s,:) = T;

        end

    end

end

% 8. SONUCLARI YAZDIR
fprintf('\n--- YALITIM DENEYLERI ---\n');

for s = 1:n

    fprintf('\nYalitim: %s\n', yalitim_isimleri{s});

    fprintf('H katsayisi: %d W/C\n', H_listesi(s));

    if isnan(opt_dakikalar(s))
        disp('Uygun baslangic bulunamadi.');
        continue;
    end

    toplam_dakika = saat_baslangic*60 ...
                    + opt_dakikalar(s);

    bas_saat = floor(toplam_dakika/60);
    bas_dakika = mod(toplam_dakika,60);

    fprintf('Optimum saat: %02d:%02d\n', ...
        bas_saat, bas_dakika);

    fprintf('18.00 sicakligi: %.2f C\n', ...
        opt_sicakliklar(s));

    fprintf('Enerji: %.2f kWh\n', ...
        opt_enerjiler(s));

end

% 9. GRAFIKLER
figure;

% Birinci grafik: Sicaklik degisimi
subplot(3,1,1);
hold on;

for s = 1:n

    plot(saat, T_grafikler(s,:), ...
        'LineWidth',2);

end

yline(T_hedef,'--k','Hedef: 21 C');

xlabel('Saat');
ylabel('Sicaklik (C)');
title('Yalitim Duzeylerine Gore Sicaklik');

legend(yalitim_isimleri,'Location','best');
grid on;

% Ikinci grafik: Enerji tuketimi
subplot(3,1,2);

bar(H_listesi,opt_enerjiler);

xlabel('Isi Kaybi Katsayisi H (W/C)');
ylabel('Enerji (kWh)');
title('Yalitima Gore Enerji Tuketimi');

grid on;

% Ucuncu grafik: Baslangic saatleri
subplot(3,1,3);

opt_saatler = saat_baslangic + opt_dakikalar/60;

bar(H_listesi,opt_saatler);

xlabel('Isi Kaybi Katsayisi H (W/C)');
ylabel('Baslangic Saati');
title('Yalitima Gore Optimum Baslangic');

yticks(8:2:18);
ylim([8 18]);

grid on;
