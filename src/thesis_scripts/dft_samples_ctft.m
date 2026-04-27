%% dft_samples_ctft.m
% Ilustrace A: DFT jako vzorkování spojitého spektra (CTFT vs. DFT)
clc; clear; close all;

% Parametry
Fs = 500;     % vzorkovací frekvence
T  = 1.0;     % délka signálu
N  = 64;      % počet vzorků pro DFT (schválně menší, ať je vidět diskrétnost)
t  = (0:N-1)/Fs;

% Signál (2 frekvence)
f1 = 15; A1 = 1.0;
f2 = 55; A2 = 0.6;
x  = A1*sin(2*pi*f1*t) + A2*sin(2*pi*f2*t);

% --- "Spojité" spektrum: numerická aproximace s jemným Nfft
Nfft = 8192;
Xc   = fft(x, Nfft);
fc   = (0:Nfft/2)*(Fs/Nfft);
Pc   = abs(Xc)/N;                 % normalizace podle N (kvůli srovnání)
Pc   = Pc(1:Nfft/2+1);
Pc(2:end-1) = 2*Pc(2:end-1);

% --- DFT spektrum pro N bodů
Xd  = fft(x, N);
fd  = (0:floor(N/2))*(Fs/N);
Pd  = abs(Xd)/N;
Pd  = Pd(1:floor(N/2)+1);
Pd(2:end-1) = 2*Pd(2:end-1);

% --- Obrázek
fig = figure('Color','w','Position',[100 100 1200 420]);

% Panel 1: "spojité" spektrum (jemné)
subplot(1,2,1);
plot(fc, Pc, 'LineWidth', 1.2);
grid on;
title('Aproximace spojitého spektra $|F(f)|$', 'Interpreter','latex', ...
    'Color','k','FontWeight','normal');
xlabel('Frekvence $f$ [Hz]','Interpreter','latex','Color','k');
ylabel('Amplituda','Interpreter','latex','Color','k');
set(gca,'XColor','k','YColor','k','FontWeight','normal','Color','w');
xlim([0 120]);

% Panel 2: DFT vzorky spektra
subplot(1,2,2);
stem(fd, Pd, 'filled', 'LineWidth', 1.0);
grid on;
title('Diskrétní spektrum DFT $|X[k]|$', 'Interpreter','latex', ...
    'Color','k','FontWeight','normal');
xlabel('Frekvence $f_k = k \cdot F_s/N$ [Hz]','Interpreter','latex','Color','k');
ylabel('Amplituda','Interpreter','latex','Color','k');
set(gca,'XColor','k','YColor','k','FontWeight','normal','Color','w');
xlim([0 120]);

% zvýraznění skutečných složek
hold on;
[~,i1] = min(abs(fd - f1));
[~,i2] = min(abs(fd - f2));
stem(fd([i1 i2]), Pd([i1 i2]), 'LineWidth', 1.4, 'Marker', 'o'); % zvýrazněné špičky
text(fd(i1)+2, Pd(i1), sprintf('%d Hz', f1), 'Color','k','FontWeight','normal', 'VerticalAlignment','bottom');
text(fd(i2)+2, Pd(i2), sprintf('%d Hz', f2), 'Color','k','FontWeight','normal', 'VerticalAlignment','bottom');
hold off;

exportgraphics(fig, 'dft_as_sampling.png', 'Resolution', 300);