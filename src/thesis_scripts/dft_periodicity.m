%% make_dft_periodicity.m
% Ilustrace B: Periodičnost/symetrie spektra DFT pomocí fftshift
clc; clear; close all;

Fs = 500;
N  = 128;
t  = (0:N-1)/Fs;

% Signál (přidáme i šum, ať je vidět podlaha spektra)
f1 = 25; A1 = 1.0;
f2 = 80; A2 = 0.5;
rng(1);
x  = A1*sin(2*pi*f1*t) + A2*sin(2*pi*f2*t) + 0.15*randn(size(t));

% DFT
X = fft(x, N);

% Frekvenční osa kolem 0 Hz
Xsh = fftshift(X);
f   = (-N/2:N/2-1)*(Fs/N);

% Amplituda v dB, aby bylo vidět i pozadí
P   = abs(Xsh)/N;
PdB = 20*log10(P + eps);

fig = figure('Color','w','Position',[100 100 1100 420]);
plot(f, PdB, 'LineWidth', 1.2);
grid on;
title('Periodické spektrum DFT (zobrazené kolem $0$ Hz)', 'Interpreter','latex', ...
    'Color','k','FontWeight','normal');
xlabel('Frekvence $f$ [Hz]','Interpreter','latex','Color','k');
ylabel('Amplituda [dB]','Interpreter','latex','Color','k');
set(gca,'XColor','k','YColor','k','FontWeight','normal','Color','w');
xlim([-Fs/2 Fs/2]);

% zvýraznění +/- frekvencí
hold on;
xline( f1, '--', 'LineWidth', 1.0); xline(-f1, '--', 'LineWidth', 1.0);
xline( f2, '--', 'LineWidth', 1.0); xline(-f2, '--', 'LineWidth', 1.0);
text( f1+2, max(PdB), sprintf('+%d Hz', f1), 'Color','k','FontWeight','normal','VerticalAlignment','top');
text(-f1+2, max(PdB), sprintf('-%d Hz', f1), 'Color','k','FontWeight','normal','VerticalAlignment','top');
text( f2+2, max(PdB)-8, sprintf('+%d Hz', f2), 'Color','k','FontWeight','normal','VerticalAlignment','top');
text(-f2+2, max(PdB)-8, sprintf('-%d Hz', f2), 'Color','k','FontWeight','normal','VerticalAlignment','top');
hold off;

exportgraphics(fig, 'dft_periodicity.png', 'Resolution', 300);