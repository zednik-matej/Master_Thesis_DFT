% Spojitý a diskrétní signál – porovnání dvou vzorkovacích frekvencí

t_cont = 0:0.0001:1;
f = 5;
x_cont = sin(2*pi*f*t_cont);

fs1 = 15;    % nízká vzorkovací frekvence
fs2 = 100;    % vyšší vzorkovací frekvence

t_disc1 = 0:1/fs1:1;
x_disc1 = sin(2*pi*f*t_disc1);

t_disc2 = 0:1/fs2:1;
x_disc2 = sin(2*pi*f*t_disc2);

figure('Color','w','Position',[100 100 1200 400])

subplot(1,3,1)
plot(t_cont, x_cont, 'r', 'LineWidth',1.5) 
grid on
set(gca,'XColor','k','YColor','k','LineWidth',0.5)
xlabel('čas t','Color','k')
ylabel('amplituda','Color','k')
title('Spojitý signál x(t)','Interpreter','latex','Color','k')

subplot(1,3,2)
stem(t_disc1, x_disc1, 'filled', ...
     'MarkerFaceColor','k', ...
     'MarkerEdgeColor','k', ...
     'LineWidth',1)
grid on
set(gca,'XColor','k','YColor','k','LineWidth',0.5)
xlabel('index vzorku n','Color','k')
ylabel('amplituda','Color','k')
title(['Diskrétní signál, ' num2str(fs1) ' vzorků'],'Interpreter','latex','Color','k')

subplot(1,3,3)
stem(t_disc2, x_disc2, 'filled', ...
     'MarkerFaceColor','k', ...
     'MarkerEdgeColor','k', ...
     'LineWidth',1)
grid on
set(gca,'XColor','k','YColor','k','LineWidth',0.5)
xlabel('index vzorku n','Color','k')
ylabel('amplituda','Color','k')
title(['Diskrétní signál, ' num2str(fs2) ' vzorků'],'Interpreter','latex','Color','k')

exportgraphics(gcf,'sampling_comparison.png','Resolution',300)
