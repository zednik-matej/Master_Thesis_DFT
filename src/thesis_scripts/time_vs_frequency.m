%% Fourier: časová vs. frekvenční oblast (lepší vizualizace)
clc; clear; close all;

%% Parametry signálu
Fs = 500;              % [Hz]
T  = 1.0;              % [s]
t  = 0:1/Fs:T-1/Fs;

f1 = 12; f2 = 45;
A1 = 1.0; A2 = 0.5;

rng(1);
noiseSigma = 0.25;

x = A1*sin(2*pi*f1*t) + A2*sin(2*pi*f2*t) + noiseSigma*randn(size(t));

%% FFT (jednosměrné amplitudové spektrum)
N  = numel(x);
X  = fft(x);

f  = (0:floor(N/2))*(Fs/N);          % 0..Fs/2
P2 = abs(X)/N;
P1 = P2(1:floor(N/2)+1);
P1(2:end-1) = 2*P1(2:end-1);

% dB škála (aby byl vidět šum); přidáme eps kvůli log(0)
P1dB = 20*log10(P1 + eps);

%% Najdi dvě největší špičky (mimo DC složku)
Ptmp = P1;
Ptmp(1) = 0; % ignoruj DC
[~, idx] = maxk(Ptmp, 2);
peakFreqs = f(idx);
peakValsdB = P1dB(idx);

%% Obrázek
fig = figure('Color','w','Position',[100 100 1100 420]);

% --- Časová oblast ---
subplot(1,2,1);
plot(t, x, 'LineWidth', 1.2);
grid on;
title('Signál v časové oblasti', 'Color','k', 'FontWeight','normal');
xlabel('Čas t [s]', 'Color','k');
ylabel('Amplituda', 'Color','k');
set(gca,'XColor','k','YColor','k','FontWeight','normal','Color','w');

% --- Frekvenční oblast (dB) ---
subplot(1,2,2);
plot(f, P1dB, 'LineWidth', 1.2);
grid on;
title('Amplitudové spektrum (FFT) v dB', 'Color','k', 'FontWeight','normal');
xlabel('Frekvence f [Hz]', 'Color','k');
ylabel('Amplituda [dB]', 'Color','k');
set(gca,'XColor','k','YColor','k','FontWeight','normal','Color','w');
xlim([0 120]);

% Označení dominantních složek
hold on;
for i = 1:numel(peakFreqs)
    xline(peakFreqs(i), '--', 'LineWidth', 1.0);
    text(peakFreqs(i)+1, peakValsdB(i), sprintf('%.0f Hz', peakFreqs(i)), ...
        'Color','k', 'FontWeight','normal', 'VerticalAlignment','bottom');
end
hold off;

%% Uložení do PNG (pro LaTeX)
exportgraphics(fig, 'time_vs_frequency.png', 'Resolution', 300);