% 2dfft_image_spectrum.m
% Ilustrace: obraz a jeho 2D Fourierovo spektrum
clc; clear; close all;

% Načti obraz (klidně nahraď vlastním)
I = imread('cameraman.tif');   % vestavěný MATLAB obraz
I = im2double(I);

% 2D FFT
F = fft2(I);
Fsh = fftshift(F);

% Logaritmická amplituda
S = log(abs(Fsh) + 1);

fig = figure('Color','w','Position',[100 100 1000 420]);

% Původní obraz
subplot(1,2,1);
imshow(I, []);
title('Původní obraz (prostorová oblast)', ...
      'Color','k','FontWeight','normal');
set(gca,'Color','w');

% Spektrum
subplot(1,2,2);
imshow(mat2gray(S));
title('Spektrum 2D Fourierovy transformace', ...
      'Color','k','FontWeight','normal');
set(gca,'Color','w');

exportgraphics(fig, 'image_2dfft_spectrum.png', 'Resolution', 300);