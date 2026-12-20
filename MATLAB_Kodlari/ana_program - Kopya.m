
% AKILLI EV ON ISITMA OPTIMIZASYONU
% ANA PROGRAM - ILK SURUM

clc;
clear;
close all;

% 1. KULLANICI PARAMETRELERI

T_dis = 5;           % Dis sicaklik (C)
H = 100;             % Isi kaybi katsayisi (W/C)
T_min = 17;          % Minimum ev sicakligi (C)

gecis_saati = 16;    % Konfor moduna gecis

% 2. SAATI DAKIKAYA CEVIR
% Simulasyon saat 08.00'de basliyor.

gecis_dakika = (gecis_saati-8)*60;

% 3. EV SIMULASYONUNU CALISTIR

sonuc = ev_simulasyonu( ...
    T_dis, H, gecis_dakika, T_min);

% 4. SONUCLARI YAZDIR

fprintf('\n--- AKILLI EV SIMULASYONU ---\n');

fprintf('Dis sicaklik: %.0f C\n', T_dis);
fprintf('Isi kaybi katsayisi: %.0f W/C\n', H);

fprintf('Konfor moduna gecis: %.2f\n', ...
    gecis_saati);

fprintf('Minimum sicaklik: %.2f C\n', ...
    sonuc.minimum_sicaklik);

fprintf('18.00 sicakligi: %.2f C\n', ...
    sonuc.son_sicaklik);

fprintf('Enerji tuketimi: %.2f kWh\n', ...
    sonuc.enerji);

% 5. HEDEF KONTROLU

if sonuc.minimum_saglandi
    disp('Minimum sicaklik kosulu: Saglandi');
else
    disp('Minimum sicaklik kosulu: Saglanmadi');
end

if sonuc.hedef_saglandi
    disp('21 C hedefi: Saglandi');
else
    disp('21 C hedefi: Saglanmadi');
end

% 6. GRAFIKLER

figure;

% SICAKLIK GRAFIGI
subplot(2,1,1);

plot(sonuc.saat, sonuc.sicaklik, ...
    'b', 'LineWidth',2);

hold on;

yline(T_min,'--r','Minimum Sicaklik');
yline(21,'--g','Hedef: 21 C');

xline(gecis_saati,'--k','Konfor Modu');

xlabel('Saat');
ylabel('Sicaklik (C)');

title('Akilli Ev Sicaklik Simulasyonu');
grid on;

% ISITICI DURUM GRAFIGI
subplot(2,1,2);

durum_grafik = [sonuc.isitici_durumu, ...
                sonuc.isitici_durumu(end)];

stairs(sonuc.saat, durum_grafik, ...
    'LineWidth',2);

hold on;
xline(gecis_saati,'--k','Konfor Modu');

xlabel('Saat');
ylabel('Isitici Durumu');

yticks([0 1]);
yticklabels({'Kapali','Acik'});
ylim([-0.2 1.2]);

title('Isiticinin Calisma Durumu');
grid on;
