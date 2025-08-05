k = 6;
tau = 0.75;
G = tf(k, [tau 1]);  % First-order transfer function
[y, t] = step(G);
plot(t, y);
grid on;
title('Step Response of First-Order System - Olude Adeola 210407075');
xlabel('Time (s)');
ylabel('Amplitude');
idx = find(y >= 0.632 * k, 1);
tau_measured = t(idx);
fprintf("Measured tau = %.3f s\n", tau_measured);
