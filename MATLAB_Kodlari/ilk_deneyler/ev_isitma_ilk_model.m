
% ADIM 3: Evin isinma simulasyonu

clc;
clear;
close all;

% 1. EVIN OZELLIKLERI
T_dis = 5;          % Dis sicaklik (C)
T_baslangic = 17;   % Ilk ic sicaklik (C)
P = 3000;           % Isitici gucu (W)
H = 100;            % Isi kaybi katsayisi (W/C)
C = 3000000;        % Isil kapasite (J/C)

% 2. ZAMAN AYARLARI
dt = 60;                  % 60 saniye
sure = 4 * 3600;          % 4 saat
zaman = 0:dt:sure;

% 3. SICAKLIK HESAPLAMASI
T = zeros(size(zaman));
T(1) = T_baslangic;

for i = 1:length(zaman)-1
    isi_kaybi = H * (T(i) - T_dis);
    net_guc = P - isi_kaybi;
    T(i+1) = T(i) + (net_guc / C) * dt;
end

% 4. GRAFIK
figure;
plot(zaman/3600, T, 'LineWidth', 2);
hold on;
yline(21, '--', 'Hedef: 21 C');
xlabel('Zaman (saat)');
ylabel('Ev sicakligi (C)');
title('Evin 4 Saatlik Isinma Simulasyonu');
grid on;

% 5. SONUCLAR
fprintf('4 saat sonraki sicaklik: %.2f C\n', T(end));

hedef_index = find(T >= 21, 1);

if ~isempty(hedef_index)
    fprintf('21 C hedefine ulasma: %.0f dakika\n', ...
        zaman(hedef_index)/60);
else
    disp('4 saat icinde hedefe ulasilamadi.');
end
