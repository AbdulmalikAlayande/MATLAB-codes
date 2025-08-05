%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% EXPERIMENT 7.1: ADVANCED 2D PLOTTING WITH COMPLEX FUNCTIONS
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% --- Task 1: Plot Composite Function ---
x = linspace(-10, 10, 1000);
f = exp(x.*log(abs(x)+eps)).*cos(x) + 1./(1+x.^2) + (2./x).*atan(x);
figure('Position', [100 100 800 600]);
plot(x, f, 'r--', 'LineWidth', 2);
title('f(x) = e^{xln|x|}cosx + \frac{1}{1+x^2} + \frac{2}{x}tan^{-1}x', 'FontSize', 12);
xlabel('x values', 'FontWeight', 'bold');
ylabel('f(x) values', 'FontWeight', 'bold');
grid on;
set(gca, 'FontSize', 11);

% --- Task 2: Plot Individual Components ---
hold on;
f1 = exp(x.*log(abs(x)+eps)).*cos(x);
f2 = 1./(1+x.^2);
f3 = (2./x).*atan(x);
plot(x, f1, 'b-o', 'MarkerIndices', 1:100:length(x), 'LineWidth', 1.5);
plot(x, f2, 'g--', 'LineWidth', 1.5);
plot(x, f3, 'm-s', 'MarkerIndices', 1:100:length(x), 'LineWidth', 1.5);
legend('Composite', 'e^{xln|x|}cosx', '1/(1+x^2)', '(2/x)tan^{-1}x');
hold off;

% --- Task 3: Annotate Extrema ---
[~, max_idx] = max(f);
text(x(max_idx), f(max_idx), sprintf('Max: (%.2f, %.2f)', x(max_idx), f(max_idx)), ...
    'VerticalAlignment', 'bottom', 'FontSize', 10);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% EXPERIMENT 7.2: COMPLEX 2D PLOTTING WITH MULTIPLE FUNCTIONS
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% --- Task 1: Plot Composite Function ---
f = exp(sin(x.^2))./(1+cos(x.^3)) + log(x.^2+1).*sin(x/2) + 3./(x.^2+4);
figure;
plot(x, f, 'k-', 'LineWidth', 2);
title('Complex Function: e^{sin(x^2)}/(1+cos(x^3)) + ln(x^2+1)sin(x/2) + 3/(x^2+4)');
xlim([-10 10]);
grid minor;

% --- Task 2: Adjust Axes ---
axis([-10 10 -1 5]);
set(gca, 'XTick', -10:2:10, 'YTick', -1:0.5:5);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% EXPERIMENT 7.3: 3D PLOTTING AND COMPLEX FUNCTION VISUALIZATION
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% --- Task 1: 3D Surface Plot ---
[X,Y] = meshgrid(-5:0.1:5);
Z = sin(X.^2 + Y.^2).*exp(-(X.^2 + Y.^2)) + tan(X.*Y)./(X.^2 + Y.^2 + 1);
figure;
surf(X, Y, Z, 'EdgeColor', 'none');
xlabel('x'); ylabel('y'); zlabel('f(x,y)');
title('3D Surface: sin(x^2+y^2)e^{-(x^2+y^2)} + tan(xy)/(x^2+y^2+1)');
colormap(jet);
colorbar;
axis equal;
view(-30, 30);

% --- Task 2: Contour Plot ---
figure;
contourf(X, Y, Z, 20, 'LineColor', 'none');
colorbar;
title('Contour Plot of Complex 3D Function');

% --- Task 3: Animation ---
figure;
h = surf(X, Y, Z, 'EdgeColor', 'none');
for angle = 0:5:360
    view(angle, 30);
    drawnow;
    pause(0.05);
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% EXPERIMENT 7.4: COMPLEX FUNCTION PLOTS AND CUSTOMIZATION
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% --- Task 1: Complex Function Visualization ---
[ReZ, ImZ] = meshgrid(-2:0.05:2, -2:0.05:2);
Z = ReZ + 1i*ImZ;
F = exp(1i*Z) - 1;

% --- Task 2: Modulus and Phase Plots ---
figure;
subplot(1,2,1);
contourf(ReZ, ImZ, abs(F), 20, 'LineColor', 'none');
colorbar;
title('|f(z)| = |e^{iz} - 1|');
axis square;

subplot(1,2,2);
contourf(ReZ, ImZ, angle(F), 20, 'LineColor', 'none');
colorbar;
title('Phase of f(z) = e^{iz} - 1');
axis square;

% --- Task 3: Save Figures ---
saveas(gcf, 'complex_function_plots.png');
savefig('complex_function_plots.fig');