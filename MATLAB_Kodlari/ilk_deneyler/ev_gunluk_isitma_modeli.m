
% ADIM 5: Gunluk Ev Isitma Simulasyonu

clc;
clear;
close all;

% 1. EVIN OZELLIKLERI
T_dis = 5;          % Dis sicaklik (C)
T_baslangic = 21;   % Sabah evin sicakligi
P = 3000;           % Isitici gucu (W)
H = 100;            % Isi kaybi katsayisi
C = 3000000;        % Isil kapasite

% 2. TERMOSTAT AYARLARI
T_alt = 20;
T_ust = 22;
T_hedef = 21;

% 3. GUNLUK ZAMAN PLANI
saat_baslangic = 8;
saat_bitis = 18;

% Isitmanin acilmasina izin verilen saat
isitma_baslangic = 16;

dt = 60;

sure = (saat_bitis - saat_baslangic) * 3600;

zaman = 0:dt:sure;

% Saat cinsinden zaman
saat = saat_baslangic + zaman / 3600;

% 4. DEGISKENLER
T = zeros(size(zaman));
T(1) = T_baslangic;

isitici_durumu = zeros(size(zaman));

isitici_acik = false;

% 5. SIMULASYON
for i = 1:length(zaman)-1

    % Saat 16.00'dan once isitici kapali
    if saat(i) < isitma_baslangic

        isitici_acik = false;

    else

        % Saat 16.00'dan sonra termostat aktif
        if T(i) <= T_alt
            isitici_acik = true;

        elseif T(i) >= T_ust
            isitici_acik = false;
        end

    end

    isitici_durumu(i) = double(isitici_acik);

    % Isi kaybi
    isi_kaybi = H * (T(i) - T_dis);

    % Net guc
    net_guc = P * isitici_durumu(i) - isi_kaybi;

    % Yeni sicaklik
    T(i+1) = T(i) + (net_guc / C) * dt;

end

isitici_durumu(end) = isitici_durumu(end-1);

% 6. ENERJI TUKETIMI
calisma_dakikasi = ...
    sum(isitici_durumu(1:end-1)) * dt / 60;

enerji_kWh = ...
    (P / 1000) * (calisma_dakikasi / 60);

% 7. GRAFIKLER
figure;

subplot(2,1,1);

plot(saat, T, 'b', 'LineWidth', 2);
hold on;

yline(T_hedef, '--g', 'Hedef: 21 C');
xline(isitma_baslangic, '--r', 'Isitma baslangici');

xlabel('Saat');
ylabel('Ev Sicakligi (C)');
title('08.00 - 18.00 Gunluk Sicaklik Degisimi');

grid on;

subplot(2,1,2);

stairs(saat, isitici_durumu, ...
    'LineWidth', 2);

xlabel('Saat');
ylabel('Isitici Durumu');
title('Gunluk Isitici Calisma Plani');

yticks([0 1]);
yticklabels({'Kapali','Acik'});
ylim([-0.2 1.2]);

grid on;

% 8. SONUCLAR
fprintf('Isitma baslangic saati: %.2f\n', ...
    isitma_baslangic);

fprintf('18.00 sicakligi: %.2f C\n', T(end));

fprintf('Hedef sicaklik: %.2f C\n', T_hedef);

fprintf('Isitici calisma suresi: %.0f dakika\n', ...
    calisma_dakikasi);

fprintf('Enerji tuketimi: %.2f kWh\n', enerji_kWh);

% 9. HEDEF KONTROLU
if T(end) >= T_hedef

    disp('Hedef sicakliga ulasildi.');

else

    disp('Hedef sicakliga ulasilamadi.');

end
