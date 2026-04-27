clc; clear; close all;

%% Digitální obraz (2D)
img = [0 1 0 1;
       1 0 1 0;
       0 1 0 1;
       1 0 1 0]; % jednoduchá 4x4 matice pixelů

figure('Position',[100 100 900 400])

% --- 2D obraz ---
subplot(1,2,1)
imagesc(img)
colormap(gray)
axis equal tight
xticks(1:4); yticks(1:4)
xlabel('n (sloupec)')
ylabel('m (řádek)')
title('Digitální obraz: f[m,n]')
text(4.5, 4.5, 'Hodnota = jas pixelu', 'FontSize',10,'Color','r')

% --- 3D video ---
subplot(1,2,2)
video = cat(3, img, img*0.5, img*0.8); % 3 snímky pro ilustraci
[X,Y,Z] = meshgrid(1:4,1:4,1:3);
scatter3(X(:), Y(:), Z(:), 300, video(:), 'filled')
xlabel('n (sloupec)')
ylabel('m (řádek)')
zlabel('k (snímek)')
title('Digitální video: f[m,n,k]')
colormap(gray)
view(45,30)
grid on
