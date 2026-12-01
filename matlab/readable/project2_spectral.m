% Code cells transcribed from matlab/live/project2/Project_2_vibal_yo.mlx for GitHub readability.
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
beta=4.35;
b=-1/beta;
C=1.23E15;

% Datos de la tabla
Hs = 5.53;
Td = 10.30;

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

% Moments spectraux 
m0 = trapz(f_band, G); 
m1 = trapz(f_band, (2*pi*f_band) .* G);
m2 = trapz(f_band, (2*pi*f_band).^2 .* G);
m4 = trapz(f_band, (2*pi*f_band).^4 .* G);

% Nombre de passage par 0 du processus S(t)
E0=1/(2*pi)*sqrt(m2/m0);

% Calcul de Gammas
G1=gamma(beta/2 + 1);
G2=gamma(1+beta);

%%%%%%%%%%%%%%%%%%% NARROW-BAND %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
T=1; % Temps fixé à 1 seconde
EDNarrow=1/C*E0*T*(sqrt(2*m0)^beta)*G1; %Dommage/s

Dcr=1; %dommage critique
TvieNarrow=Dcr/EDNarrow; % Durée de vie utile

[y,d,h,m,s]=time_format_conversion(TvieNarrow);
fprintf('Narrow Band  %g years %g days %g hr %g min %g sec\n',y,d,h,m,s);

%%%%%%%%%%%% DIRLIRK METHOD %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
delta = m2/sqrt(m0*m4);
xm = delta*m1/sqrt(m0*m2);
D1 = 2 * (xm - delta^2)/(1 + delta);
R = (delta - xm - D1^2)/(1 - delta - D1 + D1^2);
D2 = (1 - delta - D1 + D1^2)/ (1 - R);
D3 = 1 - D1 - D2;
Q = 1.25 * (delta - D3 - R * D2) / D1;


EDDirlik1=1/C*E0*T*(sqrt(m0)^beta)*(D1*(Q^beta)*G2 + (sqrt(2)^beta)*G1*(D2*(abs(R)^beta) + D3)); % 1ere version Dirlik
TvieDirlik1=Dcr/EDDirlik1; % Durée de vie utile

[y,d,h,m,s]=time_format_conversion(TvieDirlik1);
fprintf('Dirlik1  %g years %g days %g hr %g min %g sec\n',y,d,h,m,s);

dSa=0.1;
Sa=0:dSa:6*sqrt(m0); %6 fois 
Z= Sa./sqrt(m0);

pSa_Dirl = (D1 ./ Q .* exp(-Z ./ Q) + D2 .* Z ./ R.^2 .* exp(-Z.^2 ./ (2 * R.^2)) + D3 .* Z .* exp(-Z.^2 ./ 2)) ./ sqrt(m0);

value=0;
sumDirlik=0;
for i=1:length(Z)
value=Sa(i).^beta*pSa_Dirl(i)';
value=value*dSa;
sumDirlik=sumDirlik+value;    
end 

EDDirlik2=1/C*E0*T*sumDirlik;
TvieDirlik2=Dcr./EDDirlik2; % Durée de vie utile

[y,d,h,m,s]=time_format_conversion(TvieDirlik2);
fprintf('Dirlik2  %g years %g days %g hr %g min %g sec\n',y,d,h,m,s);
