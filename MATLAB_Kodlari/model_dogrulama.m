
% ADIM 14.3: Matematiksel Model Dogrulama

clc;
clear;
close all;

% 1. EV PARAMETRELERI
T_dis = 5;
P = 3000;
H = 100;
C = 3000000;

% 2. SIMULASYON SURESI
sure = 4 * 3600;     % 4 saat (saniye)

% 3. ZAMAN ADIMLARI
dt_listesi = [60 10 1];

% 4. IKI FARKLI DENEY
% Deney 1: Isitici kapali
% Deney 2: Isitici acik

baslangiclar = [21 17];
isitici_durumlari = [0 1];

deney_isimleri = {'SOGUMA', 'ISINMA'};

for s = 1:2

    T0 = baslangiclar(s);
    u = isitici_durumlari(s);

    fprintf('\n--- %s DENEYI ---\n', ...
        deney_isimleri{s});

    % ANALITIK COZUM
    T_denge = T_dis + (P*u/H);

    T_analitik = T_denge + ...
        (T0-T_denge)*exp(-H*sure/C);

    fprintf('Analitik sonuc: %.5f C\n', ...
        T_analitik);

    % SAYISAL COZUMLER
    for k = 1:length(dt_listesi)

        dt = dt_listesi(k);

        adim_sayisi = round(sure/dt);

        T = zeros(1,adim_sayisi+1);
        T(1) = T0;

        for i = 1:adim_sayisi

            isi_kaybi = H*(T(i)-T_dis);

            net_guc = P*u-isi_kaybi;

            T(i+1) = T(i)+(net_guc/C)*dt;

        end

        % Analitik ve sayisal sonuc farki
        hata = abs(T(end)-T_analitik);

        fprintf('\nZaman adimi: %d saniye\n',dt);

        fprintf('Sayisal sonuc: %.5f C\n',T(end));

        fprintf('Mutlak hata: %.6f C\n',hata);

    end

end
