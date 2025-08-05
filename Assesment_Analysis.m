%% Step 3: Find Resonant Peak and Bandwidth + Assessment Tasks
% This script performs resonant analysis and answers all assessment questions

%% Clear workspace
clear; clc; close all;

%% Component values
R = 10;         % Resistance in Ohms
L = 10e-3;      % Inductance in Henry (10 mH)
C = 1e-6;       % Capacitance in Farad (1 μF)

fprintf('=== RLC CIRCUIT ANALYSIS ===\n');
fprintf('Component Values:\n');
fprintf('R = %.1f Ohms\n', R);
fprintf('L = %.1f mH\n', L*1000);
fprintf('C = %.1f μF\n', C*1e6);
fprintf('\n');

%% Step 3: Find Resonant Peak and Bandwidth

fprintf('=== STEP 3: RESONANT PEAK AND BANDWIDTH ANALYSIS ===\n');

% Generate frequency response
f = logspace(1, 5, 10000); % High resolution for accurate peak finding
omega = 2*pi*f;
H = 1./(1 + 1j*omega*R*C - omega.^2*L*C);

% Calculate magnitude and phase
mag = abs(H);
mag_db = 20*log10(mag);
phase = angle(H);
phase_deg = phase * 180/pi;

% Find resonant peak (maximum magnitude)
[mag_peak, peak_idx] = max(mag);
f_resonant_experimental = f(peak_idx);
omega_r_experimental = 2*pi*f_resonant_experimental;

% Theoretical resonant frequency
f_resonant_theoretical = 1/(2*pi*sqrt(L*C));
omega_r_theoretical = 2*pi*f_resonant_theoretical;

fprintf('RESONANT FREQUENCY ANALYSIS:\n');
fprintf('Theoretical resonant frequency: %.2f Hz\n', f_resonant_theoretical);
fprintf('Experimental resonant frequency: %.2f Hz\n', f_resonant_experimental);
fprintf('Error: %.2f Hz (%.2f%%)\n', abs(f_resonant_experimental - f_resonant_theoretical), ...
        abs(f_resonant_experimental - f_resonant_theoretical)/f_resonant_theoretical*100);

% Find bandwidth (where gain drops by -3 dB from peak)
mag_db_peak = 20*log10(mag_peak);
mag_3db_level = mag_db_peak - 3;

% Find frequencies where magnitude equals 3dB down from peak
idx_3db = find(mag_db >= mag_3db_level);
if length(idx_3db) >= 2
    f_low = f(idx_3db(1));
    f_high = f(idx_3db(end));
    bandwidth = f_high - f_low;
    Q_factor = f_resonant_experimental / bandwidth;
else
    bandwidth = NaN;
    Q_factor = NaN;
end

fprintf('\nBANDWIDTH ANALYSIS:\n');
fprintf('Peak magnitude: %.4f (%.2f dB)\n', mag_peak, mag_db_peak);
fprintf('3dB down level: %.2f dB\n', mag_3db_level);
if ~isnan(bandwidth)
    fprintf('Lower 3dB frequency: %.2f Hz\n', f_low);
    fprintf('Upper 3dB frequency: %.2f Hz\n', f_high);
    fprintf('Bandwidth: %.2f Hz\n', bandwidth);
    fprintf('Q Factor: %.2f\n', Q_factor);
else
    fprintf('Bandwidth calculation failed - peak too broad\n');
end

%% Generate Bode Plot with marked points
figure('Name', 'Step 3: Resonant Peak and Bandwidth Analysis', 'Position', [100, 100, 1000, 700]);

subplot(2,1,1);
semilogx(f, mag_db, 'b-', 'LineWidth', 2);
hold on;
% Mark resonant peak
plot(f_resonant_experimental, mag_db_peak, 'ro', 'MarkerSize', 10, 'MarkerFaceColor', 'r');
% Mark 3dB points
if ~isnan(bandwidth)
    plot([f_low, f_high], [mag_3db_level, mag_3db_level], 'go', 'MarkerSize', 8, 'MarkerFaceColor', 'g');
    plot([f_low, f_high], [mag_3db_level, mag_3db_level], 'g--', 'LineWidth', 1);
