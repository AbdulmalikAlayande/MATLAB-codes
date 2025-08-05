%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% EXPERIMENT 9.1: DEBUGGING SYNTAX ERRORS
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% --- Corrected Script with Syntax Errors Fixed ---
x = 5;
y = 3;
result = x * (y + 2);  % Added missing parenthesis
disp(['The result is ', num2str(result)]);  % Added comma

% --- Newton Quotient Implementation ---
x = 2;
h_values = logspace(-1, -15, 15);
f = @(x) x^2;

fprintf('Newton Quotient Analysis:\n');
fprintf('%-10s %-15s %-15s\n', 'h value', 'Derivative', 'Error');
for h = h_values
    derivative = (f(x+h) - f(x)) / h;
    error = abs(derivative - 4);  % Exact derivative of x^2 at x=2 is 4
    fprintf('%-10.2e %-15.10f %-15.10f\n', h, derivative, error);
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% EXPERIMENT 9.2: ROUNDING ERRORS IN SIMULTANEOUS EQUATIONS
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% --- System with Rounding Errors ---
A = [0.2038, 0.1218; 
     0.4071, 0.2436];
b = [0.2014; 0.4038];

% Exact solution
x_exact = A\b;

% Rounded coefficients (3 decimal places)
A_rounded = round(A * 1000)/1000;
b_rounded = round(b * 1000)/1000;

% Rounded solution
x_rounded = A_rounded\b_rounded;

fprintf('\nEquation System Analysis:\n');
fprintf('%-15s %-15s %-15s\n', 'Method', 'x1', 'x2');
fprintf('%-15s %-15.10f %-15.10f\n', 'Exact', x_exact(1), x_exact(2));
fprintf('%-15s %-15.10f %-15.10f\n', 'Rounded', x_rounded(1), x_rounded(2));
fprintf('Error: %.10f\n', norm(x_exact - x_rounded));

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% EXPERIMENT 9.3: ERROR TRAPPING AND HANDLING
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% --- Division with Try-Catch ---
num1 = 10;
num2 = 0;

try
    result = num1 / num2;
    disp(['Result: ', num2str(result)]);
catch ME
    disp('Error occurred: Division by zero!');
    disp(['MATLAB says: ', ME.message]);
end

% --- Quadratic Solver with Error Checking ---
function roots = quadraticSolver(a, b, c)
    if a == 0
        error('This is not a quadratic equation!');
    end
    
    discriminant = b^2 - 4*a*c;
    
    if discriminant < 0
        error('Complex roots detected!');
    end
    
    roots = [(-b + sqrt(discriminant))/(2*a);
             (-b - sqrt(discriminant))/(2*a)];
end

% Test cases:
try
    fprintf('\nRoots of x^2 -5x +6: ');
    disp(quadraticSolver(1, -5, 6));
catch ME
    disp(ME.message);
end

try
    disp('Testing linear equation:');
    quadraticSolver(0, 2, 3);
catch ME
    disp(['Caught error: ', ME.message]);
end

% --- Error Generator and Analyzer ---
function testErrorConditions()
    % Mismatched matrix dimensions
    try
        A = [1, 2; 3, 4];
        B = [1, 2, 3];
        C = A + B;
    catch ME
        disp(['Matrix dimension error: ', ME.message]);
    end
    
    % Missing function argument
    try
        x = sin();
    catch ME
        disp(['Function argument error: ', ME.message]);
    end
    
    % String + number concatenation
    try
        x = 5;
        y = 'hello';
        z = x + y;
    catch ME
        disp(['Type mismatch error: ', ME.message]);
    end
end

% Run error tests
testErrorConditions();