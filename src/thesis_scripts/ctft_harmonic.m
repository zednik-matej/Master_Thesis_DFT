%% make_ctft_harmonic_decomposition.m
% Ilustrace: rozklad signálu na harmonické složky a jejich superpozice
clc; clear; close all;

Fs = 2000;
T  = 1.0;
t  = 0:1/Fs:T-1/Fs;

% Definuj složky (můžeš upravit)
f1 = 5;   A1 = 1.0;  phi1 = 0.0;
f2 = 15;  A2 = 0.6;  phi2 = pi/4;
f3 = 30;  A3 = 0.25; phi3 = -pi/6;

x1 = A1*sin(2*pi*f1*t + phi1);
x2 = A2*sin(2*pi*f2*t + phi2);
x3 = A3*sin(2*pi*f3*t + phi3);
x  = x1 + x2 + x3;

fig = figure('Color','w','Position',[100 80 1000 700]);

% 1) původní signál (superpozice)
subplot(4,1,1);
plot(t, x, 'LineWidth', 1.2);
grid on;
title('Původní signál $f(t)$ (superpozice složek)','Interpreter','latex','Color','k','FontWeight','normal');
ylabel('Amplituda','Interpreter','latex','Color','k');
set(gca,'XColor','k','YColor','k','FontWeight','normal','Color','w');
xlim([0 1]);

% 2) složka 1
subplot(4,1,2);
plot(t, x1, 'LineWidth', 1.2);
grid on;
title(sprintf('Harmonická složka: %d Hz', f1),'Color','k','FontWeight','normal');
ylabel('Amplituda','Interpreter','latex','Color','k');
set(gca,'XColor','k','YColor','k','FontWeight','normal','Color','w');
xlim([0 1]);

% 3) složka 2
subplot(4,1,3);
plot(t, x2, 'LineWidth', 1.2);
grid on;
title(sprintf('Harmonická složka: %d Hz', f2),'Color','k','FontWeight','normal');
ylabel('Amplituda','Interpreter','latex','Color','k');
set(gca,'XColor','k','YColor','k','FontWeight','normal','Color','w');
xlim([0 1]);

% 4) složka 3
subplot(4,1,4);
plot(t, x3, 'LineWidth', 1.2);
grid on;
title(sprintf('Harmonická složka: %d Hz', f3),'Color','k','FontWeight','normal');
xlabel('Čas $t$ [s]','Interpreter','latex','Color','k');
ylabel('Amplituda','Interpreter','latex','Color','k');
set(gca,'XColor','k','YColor','k','FontWeight','normal','Color','w');
xlim([0 1]);

exportgraphics(fig, 'ctft_harmonic_decomposition.png', 'Resolution', 300);