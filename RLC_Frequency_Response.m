%% RLC Circuit Frequency Response Analysis Script
% This script performs frequency response analysis for the RLC circuit
% in Simulink model 'Frequency_Domain'

%% Clear workspace and close figures
clear; clc; close all;

%% Method 1: Using Simulink Model Linearization
try
    fprintf('Attempting to linearize Simulink model...\n');
    
    % Load and linearize the model
    load_system('Frequency_Domain');
    sys = linearize('Frequency_Domain');
    
    % Create frequency vector
    w = logspace(0, 5, 1000); % 1 to 100k rad/s
    f = w/(2*pi); % Convert to Hz
    
    % Get frequency response
    [mag, phase] = bode(sys, w);
    
    % Handle dimensions properly
    if ndims(mag) == 3
        mag_plot = squeeze(mag(1,1,:));
        phase_plot = squeeze(phase(1,1,:));
    else
        mag_plot = squeeze(mag);
        phase_plot = squeeze(phase);
    end
    
    % Convert to column vectors if needed
    mag_plot = mag_plot(:);
    phase_plot = phase_plot(:);
    
    % Plot Simulink results
    figure('Name', 'Simulink Model Frequency Response', 'Position', [100, 100, 800, 600]);
    
    subplot(2,1,1);
    semilogx(f, 20*log10(mag_plot), 'b-', 'LineWidth', 2);
    title('RLC Circuit Frequency Response (from Simulink Model)');
    ylabel('Magnitude (dB)');
    xlabel('Frequency (Hz)');
    grid on;
    
    subplot(2,1,2);
    semilogx(f, phase_plot*180/pi, 'b-', 'LineWidth', 2);
    ylabel('Phase (degrees)');
    xlabel('Frequency (Hz)');
    grid on;
    
    fprintf('Simulink linearization successful!\n');
    simulink_success = true;
    
catch ME
    fprintf('Simulink linearization failed: %s\n', ME.message);
    simulink_success = false;
end

%% Method 2: Analytical Calculation (Always works)
fprintf('Performing analytical frequency response calculation...\n');

% Component values from your document
R = 10;         % Resistance in Ohms
L = 10e-3;      % Inductance in Henry (10 mH)
C = 1e-6;       % Capacitance in Farad (1 μF)

% Frequency range
f_analytical = logspace(1, 5, 1000); % 10 Hz to 100 kHz
omega = 2*pi*f_analytical;

% Calculate transfer function H(jω) for series RLC circuit
% H(jω) = Vout/Vin = 1/(jωL + R + 1/(jωC))
% Simplified: H(jω) = 1/(1 + jωRC - ω²LC)
H = 1./(1 + 1j*omega*R*C - omega.^2*L*C);

% Calculate magnitude and phase
mag_db = 20*log10(abs(H));
phase_deg = angle(H)*180/pi;

% Find resonant frequency
f_resonant = 1/(2*pi*sqrt(L*C));
fprintf('Theoretical resonant frequency: %.2f Hz\n', f_resonant);

% Plot analytical results
figure('Name', 'Analytical Frequency Response', 'Position', [200, 200, 800, 600]);

subplot(2,1,1);
semilogx(f_analytical, mag_db, 'r-', 'LineWidth', 2);
title('RLC Circuit Frequency Response (Analytical)');
ylabel('Magnitude (dB)');
xlabel('Frequency (Hz)');
grid on;
hold on;
% Mark resonant frequency
plot(f_resonant, interp1(f_analytical, mag_db, f_resonant), 'ko', 'MarkerSize', 8, 'MarkerFaceColor', 'k');
text(f_resonant*1.5, interp1(f_analytical, mag_db, f_resonant), sprintf('f_r = %.0f Hz', f_resonant));
hold off;

subplot(2,1,2);
semilogx(f_analytical, phase_deg, 'r-', 'LineWidth', 2);
ylabel('Phase (degrees)');
xlabel('Frequency (Hz)');
grid on;
hold on;
% Mark resonant frequency
plot(f_resonant, interp1(f_analytical, phase_deg, f_resonant), 'ko', 'MarkerSize', 8, 'MarkerFaceColor', 'k');
hold off;

%% Method 3: Compare Different Damping Ratios (Step 4 from your document)
fprintf('Analyzing different damping ratios...\n');

% Different R values for comparison (from your document)
R_values = [5, 31.6, 100]; % Underdamped, critically damped, overdamped
colors = {'b-', 'g-', 'm-'};
labels = {'\zeta=0.2', '\zeta=0.7', '\zeta=1.0', '\zeta=2.0'};

figure('Name', 'Damping Ratio Comparison', 'Position', [300, 300, 800, 600]);

subplot(2,1,1);
hold on;
for i = 1:length(R_values)
    R_temp = R_values(i);
    H_temp = 1./(1 + 1j*omega*R_temp*C - omega.^2*L*C);
    mag_temp = 20*log10(abs(H_temp));
    semilogx(f_analytical, mag_temp, colors{i}, 'LineWidth', 2);
end
title('RLC Circuit - Different Damping Ratios');
ylabel('Magnitude (dB)');
xlabel('Frequency (Hz)');
grid on;
legend('R = 5Ω (Underdamped)', 'R = 31.6Ω (Critical)', 'R = 100Ω (Overdamped)', 'Location', 'best');

subplot(2,1,2);
hold on;
for i = 1:length(R_values)
    R_temp = R_values(i);
    H_temp = 1./(1 + 1j*omega*R_temp*C - omega.^2*L*C);
    phase_temp = angle(H_temp)*180/pi;
    semilogx(f_analytical, phase_temp, colors{i}, 'LineWidth', 2);
end
ylabel('Phase (degrees)');
xlabel('Frequency (Hz)');
grid on;
legend('R = 5Ω', 'R = 31.6Ω', 'R = 100Ω', 'Location', 'best');

%% Summary Results
fprintf('\n=== ANALYSIS RESULTS ===\n');
fprintf('Component Values:\n');
fprintf('  R = %.1f Ohms\n', R);
fprintf('  L = %.1f mH\n', L*1000);
fprintf('  C = %.1f μF\n', C*1e6);
fprintf('  Resonant Frequency = %.2f Hz\n', f_resonant);

% Find 3dB bandwidth
mag_linear = abs(H);
max_gain = max(mag_linear);
gain_3db = max_gain/sqrt(2);
idx_3db = find(mag_linear >= gain_3db);
if length(idx_3db) > 1
    f_low = f_analytical(idx_3db(1));
    f_high = f_analytical(idx_3db(end));
    bandwidth = f_high - f_low;
    fprintf('  3dB Bandwidth = %.2f Hz\n', bandwidth);
    fprintf('  Q Factor = %.2f\n', f_resonant/bandwidth);
end

fprintf('\nScript execution completed successfully!\n');

%% Save results (optional)
% Uncomment the following lines if you want to save the data
% save('RLC_frequency_response.mat', 'f_analytical', 'H', 'mag_db', 'phase_deg', 'R', 'L', 'C', 'f_resonant');
% fprintf('Results saved to RLC_frequency_response.mat\n');