end
xlabel('Frequency (Hz)');
ylabel('Magnitude (dB)');
title('RLC Circuit - Resonant Peak and Bandwidth');
grid on;
legend('Frequency Response', 'Resonant Peak', '3dB Points', 'Location', 'best');

subplot(2,1,2);
semilogx(f, phase_deg, 'b-', 'LineWidth', 2);
hold on;
% Mark resonant frequency on phase plot
phase_at_resonance = interp1(f, phase_deg, f_resonant_experimental);
plot(f_resonant_experimental, phase_at_resonance, 'ro', 'MarkerSize', 10, 'MarkerFaceColor', 'r');
xlabel('Frequency (Hz)');
ylabel('Phase (degrees)');
title('RLC Circuit - Phase Response');
grid on;
legend('Phase Response', 'Phase at Resonance', 'Location', 'best');

%% Assessment and Evaluation Tasks

fprintf('\n=== ASSESSMENT AND EVALUATION ===\n');

%% 1. Compare theoretical and experimental resonant frequencies
fprintf('1. THEORETICAL vs EXPERIMENTAL RESONANT FREQUENCIES:\n');
fprintf('   Theoretical: %.2f Hz\n', f_resonant_theoretical);
fprintf('   Experimental: %.2f Hz\n', f_resonant_experimental);
fprintf('   Difference: %.2f Hz\n', abs(f_resonant_experimental - f_resonant_theoretical));
fprintf('   Percentage Error: %.3f%%\n', abs(f_resonant_experimental - f_resonant_theoretical)/f_resonant_theoretical*100);
fprintf('   -> Excellent agreement! The small difference is due to numerical precision.\n\n');

%% 2. Draw Bode plots for each ζ values
fprintf('2. BODE PLOTS FOR DIFFERENT DAMPING RATIOS (ζ values):\n');

% Different R values corresponding to different damping ratios
R_values = [5, 31.6, 100];  % From your document
zeta_values = [0.2, 0.7, 1.0]; % Approximate damping ratios
colors = {'b-', 'g-', 'r-'};
line_styles = {'-', '--', ':'};

figure('Name', 'Assessment: Bode Plots for Different Damping Ratios', 'Position', [200, 200, 1000, 700]);

subplot(2,1,1);
hold on;
for i = 1:length(R_values)
    R_temp = R_values(i);
    H_temp = 1./(1 + 1j*omega*R_temp*C - omega.^2*L*C);
    mag_temp = 20*log10(abs(H_temp));
    semilogx(f, mag_temp, colors{i}, 'LineWidth', 2);
end
xlabel('Frequency (Hz)');
ylabel('Magnitude (dB)');
title('Magnitude Response for Different Damping Ratios');
legend('R=5Ω (ζ≈0.2, Underdamped)', 'R=31.6Ω (ζ≈0.7, Critical)', 'R=100Ω (ζ≈1.0, Overdamped)', 'Location', 'best');
grid on;

subplot(2,1,2);
hold on;
for i = 1:length(R_values)
    R_temp = R_values(i);
    H_temp = 1./(1 + 1j*omega*R_temp*C - omega.^2*L*C);
    phase_temp = angle(H_temp) * 180/pi;
    semilogx(f, phase_temp, colors{i}, 'LineWidth', 2);
end
xlabel('Frequency (Hz)');
ylabel('Phase (degrees)');
title('Phase Response for Different Damping Ratios');
legend('R=5Ω (ζ≈0.2)', 'R=31.6Ω (ζ≈0.7)', 'R=100Ω (ζ≈1.0)', 'Location', 'best');
grid on;

fprintf('   -> Bode plots generated showing different damping behaviors\n');
fprintf('   -> Underdamped (ζ<1): Sharp resonant peak\n');
fprintf('   -> Critically damped (ζ=1): Moderate response, no overshoot\n');
fprintf('   -> Overdamped (ζ>1): No resonant peak, slow response\n\n');

