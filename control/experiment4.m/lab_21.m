%% LAB 21: WIND FARM OPTIMIZATION
clear; clc;

% --- 1. DEFINE WINDFARM GRID AND WIND MAP ---
gridSize = 20; % 20x20 grid
numCells = gridSize * gridSize;
[x, y] = meshgrid(1:gridSize, 1:gridSize);

% Generate synthetic wind map (Higher wind in NW quadrant)
windMap = 7 + 3 * exp(-0.05*((x-5).^2 + (y-15).^2)); % Gaussian hill centered at (5,15)
% Define dominant wind direction (West to East)
windDir = 'W-E';

% --- 2. DEFINE TURBINE AND COST PARAMETERS ---
C_turbine = 5000; % kW rated capacity
eta = 0.45;       % efficiency
cost_per_turbine = 1e6;   % $ installation & operational cost
land_cost_per_cell = 1e4; % $ proportional cost
lambda1 = 1e-6; % Weight for land cost in objective
lambda2 = 1e-6; % Weight for operational cost

% Pre-calculate power potential for each cell WITHOUT wake effects
P_max = eta * C_turbine * (windMap .^ 3);
P_max_vec = P_max(:); % Vectorize

% --- 3. MILP OPTIMIZATION (SIMPLIFIED - NO WAKE) ---
fprintf('--- RUNNING MILP OPTIMIZATION ---\n');
% Objective: max sum(P_i * x_i) - lambda * sum(x_i)
f_MILP = -P_max_vec + (lambda1 * land_cost_per_cell + lambda2 * cost_per_turbine);
% Integer variables: all x_i are binary
intcon = 1:numCells;
% Constraints: No constraints beyond bounds (for simplicity)
A = [];
b = [];
Aeq = [];
beq = [];
lb = zeros(numCells, 1);
ub = ones(numCells, 1);

% Solve MILP
options_milp = optimoptions('intlinprog', 'Display', 'final', 'MaxTime', 60);
[x_opt_milp, fval_milp, exitflag_milp] = intlinprog(f_MILP, intcon, A, b, Aeq, beq, lb, ub, options_milp);
layout_milp = reshape(x_opt_milp, gridSize, gridSize);
num_turbines_milp = sum(x_opt_milp);
total_power_milp = P_max_vec' * x_opt_milp;
fprintf('MILP Results: %d turbines, Power: %.2f kW\n', num_turbines_milp, total_power_milp);

% --- 4. GENETIC ALGORITHM OPTIMIZATION (WITH WAKE EFFECTS) ---
fprintf('--- RUNNING GA OPTIMIZATION ---\n');
% Fitness function that includes wake effects
fitnessfcn = @(x) -windFarmFitness(x, gridSize, windMap, windDir, C_turbine, eta, cost_per_turbine, land_cost_per_cell, lambda1, lambda2);

% GA options
options_ga = optimoptions('ga', 'Display', 'iter', 'MaxGenerations', 50, 'PopulationSize', 100, 'MaxStallGenerations', 10, 'UseVectorized', true);
% Run GA
[x_opt_ga, fval_ga, exitflag_ga] = ga(fitnessfcn, numCells, [], [], [], [], lb, ub, [], 1:numCells, options_ga); % 1:numCells specifies integer constraints
layout_ga = reshape(x_opt_ga, gridSize, gridSize);
[total_power_ga, ~] = windFarmFitness(x_opt_ga, gridSize, windMap, windDir, C_turbine, eta, cost_per_turbine, land_cost_per_cell, lambda1, lambda2);
num_turbines_ga = sum(x_opt_ga);
fprintf('GA Results: %d turbines, Power: %.2f kW\n', num_turbines_ga, total_power_ga);

% --- 5. COMPARISON AND VISUALIZATION ---
% ... (Code to plot the wind map, the two layouts, and compare results)

% --- FITNESS FUNCTION FOR GA (WITH WAKE EFFECTS) ---
function [total_power, total_cost] = windFarmFitness(x, gridSize, windMap, windDir, C_turbine, eta, cost_per_turb, land_cost, lambda1, lambda2)
    layout = reshape(x, gridSize, gridSize);
    [rows, cols] = find(layout); % Find turbine coordinates
    numTurbines = length(rows);
    V_effective = windMap; % Start with free-stream wind speed

    % Simple Wake Model: Reduce wind speed for turbines in the wake
    if strcmp(windDir, 'W-E')
        for i = 1:numTurbines
            for j = 1:numTurbines
                if i ~= j
                    % If turbine j is East of turbine i and roughly aligned N-S
                    if (cols(j) > cols(i)) && (abs(rows(j) - rows(i)) < 3)
                        V_effective(rows(j), cols(j)) = V_effective(rows(j), cols(j)) * 0.9; % 10% reduction
                    end
                end
            end
        end
    end
    % Calculate power for each turbine cell, sum, and apply cost
    P_vec = eta * C_turbine * (V_effective .^ 3) .* layout;
    total_power = sum(P_vec(:));
    total_cost = cost_per_turb * numTurbines + land_cost * numTurbines;
    % Fitness is profit (Power - Cost). GA minimizes, so return negative profit.
    total_power = total_power - lambda1 * land_cost * numTurbines - lambda2 * cost_per_turb * numTurbines;
end