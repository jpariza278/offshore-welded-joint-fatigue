% Code cells transcribed from matlab/live/project1/DSP.mlx for GitHub readability.
% Original calculations retained; see the README for limitations.

function G = DSP(A, phi, fn, f, damp, Hs, Td)
const = 1050;
pi_val = pi;

% Calculate the G(f)
G = (A * Hs^phi )*(exp(-const/((Td *2*pi_val*f)^4)))/((Td^4)*((2*pi_val*f)^5)*((1 - (f/fn)^2)^2 + (2*damp*f/fn)^2));

end
