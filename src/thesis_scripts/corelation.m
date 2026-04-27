%% --- Načtení obrázků ---
frame1 = imread('frame1.png'); % 44x70
frame2 = imread('frame2.png'); % 39x63

% Převod na šedou
if size(frame1,3) == 3
    frame1 = rgb2gray(frame1);
end
if size(frame2,3) == 3
    frame2 = rgb2gray(frame2);
end

%% --- Výběr výřezu (patch) ---
patch = frame1(10:29, 20:39); % 20x20 patch, uvnitř frame1
search_area = frame2;          % celý menší snímek

%% --- Výpočet normalizované křížové korelace ---
corr_map = normxcorr2(patch, search_area);

%% --- Oříznutí mapy ---
[patch_h, patch_w] = size(patch);
corr_map_cropped = corr_map(patch_h:end-patch_h+1, patch_w:end-patch_w+1);

%% --- Normalizace ---
corr_map_cropped = corr_map_cropped - min(corr_map_cropped(:));
corr_map_cropped = corr_map_cropped / max(corr_map_cropped(:));

%% --- Zobrazení ---
figure('Color','w');
imagesc(corr_map_cropped);
colormap(jet);
colorbar;
axis image;
title('Korelační mapa výřezu dvou snímků','Color','k','FontWeight','normal');
xlabel('Pixel X','Color','k');
ylabel('Pixel Y','Color','k');
set(gca,'XColor','k','YColor','k');

%% --- Zvýraznění maxima korelace ---
[max_val, max_idx] = max(corr_map_cropped(:));
[y_max, x_max] = ind2sub(size(corr_map_cropped), max_idx);
hold on;
plot(x_max, y_max, 'ro', 'MarkerSize',12, 'LineWidth',2);
text(x_max+1, y_max, sprintf('Max: %.2f', max_val), 'Color','r','FontWeight','bold');

saveas(gcf,'corelation_demo.png')