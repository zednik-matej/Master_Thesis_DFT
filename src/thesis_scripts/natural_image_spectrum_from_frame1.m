%% natural_image_spectrum_from_frame1.m
clc; clear; close all;

% --- Načtení
Irgb = imread('frame1.png');  % dej do stejné složky jako skript
if size(Irgb,3) == 3
    I = rgb2gray(Irgb);
else
    I = Irgb;
end
I = im2double(I);

% (Volitelné) zvětšení pro hezčí vizualizaci spektra u malých obrázků
scale = 6; % zkus 4–10 podle velikosti obrázku
I_up = imresize(I, scale, 'nearest');

% --- 2D FFT
F = fft2(I_up);
Fsh = fftshift(F);

% Log amplituda (aby byly vidět i slabé složky)
S = log(abs(Fsh) + 1);

% --- Figure: obraz + spektrum
fig1 = figure('Color','w','Position',[100 100 1050 420]);

subplot(1,2,1);
imshow(I_up, []);
title('Obraz (prostorová oblast)','Color','k','FontWeight','normal');
set(gca,'Color','w');

subplot(1,2,2);
imshow(mat2gray(S));
title('Log-amplitudové spektrum 2D FFT','Color','k','FontWeight','normal');
set(gca,'Color','w');

exportgraphics(fig1, 'frame1_spectrum.png', 'Resolution', 300);