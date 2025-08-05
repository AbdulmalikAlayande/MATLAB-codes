%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% EXPERIMENT 6.1: LOGICAL VECTORS AND MATHEMATICAL APPLICATIONS
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% --- Task 1: Logical Vector Operations ---
a = [1, 4, 7, 10, 12];
greater_than_5 = a(a > 5);
divisible_by_2 = a(mod(a,2) == 0);
count_ge_5 = sum(a >= 5);

% --- Task 2: Avoiding Division by Zero ---
x = -4*pi:pi/20:4*pi;
y = sin(x)./(x + (x == 0)); % Handles x=0 case

% --- Task 3: Discontinuous Function ---
x = linspace(0, 2*pi, 1000);
y = sin(x);
y(y <= 0) = 0; % Set negative values to 0
figure; plot(x,y); title('Discontinuous Function');

% --- Task 4: Counting Conditions ---
r = rand(1,1000);
count_lt_03 = sum(r < 0.3);
count_ge_05 = sum(r >= 0.5);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% EXPERIMENT 6.2: ADVANCED LOGICAL FUNCTIONS AND VECTORIZATION
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% --- Task 1: any() and all() Functions ---
b = rand(1,15);
any_lt_03 = any(b < 0.3);
all_gt_05 = all(b > 0.5);

% --- Task 2: Dice Roll Simulation ---
rolls = floor(6*rand(1,1000)) + 1;
sixes = sum(rolls == 6);
prob_six = sixes/1000;

% --- Task 3: Monte Carlo Pi Estimation ---
points = rand(1000,2);
inside = sum(points(:,1).^2 + points(:,2).^2 <= 1);
pi_est = 4 * inside/1000;

% --- Task 4: Logical Subsetting ---
a_vec = [-4, 0, 5, -3, 0, 3, 7, -1, 6];
positives = a_vec(a_vec > 0);
negatives = a_vec(a_vec < 0);
zeros = a_vec(a_vec == 0);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% EXPERIMENT 6.3: LOGICAL VECTORS IN CONTROL STRUCTURES
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% --- Income Tax Calculation ---
income = [8000, 15000, 25000];
tax = income.*0.10; % Base rate
tax(income > 10000) = 1000 + 0.20*(income(income > 10000) - 10000);
tax(income > 20000) = 3000 + 0.50*(income(income > 20000) - 20000);
disp(['Tax amounts: ', num2str(tax)]);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% EXPERIMENT 6.4: MATRIX CREATION AND ADVANCED MATRIX OPERATIONS
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% --- Task 1: Matrix Creation and Access ---
A = [1, 2, 3; 4, 5, 6; 7, 8, 9];
element_23 = A(2,3);
column_2 = A(:,2);

% --- Task 2: Matrix Multiplication ---
B = [5, 6; 7, 8; 9, 10]; % Corrected size for multiplication
C = A * B; % Proper matrix multiplication

% --- Task 3: Matrix Transposition ---
A_trans = A';
submatrix = A(1:2, 2:3);

% --- Task 4: Matrix Reshaping ---
x = 1:9;
reshaped = reshape(x,3,3);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% EXPERIMENT 6.5: SOLVING LINEAR SYSTEMS AND MATRIX FUNCTIONS
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% --- Task 1: Linear System Solution ---
M = [2, 3; 4, 5];
b = [8; 14];
x = M\b;
disp(['Linear system solution: x1=', num2str(x(1)), ', x2=', num2str(x(2))]);

% --- Task 2: Matrix Inverses ---
A_mat = [3, 2; 4, 1];
det_A = det(A_mat);
inv_A = inv(A_mat);

% --- Task 3: Eigenvalue Decomposition ---
[V,D] = eig([4,1;2,3]);
disp('Eigenvalues:'); disp(diag(D)');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% EXPERIMENT 6.6: MULTIDIMENSIONAL ARRAYS AND SPECIAL MATRICES
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% --- Task 1: 3D Array ---
A_3D = reshape(1:18,[3,2,3]);

% --- Task 2: Special Matrices ---
I = eye(3);
P = pascal(5);

% --- Task 3: Matrix Tiling ---
row = [1,2,3];
tiled = repmat(row,3,1);