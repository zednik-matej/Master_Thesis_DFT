%% make_fft_decomposition_scheme.m
% Barevná schematická ilustrace principu FFT (sudé / liché rozdělení)
clc; clear; close all;

fig = figure('Color','w','Position',[100 100 900 500]);
axis off;
hold on;

% --- Definice barev (jemné, publikovatelné)
c_main  = [0.85 0.90 1.00];   % světle modrá
c_even  = [0.88 0.95 0.88];   % světle zelená
c_odd   = [1.00 0.92 0.85];   % světle oranžová
c_leaf  = [0.93 0.93 0.93];   % světle šedá
c_arrow = [0.4  0.4  0.4];    % tmavě šedá

% Pomocná funkce na bloky
rect = @(x,y,w,h,col) rectangle( ...
    'Position',[x y w h], ...
    'EdgeColor','k', ...
    'FaceColor',col, ...
    'LineWidth',1.1);

% --- Hlavní blok
rect(0.35, 0.7, 0.3, 0.15, c_main);
text(0.5, 0.775, 'DFT (N)', ...
    'HorizontalAlignment','center', ...
    'FontWeight','normal', ...
    'Color','k');

% --- Sudé / liché
rect(0.15, 0.4, 0.3, 0.15, c_even);
rect(0.55, 0.4, 0.3, 0.15, c_odd);

text(0.3, 0.475, 'DFT sudé (N/2)', ...
    'HorizontalAlignment','center','Color','k');
text(0.7, 0.475, 'DFT liché (N/2)', ...
    'HorizontalAlignment','center','Color','k');

% --- Šipky
annotation('arrow',[0.5 0.3],[0.7 0.55],'Color',c_arrow,'LineWidth',1.1);
annotation('arrow',[0.5 0.7],[0.7 0.55],'Color',c_arrow,'LineWidth',1.1);

% --- Další úroveň rozkladu
rect(0.05, 0.15, 0.2, 0.15, c_leaf);
rect(0.25, 0.15, 0.2, 0.15, c_leaf);
rect(0.55, 0.15, 0.2, 0.15, c_leaf);
rect(0.75, 0.15, 0.2, 0.15, c_leaf);

text(0.15,0.225,'N/4','HorizontalAlignment','center','Color','k');
text(0.35,0.225,'N/4','HorizontalAlignment','center','Color','k');
text(0.65,0.225,'N/4','HorizontalAlignment','center','Color','k');
text(0.85,0.225,'N/4','HorizontalAlignment','center','Color','k');

% --- Export
exportgraphics(fig, 'fft_decomposition.png', 'Resolution', 300);