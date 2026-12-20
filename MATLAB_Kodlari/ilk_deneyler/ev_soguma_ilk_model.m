
% ADIM 3.2: Evin Soguma Simulasyonu

clc;
clear;
close all;

% 1. EVIN OZELLIKLERI
T_dis = 5;          % Dis sicaklik (C)
T_baslangic = 21;   % Ilk ic sicaklik (C)
P = 0;              % Isitici kapali (W)
H = 100;            % Isi kaybi katsayisi (W/C)
C = 3000000;        % Isil kapasite (J/C)

% 2. ZAMAN AYARLARI
dt = 60;                  % Zaman adimi: 60 saniye
sure = 4 * 3600;          % Toplam sure: 4 saat
zaman = 0:dt:sure;

% 3. SICAKLIK HESAPLAMASI
T = zeros(size(zaman));
T(1) = T_baslangic;

for i = 1:length(zaman)-1

    % Evin disariya kaybettigi isi gucu
    isi_kaybi = H * (T(i) - T_dis);

    % Isitici kapali oldugu icin net guc negatif
    net_guc = P - isi_kaybi;

    % Bir sonraki dakikanin sicakligini hesapla
    T(i+1) = T(i) + (net_guc / C) * dt;

end

% 4. GRAFIK
figure;

plot(zaman/3600, T, 'b', 'LineWidth', 2);
hold on;

yline(17, '--r', 'Referans: 17 C');

xlabel('Zaman (saat)');
ylabel('Ev sicakligi (C)');
title('Evin 4 Saatlik Soguma Simulasyonu');

grid on;

% 5. SONUCLAR
fprintf('Baslangic sicakligi: %.2f C\n', T(1));
fprintf('4 saat sonraki sicaklik: %.2f C\n', T(end));

sicaklik_dususu = T(1) - T(end);

fprintf('Toplam sicaklik dususu: %.2f C\n', ...
    sicaklik_dususu);
