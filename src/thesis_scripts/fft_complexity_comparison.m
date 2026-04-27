%% make_fft_complexity_comparison.m
% Ilustrace: porovnání výpočetní složitosti DFT vs FFT
clc; clear; close all;

% Rozsah velikostí signálu
N = 2.^(4:14);   % 16 až 16384 (typické velikosti FFT)

% Teoretické počty operací
ops_DFT = N.^2;
ops_FFT = N .* log2(N);

fig = figure('Color','w','Position',[100 100 900 500]);

loglog(N, ops_DFT, '-o', 'LineWidth', 1.4); hold on;
loglog(N, ops_FFT, '-s', 'LineWidth', 1.4);
grid on;

xlabel('Počet vzorků $N$', 'Interpreter','latex','Color','k');
ylabel('Relativní počet operací', 'Interpreter','latex','Color','k');
title('Porovnání výpočetní složitosti DFT a FFT', ...
      'Interpreter','latex','Color','k','FontWeight','normal');

legend({'DFT: $\mathcal{O}(N^2)$','FFT: $\mathcal{O}(N \log N)$'}, ...
       'Interpreter','latex','Location','northwest');

set(gca,'XColor','k','YColor','k','FontWeight','normal','Color','w');

exportgraphics(fig, 'fft_complexity.png', 'Resolution', 300);