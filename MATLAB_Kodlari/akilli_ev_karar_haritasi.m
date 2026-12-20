%% AKILLI EV - 2 BOYUTLU OPTIMIZASYON KARAR HARITASI
% MATLAB kodlarinizi / Simulink modelinizi degistirmez.
% Tek basina calisir. 5 dis sicaklik x 5 yalitim = 25 senaryo;
% her senaryo icin 121 konfor gecis saati (5 dakika araliklarla).
% Model: C*dT/dt = P*u-H*(T-T_dis), Euler dt=60 s
%
% NOT: Bunlar fiziksel model uzerinde hesaplanan simulasyon sonuclaridir.

clearvars;
clc;

%% PARAMETRELER
P = 3000;                 % W
C = 3000000;              % J / derece C
T_min = 17;              % Ekonomik mod minimumu
T_baslangic = 21;         % Sabah 08.00'deki sicaklik
T_dis_listesi = [-5 0 5 10 15];
H_listesi = [70 85 100 115 130];
sabit_gecis = 480;        % Saat 16.00; 08.00'den itibaren dakika
adaylar = 0:5:600;        % 121 aday

nH = numel(H_listesi);
nD = numel(T_dis_listesi);
opt_dakika = NaN(nH,nD);
opt_enerji = NaN(nH,nD);
sabit_uygun = false(nH,nD);
sabit_son = NaN(nH,nD);
uygun_adet = zeros(nH,nD);

%% 25 SENARYONUN OPTIMIZASYONU
fprintf('\nAKILLI EV - 2 BOYUTLU KARAR HARITASI\n');
fprintf('Senaryolar: %d | Her birinde %d aday gecis\n', nH*nD, numel(adaylar));

for i = 1:nH
    for j = 1:nD
        H = H_listesi(i);
        T_dis = T_dis_listesi(j);
        [T_sabit, ~, ~, ~] = yerel_ev_sim(T_dis,H,sabit_gecis,P,C,T_min,T_baslangic);
        sabit_son(i,j) = T_sabit(end);
        sabit_uygun(i,j) = (min(T_sabit)>=T_min-1e-8) && ...
                             (T_sabit(end)>=21) && (T_sabit(end)<=22.1);

        en_iyi_enerji = inf;
        en_iyi_dakika = NaN;
        sayac = 0;
        for gecis = adaylar
            [T, ~, E, ~] = yerel_ev_sim(T_dis,H,gecis,P,C,T_min,T_baslangic);
            uygun = (min(T)>=T_min-1e-8) && ...
                    (T(end)>=21) && (T(end)<=22.1);
            if uygun
                sayac = sayac + 1;
                if E < en_iyi_enerji-1e-9
                    en_iyi_enerji = E;
                    en_iyi_dakika = gecis;
                end
            end
        end
        uygun_adet(i,j) = sayac;
        if ~isnan(en_iyi_dakika)
            opt_dakika(i,j) = en_iyi_dakika;
            opt_enerji(i,j) = en_iyi_enerji;
        end
    end
end

% 5 C ve H=100 icin daha onceki MATLAB sonucuna esit olmali.
i5 = find(H_listesi==100,1);
j5 = find(T_dis_listesi==5,1);
assert(opt_dakika(i5,j5)==480 && abs(opt_enerji(i5,j5)-13.20)<0.001, ...
    'Referans test basarisiz! MATLAB modelinizle ayarlari kontrol edin.');

%% DORT PANOLU BILIMSEL GOSTERGE PANELI
fig = figure('Name','AKILLI EV | OPTIMUM KARAR HARITASI', ...
    'Color',[0.07 0.10 0.16],'Position',[70 70 1480 850]);
ana = tiledlayout(fig,2,2,'TileSpacing','compact','Padding','compact');
ana.Title.String = 'AKILLI EV | SICAKLIK - YALITIM KARAR HARITASI';
ana.Title.Color = [0.95 0.97 1];
ana.Title.FontSize = 17;
ana.Title.FontWeight = 'bold';

