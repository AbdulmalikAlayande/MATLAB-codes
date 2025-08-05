%% Define the Second-Order System
wn = 10;
zeta = 0.3;
G = tf(wn^2, [1, 2*zeta*wn, wn^2]);

%% Generate the Bode plot
bode(G);
title('Bode plot of second-order system');

%% Find the resonant peak and bandwith
[mag, phase, wn] = bode(G);
mag_db = 20*log10(squeeze(mag));
[Mp, idx] = max(mag_db);
omega_r = w(idx);
% Bandwith (find when gain drops by -3 db);
dc_gain = mag_db(1);
omega_bw = w(find(mag_db <= dc_gain - 3, 1));

%% Compare different damping ratios
zeta_values = [0.2, 0.7, 1.0, 2.0];
overdamped

for z = zeta_values
    G = tf(wn^2, [1, 2*z*wn, wn^2]);
    bode(G)
    hold on;
end

legend('\zeta=0.2', '\zeta=0.7', '\zeta=1.0', '\zeta=2.0')