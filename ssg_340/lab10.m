%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% EXPERIMENT 10.1: INLINE OBJECTS FOR HARMONIC OSCILLATORS
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Define inline function for coupled harmonic oscillators
h = @(t) cos(8*t) + cos(9*t);

% Plot over specified range
t = 0:pi/40:6*pi;
figure;
plot(t, h(t), 'b-', 'LineWidth', 2);
title('Coupled Harmonic Oscillators: cos(8t) + cos(9t)');
xlabel('Time (s)'); ylabel('Amplitude');
grid on;

% Modified function with additional oscillators
h_modified = @(t) cos(8*t) + cos(9*t) + cos(10*t);
hold on;
plot(t, h_modified(t), 'r--', 'LineWidth', 1.5);
legend('Original', 'With Additional Oscillator');
hold off;

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% EXPERIMENT 10.2: NEWTON'S METHOD WITH FUNCTION M-FILES
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Define function and its derivative
f = @(x) x^3 + x - 3;
df = @(x) 3*x^2 + 1;

% Newton's method implementation
function root = newtons_method(f, df, x0, tol, max_iter)
    for iter = 1:max_iter
        fx = f(x0);
        dfx = df(x0);
        x1 = x0 - fx/dfx;
        
        if abs(x1 - x0) < tol
            root = x1;
            return;
        end
        
        x0 = x1;
    end
    error('Newton''s method did not converge');
end

% Test with different initial guesses
guesses = [1.0, 1.5, 2.0];
tol = 1e-8;
fprintf('\nNewton''s Method Results:\n');
for x0 = guesses
    root = newtons_method(f, df, x0, tol, 100);
    fprintf('Initial guess %.1f → Root: %.8f\n', x0, root);
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% EXPERIMENT 10.3: RECURSIVE FACTORIAL CALCULATION
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

function result = fact(n)
    if n == 1
        result = 1;
    else
        result = n * fact(n-1);
    end
    fprintf('fact(%d) = %d\n', n, result); % Show recursion steps
end

% Test factorial function
fprintf('\nFactorial Calculations:\n');
for n = 1:10
    fprintf('%d! = %d\n', n, fact(n));
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% EXPERIMENT 10.4: DEBUGGING MATLAB FUNCTIONS
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Debugging example with intentional error
function y = buggy_function(x)
    y = x^2 + 3*x;  % Missing semicolon for demonstration
    z = y / (x - 2);  % Potential division by zero
    
    % Set breakpoint here to inspect variables
    disp(['Intermediate value: ', num2str(z)]);
end

% Debug session would involve:
% 1. Setting breakpoints
% 2. Stepping through code
% 3. Inspecting variables

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% EXPERIMENT 10.5: FUNCTION HANDLES AND NEWTON'S METHOD
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Generalized Newton's method with function handles
function root = generalized_newton(f, df, x0, tol)
    while true
        fx = f(x0);
        dfx = df(x0);
        x1 = x0 - fx/dfx;
        
        if abs(x1 - x0) < tol
            root = x1;
            break;
        end
        
        x0 = x1;
    end
end

% Test with different functions
f1 = @(x) exp(-x) - x;
df1 = @(x) -exp(-x) - 1;
root1 = generalized_newton(f1, df1, 0.5, 1e-8);
fprintf('\nRoot of e^{-x} - x = 0: %.8f\n', root1);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% EXPERIMENT 10.6: NORMAL DISTRIBUTION APPROXIMATION
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

function phi = normal_cdf(x)
    % Constants for approximation
    a = 0.4361836;
    b = -0.1201676;
    c = 0.937298;
    
    t = 1./(1 + 0.33267*abs(x));
    r = exp(-0.5*x.^2)/sqrt(2*pi);
    phi = 0.5 - r.*(a*t + b*t.^2 + c*t.^3);
    phi(x > 0) = 1 - phi(x > 0);
end

% Compare with built-in normcdf
x = 0:0.1:4;
approx = arrayfun(@normal_cdf, x);
exact = normcdf(x);

fprintf('\nCDF Comparison:\n');
fprintf('x\tApproximation\tExact\t\tDifference\n');
for i = 1:length(x)
    fprintf('%.1f\t%.8f\t%.8f\t%.8f\n', x(i), approx(i), exact(i), abs(approx(i)-exact(i)));
end

% Plot comparison
figure;
plot(x, approx, 'b-', x, exact, 'r--');
legend('Approximation', 'Exact', 'Location', 'southeast');
title('Standard Normal CDF Comparison');
xlabel('x'); ylabel('Φ(x)');
grid on;
