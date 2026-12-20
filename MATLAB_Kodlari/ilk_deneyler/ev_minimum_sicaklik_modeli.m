
% ADIM 9: Minimum Sicaklik Kontrollu Ev Modeli

clc;
clear;
close all;

% 1. EVIN OZELLIKLERI
T_dis = 5;
T_baslangic = 21;
P = 3000;
H = 100;
C = 3000000;

% 2. SICAKLIK SINIRLARI
T_min = 17;         % Ev bosken minimum sicaklik

T_eko_alt = 17.2;   % Ekonomik mod acilma esigi
T_eko_ust = 17.8;   % Ekonomik mod kapanma esigi

T_konfor_alt = 20;  % Konfor modu acilma esigi
T_konfor_ust = 22;  % Konfor modu kapanma esigi

T_hedef = 21;

% 3. ZAMAN AYARLARI
dt = 60;

saat_baslangic = 8;
saat_bitis = 18;

% Konfor moduna gecis saati
konfor_baslangic = 16;

sure = (saat_bitis - saat_baslangic)*3600;

zaman = 0:dt:sure;
saat = saat_baslangic + zaman/3600;

% 4. DEGISKENLER
T = zeros(size(zaman));
T(1) = T_baslangic;

durum = zeros(1,length(zaman)-1);
isitici_acik = false;

% 5. SIMULASYON
for i = 1:length(zaman)-1

    if saat(i) < konfor_baslangic

        % EKONOMIK MOD
        if T(i) <= T_eko_alt
            isitici_acik = true;

        elseif T(i) >= T_eko_ust
            isitici_acik = false;
        end

    else

        % KONFOR MODU
        if T(i) <= T_konfor_alt
            isitici_acik = true;

        elseif T(i) >= T_konfor_ust
            isitici_acik = false;
        end

    end

    % Isitici durumunu kaydet
    durum(i) = double(isitici_acik);

    % Isi dengesi
    isi_kaybi = H*(T(i)-T_dis);

    net_guc = P*durum(i)-isi_kaybi;

    % Yeni sicaklik
    T(i+1) = T(i)+(net_guc/C)*dt;

end

% 6. ENERJI TUKETIMI
enerji_kWh = sum(durum)*(P/1000)*(dt/3600);

% Ekonomik ve konfor modundaki enerji
eko_indeks = saat(1:end-1) < konfor_baslangic;

enerji_eko = sum(durum(eko_indeks)) ...
             *(P/1000)*(dt/3600);

enerji_konfor = sum(durum(~eko_indeks)) ...
                *(P/1000)*(dt/3600);

% 7. SICAKLIK KONTROLU
min_sicaklik = min(T);

if min_sicaklik >= T_min
    min_kosul = 'Saglandi';
else
    min_kosul = 'Saglanmadi';
end

if T(end) >= T_hedef
    hedef_kosul = 'Saglandi';
else
    hedef_kosul = 'Saglanmadi';
end

% 8. GRAFIKLER
figure;

subplot(2,1,1);

plot(saat,T,'b','LineWidth',2);
hold on;

yline(T_min,'--r','Minimum: 17 C');
yline(T_hedef,'--g','Hedef: 21 C');

xline(konfor_baslangic,'--k', ...
    'Konfor moduna gecis');

xlabel('Saat');
ylabel('Ev Sicakligi (C)');
title('Ekonomik ve Konfor Modlu Ev Modeli');

grid on;

subplot(2,1,2);

durum_grafik = [durum durum(end)];

stairs(saat,durum_grafik,'LineWidth',2);

xline(konfor_baslangic,'--k', ...
    'Konfor moduna gecis');

xlabel('Saat');
ylabel('Isitici Durumu');

yticks([0 1]);
yticklabels({'Kapali','Acik'});
ylim([-0.2 1.2]);

title('Isiticinin Calisma Durumu');

grid on;

% 9. SONUCLAR
fprintf('\n--- MINIMUM SICAKLIK DENEYI ---\n');

fprintf('Konfor moduna gecis: %.2f\n', ...
    konfor_baslangic);

fprintf('Minimum sicaklik: %.2f C\n', ...
    min_sicaklik);

fprintf('18.00 sicakligi: %.2f C\n',T(end));

fprintf('Ekonomik mod enerjisi: %.2f kWh\n', ...
    enerji_eko);

fprintf('Konfor modu enerjisi: %.2f kWh\n', ...
    enerji_konfor);

fprintf('Toplam enerji: %.2f kWh\n',enerji_kWh);

fprintf('Minimum sicaklik kosulu: %s\n', ...
    min_kosul);

fprintf('21 C hedefi: %s\n',hedef_kosul);
