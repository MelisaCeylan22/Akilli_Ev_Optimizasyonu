%% AKILLI EV - SIMULINK MODELINI OLUSTUR VE CALISTIR
% Bu dosyayi MATLAB'da acip Run dugmesine basin.
% Simulink modeli (.slx) bu dosyanin bulundugu klasore kaydedilir.
% Yalnizca ilk asamadaki parametreleri degistirip tekrar calistirabilirsiniz.

clearvars;
clc;

%% 1) SENARYO PARAMETRELERI
P = 3000;                 % Isitici gucu (W)
C = 3000000;              % Isil kapasite (J/C)
H = 100;                  % Isi kaybi katsayisi (W/C)
T_dis = 10;                % Dis ortam sicakligi (C)
T_min = 17;               % Ekonomik mod minimum sicakligi (C)
T_baslangic = 21;        % Saat 08.00'de ic sicaklik (C)
gecis_dakika = 515;       % 08.00'den sonra dakika: 480 = 16.00

% Ornekler:
% T_dis = 0; gecis_dakika = 435;  % 0 C icin 15.15
% T_dis = 10; gecis_dakika = 515; % 10 C icin 16.35
% H = 70; gecis_dakika = 505;     % iyi yalitimda 16.25
% H = 130; gecis_dakika = 435;    % zayif yalitimda 15.15

%% 2) DOSYA KONUMU VE YENI MODELIN OLUSTURULMASI
model = 'akilli_ev_isitma_simulink';
bu_dosya = mfilename('fullpath');
if isempty(bu_dosya)
    kayit_klasoru = pwd;
else
    kayit_klasoru = fileparts(bu_dosya);
end
slx_yolu = fullfile(kayit_klasoru, [model '.slx']);

% Model varsa yeniden olusturmak yerine ac ve parametrelerini guncelle.
if bdIsLoaded(model)
    % Zaten yuklu.
elseif exist(slx_yolu, 'file')
    load_system(slx_yolu);
