%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% EXPERIMENT 12.1: ADVANCED HANDLE GRAPHICS
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% --- Lissajous Curve Generation ---
A = 1; B = 1; a = 3; b = 2; theta = pi/4;
t = linspace(0, 2*pi, 1000);
x = A * sin(a*t + theta);
y = B * sin(b*t);

% --- Plot with Handle Customization ---
fig = figure('Position', [100 100 800 600]);
ax = axes(fig);
curve = plot(ax, x, y, 'LineWidth', 2);
set(curve, 'Color', [0.2 0.4 0.8]); % RGB color
title(ax, 'Lissajous Curve: A\sin(at+θ) vs B\sin(bt)');
xlabel(ax, 'X position'); ylabel(ax, 'Y position');
grid(ax, 'on');

% --- Multiple Curves with Varying Parameters ---
hold(ax, 'on');
params = [1 2 1 0; 1 1 2 0; 2 1 3 pi/2]; % [A B a θ]
colors = {'r', 'g', 'm'};
handles = gobjects(1,size(params,1));

for i = 1:size(params,1)
    x = params(i,1)*sin(params(i,3)*t + params(i,4));
    y = params(i,2)*sin(2*t);
    handles(i) = plot(ax, x, y, 'LineStyle', '--', 'Color', colors{i});
end
legend([curve, handles], 'Original', 'Variant 1', 'Variant 2', 'Variant 3');
hold(ax, 'off');

% --- Save Figures ---
saveas(fig, 'lissajous_curve.fig');
print(fig, 'lissajous_curve.png', '-dpng', '-r300');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% EXPERIMENT 12.2: LORENZ ATTRACTOR ANIMATION
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% --- Lorenz System Parameters ---
sigma = 10; rho = 28; beta = 8/3;
dt = 0.01; tspan = 0:dt:50;

% --- Euler Method Integration ---
x = zeros(size(tspan)); y = x; z = x;
x(1) = 1; y(1) = 1; z(1) = 1;

for i = 2:length(tspan)
    dx = sigma*(y(i-1) - x(i-1));
    dy = x(i-1)*(rho - z(i-1)) - y(i-1);
    dz = x(i-1)*y(i-1) - beta*z(i-1);
    
    x(i) = x(i-1) + dx*dt;
    y(i) = y(i-1) + dy*dt;
    z(i) = z(i-1) + dz*dt;
end

% --- 3D Animation Setup ---
fig = figure('Position', [100 100 900 700]);
ax = axes(fig);
set(ax, 'XLim', [-20 20], 'YLim', [-30 30], 'ZLim', [0 50]);
view(ax, 3);
grid(ax, 'on');
xlabel(ax, 'X'); ylabel(ax, 'Y'); zlabel(ax, 'Z');
title(ax, 'Lorenz Attractor Animation');

% --- Animation Loop ---
traj = plot3(ax, x(1), y(1), z(1), 'LineWidth', 1.5);
hold(ax, 'on');
for i = 2:100:length(tspan)
    set(traj, 'XData', x(1:i), 'YData', y(1:i), 'ZData', z(1:i));
    
    % Change color every 500 points
    if mod(i,500) == 0
        set(traj, 'Color', rand(1,3));
    end
    
    drawnow;
    pause(0.01);
end
hold(ax, 'off');

% --- Save Animation ---
writer = VideoWriter('lorenz_animation.mp4', 'MPEG-4');
open(writer);
for angle = 0:2:360
    view(ax, angle, 30);
    frame = getframe(fig);
    writeVideo(writer, frame);
end
close(writer);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% EXPERIMENT 12.3: ADVANCED SURFACE PLOTS
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% --- Generate Surface Data ---
[X,Y] = meshgrid(-3:0.1:3);
Z = peaks(X,Y);

% --- Surface Plot with Lighting ---
fig = figure('Position', [100 100 800 600]);
ax = axes(fig);
surf_plot = surf(ax, X, Y, Z);
shading(ax, 'interp');
colormap(ax, 'hot');
colorbar('Location', 'eastoutside');
title(ax, 'Advanced Surface Plot with Lighting');
xlabel(ax, 'X'); ylabel(ax, 'Y'); zlabel(ax, 'Z');

% --- Lighting and Camera Control ---
light(ax, 'Position', [1 1 1], 'Style', 'infinite');
lighting(ax, 'gouraud');
material(ax, 'dull');
camlight(ax, 'headlight');

% --- Camera Rotation ---
for angle = 0:5:360
    view(ax, angle, 30);
    drawnow;
    pause(0.05);
end

% --- Save Figure ---
saveas(fig, 'surface_plot.fig');
print(fig, 'surface_plot.png', '-dpng', '-r300');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% EXPERIMENT 12.4: COMPLEX FUNCTION VISUALIZATION
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% --- Complex Function Definition ---
[ReZ, ImZ] = meshgrid(-2:0.05:2);
Z = ReZ + 1i*ImZ;
F = exp(1i*Z) - 1;

% --- Modulus and Phase Plots ---
fig = figure('Position', [100 100 1200 500]);

% Modulus Plot
subplot(1,2,1);
contourf(ReZ, ImZ, abs(F), 20, 'LineColor', 'none');
colormap('parula');
colorbar;
title('|e^{iz} - 1|');
xlabel('Re(z)'); ylabel('Im(z)');
axis equal;

% Phase Plot
subplot(1,2,2);
contourf(ReZ, ImZ, angle(F), 20, 'LineColor', 'none');
colormap('hsv');
colorbar;
title('Phase(e^{iz} - 1)');
xlabel('Re(z)'); ylabel('Im(z)');
axis equal;

% --- Save Figure ---
print(fig, 'complex_function.png', '-dpng', '-r300');