%% amplitude_phase_interpretation.m
% Ilustrace významu amplitudového a fázového spektra
clc; clear; close all;

% Načtení obrazu
I = imread('cameraman.tif');
I = im2double(I);

% 2D FFT
F = fft2(I);
A = abs(F);        % amplituda
P = angle(F);      % fáze

% --- Rekonstrukce pouze z amplitudy: náhodná fáze
rng(1); % ať je výsledek reprodukovatelný
Prand = (2*pi)*rand(size(P)) - pi;   % náhodná fáze v (-pi, pi)
F_amp = A .* exp(1j * Prand);
I_amp = real(ifft2(F_amp));

% --- Rekonstrukce pouze z fáze: jednotková amplituda
F_phase = exp(1j * P);
I_phase = real(ifft2(F_phase));

% Robustní normalizace pro zobrazení (vyhne se "černému" obrázku)
I_amp   = mat2gray(I_amp);      % rozprostře rozsah na [0,1]
I_phase = mat2gray(I_phase);

fig = figure('Color','w','Position',[100 100 1200 420]);

subplot(1,3,1);
imshow(I, []);
title('Původní obraz','Color','k','FontWeight','normal');
set(gca,'Color','w');

subplot(1,3,2);
imshow(I_amp, []);
title('Pouze amplituda (náhodná fáze)','Color','k','FontWeight','normal');
set(gca,'Color','w');

subplot(1,3,3);
imshow(I_phase, []);
title('Pouze fáze (jednotková amplituda)','Color','k','FontWeight','normal');
set(gca,'Color','w');

exportgraphics(fig, 'amplitude_vs_phase.png', 'Resolution', 300);