else
    new_system(model);

    % Sol ust: ekonomik ve konfor termostatlari.
    add_block('simulink/Math Operations/Gain', [model '/Eksi_T'], ...
        'Gain','-1','Position',[190 125 240 160]);
    add_block('simulink/Discontinuities/Relay', [model '/Ekonomik_Termostat'], ...
        'Position',[325 55 405 100]);
    add_block('simulink/Discontinuities/Relay', [model '/Konfor_Termostati'], ...
        'Position',[325 155 405 200]);
    add_block('simulink/Sources/Step', [model '/Konfor_Gecisi'], ...
        'InitialValue','0','FinalValue','1','Position',[320 255 405 290]);
    add_block('simulink/Signal Routing/Switch', [model '/Mod_Secimi'], ...
        'Criteria','u2 >= Threshold','Threshold','0.5', ...
        'Position',[500 115 550 200]);

    % Orta: isitici gucu ve isi dengesi.
    add_block('simulink/Math Operations/Gain', [model '/Isitici_P'], ...
        'Position',[615 140 690 175]);
    add_block('simulink/Sources/Constant', [model '/Dis_Hava'], ...
        'Position',[190 395 265 425]);
    add_block('simulink/Math Operations/Sum', [model '/Sicaklik_Farki'], ...
        'Inputs','+-','Position',[340 365 370 410]);
    add_block('simulink/Math Operations/Gain', [model '/Isi_Kaybi_H'], ...
        'Position',[460 365 535 400]);
    add_block('simulink/Math Operations/Sum', [model '/Net_Isi_Gucu'], ...
        'Inputs','+-','Position',[610 330 640 375]);
    add_block('simulink/Math Operations/Gain', [model '/Bir_Bolu_C'], ...
        'Position',[720 340 805 375]);
    add_block('simulink/Continuous/Integrator', [model '/Ic_Sicaklik'], ...
        'Position',[880 340 930 375]);

    % Sag: enerji hesabı ve sonuc grafigi.
    add_block('simulink/Math Operations/Gain', [model '/Guc_kWh_saniye'], ...
        'Position',[720 85 805 120]);
    add_block('simulink/Continuous/Integrator', [model '/Toplam_Enerji_kWh'], ...
        'InitialCondition','0','Position',[880 85 930 120]);
    add_block('simulink/Sinks/Scope', [model '/Sicaklik_Scope'], ...
        'Position',[1090 310 1140 350]);
    add_block('simulink/Sinks/Scope', [model '/Enerji_Scope'], ...
        'Position',[1090 70 1140 110]);
    add_block('simulink/Sinks/Scope', [model '/Isitici_Scope'], ...
        'Position',[720 210 770 245]);

    % Matlab'a ham verileri tasimak icin cikislar.
    add_block('simulink/Sinks/To Workspace', [model '/Sicaklik_Kaydi'], ...
        'VariableName','T_ev_log','SaveFormat','Timeseries', ...
        'Position',[1090 375 1190 410]);
    add_block('simulink/Sinks/To Workspace', [model '/Enerji_Kaydi'], ...
        'VariableName','Enerji_log','SaveFormat','Timeseries', ...
        'Position',[1090 135 1190 170]);
    add_block('simulink/Sinks/To Workspace', [model '/Isitici_Kaydi'], ...
        'VariableName','Isitici_log','SaveFormat','Timeseries', ...
        'Position',[810 210 910 245]);

    % Baglantilar: termostat ve konfor gecis zamanlayicisi.
    add_line(model,'Ic_Sicaklik/1','Eksi_T/1','autorouting','on');
    add_line(model,'Eksi_T/1','Ekonomik_Termostat/1','autorouting','on');
    add_line(model,'Eksi_T/1','Konfor_Termostati/1','autorouting','on');
    add_line(model,'Ekonomik_Termostat/1','Mod_Secimi/3','autorouting','on');
    add_line(model,'Konfor_Termostati/1','Mod_Secimi/1','autorouting','on');
    add_line(model,'Konfor_Gecisi/1','Mod_Secimi/2','autorouting','on');
    add_line(model,'Mod_Secimi/1','Isitici_P/1','autorouting','on');
    add_line(model,'Mod_Secimi/1','Guc_kWh_saniye/1','autorouting','on');
    add_line(model,'Mod_Secimi/1','Isitici_Scope/1','autorouting','on');
    add_line(model,'Mod_Secimi/1','Isitici_Kaydi/1','autorouting','on');

    % Baglantilar: C*dT/dt = P*u - H*(T - T_dis)
    add_line(model,'Ic_Sicaklik/1','Sicaklik_Farki/1','autorouting','on');
    add_line(model,'Dis_Hava/1','Sicaklik_Farki/2','autorouting','on');
    add_line(model,'Sicaklik_Farki/1','Isi_Kaybi_H/1','autorouting','on');
    add_line(model,'Isitici_P/1','Net_Isi_Gucu/1','autorouting','on');
    add_line(model,'Isi_Kaybi_H/1','Net_Isi_Gucu/2','autorouting','on');
    add_line(model,'Net_Isi_Gucu/1','Bir_Bolu_C/1','autorouting','on');
    add_line(model,'Bir_Bolu_C/1','Ic_Sicaklik/1','autorouting','on');
    add_line(model,'Ic_Sicaklik/1','Sicaklik_Scope/1','autorouting','on');
    add_line(model,'Ic_Sicaklik/1','Sicaklik_Kaydi/1','autorouting','on');

    % Baglantilar: toplam enerji (kWh).
    add_line(model,'Guc_kWh_saniye/1','Toplam_Enerji_kWh/1','autorouting','on');
    add_line(model,'Toplam_Enerji_kWh/1','Enerji_Scope/1','autorouting','on');
    add_line(model,'Toplam_Enerji_kWh/1','Enerji_Kaydi/1','autorouting','on');
end

