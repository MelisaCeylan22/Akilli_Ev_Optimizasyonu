
% ADIM 13: Minimum Sicaklik Duyarlilik Analizi

clc;
clear;
close all;

% 1. EV PARAMETRELERI
T_dis = 5;
T_baslangic = 21;
P = 3000;
H = 100;
C = 3000000;

% 2. DENEYECEGIMIZ MINIMUM SICAKLIKLAR
T_min_listesi = [15 17 19];

% 3. KONFOR AYARLARI
T_konfor_alt = 20;
T_konfor_ust = 22;
T_hedef = 21;

% 4. ZAMAN AYARLARI
dt = 60;

saat_baslangic = 8;
saat_bitis = 18;

toplam_dakika = 600;
zaman = 0:dt:toplam_dakika*60;
saat = saat_baslangic + zaman/3600;

% 5. ADAY GECIS ZAMANLARI
adaylar = 0:5:600;

% 6. SONUC DEGISKENLERI
n = length(T_min_listesi);

opt_dakika = NaN(1,n);
opt_enerji = NaN(1,n);
opt_son = NaN(1,n);
gercek_min = NaN(1,n);

T_grafikler = NaN(n,length(zaman));

% 7. MINIMUM SICAKLIK DENEYLERI
for s = 1:n

    T_min = T_min_listesi(s);

    % Ekonomik modun termostat esikleri
    T_eko_alt = T_min + 0.2;
    T_eko_ust = T_min + 0.8;

    en_iyi_enerji = Inf;

    % Tum baslangic saatlerini dene
    for k = 1:length(adaylar)

        T = zeros(size(zaman));
        T(1) = T_baslangic;

        durum = zeros(1,length(zaman)-1);

        isitici_acik = false;

        % EV SIMULASYONU
        for i = 1:length(zaman)-1

            gecen_dakika = zaman(i)/60;

            % Ekonomik veya konfor modunu sec
            if gecen_dakika < adaylar(k)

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

            % Isi kaybi ve net guc
            isi_kaybi = H*(T(i)-T_dis);

            net_guc = P*durum(i)-isi_kaybi;

            % Yeni sicaklik
            T(i+1) = T(i)+(net_guc/C)*dt;

        end

        % Toplam enerji tuketimi
        enerji = sum(durum)*(P/1000)*(dt/3600);

        % Kosullari kontrol et
        minimum_uygun = min(T) >= T_min;

        hedef_uygun = T(end) >= T_hedef && ...
                      T(end) <= 22.1;

        % En dusuk enerjili uygun plani sec
        if minimum_uygun && hedef_uygun && ...
                enerji < en_iyi_enerji

            en_iyi_enerji = enerji;

            opt_dakika(s) = adaylar(k);
            opt_enerji(s) = enerji;

            opt_son(s) = T(end);
            gercek_min(s) = min(T);

            T_grafikler(s,:) = T;

        end

    end
end

% 8. SONUCLARI YAZDIR
fprintf('\n--- MINIMUM SICAKLIK ANALIZI ---\n');

for s = 1:n

    fprintf('\nMinimum sicaklik siniri: %d C\n', ...
        T_min_listesi(s));

    if isnan(opt_dakika(s))
        disp('Uygun plan bulunamadi.');
        continue;
    end

    dakika = saat_baslangic*60 + opt_dakika(s);

    bas_saat = floor(dakika/60);
    bas_dakika = mod(dakika,60);

    fprintf('Optimum gecis: %02d:%02d\n', ...
        bas_saat,bas_dakika);

    fprintf('Gercek minimum: %.2f C\n', ...
        gercek_min(s));

    fprintf('18.00 sicakligi: %.2f C\n', ...
        opt_son(s));

    fprintf('Toplam enerji: %.2f kWh\n', ...
        opt_enerji(s));

end

% 9. GRAFIKLER
figure;

% Grafik 1: Sicaklik degisimi
subplot(3,1,1);
hold on;

for s = 1:n

    plot(saat,T_grafikler(s,:), ...
        'LineWidth',1.8);

end

yline(21,'--k','Hedef: 21 C');

xlabel('Saat');
ylabel('Sicaklik (C)');

title('Minimum Sicakliklara Gore Isitma Planlari');

legend('Minimum 15 C','Minimum 17 C', ...
       'Minimum 19 C','Location','best');

grid on;

% Grafik 2: Enerji tuketimi
subplot(3,1,2);

bar(T_min_listesi,opt_enerji);

xlabel('Minimum Sicaklik (C)');
ylabel('Enerji (kWh)');

title('Minimum Sicakligin Enerjiye Etkisi');

grid on;

% Grafik 3: Optimum gecis saati
subplot(3,1,3);

opt_saat = saat_baslangic + opt_dakika/60;

bar(T_min_listesi,opt_saat);

xlabel('Minimum Sicaklik (C)');
ylabel('Gecis Saati');

title('Minimum Sicakliga Gore Optimum Gecis');

ylim([8 18]);
yticks(8:2:18);

grid on;
