%% Experiment 12 Suite: Advanced Handle Graphics, Lorenz Animation, Complex Surfaces, Complex Function Viz, and Figure Export
clear; clc; close all;
%% ---------- Output Folder & Utilities ----------
OUTDIR = fullfile(pwd, 'Experiment12figures');
try
    if ~exist(OUTDIR, 'dir')
        mkdir(OUTDIR);
    end
catch err
    error('Failed to create output folder "%s": %s', OUTDIR, err.message);
end

% Common image formats to save
IMG_FORMATS = {'png', 'jpg', 'eps', 'pdf'};  % adjust as needed

% Helper to save a single figure in multiple formats + .fig
save_all = @(fh, base) save_all_impl(fh, base, OUTDIR, IMG_FORMATS);

% Set a consistent default figure size for clarity
set(0, 'DefaultFigurePosition', [100 100 1000 800]);

%% Experiment 12.1: Advanced Handle Graphics
% Task 1: Lissajous Curve
A = 3; B = 2; a = 3; b = 2; delta = pi/2;
t = linspace(0, 4*pi, 1000);
x = A * sin(a*t + delta);
y = B * sin(b*t);

fig1 = figure('Name','E12.1 - Lissajous Single');
plot(x, y, 'b-', 'LineWidth', 2); grid on;
xlabel('X Position'); ylabel('Y Position');
title('Lissajous: x = 3sin(3t + \pi/2), y = 2sin(2t)');
save_all(fig1, 'e12_1_lissajous_single');

% Task 2: Multiple curves using handles
params = [3, 2, 3, 2; 2, 3, 2, 3; 4, 1, 1, 4; 1, 1, 5, 3];
colors = {'r','g','b','m'};
fig2 = figure('Name','E12.1 - Lissajous Multiple'); hold on;
handles = gobjects(1, size(params,1));
for i = 1:size(params,1)
    Ai = params(i,1); Bi = params(i,2); ai = params(i,3); bi = params(i,4);
    xi = Ai * sin(ai*t + delta);
    yi = Bi * sin(bi*t);
    handles(i) = plot(xi, yi, 'LineWidth', 1.8, 'Color', colors{i});
end
xlabel('X Position'); ylabel('Y Position');
title('Multiple Lissajous Curves with Different Parameters');
legend('Curve 1','Curve 2','Curve 3','Curve 4','Location','best'); grid on; hold off;

% Task 3: Manipulate plot properties
line_styles = {'-','--','-.',':'};
for i = 1:numel(handles)
    set(handles(i), 'LineStyle', line_styles{i});
end

% Task 4: Add Annotations (on the current axes)
ax = gca;
xlim(ax, [min(x) max(x)]);
ylim(ax, [min(y) max(y)]);
text_x = ax.XLim(1) + 0.7*range(ax.XLim);
text_y = ax.YLim(1) + 0.8*range(ax.YLim);
text(text_x, text_y, '$x = A\sin(at + \delta),\; y = B\sin(bt)$', ...
    'Interpreter','latex','FontSize',12,'BackgroundColor','w');
annotation('arrow', [0.3, 0.4], [0.6, 0.7]);
save_all(fig2, 'e12_1_lissajous_multi');

% Task 5: Vector of handles (sine vs decaying sine)
t_sine = t; % reuse
y_sine = sin(t_sine);
y_exp_decay = exp(-0.3*t_sine) .* sin(t_sine);

fig3 = figure('Name','E12.1 - Sine vs Decaying Sine');
h_sine = plot(t_sine, y_sine, 'r-', 'LineWidth', 2); hold on;
h_exp  = plot(t_sine, y_exp_decay, 'b--', 'LineWidth', 2);
set(h_sine, 'Marker', 'o', 'MarkerSize', 4, 'MarkerIndices', 1:50:numel(t_sine));
xlabel('Time (t)'); ylabel('Amplitude');
title('Sine Wave and Exponentially Decaying Sine Wave');
legend('sin(t)','e^{-0.3t}sin(t)','Location','best'); grid on;
xlim([0, 4*pi]); ylim([-1.2, 1.2]); hold off;
save_all(fig3, 'e12_1_sine_decay');

fprintf('Experiment 12.1 completed. Saved to %s\n', OUTDIR);


%% Experiment 12.2: Animation of Chaotic Systems (Lorenz System)
sigma = 10; rho = 28; beta = 8/3;
x0 = 1; y0 = 1; z0 = 1;
dt = 0.01; t_end = 20;
n_steps = round(t_end / dt);

