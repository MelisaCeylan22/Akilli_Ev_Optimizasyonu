
% ADIM 12: Yalitim ve Adaptif Isitma Karsilastirmasi

clc;
clear;
close all;

% 1. DENEY PARAMETRELERI
T_dis = 5;

H_listesi = [70 100 130];
isimler = {'Iyi', 'Orta', 'Zayif'};

% Saat 08.00'den itibaren gecen dakika
sabit_baslangic = 480;  % Saat 16.00

% 5'er dakikalik aday saatler
adaylar = 0:5:600;

% 2. SONUC DIZILERI
n = length(H_listesi);

sabit_enerji = NaN(1,n);
adaptif_enerji = NaN(1,n);

sabit_son = NaN(1,n);
adaptif_son = NaN(1,n);

opt_dakika = NaN(1,n);

T_sabit = NaN(n,601);
T_adaptif = NaN(n,601);

% 3. YALITIM DENEYLERI
for s = 1:n

    H = H_listesi(s);

    % SABIT YONTEM: 16.00
    [Ts, Es] = evModeli(H,T_dis,sabit_baslangic);

    T_sabit(s,:) = Ts;
    sabit_enerji(s) = Es;
    sabit_son(s) = Ts(end);

    % ADAPTIF YONTEM
    en_iyi_enerji = Inf;

    for k = 1:length(adaylar)

        aday = adaylar(k);

        [Ta, Ea] = evModeli(H,T_dis,aday);

        % Minimum sicaklik kosulu
        min_uygun = min(Ta) >= 17;

        % Eve donus sicaklik hedefi
        hedef_uygun = Ta(end) >= 21 && ...
                      Ta(end) <= 22.1;

        if min_uygun && hedef_uygun && ...
                Ea < en_iyi_enerji

            en_iyi_enerji = Ea;

            adaptif_enerji(s) = Ea;
            adaptif_son(s) = Ta(end);
            opt_dakika(s) = aday;

            T_adaptif(s,:) = Ta;

        end
    end
end

% 4. SONUCLARI YAZDIR
fprintf('\n--- YALITIM VE ADAPTIF SISTEM ---\n');

for s = 1:n

    fprintf('\nYalitim: %s (H = %d)\n', ...
        isimler{s},H_listesi(s));

    fprintf('Sabit enerji: %.2f kWh\n', ...
        sabit_enerji(s));

    fprintf('Sabit 18.00 sicakligi: %.2f C\n', ...
        sabit_son(s));

    if isnan(opt_dakika(s))
        disp('Uygun adaptif plan bulunamadi.');
        continue;
    end

    toplam_dakika = 8*60 + opt_dakika(s);

    bas_saat = floor(toplam_dakika/60);
    bas_dak = mod(toplam_dakika,60);

    fprintf('Adaptif baslangic: %02d:%02d\n', ...
        bas_saat,bas_dak);

    fprintf('Adaptif enerji: %.2f kWh\n', ...
        adaptif_enerji(s));

    fprintf('Adaptif 18.00 sicakligi: %.2f C\n', ...
        adaptif_son(s));

    fark = sabit_enerji(s)-adaptif_enerji(s);

    fprintf('Enerji farki (Sabit-Adaptif): %.2f kWh\n', ...
        fark);

end

% 5. SICAKLIK GRAFIKLERI
saat = 8+(0:600)/60;

figure;

for s = 1:n

    subplot(3,1,s);

    plot(saat,T_sabit(s,:), ...
        'r','LineWidth',1.8);

    hold on;

    plot(saat,T_adaptif(s,:), ...
        'b','LineWidth',1.8);

    yline(21,'--k','Hedef 21 C');
    yline(17,':k','Minimum 17 C');

    xlabel('Saat');
    ylabel('Sicaklik (C)');

    title(sprintf('%s Yalitim (H=%d)', ...
        isimler{s},H_listesi(s)));

    legend('Sabit 16.00','Adaptif', ...
        'Location','best');

    grid on;
end

% 6. ENERJI KARSILASTIRMASI
figure;

enerji_verileri = [sabit_enerji(:), ...
                   adaptif_enerji(:)];

bar(1:n,enerji_verileri,'grouped');

set(gca,'XTick',1:n,'XTickLabel',isimler);

xlabel('Yalitim Duzeyi');
ylabel('Enerji (kWh)');

title('Yalitima Gore Sabit ve Adaptif Enerji');

legend('Sabit 16.00','Adaptif');
grid on;

% 7. EVIN MATEMATIKSEL SIMULASYONU
function [T,enerji] = evModeli(H,T_dis,gecis_dakika)

    P = 3000;
    C = 3000000;
    dt = 60;

    T = zeros(1,601);
    T(1) = 21;

    durum = zeros(1,600);
    isitici_acik = false;

    for i = 1:600

        % Mod secimi
        if (i-1) < gecis_dakika
            alt = 17.2;
            ust = 17.8;
        else
            alt = 20;
            ust = 22;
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

end
