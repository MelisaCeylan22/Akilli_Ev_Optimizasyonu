
% ADIM 7: Dis Sicakligin Optimum Saat Uzerindeki Etkisi

clc;
clear;
close all;

% 1. EVIN OZELLIKLERI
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

sure = (saat_bitis - saat_baslangic)*3600;

zaman = 0:dt:sure;
saat = saat_baslangic + zaman/3600;

% 4. DENEYECEGIMIZ DIS SICAKLIKLAR
T_dis_listesi = [0 5 10];

% 5. ADAY BASLANGIC ZAMANLARI
baslamalar = 0:5:600;

% 6. SONUCLARI SAKLAYACAGIMIZ DIZILER
n = length(T_dis_listesi);

opt_dakikalar = NaN(1,n);
opt_enerjiler = NaN(1,n);
opt_sicakliklar = NaN(1,n);

T_grafikler = NaN(n,length(zaman));

% 7. DIS SICAKLIK SENARYOLARI
for s = 1:n

    T_dis = T_dis_listesi(s);

    en_iyi_enerji = Inf;

    % Farkli baslangic saatlerini dene
    for k = 1:length(baslamalar)

        T = zeros(size(zaman));
        T(1) = T_baslangic;

        durum = zeros(size(zaman));
        isitici_acik = false;

        for i = 1:length(zaman)-1

            if (i-1) < baslamalar(k)

                isitici_acik = false;

            else

                if T(i) <= T_alt
                    isitici_acik = true;

                elseif T(i) >= T_ust
                    isitici_acik = false;
                end

            end

            durum(i) = double(isitici_acik);

            % Isi dengesi
            isi_kaybi = H*(T(i)-T_dis);

            net_guc = P*durum(i)-isi_kaybi;

            T(i+1) = T(i)+(net_guc/C)*dt;

        end

        % Enerji tuketimi
        enerji = sum(durum(1:end-1)) ...
                 *(P/1000)*(dt/3600);

        % Hedefi sagliyor mu?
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
fprintf('\n--- DIS SICAKLIK DENEYLERI ---\n');

for s = 1:n

    if isnan(opt_dakikalar(s))
        fprintf('%d C: Uygun plan bulunamadi.\n', ...
            T_dis_listesi(s));
        continue;
    end

    toplam_dakika = saat_baslangic*60 ...
                    + opt_dakikalar(s);

    bas_saat = floor(toplam_dakika/60);
    bas_dakika = mod(toplam_dakika,60);

    fprintf('\nDis sicaklik: %d C\n', ...
        T_dis_listesi(s));

    fprintf('Optimum saat: %02d:%02d\n', ...
        bas_saat, bas_dakika);

    fprintf('18.00 sicakligi: %.2f C\n', ...
        opt_sicakliklar(s));

    fprintf('Enerji: %.2f kWh\n', ...
        opt_enerjiler(s));

end

% 9. GRAFIKLER
figure;

subplot(2,1,1);
hold on;

etiketler = cell(1,n);

for s = 1:n

    plot(saat,T_grafikler(s,:), ...
        'LineWidth',2);

    etiketler{s} = sprintf('Dis: %d C', ...
        T_dis_listesi(s));

end

yline(T_hedef,'--k','Hedef: 21 C');

xlabel('Saat');
ylabel('Ev Sicakligi (C)');

title('Dis Sicakliga Gore Optimum Isitma Planlari');

legend(etiketler,'Location','best');
grid on;

subplot(2,1,2);

bar(T_dis_listesi,opt_enerjiler);

xlabel('Dis Sicaklik (C)');
ylabel('Enerji Tuketimi (kWh)');

title('Dis Sicakliga Gore Enerji Tuketimi');

grid on;
