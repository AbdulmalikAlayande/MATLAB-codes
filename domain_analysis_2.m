clear all; close all; clc;

k = 6;          % DC gain
tau = 0.18;      % Time constant (seconds)

G = tf(k, [tau 1]);

figure(1);
step(G);
grid on;
title('Step Response of First-Order System (Abdulmalik Alayande - 230407518)');
xlabel('Time (s)');
ylabel('Amplitude');

[y, t] = step(G);

final_value = k;  % For unit step input, final value = k
tau_target = 0.632 * final_value;
idx = find(y >= tau_target, 1);
tau_measured = t(idx);

%% Verification of Key Parameters
% Rise time (10% to 90% of final value)
idx_10 = find(y >= 0.1 * final_value, 1);
idx_90 = find(y >= 0.9 * final_value, 1);
rise_time = t(idx_90) - t(idx_10);

% Settling time (2% criterion)
settling_tolerance = 0.02 * final_value;
settling_indices = find(abs(y - final_value) <= settling_tolerance);
settling_time = t(settling_indices(1));

% Effect of doubling K
figure(2);
k_values = [3, 6, 12];  % Original, doubled
colors = ['b', 'r', 'g'];

for i = 1:length(k_values)
    G_k = tf(k_values(i), [tau 1]);
    [y_k, t_k] = step(G_k);
    plot(t_k, y_k, colors(i), 'LineWidth', 2);
    hold on;
end

grid on;
title('Effect of Varying Gain K (Abdulmalik Alayande - 230407518)');
xlabel('Time (s)');
ylabel('Amplitude');
legend(sprintf('K = %.1f', k_values(1)), ...
       sprintf('K = %.1f', k_values(2)), ...
       sprintf('K = %.1f', k_values(3)), ...
       'Location', 'southeast');



% Effect of varying tau
figure(3);
tau_values = [0.05, 0.1, 0.2];  % Decreased, original, increased
colors = ['b', 'r', 'g'];

for i = 1:length(tau_values)
    G_tau = tf(k, [tau_values(i) 1]);
    [y_tau, t_tau] = step(G_tau);
    plot(t_tau, y_tau, colors(i), 'LineWidth', 2);
    hold on;
end

grid on;
title('Effect of Varying Time Constant τ (Abdulmalik Alayande - 230407518)');
xlabel('Time (s)');
ylabel('Amplitude');
legend(sprintf('τ = %.3f s', tau_values(1)), ...
       sprintf('τ = %.3f s', tau_values(2)), ...
       sprintf('τ = %.3f s', tau_values(3)), ...
       'Location', 'southeast');