%% 3) SENARYO DEGERLERINI BLOKLARA YAZ
set_param([model '/Dis_Hava'],'Value',num2str(T_dis,16));
set_param([model '/Isitici_P'],'Gain',num2str(P,16));
set_param([model '/Isi_Kaybi_H'],'Gain',num2str(H,16));
set_param([model '/Bir_Bolu_C'],'Gain',num2str(1/C,16));
set_param([model '/Ic_Sicaklik'],'InitialCondition',num2str(T_baslangic,16));
set_param([model '/Konfor_Gecisi'],'Time',num2str(60*gecis_dakika,16));
set_param([model '/Guc_kWh_saniye'],'Gain',num2str(P/3600000,16));

% Relay, -T sinyalini kullanir:
% Ekonomik mod: T <= T_min+0.2 ise AC, T >= T_min+0.8 ise KAPAT.
% Konfor modu: T <= 20 ise AC, T >= 22 ise KAPAT.
set_param([model '/Ekonomik_Termostat'], ...
    'OnSwitchValue',num2str(-(T_min+0.2),16), ...
    'OffSwitchValue',num2str(-(T_min+0.8),16), ...
    'OnOutputValue','1','OffOutputValue','0');
set_param([model '/Konfor_Termostati'], ...
    'OnSwitchValue','-20','OffSwitchValue','-22', ...
    'OnOutputValue','1','OffOutputValue','0');

% Sabah 08.00 = simulasyonun 0. saniyesi; aksam 18.00 = 36000 saniye.
% MATLAB'daki ayni sayisal yontem: sabit 60 saniye ve Euler (ode1).
set_param(model, 'SolverType','Fixed-step', ...
    'Solver','ode1','FixedStep','60','StartTime','0','StopTime','36000');

save_system(model,slx_yolu);
open_system(model);

%% 4) MODELI CALISTIR, KONTROL ET VE GRAFIK OLUSTUR
simSonuc = sim(model);
Tlog = simSonuc.get('T_ev_log');
Elog = simSonuc.get('Enerji_log');
Ulog = simSonuc.get('Isitici_log');

zaman = Tlog.Time;
sicaklik = squeeze(Tlog.Data);
enerji = squeeze(Elog.Data);
isitici = squeeze(Ulog.Data);

fprintf('\n--- SIMULINK SONUCU ---\n');
fprintf('Dis sicaklik: %.1f C | H: %.0f W/C | Minimum: %.1f C\n', ...
    T_dis,H,T_min);
fprintf('Konfor moduna gecis: %02d:%02d\n', ...
    8+floor(gecis_dakika/60), mod(gecis_dakika,60));
fprintf('18.00 ev sicakligi: %.2f C\n',sicaklik(end));
fprintf('Gun icindeki minimum: %.2f C\n',min(sicaklik));
fprintf('Toplam elektrik enerjisi: %.2f kWh\n',enerji(end));
fprintf('18.00 hedefi saglandi mi?: %d\n', ...
    (sicaklik(end)>=21 && sicaklik(end)<=22.1));

figure('Name','Simulink - Akilli Ev Sonuclari','Color','w');
subplot(2,1,1)
plot(8+zaman/3600,sicaklik,'b','LineWidth',1.8); hold on;
yline(T_min,'--','Minimum');
yline(21,'--','Hedef 21 C');
xline(8+gecis_dakika/60,':','Konfor gecisi');
grid on;
xlim([8 18]); xlabel('Saat'); ylabel('Ic sicaklik (C)');
title('Simulink - Ev sicakligi');
subplot(2,1,2)
stairs(8+zaman/3600,isitici,'LineWidth',1.3);
grid on; xlim([8 18]); ylim([-0.1 1.1]);
xlabel('Saat'); ylabel('Isitici acik / kapali');
title(sprintf('Isitici durumu | Toplam enerji: %.2f kWh',enerji(end)));

% Modu kaydedilen dosya yolunu goster.
fprintf('\nModel kaydedildi: %s\n',slx_yolu);
fprintf('Simulink penceresinde Sicaklik_Scope bloguna cift tiklayabilirsiniz.\n');

