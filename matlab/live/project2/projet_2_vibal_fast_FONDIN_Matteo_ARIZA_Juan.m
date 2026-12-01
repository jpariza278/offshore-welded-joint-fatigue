clear all 
close all 

% Paramètres
A = 5580;
phi = 3.25;
fn = 0.286;
N=2^12;
df=(0.5-0.0001)/N; % pas fréquentiel
f=0.0001:df:0.5; 
xi = 0.02;
nf=length(f);
nrep=1;
beta=4.35;
b=-1/beta;
C=1.23E15;


%Etats de mer 
Hs=5.53;
Td=10.3; 


t=linspace(0,Td,1000); 

% DSP 

S = A * Hs^phi .* exp(-1050 ./ (Td * 2 * pi * f).^4) ./ (Td^4 .* (2 * pi * f).^5 .* ((1 - (f / fn).^2).^2 + (2 * xi * f / fn).^2));
 
plot(f,S);

% Moments spectraux 
m0 = trapz(f, S); 
m1 = trapz(f, (2*pi*f) .* S);
m2 = trapz(f, (2*pi*f).^2 .* S);
m4 = trapz(f, (2*pi*f).^4 .* S);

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

% % Calcul de dommage  
% Sf=1.95E4;
% Nft=1E7;
% b=-0.2513;
% Su=200e6;
% Sd=Sf*Nft^b; %basquin 
% Dcr=0.5; %Dommage critique
% 
% D=zeros(11,1);
% for i=1:11
% R=rainflow(X(i,:));
% 
% for j=1:size(R,1)
% Sdp_Goodman=(1-R(j,3)/Su)*Sd;
% Sfp_Goodman=Sf*Sdp_Goodman/Sd;
% D_Goodman(i,j)=Dcr/(R(j,2)/(2*Sfp_Goodman))^(1/b);
% end 
% DT=sum(D_Goodman(:)); %Dommage total 
% end
% 
% n_cycle=Dcr/DT;
% 
% [y,d,h,m,s]=time_format_conversion(n_cycle);
% fprintf('Miner  %g years %g days %g hr %g min %g sec\n',y,d,h,m,s);



%%
function[y,d,h,m,s]=time_format_conversion(tsec)

dsec=3600*24;
ysec=dsec*365;

y=floor(tsec/ysec);
d=floor((tsec-y*ysec)/dsec);

h=floor((tsec-y*ysec-d*dsec)/3600);
m=floor((tsec-y*ysec-d*dsec-h*3600)/60);
s=floor( tsec-y*ysec-d*dsec-h*3600-m*60);
end