% 1 - Optimum gecis saati haritasi
ax1 = nexttile(ana,1);
im1 = imagesc(ax1,1:nD,1:nH,8+opt_dakika/60);
set(im1,'AlphaData',~isnan(opt_dakika));
colormap(ax1,parula(128));
set(ax1,'CLim',[11 18],'Color',[0.36 0.29 0.36]);
karar_eksen_stili(ax1,T_dis_listesi,H_listesi);
title(ax1,'1 | Optimum konfor gecis saati','Color','w','FontWeight','bold');
cb1 = colorbar(ax1); cb1.Color = [0.9 0.9 0.95];
cb1.Label.String = 'Saat (ondalik)';
for i=1:nH
    for j=1:nD
        dakika = opt_dakika(i,j);
        if isnan(dakika)
            s = 'YOK';
        else
            s = sprintf('%02d:%02d',8+floor(dakika/60),mod(dakika,60));
        end
        text(ax1,j,i,s,'HorizontalAlignment','center', ...
            'FontSize',10,'FontWeight','bold','Color',[1 1 1]);
    end
end

% 2 - Sabit 16:00 hedefi saglayabiliyor mu?
ax2 = nexttile(ana,2);
imagesc(ax2,1:nD,1:nH,double(sabit_uygun));
colormap(ax2,[0.72 0.24 0.31; 0.17 0.59 0.40]);
set(ax2,'CLim',[-0.5 1.5]);
karar_eksen_stili(ax2,T_dis_listesi,H_listesi);
title(ax2,'2 | Sabit 16:00 hedefi karsiliyor mu?','Color','w','FontWeight','bold');
for i=1:nH
    for j=1:nD
        if sabit_uygun(i,j), s='EVET'; else, s='HAYIR'; end
        text(ax2,j,i,s,'HorizontalAlignment','center', ...
            'FontSize',10,'FontWeight','bold','Color','w');
    end
end

% 3 - Adaptif planda tuketim haritasi
ax3 = nexttile(ana,3);
im3 = imagesc(ax3,1:nD,1:nH,opt_enerji);
set(im3,'AlphaData',~isnan(opt_enerji));
colormap(ax3,parula(128));
set(ax3,'Color',[0.36 0.29 0.36]);
karar_eksen_stili(ax3,T_dis_listesi,H_listesi);
title(ax3,'3 | Adaptif plan: toplam enerji (kWh)','Color','w','FontWeight','bold');
cb3 = colorbar(ax3); cb3.Color = [0.9 0.9 0.95];
cb3.Label.String='kWh';
for i=1:nH
    for j=1:nD
        if isnan(opt_enerji(i,j))
            s='YOK';
        else
            s=sprintf('%.1f',opt_enerji(i,j));
        end
        text(ax3,j,i,s,'HorizontalAlignment','center', ...
            'FontSize',10,'FontWeight','bold','Color',[1 1 1]);
    end
end

% 4 - Ornek olay: 0 C ve H=100. Sabit / adaptif karsilastirmasi
ax4 = nexttile(ana,4);
sec_T_dis = 0;
sec_H = 100;
i0 = find(H_listesi==sec_H,1);
j0 = find(T_dis_listesi==sec_T_dis,1);
sec_gecis = opt_dakika(i0,j0);
[T_f,~,E_f,saatler] = yerel_ev_sim(sec_T_dis,sec_H,sabit_gecis,P,C,T_min,T_baslangic);
[T_a,~,E_a,~] = yerel_ev_sim(sec_T_dis,sec_H,sec_gecis,P,C,T_min,T_baslangic);
plot(ax4,saatler,T_f,'LineWidth',2.3,'Color',[0.94 0.53 0.34]); hold(ax4,'on');
plot(ax4,saatler,T_a,'LineWidth',2.3,'Color',[0.35 0.77 0.99]);
yline(ax4,21,':','Hedef: 21 C','Color',[0.8 0.95 0.85]);
yline(ax4,T_min,':','Min: 17 C','Color',[0.9 0.9 0.9]);
xlim(ax4,[8 18]); ylim(ax4,[16.5 22.5]);
set(ax4,'Color',[0.10 0.14 0.22], 'XColor',[0.9 0.9 0.95], ...
    'YColor',[0.9 0.9 0.95],'GridColor',[0.3 0.36 0.44], ...
    'FontSize',10);
