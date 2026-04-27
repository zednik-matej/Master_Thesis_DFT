%% make_ctft_time_frequency.m
% Ilustrace: spojitý signál v časové oblasti + jeho frekvenční spektrum
clc; clear; close all;

% --- Parametry "spojitého" signálu (jemné vzorkování pro vizualizaci)
Fs = 5000;           % vysoké Fs -> vizuálně skoro spojitý průběh
T  = 1.0;            % délka [s]
t  = 0:1/Fs:T-1/Fs;

% Složky signálu
f1 = 6;   A1 = 1.0;  phi1 = 0.0;
f2 = 18;  A2 = 0.6;  phi2 = pi/4;
f3 = 40;  A3 = 0.25; phi3 = -pi/6;

x = A1*sin(2*pi*f1*t + phi1) + A2*sin(2*pi*f2*t + phi2) + A3*sin(2*pi*f3*t + phi3);

% --- Spektrum (FFT jako numerická aproximace CTFT)
N  = numel(x);
X  = fft(x);
f  = (0:floor(N/2))*(Fs/N);
P2 = abs(X)/N;
P1 = P2(1:floor(N/2)+1);
P1(2:end-1) = 2*P1(2:end-1);

% --- Obrázek
fig = figure('Color','w','Position',[100 100 1200 420]);

% Časová oblast
subplot(1,2,1);
plot(t, x, 'LineWidth', 1.2);
grid on;
title('Signál v časové oblasti $f(t)$','Interpreter','latex','Color','k','FontWeight','normal');
xlabel('Čas $t$ [s]','Interpreter','latex','Color','k');
ylabel('Amplituda','Interpreter','latex','Color','k');
set(gca,'XColor','k','YColor','k','FontWeight','normal','Color','w');

% aby to bylo čitelné: ukážeme třeba prvních 0.5 s
xlim([0 0.5]);

% Frekvenční oblast (amplitudové spektrum)
subplot(1,2,2);
plot(f, P1, 'LineWidth', 1.2);
grid on;
title('Amplitudové spektrum $|F(f)|$','Interpreter','latex','Color','k','FontWeight','normal');
xlabel('Frekvence $f$ [Hz]','Interpreter','latex','Color','k');
ylabel('Amplituda','Interpreter','latex','Color','k');
set(gca,'XColor','k','YColor','k','FontWeight','normal','Color','w');

xlim([0 60]);

% Označení dominantních frekvencí (nejbližší bin)
hold on;
[~, i1] = min(abs(f - f1));
[~, i2] = min(abs(f - f2));
[~, i3] = min(abs(f - f3));
stem(f([i1 i2 i3]), P1([i1 i2 i3]), 'LineWidth', 1.0, 'Marker', 'o'); % zvýraznění
text(f(i1)+1, P1(i1), sprintf('%d Hz', f1), 'Color','k','FontWeight','normal','VerticalAlignment','bottom');
text(f(i2)+1, P1(i2), sprintf('%d Hz', f2), 'Color','k','FontWeight','normal','VerticalAlignment','bottom');
text(f(i3)+1, P1(i3), sprintf('%d Hz', f3), 'Color','k','FontWeight','normal','VerticalAlignment','bottom');
hold off;

% Export
exportgraphics(fig, 'ctft_time_frequency.png', 'Resolution', 300);