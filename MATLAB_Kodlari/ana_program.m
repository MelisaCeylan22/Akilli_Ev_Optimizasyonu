
% AKILLI EV ON ISITMA OPTIMIZASYONU
% ANA PROGRAM - SURUM 2

clc;
clear;
close all;

% =========================================
% 1. KULLANICI PARAMETRELERI
% =========================================

T_dis = 5;           % Dis sicaklik (C)
H = 100;             % Isi kaybi katsayisi (W/C)
T_min = 17;          % Minimum sicaklik (C)

sabit_gecis_saati = 16;

sabit_gecis_dakika = ...
    (sabit_gecis_saati - 8)*60;

% =========================================
% 2. SABIT ZAMANLAYICI
% =========================================

sonuc_sabit = ev_simulasyonu( ...
    T_dis, H, sabit_gecis_dakika, T_min);

% =========================================
% 3. ADAPTIF OPTIMIZASYON
% =========================================

opt = optimizasyon(T_dis, H, T_min);

% =========================================
% 4. SONUCLARI YAZDIR
% =========================================

fprintf('\n=== AKILLI EV OPTIMIZASYONU ===\n');

fprintf('Dis sicaklik: %.0f C\n', T_dis);

fprintf('Isi kaybi katsayisi: %.0f W/C\n', H);

fprintf('Minimum sicaklik: %.0f C\n', T_min);

fprintf('\n--- SABIT ZAMANLAYICI ---\n');

fprintf('Gecis saati: 16:00\n');

fprintf('18.00 sicakligi: %.2f C\n', ...
    sonuc_sabit.son_sicaklik);

fprintf('Enerji: %.2f kWh\n', ...
    sonuc_sabit.enerji);

if sonuc_sabit.minimum_saglandi && ...
        sonuc_sabit.hedef_saglandi

    disp('Sabit plan: Kosullar saglandi.');

else

    disp('Sabit plan: Kosullar saglanmadi.');

end

% ADAPTIF SONUCLAR
fprintf('\n--- ADAPTIF PLANLAYICI ---\n');

fprintf('Denenen aday sayisi: %d\n', ...
    length(opt.adaylar));

fprintf('Uygun aday sayisi: %d\n', ...
    opt.uygun_sayisi);

if opt.bulundu

    toplam_dakika = 8*60 + opt.gecis_dakika;

    bas_saat = floor(toplam_dakika/60);

    bas_dakika = mod(toplam_dakika,60);

    fprintf('Optimum gecis: %02d:%02d\n', ...
        bas_saat, bas_dakika);

    fprintf('18.00 sicakligi: %.2f C\n', ...
        opt.sonuc.son_sicaklik);

    fprintf('Minimum sicaklik: %.2f C\n', ...
        opt.sonuc.minimum_sicaklik);

    fprintf('Enerji: %.2f kWh\n', ...
        opt.sonuc.enerji);

    enerji_farki = sonuc_sabit.enerji - ...
                   opt.sonuc.enerji;

    fprintf('Enerji farki (Sabit-Adaptif): %.2f kWh\n', ...
        enerji_farki);

else

    disp('Uygun adaptif plan bulunamadi.');

end

% =========================================
% 5. KARSILASTIRMA GRAFIKLERI
% =========================================

if opt.bulundu

    figure;

    % SICAKLIK GRAFIGI
    subplot(2,1,1);

    h1 = plot(sonuc_sabit.saat, ...
        sonuc_sabit.sicaklik, ...
        'r','LineWidth',2);

    hold on;

    h2 = plot(opt.sonuc.saat, ...
        opt.sonuc.sicaklik, ...
        'b','LineWidth',2);

    yline(21,'--k','Hedef: 21 C');

    yline(T_min,':k','Minimum Sicaklik');

    xlabel('Saat');
    ylabel('Sicaklik (C)');

    title('Sabit ve Adaptif Isitma Plani');

    legend([h1 h2], ...
        'Sabit 16.00', 'Adaptif', ...
        'Location','best');

    grid on;

    % ENERJI GRAFIGI
    subplot(2,1,2);

    bar([sonuc_sabit.enerji, ...
         opt.sonuc.enerji]);

    xticks([1 2]);

    xticklabels({'Sabit 16.00', 'Adaptif'});

    ylabel('Enerji (kWh)');

    title('Enerji Tuketimi Karsilastirmasi');

    grid on;

end