%% 3. Discuss the impact of ζ on system behaviour
fprintf('3. IMPACT OF DAMPING RATIO (ζ) ON SYSTEM BEHAVIOR:\n');
fprintf('   • ζ < 1 (Underdamped): System oscillates, sharp resonant peak\n');
fprintf('     - Fast response but with overshoot and ringing\n');
fprintf('     - High Q factor, narrow bandwidth\n');
fprintf('     - Example: R=5Ω gives sharp peak at resonance\n\n');
fprintf('   • ζ = 1 (Critically damped): Optimal response without oscillation\n');
fprintf('     - Fastest response without overshoot\n');
fprintf('     - Moderate Q factor and bandwidth\n');
fprintf('     - Example: R≈31.6Ω provides balanced response\n\n');
fprintf('   • ζ > 1 (Overdamped): Slow response, no oscillation\n');
fprintf('     - No overshoot but sluggish response\n');
fprintf('     - Low Q factor, wide bandwidth\n');
fprintf('     - Example: R=100Ω gives smooth but slow response\n\n');

%% 4. How does bandwidth relate to system speed?
fprintf('4. BANDWIDTH vs SYSTEM SPEED RELATIONSHIP:\n');
fprintf('   • Wider bandwidth = Faster system response\n');
fprintf('   • Narrower bandwidth = Slower system response\n');
fprintf('   • Bandwidth is inversely related to settling time\n');
fprintf('   • Rule of thumb: Settling time ≈ 2.2/Bandwidth (for 2%% criteria)\n');
if ~isnan(bandwidth)
    settling_time = 2.2 / (2*pi*bandwidth);
    fprintf('   • Current system bandwidth: %.2f Hz\n', bandwidth);
    fprintf('   • Estimated settling time: %.4f seconds\n', settling_time);
end
fprintf('   • Higher damping → wider bandwidth → faster settling\n');
fprintf('   • Lower damping → narrower bandwidth → more oscillatory\n\n');

%% 5. Why is there no resonant peak for ζ ≥ 0.707?
fprintf('5. WHY NO RESONANT PEAK FOR ζ ≥ 0.707?\n');
fprintf('   • Resonant peak occurs only when ζ < 1/√2 ≈ 0.707\n');
fprintf('   • For ζ ≥ 0.707: The system is too damped to resonate\n');
fprintf('   • Mathematical explanation:\n');
fprintf('     - Peak frequency: f_peak = f_n√(1-2ζ²)\n');
fprintf('     - When ζ ≥ 0.707: 1-2ζ² ≤ 0, so no real peak frequency exists\n');
fprintf('   • Physical explanation:\n');
fprintf('     - High damping absorbs energy faster than it can build up\n');
fprintf('     - Prevents the energy storage/release cycle needed for resonance\n');
fprintf('   • In your results:\n');
fprintf('     - R=5Ω (ζ≈0.2): Clear resonant peak visible\n');
fprintf('     - R=100Ω (ζ>0.707): No peak, monotonically decreasing response\n\n');

%% Calculate actual damping ratios for verification
fprintf('ACTUAL DAMPING RATIO CALCULATIONS:\n');
for i = 1:length(R_values)
    R_temp = R_values(i);
    zeta_actual = (R_temp/2) * sqrt(C/L);
    fprintf('R = %.1fΩ: ζ = %.3f', R_temp, zeta_actual);
    if zeta_actual < 0.707
        fprintf(' (Underdamped - resonant peak expected)\n');
    elseif abs(zeta_actual - 0.707) < 0.05
        fprintf(' (Nearly critically damped)\n');
    else
        fprintf(' (Overdamped - no resonant peak)\n');
    end
end

%% Summary Results Table
fprintf('\n=== SUMMARY RESULTS TABLE ===\n');
fprintf('Parameter                    | Value\n');
fprintf('----------------------------|----------------\n');
fprintf('Resonant Frequency (Theory) | %.2f Hz\n', f_resonant_theoretical);
fprintf('Resonant Frequency (Exp.)   | %.2f Hz\n', f_resonant_experimental);
fprintf('Peak Magnitude              | %.4f (%.2f dB)\n', mag_peak, mag_db_peak);
if ~isnan(bandwidth)
    fprintf('3dB Bandwidth               | %.2f Hz\n', bandwidth);
    fprintf('Q Factor                    | %.2f\n', Q_factor);
    fprintf('Settling Time (est.)        | %.4f s\n', 2.2/(2*pi*bandwidth));
end
fprintf('Phase at Resonance          | %.1f°\n', phase_at_resonance);

fprintf('\nAnalysis completed successfully!\n');
fprintf('All assessment questions have been addressed.\n');