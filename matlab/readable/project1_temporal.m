% Code cells transcribed from matlab/live/project1/Projet.mlx for GitHub readability.
% Original calculations retained; see the README for limitations.

%% Definition DSP
close all
clear all

A = 5580; % facteur d'échelle
phi = 3.25; % Fréquence naturelle de la structure en rad/s
f_n = 0.286; % Fréquence naturelle de la structure en Hz
f_min = 10e-4; % Frecuencia mínima en Hz
f_max = 0.5; % Frecuencia máxima en Hz
N=2^12;
df = (f_max-f_min) / N; % Paso basado en la frecuencia natural
% Definir el vector de frecuencias
f_band = f_min:df:f_max;
damp = 0.02; % Amortissement

% Datos de la tabla
Hs = [0.76, 2.28, 3.81, 5.53, 6.86, 8.38, 9.9, 11.43, 12.96, 14.48, 16.01];
Td = [4.40, 7.70, 9.10, 10.30, 11.60, 12.70, 13.60, 14.70, 15.80, 16.50, 17.30];

G=zeros(length(Hs),length(f_band));

for i=1:length(Hs)
    for j=1:length(f_band)
        G(i,j)=DSP(A, phi, f_n, f_band(j), damp, Hs(i), Td(i));
    end
end
plot(f_band,G)
title('DSP')
xlabel('Frequencies')
ylabel('G(f)')
legend('show')

%% Signaux	temporels
nf=length(f_band);
nt=1000; % Número de divisiones por intervalo de tiempo
time_matrix = zeros(length(Td), nt); % Preasignación de la matriz

for i = 1:length(Td)
    Ti = Td(i);
    time_vector = linspace(0, Ti, nt); % Crear vector de tiempo
    time_matrix(i, :) = time_vector; % Asignar a la fila correspondiente
end

% Preasignación de las matrices de señal temporal
X = zeros(length(Td), nt);

% Calcula las señales temporales
for k = 1:length(Td)
    A = normrnd(0, sqrt(G(k, :) / nf), 1, nf);
    B = normrnd(0, sqrt(G(k, :) / nf), 1, nf);
    temp_signal = zeros(1, nt);
    for i = 1:nf
        temp_signal = temp_signal + A(i) * cos(2 * pi * f_band(i) * time_matrix(k, :)) + B(i) * sin(2 * pi * f_band(i) * time_matrix(k, :));
    end
    X(k, :) = temp_signal;
end


% plot(time_matrix(1,:),X(1,:))
% plot(time_matrix(2,:),X(2,:))
% plot(time_matrix(3,:),X(3,:))
% plot(time_matrix(4,:),X(4,:))
% plot(time_matrix(5,:),X(5,:))
% plot(time_matrix(6,:),X(6,:))
% plot(time_matrix(7,:),X(7,:))
% plot(time_matrix(8,:),X(8,:))
% plot(time_matrix(9,:),X(9,:))
% plot(time_matrix(11,:),X(11,:))

figure; % Crea una nueva figura
hold on; % Mantiene la misma figura para múltiples trazos
% Bucle para trazar cada señal temporal
for k = 1:length(Td)
    plot(time_matrix(k, :), X(k, :));
end
hold off; % Finaliza la adición de trazos a la figura
xlabel('Tiempo (s)'); % Etiqueta del eje x
ylabel('Señal Temporal'); % Etiqueta del eje y
title('Señales Temporales para Diferentes Estados del Mar'); % Título del gráfico
legend(arrayfun(@(x) sprintf('Mar %d', x), 1:length(Td), 'UniformOutput', false)); % Leyenda

%% Signaux	temporels
% Parámetros de la curva SN
beta=3.98;
sf=1.95E04 ;
b=-0.2513;
Su=200;
C=sf^beta;    
sd=sf*1e7^b;

% Daño crítico
Dcr = 0.5;

for k = 1:length(Td)
    signal = X(k, :);
    [c,hist,edges,rmm,idx] = rainflow(signal);
    Sa=0.5*c(:,2);
    Sm=c(:,3);
    count=c(:,1);

    % Cálculo del daño para cada ciclo
    for i = 1:length(Sa) 
        sd_prime(i)=(1-(Sm(i)/Su))*sd;
        sf_prime(i)=sf*sd_prime(i)/sd;
        Damage(i)=count(i)/((Sa(i)/sf_prime(i))^(1/b));
    end
    total_damage(k)=sum(Damage);
end

Total_final=sum(total_damage);
cycles=0.5/Total_final

[y,d,h,m,s]=time_format_conversion(cycles);
fprintf('Miner  %g years %g days %g hr %g min %g sec\n',y,d,h,m,s)
