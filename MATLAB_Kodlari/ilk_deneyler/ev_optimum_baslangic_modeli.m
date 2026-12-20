
% ADIM 6: Optimum On Isitma Saatinin Belirlenmesi

clc;
clear;
close all;

% 1. EVIN OZELLIKLERI
T_dis = 5;
T_baslangic = 21;
P = 3000;
H = 100;
C = 3000000;

% 2. TERMOSTAT AYARLARI
T_alt = 20;
T_ust = 22;
T_hedef = 21;

% 3. ZAMAN AYARLARI
dt = 60;
saat_baslangic = 8;
saat_bitis = 18;

sure = (saat_bitis - saat_baslangic) * 3600;
zaman = 0:dt:sure;
saat = saat_baslangic + zaman/3600;

% 4. ADAY BASLANGIC ZAMANLARI
% 08.00 ile 18.00 arasini 5'er dakika dene
baslamalar = 0:5:600;

son_sicaklik = zeros(size(baslamalar));
enerjiler = zeros(size(baslamalar));

tum_sicakliklar = zeros(length(baslamalar), ...
                        length(zaman));

% 5. HER BASLANGIC SAATINI DENE
for k = 1:length(baslamalar)

    T = zeros(size(zaman));
    T(1) = T_baslangic;

    durum = zeros(size(zaman));
    isitici_acik = false;

    for i = 1:length(zaman)-1

        % Planlanan saatten once isitici kapali
        if (i-1) < baslamalar(k)

            isitici_acik = false;

        else

            % Planlanan saatten sonra termostat aktif
            if T(i) <= T_alt
                isitici_acik = true;

            elseif T(i) >= T_ust
                isitici_acik = false;
            end

        end

        durum(i) = double(isitici_acik);

        % Isi dengesi
        isi_kaybi = H * (T(i) - T_dis);
        net_guc = P * durum(i) - isi_kaybi;

        T(i+1) = T(i) + (net_guc/C)*dt;

    end

    % Deney sonucunu kaydet
    son_sicaklik(k) = T(end);

    enerjiler(k) = sum(durum(1:end-1)) ...
                   * (P/1000) * (dt/3600);

    tum_sicakliklar(k,:) = T;

end

% 6. HEDEFI SAGLAYAN SAATLERI BUL
% Sayisal hesaplama icin 0.1 C ust tolerans
uygun = find(son_sicaklik >= T_hedef & ...
             son_sicaklik <= T_ust + 0.1);

if isempty(uygun)
    error('Hedefi saglayan baslangic saati bulunamadi.');
end

% 7. EN AZ ENERJI HARCAYAN SECENEGI BUL
[enerji_opt, konum] = min(enerjiler(uygun));

en_iyi_index = uygun(konum);
en_iyi_dakika = baslamalar(en_iyi_index);

opt_saat = saat_baslangic*60 + en_iyi_dakika;
opt_saat_h = floor(opt_saat/60);
opt_saat_m = mod(opt_saat,60);

% 8. SABIT 16.00 PLANIYLA KARSILASTIR
sabit_dakika = (16 - saat_baslangic)*60;
sabit_index = find(baslamalar == sabit_dakika);

% 9. SONUCLAR
fprintf('\n--- OPTIMIZASYON SONUCLARI ---\n');

fprintf('En uygun baslangic: %02d:%02d\n', ...
        opt_saat_h, opt_saat_m);

fprintf('18.00 sicakligi: %.2f C\n', ...
        son_sicaklik(en_iyi_index));

fprintf('Optimum enerji: %.2f kWh\n', enerji_opt);

fprintf('\n--- SABIT 16.00 PLANI ---\n');

fprintf('18.00 sicakligi: %.2f C\n', ...
        son_sicaklik(sabit_index));

fprintf('Enerji: %.2f kWh\n', ...
        enerjiler(sabit_index));

% 10. GRAFIKLER
figure;

subplot(2,1,1);

h1 = plot(saat, ...
    tum_sicakliklar(sabit_index,:), ...
    'r', 'LineWidth', 2);

hold on;

h2 = plot(saat, ...
    tum_sicakliklar(en_iyi_index,:), ...
    'b', 'LineWidth', 2);

yline(T_hedef,'--k','Hedef: 21 C');

xlabel('Saat');
ylabel('Ev Sicakligi (C)');
title('Sabit ve Optimum Baslangic Karsilastirmasi');

legend([h1 h2], ...
    'Sabit 16.00', 'Optimum Plan', ...
    'Location','best');

grid on;

subplot(2,1,2);

bar([enerjiler(sabit_index), enerji_opt]);

set(gca,'XTickLabel', ...
    {'Sabit 16.00', 'Optimum Plan'});

ylabel('Enerji (kWh)');
title('Enerji Tuketimlerinin Karsilastirilmasi');

grid on;
