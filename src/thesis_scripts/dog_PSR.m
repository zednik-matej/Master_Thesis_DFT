clc; clear; close all;


% Načtení barevného obrazu
img = im2double(imread('dog_sharp.jpeg'));

% Parametry motion blur
len = 30; % délka rozmazání (pixely)
angle = 0; % směr pohybu (0° = vodorovně)


% PSF
psf = fspecial('motion', len, angle);


% Aplikace rozmazání na každý barevný kanál
img_blur = zeros(size(img));
for c = 1:3
img_blur(:,:,c) = imfilter(img(:,:,c), psf, 'conv', 'replicate');
end


% ===== Vizualizace =====
fig = figure('Color','w','Position',[100 100 1200 420]);


% Ostrý obraz
subplot(1,3,1);
imshow(img);
title('Ostrý barevný obraz', ...
'FontWeight','normal','Color','k');
set(gca,'Color','w','XColor','k','YColor','k');


% PSF
subplot(1,3,2);
imshow(psf,[],'InitialMagnification','fit');
colormap(gca,parula);
colorbar('Color','k');
title('Bodová rozptylová funkce (PSF)', ...
'FontWeight','normal','Color','k');
set(gca,'Color','w','XColor','k','YColor','k');


% Rozmazaný obraz
subplot(1,3,3);
imshow(img_blur);
title('Simulované rozmazání pohybem', ...
'FontWeight','normal','Color','k');
set(gca,'Color','w','XColor','k','YColor','k');


% Export pro LaTeX
exportgraphics(fig,'dog_motion_blur_color.png','Resolution',300);