lorenz_system = @(x, y, z) [sigma*(y-x); x*(rho-z)-y; x*y-beta*z];

% Preallocate
x = zeros(1, n_steps); y = x; z = x;
x(1) = x0; y(1) = y0; z(1) = z0;

fig4 = figure('Name','E12.2 - Lorenz Animation');
h_plot = plot3(x(1), y(1), z(1), 'b-', 'LineWidth', 1.5); hold on;
h_point = plot3(x(1), y(1), z(1), 'ro', 'MarkerSize', 8, 'MarkerFaceColor', 'r');
xlabel('X'); ylabel('Y'); zlabel('Z');
title('Lorenz Attractor Animation'); grid on; axis([-25 25 -25 25 0 50]); view(3);

colors = hsv(floor(n_steps/500) + 1);
color_index = 1;

for i = 2:n_steps
    d = lorenz_system(x(i-1), y(i-1), z(i-1));
    x(i) = x(i-1) + dt * d(1);
    y(i) = y(i-1) + dt * d(2);
    z(i) = z(i-1) + dt * d(3);

    if mod(i, 10) == 0
        if mod(i, 500) == 0
            color_index = min(color_index + 1, size(colors, 1));
        end
        set(h_plot, 'XData', x(1:i), 'YData', y(1:i), 'ZData', z(1:i), ...
            'Color', colors(color_index, :));
        set(h_point, 'XData', x(i), 'YData', y(i), 'ZData', z(i));
        drawnow;
        pause(0.01);
    end
end

camlight('headlight'); lighting gouraud; material shiny;
c = colorbar; c.Label.String = 'Time Evolution'; colormap(hsv);
hold off;
save_all(fig4, 'e12_2_lorenz_anim_final');

% Movie Recording (sparser updates for performance)
x(:) = 0; y(:) = 0; z(:) = 0; x(1) = x0; y(1) = y0; z(1) = z0;
fig5 = figure('Name','E12.2 - Lorenz Movie'); 
h_traj = plot3(x(1), y(1), z(1), 'b-', 'LineWidth', 2); hold on;
h_curr = plot3(x(1), y(1), z(1), 'ro', 'MarkerSize', 10, 'MarkerFaceColor', 'r');
xlabel('X'); ylabel('Y'); zlabel('Z');
title('Lorenz Attractor - Movie Recording'); grid on;
axis([-25 25 -25 25 0 50]); view(3);

movie_frames = struct('cdata', {}, 'colormap', {});
frame_count = 1;

for i = 2:n_steps
    d = lorenz_system(x(i-1), y(i-1), z(i-1));
    x(i) = x(i-1) + dt * d(1);
    y(i) = y(i-1) + dt * d(2);
    z(i) = z(i-1) + dt * d(3);

    if mod(i, 20) == 0
        time_color = [max(0, 1-i/n_steps), 0.5, min(1, i/n_steps)];
        set(h_traj, 'XData', x(1:i), 'YData', y(1:i), 'ZData', z(1:i), 'Color', time_color);
        set(h_curr, 'XData', x(i), 'YData', y(i), 'ZData', z(i));
        view_angle = mod(i/50, 360);
        view(view_angle, 30);
        drawnow;

        if mod(i, 100) == 0
            movie_frames(frame_count) = getframe(fig5);
            frame_count = frame_count + 1;
        end
    end
end
hold off;

% Save movie if frames exist
if ~isempty(movie_frames)
    aviPath = fullfile(OUTDIR, 'e12_2_lorenz_attractor.avi');
    v = VideoWriter(aviPath);
    v.FrameRate = 10;
    open(v); writeVideo(v, movie_frames); close(v);
    fprintf('Movie saved: %s\n', aviPath);
end
save_all(fig5, 'e12_2_lorenz_movie');

fprintf('Experiment 12.2 completed. Saved to %s\n', OUTDIR);

%% ============================================================
%% Experiment 12.3: Advanced Surface Plots - Light, Camera, Animation
%% ============================================================
% Complex grid and function
xg = linspace(-3, 3, 100);
yg = linspace(-3, 3, 100);
[Xc, Yc] = meshgrid(xg, yg);
Zc = Xc + 1i*Yc;
f = @(z) z.^3 + 2*z.^2 - z + 1;
F = f(Zc);
F_real = real(F); F_imag = imag(F);

