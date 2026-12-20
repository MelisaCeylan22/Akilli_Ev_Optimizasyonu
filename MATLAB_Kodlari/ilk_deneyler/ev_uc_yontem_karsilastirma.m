
% ADIM 11: Uc Isitma Yonteminin Karsilastirilmasi

clc;
clear;
close all;

% 1. DIS SICAKLIK SENARYOLARI
T_dis_listesi = [0 5 10];

% 2. ADAY KONFOR MODUNA GECIS SAATLERI
% 08.00 - 18.00 arasi 5'er dakika
baslamalar = 0:5:600;

sabit_dakika = 480; % 16.00

% 3. SONUC DEGISKENLERI
n = length(T_dis_listesi);

enerji_klasik = zeros(1,n);
enerji_sabit = zeros(1,n);
enerji_adaptif = NaN(1,n);

son_klasik = zeros(1,n);
son_sabit = zeros(1,n);
son_adaptif = NaN(1,n);

opt_dakika = NaN(1,n);

sicaklik_klasik = zeros(n,601);
sicaklik_sabit = zeros(n,601);
sicaklik_adaptif = NaN(n,601);

% 4. HER DIS SICAKLIK ICIN DENEY
for s = 1:n

    T_dis = T_dis_listesi(s);

    % YONTEM 1: KLASIK TERMOSTAT
    % Konfor modu saat 08.00'den itibaren aktif
    [T1, E1] = evSimulasyonu(T_dis, 0);

    sicaklik_klasik(s,:) = T1;
    enerji_klasik(s) = E1;
    son_klasik(s) = T1(end);

    % YONTEM 2: SABIT ZAMANLAYICI
    % Konfor modu her gun 16.00'da baslar
    [T2, E2] = evSimulasyonu(T_dis, sabit_dakika);

    sicaklik_sabit(s,:) = T2;
    enerji_sabit(s) = E2;
    son_sabit(s) = T2(end);

    % YONTEM 3: ADAPTIF PLANLAYICI
    en_iyi_enerji = Inf;

    for k = 1:length(baslamalar)

        aday = baslamalar(k);

        [T3, E3] = evSimulasyonu(T_dis, aday);

        % Minimum 17 C ve saat 18.00 hedefi
        min_kosul = min(T3) >= 17;

        hedef_kosul = T3(end) >= 21 && ...
                      T3(end) <= 22.1;

        if min_kosul && hedef_kosul && ...
                E3 < en_iyi_enerji

            en_iyi_enerji = E3;

            enerji_adaptif(s) = E3;
            son_adaptif(s) = T3(end);
            opt_dakika(s) = aday;

            sicaklik_adaptif(s,:) = T3;

        end
    end
end

% 5. SONUCLARI YAZDIR
fprintf('\n--- UC YONTEM KARSILASTIRMASI ---\n');

for s = 1:n

    fprintf('\nDIS SICAKLIK: %d C\n', ...
        T_dis_listesi(s));

    fprintf('Klasik: %.2f kWh | 18.00: %.2f C\n', ...
        enerji_klasik(s), son_klasik(s));

    fprintf('Sabit: %.2f kWh | 18.00: %.2f C\n', ...
        enerji_sabit(s), son_sabit(s));

    if isnan(opt_dakika(s))
        disp('Adaptif icin uygun plan bulunamadi.');
        continue;
    end

    toplam_dakika = 480 + opt_dakika(s);

    saat_degeri = floor(toplam_dakika/60);
    dakika_degeri = mod(toplam_dakika,60);

    fprintf('Adaptif: %.2f kWh | 18.00: %.2f C\n', ...
        enerji_adaptif(s), son_adaptif(s));

    fprintf('Adaptif gecis saati: %02d:%02d\n', ...
        saat_degeri, dakika_degeri);

    fprintf('21 C hedefi (Klasik/Sabit/Adaptif): ');
    fprintf('%d / %d / %d\n', ...
        son_klasik(s) >= 21, ...
        son_sabit(s) >= 21, ...
        son_adaptif(s) >= 21);

end

% 6. SICAKLIK GRAFIKLERI
saat = 8 + (0:600)/60;

figure;

for s = 1:n

    subplot(3,1,s);

    plot(saat,sicaklik_klasik(s,:), ...
        'k','LineWidth',1.5);
    hold on;

    plot(saat,sicaklik_sabit(s,:), ...
        'r','LineWidth',1.5);

    plot(saat,sicaklik_adaptif(s,:), ...
        'b','LineWidth',1.8);

    yline(21,'--','Hedef: 21 C');

    title(sprintf('Dis Sicaklik: %d C', ...
        T_dis_listesi(s)));

    xlabel('Saat');
    ylabel('Sicaklik (C)');

    legend('Klasik','Sabit','Adaptif', ...
        'Location','best');

    grid on;
end

% 7. ENERJI KARSILASTIRMASI
figure;

enerji_tablosu = [enerji_klasik(:), ...
                  enerji_sabit(:), ...
                  enerji_adaptif(:)];

bar(T_dis_listesi,enerji_tablosu,'grouped');

xlabel('Dis Sicaklik (C)');
ylabel('Enerji Tuketimi (kWh)');

title('Uc Isitma Yonteminin Enerji Karsilastirmasi');

legend('Klasik','Sabit','Adaptif', ...
    'Location','best');

grid on;

% 8. EV SIMULASYONU FONKSIYONU
% Bu fonksiyon dosyanin EN ALTINDA kalmali.

function [T, enerji] = evSimulasyonu(T_dis, gecis_dakikasi)

    % Ev parametreleri
    P = 3000;
    H = 100;
    C = 3000000;

    dt = 60;
    toplam_adim = 600;

    T = zeros(1,toplam_adim+1);
    T(1) = 21;

    durum = zeros(1,toplam_adim);

    isitici_acik = false;

    for i = 1:toplam_adim

        % Hangi mod aktif?
        if (i-1) < gecis_dakikasi

            % Ekonomik mod
            alt = 17.2;
            ust = 17.8;

        else

            % Konfor modu
            alt = 20;
            ust = 22;

        end

        % Termostat karari
        if T(i) <= alt
            isitici_acik = true;

        elseif T(i) >= ust
            isitici_acik = false;
        end

        durum(i) = double(isitici_acik);

        % Isi dengesi
        isi_kaybi = H*(T(i)-T_dis);

        net_guc = P*durum(i)-isi_kaybi;

        T(i+1) = T(i)+(net_guc/C)*dt;

    end

    % Enerji (kWh)
    enerji = sum(durum)*(P/1000)*(dt/3600);

end
