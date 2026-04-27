%% convolution_model.m
% Ilustrace konvolučního modelu degradace obrazu
% g(x,y) = f(x,y) * h(x,y)

clc; clear; close all;

%% Načtení testovacího obrazu
img = im2double(imread('cameraman.tif')); % klasický testovací obraz

%% Definice PSF – lineární motion blur
len   = 25;   % délka rozmazání
angle = 20;   % směr pohybu [deg]
psf = fspecial('motion', len, angle);

%% Konvoluce (degradace obrazu)
img_blur = imfilter(img, psf, 'conv', 'same', 'replicate');

%% Vykreslení
fig = figure('Color','w','Position',[100 100 1200 420]);

% --- Původní obraz
subplot(1,3,1);
imshow(img, []);
title('Původní obraz $f(x,y)$', ...
    'Interpreter','latex','Color','k');
set(gca,'Color','w');

% --- PSF
subplot(1,3,2);
imshow(psf, [], 'InitialMagnification','fit');
title('Bodová rozptylová funkce (PSF) $h(x,y)$', ...
    'Interpreter','latex','Color','k');
colormap(gca, 'gray');
set(gca,'Color','w');

% --- Degradovaný obraz
subplot(1,3,3);
imshow(img_blur, []);
title('Degradovaný obraz $g(x,y)$', ...
    'Interpreter','latex','Color','k');
set(gca,'Color','w');

%% Společný popisek
sgtitle('Konvoluční model degradace obrazu: $g = f * h$', ...
    'Interpreter','latex','Color','k','FontWeight','normal');

%% Export
exportgraphics(fig, 'convolution_model.png', 'Resolution', 300);