% Period
P = 2*pi;

% Create x values
x = linspace(0, 2*P, 1000);

% Define periodic functions
f = sin(x);        % f(x)
g = cos(2*x);      % g(x) with same period P

% Scaling constants
a = 2;  
b = -0.5;

% h(x)
h = a*f + b*g;

% Prepare figure
figure;
hF = plot(x, f, 'b', 'LineWidth', 1.5); hold on;
hG = plot(x, g, 'r', 'LineWidth', 1.5);
hH = plot(x, h, 'g', 'LineWidth', 2);
xlabel('x'); ylabel('Value');
title('Periodic Functions and Their Combination');
legend('f(x)', 'g(x)', 'h(x)');
grid on;
ylim([-3, 3]);

% Animation loop
for shift = 0 : 0.1 : 4*P
    % Shift functions in x (wrap around)
    fShift = sin(x - shift);
    gShift = cos(2*(x - shift));
    hShift = a*fShift + b*gShift;
    
    % Update plot data
    set(hF, 'YData', fShift);
    set(hG, 'YData', gShift);
    set(hH, 'YData', hShift);
    
    % Small pause for animation speed
    pause(0.02);
end