grid(ax4,'on');
xlabel(ax4,'Saat','Color','w');
ylabel(ax4,'Ic sicaklik (C)','Color','w');
title(ax4,sprintf('4 | Ornek: 0 C, H=100 | %s vs %s', ...
    'Sabit 16:00','Adaptif 15:15'),'Color','w','FontWeight','bold');
lg = legend(ax4, ...
    sprintf('Sabit: %.2f C, %.2f kWh',T_f(end),E_f), ...
    sprintf('Adaptif: %.2f C, %.2f kWh',T_a(end),E_a), ...
    'Location','southeast');
lg.TextColor=[1 1 1]; lg.Color=[0.11 0.15 0.23];

%% KAYIT VE KOMUT PENCERESI OZETI
script_yolu = mfilename('fullpath');
if isempty(script_yolu), kayit_klasoru=pwd;
else, kayit_klasoru=fileparts(script_yolu); end
png_yolu = fullfile(kayit_klasoru,'akilli_ev_karar_haritasi.png');
try
    exportgraphics(fig,png_yolu,'Resolution',170);
catch
    saveas(fig,png_yolu);
end

fprintf('\n--- KONTROL ---\n');
fprintf('5 C, H=100 -> Optimum %02d:%02d; Enerji %.2f kWh\n', ...
    8+floor(opt_dakika(i5,j5)/60),mod(opt_dakika(i5,j5),60),opt_enerji(i5,j5));
fprintf('0 C, H=100 -> Sabit: %.2f C / %.2f kWh; Adaptif: %.2f C / %.2f kWh\n', ...
    T_f(end),E_f,T_a(end),E_a);
fprintf('Toplam senaryo: %d; Uygun plan bulunmayan senaryo: %d\n', ...
    nH*nD,sum(isnan(opt_dakika(:))));
fprintf('Dashboard kaydedildi: %s\n',png_yolu);
fprintf('NOT: YOK = Bu parametrelerdeki 121 aday arasinda tum kosullari saglayan plan bulunamadi.\n');

%% YEREL FONKSIYONLAR
function [T,u,E,saat] = yerel_ev_sim(T_dis,H,gecis_dakika,P,C,T_min,T0)
    dt=60;
    N=600;
    T=zeros(1,N+1);
    u=zeros(1,N);
    T(1)=T0;
    acik=0;
    for k=1:N
        if (k-1)<gecis_dakika
            alt=T_min+0.2;
            ust=T_min+0.8;
        else
            alt=20;
            ust=22;
        end
        if T(k)<=alt
            acik=1;
        elseif T(k)>=ust
            acik=0;
        end
        u(k)=acik;
        T(k+1)=T(k)+(dt/C)*(P*acik-H*(T(k)-T_dis));
    end
    E=(P/1000)*(sum(u)*dt/3600);
    saat=8+(0:N)/60;
end

function karar_eksen_stili(ax,td_list,H_list)
    set(ax,'YDir','normal','XTick',1:numel(td_list), ...
        'YTick',1:numel(H_list), ...
        'XTickLabel',arrayfun(@num2str,td_list,'UniformOutput',false), ...
        'YTickLabel',arrayfun(@num2str,H_list,'UniformOutput',false), ...
        'XColor',[0.95 0.95 0.95],'YColor',[0.95 0.95 0.95], ...
        'FontSize',10,'Box','on');
    xlabel(ax,'Dis sicaklik (C)','Color','w');
    ylabel(ax,'Isi kaybi H (W/C)','Color','w');
end