% Real/Imag parts
fig6 = figure('Name','E12.3 - Real & Imag Parts'); set(fig6, 'Position', [100 100 1400 600]);
tiledlayout(1,2);

nexttile;
surf(Xc, Yc, F_real); shading interp; colorbar; 
xlabel('Real(z)'); ylabel('Imag(z)'); zlabel('Real(f(z))');
title('Real Part of f(z) = z^3 + 2z^2 - z + 1');
colormap('cool');

nexttile;
surf(Xc, Yc, F_imag); shading interp; colorbar; 
xlabel('Real(z)'); ylabel('Imag(z)'); zlabel('Imag(f(z))');
title('Imag Part of f(z) = z^3 + 2z^2 - z + 1');
colormap('hot');

save_all(fig6, 'e12_3_real_imag');

% Modulus & Argument
fig7 = figure('Name','E12.3 - Modulus & Argument'); set(fig7, 'Position', [200 200 1400 600]);
tiledlayout(1,2);

F_modulus = abs(F);
F_argument = angle(F);

nexttile;
surf(Xc, Yc, F_modulus); shading interp; c1 = colorbar; c1.Label.String = '|f(z)|';
xlabel('Real(z)'); ylabel('Imag(z)'); zlabel('|f(z)|');
title('Modulus |f(z)|'); colormap('parula');
try
    camlight('left');
catch err
    warning('camlight failed: %s', err.message);
end
lighting gouraud; material shiny;

nexttile;
surf(Xc, Yc, F_argument); shading interp; c2 = colorbar; c2.Label.String = 'arg(f(z))';
xlabel('Real(z)'); ylabel('Imag(z)'); zlabel('arg(f(z))');
title('Argument arg(f(z))'); colormap('hsv');
camlight('right'); lighting gouraud; material dull;

save_all(fig7, 'e12_3_modulus_argument');

% Advanced surface (peaks) + lighting
[Xp, Yp] = meshgrid(-3:0.125:3);
Zp = peaks(Xp, Yp);

fig8 = figure('Name','E12.3 - Advanced Surface');
hs = surf(Xp, Yp, Zp); set(hs, 'FaceAlpha', 0.85, 'EdgeColor', 'none');
colormap('jet'); c3 = colorbar; c3.Label.String = 'Height';
light('Position', [1 1 1], 'Style', 'infinite', 'Color', [0.8 0.8 1]);
light('Position', [-1 -1 -1], 'Style', 'infinite', 'Color', [1 0.8 0.8]);
material([0.3 0.6 0.9 25 1]); lighting gouraud;
xlabel('X'); ylabel('Y'); zlabel('Z'); title('Advanced Surface Plot with Custom Lighting');
grid on; axis tight;
save_all(fig8, 'e12_3_advanced_surface');

% Animated surface (wave + rotating light)
fig9 = figure('Name','E12.3 - Surface Animation');
h_anim = surf(Xp, Yp, Zp); shading interp; colormap('hot');
axis([-3 3 -3 3 -8 8]); xlabel('X'); ylabel('Y'); zlabel('Z');
title('Animated Surface Plot'); h_light = light('Position', [3 3 3], 'Style', 'infinite');
lighting gouraud; material shiny;
n_frames = 50; theta = linspace(0, 2*pi, n_frames);
for k = 1:n_frames
    Z_animated = Zp .* cos(theta(k)) + 2*sin(2*theta(k));
    if isvalid(h_anim), set(h_anim, 'ZData', Z_animated); else, break; end
    set(h_light, 'Position', [3*cos(theta(k)), 3*sin(theta(k)), 3]);
    view(30 * sin(theta(k)/2), 30);
    drawnow; pause(0.05);
end
save_all(fig9, 'e12_3_surface_animation');

% Time-evolving complex function (use real part)
fig10 = figure('Name','E12.3 - Complex Function Animation');
h_complex = surf(Xc, Yc, F_real); shading interp; colorbar;
axis([-3 3 -3 3 -50 50]); xlabel('Real(z)'); ylabel('Imag(z)'); zlabel('f(z,t)');
title('Animated Complex Function f(z,t) = z^3 e^{it} + 2z^2 - z + 1');
camlight; lighting gouraud; material([0.4 0.6 0.8 10 1]);
n_time_steps = 60; timev = linspace(0, 2*pi, n_time_steps);
for ii = 1:n_time_steps
    Ft = (Zc.^3 .* exp(1i*timev(ii))) + 2*Zc.^2 - Zc + 1;
    if isvalid(h_complex)
        set(h_complex, 'ZData', real(Ft));
    end
    if ii <= n_time_steps/3, colormap('cool');
    elseif ii <= 2*n_time_steps/3, colormap('hot');
    else, colormap('jet');
    end
    title(sprintf('Animated Complex Function at t = %.2f', timev(ii)));
    drawnow; pause(0.05);
