
% ADIM 4: Termostatli Ev Isitma Simulasyonu

clc;
clear;
close all;

% 1. EVIN OZELLIKLERI
T_dis = 5;          % Dis sicaklik (C)
T_baslangic = 21;   % Baslangic sicakligi (C)
P = 3000;           % Isitici gucu (W)
H = 100;            % Isi kaybi katsayisi (W/C)
C = 3000000;        % Isil kapasite (J/C)

% 2. TERMOSTAT AYARLARI
T_alt = 20;         % Isitici acilma sicakligi
T_ust = 22;         % Isitici kapanma sicakligi

% 3. ZAMAN AYARLARI
dt = 60;                  % 1 dakika
sure = 4 * 3600;          % 4 saat
zaman = 0:dt:sure;

% 4. DEGISKENLER
T = zeros(size(zaman));
T(1) = T_baslangic;

isitici_durumu = zeros(size(zaman));

% Isitici baslangicta kapali
isitici_acik = false;

% 5. SIMULASYON
for i = 1:length(zaman)-1

    % Termostat kontrolu
    if T(i) <= T_alt
        isitici_acik = true;

    elseif T(i) >= T_ust
        isitici_acik = false;
    end

    % Isiticinin mevcut durumunu kaydet
    isitici_durumu(i) = double(isitici_acik);

    % Isi kaybini hesapla
    isi_kaybi = H * (T(i) - T_dis);

    % Isiticinin verdigi isi ve kayip
    net_guc = P * isitici_durumu(i) - isi_kaybi;

    % Yeni sicakligi hesapla
    T(i+1) = T(i) + (net_guc / C) * dt;

end

isitici_durumu(end) = isitici_durumu(end-1);

% 6. ENERJI TUKETIMI
calisma_dakikasi = sum(isitici_durumu(1:end-1)) * dt / 60;

enerji_kWh = (P / 1000) * (calisma_dakikasi / 60);

% 7. GRAFIKLER
figure;

% Birinci grafik: Ev sicakligi
subplot(2,1,1);

plot(zaman/3600, T, 'b', 'LineWidth', 2);
hold on;

yline(T_alt, '--r', 'Alt sinir: 20 C');
yline(T_ust, '--g', 'Ust sinir: 22 C');

xlabel('Zaman (saat)');
ylabel('Sicaklik (C)');
title('Termostat Kontrollu Ev Sicakligi');

grid on;

% Ikinci grafik: Isitici durumu
subplot(2,1,2);

stairs(zaman/3600, isitici_durumu, ...
    'LineWidth', 2);

xlabel('Zaman (saat)');
ylabel('Isitici Durumu');
title('Isiticinin Acilma ve Kapanma Zamanlari');

yticks([0 1]);
yticklabels({'Kapali', 'Acik'});
ylim([-0.2 1.2]);

grid on;

% 8. SONUCLAR
fprintf('Baslangic sicakligi: %.2f C\n', T(1));

fprintf('4 saat sonraki sicaklik: %.2f C\n', T(end));

fprintf('Minimum sicaklik: %.2f C\n', min(T));

fprintf('Maksimum sicaklik: %.2f C\n', max(T));

fprintf('Isitici calisma suresi: %.0f dakika\n', ...
    calisma_dakikasi);

fprintf('Enerji tuketimi: %.2f kWh\n', enerji_kWh);
