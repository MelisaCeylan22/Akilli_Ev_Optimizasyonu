
% ADIM 10: Adaptif On Isitma Optimizasyonu

clc;
clear;
close all;

% 1. EV PARAMETRELERI
T_baslangic = 21;
P = 3000;
H = 100;
C = 3000000;

% 2. SICAKLIK SINIRLARI
T_min = 17;

T_eko_alt = 17.2;
T_eko_ust = 17.8;

T_konfor_alt = 20;
T_konfor_ust = 22;
T_hedef = 21;

% 3. ZAMAN
dt = 60;
saat_baslangic = 8;
saat_bitis = 18;

zaman = 0:dt:10*3600;
saat = saat_baslangic + zaman/3600;

% 4. DIS SICAKLIK SENARYOLARI
T_dis_listesi = [0 5 10];

% 5. BASLANGIC SAATI ADAYLARI
% 08.00-18.00 arasi 5'er dakika
baslamalar = 0:5:600;

sabit_dakika = 480;  % Saat 16.00

% 6. SONUC DEGISKENLERI
n = length(T_dis_listesi);

opt_dakika = NaN(1,n);
opt_enerji = NaN(1,n);
opt_son = NaN(1,n);

sabit_enerji = NaN(1,n);
sabit_son = NaN(1,n);

T_opt = NaN(n,length(zaman));
T_sabit = NaN(n,length(zaman));

% 7. OPTIMIZASYON
for s = 1:n

    T_dis = T_dis_listesi(s);
    en_iyi_enerji = Inf;

    for k = 1:length(baslamalar)

        T = zeros(size(zaman));
        T(1) = T_baslangic;

        durum = zeros(1,length(zaman)-1);
        isitici_acik = false;

        for i = 1:length(zaman)-1

            gecen_dakika = zaman(i)/60;

            % Ekonomik mod
            if gecen_dakika < baslamalar(k)

                alt = T_eko_alt;
                ust = T_eko_ust;

            % Konfor modu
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

            % Isi dengesi
            isi_kaybi = H*(T(i)-T_dis);

            net_guc = P*durum(i)-isi_kaybi;

            T(i+1) = T(i)+(net_guc/C)*dt;

        end

        % Toplam enerji
        enerji = sum(durum)*(P/1000)*(dt/3600);

        % Sabit 16.00 planini kaydet
        if baslamalar(k) == sabit_dakika

            sabit_enerji(s) = enerji;
            sabit_son(s) = T(end);
            T_sabit(s,:) = T;

        end

        % Optimum plan icin kosullar
        minimum_saglandi = min(T) >= T_min;

        hedef_saglandi = ...
            T(end) >= T_hedef && T(end) <= 22.1;

        if minimum_saglandi && hedef_saglandi ...
                && enerji < en_iyi_enerji

            en_iyi_enerji = enerji;

            opt_dakika(s) = baslamalar(k);
            opt_enerji(s) = enerji;
            opt_son(s) = T(end);

            T_opt(s,:) = T;

        end

    end
end

% 8. SONUCLAR
fprintf('\n--- ADAPTIF OPTIMIZASYON ---\n');

for s = 1:n

    fprintf('\nDIS SICAKLIK: %d C\n', ...
        T_dis_listesi(s));

    fprintf('Sabit 16.00 sicakligi: %.2f C\n', ...
        sabit_son(s));

    fprintf('Sabit enerji: %.2f kWh\n', ...
        sabit_enerji(s));

    if sabit_son(s) >= T_hedef
        disp('Sabit plan: Hedef saglandi.');
    else
        disp('Sabit plan: Hedef saglanmadi.');
    end

    if isnan(opt_dakika(s))
        disp('Uygun optimum plan bulunamadi.');
        continue;
    end

    toplam_dakika = ...
        saat_baslangic*60 + opt_dakika(s);

    bas_saat = floor(toplam_dakika/60);
    bas_dak = mod(toplam_dakika,60);

    fprintf('Optimum gecis saati: %02d:%02d\n', ...
        bas_saat, bas_dak);

    fprintf('Optimum 18.00 sicakligi: %.2f C\n', ...
        opt_son(s));

    fprintf('Optimum enerji: %.2f kWh\n', ...
        opt_enerji(s));

end

% 9. SICAKLIK GRAFIKLERI
figure;

for s = 1:n

    subplot(3,1,s);

    plot(saat,T_sabit(s,:), ...
        'r','LineWidth',1.8);

    hold on;

    plot(saat,T_opt(s,:), ...
        'b','LineWidth',1.8);

    yline(T_hedef,'--k','Hedef: 21 C');
    yline(T_min,':k','Minimum: 17 C');

    xlabel('Saat');
    ylabel('Sicaklik (C)');

    title(sprintf('Dis Sicaklik: %d C', ...
        T_dis_listesi(s)));

    legend('Sabit 16.00','Adaptif', ...
        'Location','best');

    grid on;

end

% 10. ENERJI KARSILASTIRMASI
figure;

bar(T_dis_listesi, ...
    [sabit_enerji(:),opt_enerji(:)], ...
    'grouped');

xlabel('Dis Sicaklik (C)');
ylabel('Enerji (kWh)');

title('Sabit ve Adaptif Plan Enerji Karsilastirmasi');

legend('Sabit 16.00','Adaptif', ...
    'Location','best');

grid on;