end
save_all(fig10, 'e12_3_complex_anim');

fprintf('Experiment 12.3 completed. Saved to %s\n', OUTDIR);

%% ============================================================
%% Experiment 12.4: Complex Function Plots and Customization (f(z)=z^2)
%% ============================================================
[x2, y2] = meshgrid(-2:0.1:2, -2:0.1:2);
z2 = x2 + 1i*y2;
f_z = z2.^2;
real_part = real(f_z);
imag_part = imag(f_z);

fig11 = figure('Name','E12.4 - f(z)=z^2 Real & Imag (Overlay)');
surf(x2, y2, real_part); hold on;
surf(x2, y2, imag_part, 'FaceAlpha', 0.7);
colormap('jet'); shading interp;
lighting phong; light('Position', [1 1 1], 'Style', 'infinite');
view(45, 30);
xlabel('Real Axis'); ylabel('Imaginary Axis'); zlabel('Function Value');
title('Complex Function Visualization: f(z) = z^2'); colorbar; hold off;
save_all(fig11, 'e12_4_complex_z2');

fprintf('Experiment 12.4 completed. Saved to %s\n', OUTDIR);

%% ============================================================
%% Experiment 12.5: Saving, Printing, and Exporting MATLAB Figures
%% ============================================================
t = 0:0.01:4*pi;
y1 = sin(t); y2 = cos(t); y3 = sin(2*t);

fig12 = figure('Name','E12.5 - Multi Trig Functions');
plot(t, y1, 'LineWidth', 2); hold on;
plot(t, y2, '--', 'LineWidth', 2);
plot(t, y3, ':',  'LineWidth', 2);
xlabel('Time (s)'); ylabel('Amplitude'); grid on;
title('Multiple Trigonometric Functions');
legend('sin(t)','cos(t)','sin(2t)','Location','best'); hold off;
save_all(fig12, 'e12_5_trig_multi');

frequencies = [1,2,3,4];
clr = {'r','g','b','m'};
for i = 1:numel(frequencies)
    figi = figure('Name', sprintf('E12.5 - Sine f=%d', frequencies(i)));
    y = sin(frequencies(i) * t);
    plot(t, y, 'Color', clr{i}, 'LineWidth', 2);
    xlabel('Time (s)'); ylabel('Amplitude'); grid on;
    title(sprintf('Sine Wave: f = %d Hz', frequencies(i)));
    axis([0 4*pi -1.2 1.2]);
    save_all(figi, sprintf('e12_5_sine_f%d', frequencies(i)));
end

% Clipboard copy (Windows only) – optional, guarded
if ispc
    try
        print(fig12, '-dbitmap');
        fprintf('Trig figure copied to clipboard (Windows).\n');
    catch err
        warning('Clipboard copy failed: %s', err.message);
    end
end

fprintf('\n--- Export Summary ---\nAll figures, images, and movie saved to:\n%s\n', OUTDIR);

%% ================= Local Functions (end of script) =================
function save_all_impl(figHandle, baseName, outDir, formats)
    % Saves a figure as .fig and in each of the listed formats into outDir.
    if ~ishandle(figHandle)
        warning('Invalid figure handle for "%s". Skipping save.', baseName);
        return;
    end
    if ~exist(outDir, 'dir')
        mkdir(outDir);
    end
    % .fig
    savefig(figHandle, fullfile(outDir, [baseName '.fig']));
    % raster/vector formats
    for k = 1:numel(formats)
        fmt = lower(formats{k});
        outPath = fullfile(outDir, [baseName '.' fmt]);
        switch fmt
            case 'png'
                print(figHandle, outPath, '-dpng', '-r300');
            case 'jpg'
                print(figHandle, outPath, '-djpeg', '-r200');
            case 'eps'
                print(figHandle, outPath, '-depsc', '-r300');
            case 'pdf'
                print(figHandle, outPath, '-dpdf', '-r300');
            otherwise
                warning('Unknown format "%s" for "%s". Skipping.', fmt, baseName);
        end
    end
end
