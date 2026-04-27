%% Ilustrace vzorkování a kvantizace s barevným odlišením

clc; clear; close all;

% Spojitý signál
t = 0:0.001:1; % časová osa pro spojitý signál
f_cont = sin(2*pi*5*t) + 0.5*sin(2*pi*15*t); % kombinace dvou frekvencí

% Vzorkování
Fs1 = 20; % vzorkovací frekvence (nízká)
n1 = 0:1/Fs1:1;
f_sample1 = sin(2*pi*5*n1) + 0.5*sin(2*pi*15*n1);

Fs2 = 50; % vzorkovací frekvence (vyšší)
n2 = 0:1/Fs2:1;
f_sample2 = sin(2*pi*5*n2) + 0.5*sin(2*pi*15*n2);

% Kvantizace
levels = 8; % počet kvantizačních úrovní
f_quant2 = round(f_sample2*(levels-1))/(levels-1);

% Vykreslení
figure('Color','w','Position',[100 100 900 650]);

% --- Spojitý signál ---
subplot(3,1,1)
plot(t, f_cont, 'r', 'LineWidth', 2) % červená křivka
title('Spojitý signál','Color','k','FontWeight','normal')
xlabel('Čas [s]','Color','k'); ylabel('Amplituda','Color','k')
grid on
ax=gca; ax.XColor='k'; ax.YColor='k'; % osy černé

% --- Diskrétní vzorkování ---
subplot(3,1,2)
stem(n1, f_sample1, 'b', 'filled') % modré body
title('Vzorkovaný signál (Fs = 20 Hz)','Color','k','FontWeight','normal')
xlabel('Index vzorku','Color','k'); ylabel('Amplituda','Color','k')
grid on
ax=gca; ax.XColor='k'; ax.YColor='k';

% --- Vzorkovaný a kvantizovaný signál ---
subplot(3,1,3)
stem(n2, f_quant2, 'g', 'filled') % zelené body
hold on
plot(n2, f_quant2, 'g-', 'LineWidth', 1.5) % zelená linka propojující body
hold off
title('Vzorkovaný a kvantizovaný signál (Fs = 50 Hz, 8 úrovní)','Color','k','FontWeight','normal')
xlabel('Index vzorku','Color','k'); ylabel('Amplituda','Color','k')
grid on
ax=gca; ax.XColor='k'; ax.YColor='k';

% Uložení obrázku
saveas(gcf,'sampling_quantization_colored.png')
