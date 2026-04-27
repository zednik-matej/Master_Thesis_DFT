%% twodfft_orientation.m
% Ilustrace: orientované struktury a jejich spektrum
clc; clear; close all;

% Vytvoření syntetického obrazu s pruhy
N = 256;
I = zeros(N);

% Svislé pruhy
I(:,1:8:end) = 1;

% Přidáme i vodorovné pruhy
I(1:16:end,:) = 1;

% 2D FFT
F = fft2(I);
Fsh = fftshift(F);
S = log(abs(Fsh) + 1);

fig = figure('Color','w','Position',[100 100 1000 420]);

% Obraz
subplot(1,2,1);
imshow(I, []);
title('Obraz s orientovanými strukturami', ...
      'Color','k','FontWeight','normal');
set(gca,'Color','w');

% Spektrum
subplot(1,2,2);
imshow(mat2gray(S));
title('Spektrum – projevy orientace struktur', ...
      'Color','k','FontWeight','normal');
set(gca,'Color','w');

exportgraphics(fig, 'image_2dfft_orientation.png', 'Resolution', 300);