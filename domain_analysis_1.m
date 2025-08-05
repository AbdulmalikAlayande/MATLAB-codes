k = 6;
tau = 0.1;
G = tf(k, [tau 1]);


step(G); 
title('Step Response of First-Order System (230407518)');
xlabel('Time (s)');
ylabel('Amplitude');


[y, t] = step(G);
idx = find(y >= 0632*k, 1);

tau_measured = t(idx);
fprintf("Measured tau = %.3f s\n", tau_measured)