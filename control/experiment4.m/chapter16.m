%% Experiment 16 Suite (Optimized): Leslie Matrix, Markov Chain, Linear Systems, Sparse Ops, Gauss Elimination
% All image figures are saved in ./Experiment16figures as .fig and .png only.
% Author: (your name)

clear; clc; close all;

%% ---------- Output Folder & Utilities ----------
OUTDIR = fullfile(pwd, 'Experiment16figures');
if ~exist(OUTDIR, 'dir'), mkdir(OUTDIR); end
save_all = @(fh, base) save_all_fig_png(fh, base, OUTDIR);  % images: .fig + .png

set(0, 'DefaultFigurePosition', [90 90 1200 800]);

%% Experiment 16.1: Population Dynamics with Leslie Matrix
fprintf('=== POPULATION DYNAMICS WITH LESLIE MATRIX ===\n\n');

% Leslie parameters
f1 = 0.0;  f2 = 1.2;  f3 = 2.5;
s1 = 0.6;  s2 = 0.8;

L = [f1, f2, f3;
     s1,  0,  0;
      0, s2,  0];

fprintf('Leslie Matrix:\n'); disp(L);

% Initial population & simulation horizon
X0 = [0; 0; 1];
num_months = 24;
population_matrix = zeros(3, num_months+1);
population_matrix(:,1) = X0;
total_population = zeros(1, num_months+1);
total_population(1) = sum(X0);

fprintf('Initial Population Vector:\nYoung: %d, Adult: %d, Mature: %d\n', X0(1), X0(2), X0(3));
fprintf('\n=== POPULATION SIMULATION RESULTS ===\n');
fprintf('Month  Young   Adult  Mature   Total\n');
fprintf('-----  -----   -----  ------   -----\n');
fprintf('%3d    %5.0f   %5.0f   %5.0f    %5.0f\n', 0, X0(1), X0(2), X0(3), sum(X0));

for m = 1:num_months
    Xnew = L * population_matrix(:,m);
    population_matrix(:,m+1) = Xnew;
    total_population(m+1) = sum(Xnew);
    if m <= 12 || mod(m,3)==0
        fprintf('%3d    %5.0f   %5.0f   %5.0f    %5.0f\n', m, Xnew(1), Xnew(2), Xnew(3), sum(Xnew));
    end
end

% Eigen analysis
[V, D] = eig(L);
[dominant_eigenvalue, idx_dom] = max(diag(D));
dom_vec = V(:, idx_dom);
stable_age_structure = abs(dom_vec)/sum(abs(dom_vec));

fprintf('\n=== EIGENVALUE ANALYSIS ===\n');
fprintf('Dominant eigenvalue (growth rate): %.4f\n', dominant_eigenvalue);
if dominant_eigenvalue > 1
    fprintf('Population is GROWING (λ > 1)\n');
elseif dominant_eigenvalue < 1
    fprintf('Population is DECLINING (λ < 1)\n');
else
    fprintf('Population is STABLE (λ = 1)\n');
end
fprintf('Stable age distribution: Young %.2f%% | Adult %.2f%% | Mature %.2f%%\n', ...
        stable_age_structure(1)*100, stable_age_structure(2)*100, stable_age_structure(3)*100);

% Visualization
time_points = 0:num_months;
fig16_1a = figure('Name','E16.1 - Population Dynamics');
tiledlayout(2,2);

% Total population (log)
nexttile;
semilogy(time_points, total_population, 'b-', 'LineWidth', 3);
xlabel('Time (months)'); ylabel('Total Population (log)'); grid on;
title('Total Population Growth Over Time');

% By age class
nexttile;
plot(time_points, population_matrix(1,:), 'r-', 'LineWidth', 2); hold on;
plot(time_points, population_matrix(2,:), 'g-', 'LineWidth', 2);
plot(time_points, population_matrix(3,:), 'b-', 'LineWidth', 2);
xlabel('Time (months)'); ylabel('Population'); grid on;
title('Population by Age Class'); legend('Young','Adult','Mature','Location','northwest');

% Age proportions & stable refs
nexttile;
props = population_matrix ./ sum(population_matrix,1);
plot(time_points, props(1,:), 'r-', 'LineWidth', 2); hold on;
plot(time_points, props(2,:), 'g-', 'LineWidth', 2);
plot(time_points, props(3,:), 'b-', 'LineWidth', 2);
plot([0 num_months], [stable_age_structure(1) stable_age_structure(1)], 'r--');
plot([0 num_months], [stable_age_structure(2) stable_age_structure(2)], 'g--');
plot([0 num_months], [stable_age_structure(3) stable_age_structure(3)], 'b--');
xlabel('Time (months)'); ylabel('Proportion'); grid on;
title('Age Structure Evolution'); legend('Young','Adult','Mature','Location','east');

% Growth rate convergence
nexttile;
monthly_growth = total_population(2:end) ./ total_population(1:end-1);
plot(1:num_months, monthly_growth, 'k-', 'LineWidth', 2); hold on;
plot([1 num_months], [dominant_eigenvalue dominant_eigenvalue], 'r--', 'LineWidth', 2);
xlabel('Month'); ylabel('Growth Rate'); grid on;
title('Monthly Growth Rate Convergence'); legend('Observed','Theoretical (λ)','Location','east');

save_all(fig16_1a, 'e16_1_population');

% Sensitivity on f3
fprintf('\n=== PARAMETER SENSITIVITY ANALYSIS ===\n');
f3_values = [1.5, 2.0, 2.5, 3.0, 3.5];
growth_rates = zeros(size(f3_values));
fig16_1b = figure('Name','E16.1 - Sensitivity');
tiledlayout(2,1);
cols = lines(numel(f3_values));

% Top: population trajectories
nexttile;
for i = 1:numel(f3_values)
    Ltmp = L; Ltmp(1,3) = f3_values(i);
    growth_rates(i) = max(real(eig(Ltmp)));
    pop_tmp = zeros(1, num_months+1); Xtmp = X0; pop_tmp(1) = sum(Xtmp);
    for m = 1:num_months
        Xtmp = Ltmp * Xtmp; pop_tmp(m+1) = sum(Xtmp);
    end
    semilogy(time_points, pop_tmp, 'Color', cols(i,:), 'LineWidth', 2); hold on;
end
xlabel('Time (months)'); ylabel('Total Population (log)'); grid on;
title('Sensitivity to Mature Fertility Rate');
legend(arrayfun(@(x)sprintf('f_3 = %.1f',x), f3_values, 'UniformOutput', false),'Location','best');

% Bottom: λ vs f3
nexttile;
plot(f3_values, growth_rates, 'bo-', 'LineWidth', 2, 'MarkerSize', 8); hold on;
plot([min(f3_values) max(f3_values)], [1 1], 'r--', 'LineWidth', 2);
xlabel('Mature Fertility Rate (f_3)'); ylabel('Growth Rate (λ)'); grid on;
title('Growth Rate vs Mature Fertility');

% Critical f3 (λ=1)
critical_f3 = interp1(growth_rates, f3_values, 1, 'linear');
if ~isnan(critical_f3)
    plot(critical_f3, 1, 'ro', 'MarkerFaceColor','r', 'MarkerSize',10);
    text(critical_f3, 1.05, sprintf('Critical f_3 = %.2f', critical_f3), 'HorizontalAlignment','center');
end
save_all(fig16_1b, 'e16_1_sensitivity');

% Summary
final_pop = total_population(end);
initial_pop = total_population(1);
overall_growth = final_pop/initial_pop;
fprintf('Parameter Sensitivity Results:\n');
for i = 1:numel(f3_values)
    fprintf('f_3 = %.1f: Growth rate λ = %.4f  %s\n', f3_values(i), growth_rates(i), ...
        ternary(growth_rates(i)>1,'(Growing)', ternary(growth_rates(i)<1,'(Declining)','(Stable)')));
end
fprintf('\n=== FINAL SUMMARY ===\n');
fprintf('Simulation period: %d months | Initial: %d | Final: %.0f\n', num_months, initial_pop, final_pop);
fprintf('Overall growth factor: %.2f | Avg monthly growth: %.4f\n', overall_growth, overall_growth^(1/num_months));

%% Experiment 16.2: Markov Chain Simulation
fprintf('\n=== MARKOV CHAIN SIMULATION ===\n\n');

states = {'Home','Int A','Int B','Int C','Int D','Café'};
ns = numel(states);

P = [0.3,0.2,0.2,0.1,0.1,0.1;
     0.1,0.2,0.3,0.2,0.1,0.1;
     0.1,0.1,0.2,0.3,0.2,0.1;
     0.1,0.1,0.1,0.2,0.3,0.3;
     0.2,0.1,0.1,0.1,0.2,0.3;
     0.2,0.1,0.1,0.2,0.2,0.2];

fprintf('Transition Probability Matrix P:\n      ');
for i=1:ns, fprintf('%8s', states{i}); end, fprintf('\n');
for i=1:ns
    fprintf('%6s', states{i});
    for j=1:ns, fprintf('%8.2f', P(i,j)); end
    fprintf('\n');
end
fprintf('\nRow sums (should all be 1.0): '); fprintf('%.2f ', sum(P,2)); fprintf('\n');

% initial state distribution
X0m = zeros(ns,1); X0m(1) = 1;
fprintf('\nInitial state vector:\n');
for i=1:ns, fprintf('%s: %.3f\n', states{i}, X0m(i)); end

% evolve distribution
num_steps = 50;
state_hist = zeros(ns, num_steps+1); state_hist(:,1) = X0m;
fprintf('\n=== MARKOV CHAIN EVOLUTION ===\n');
fprintf('Step   Home   Int A   Int B   Int C   Int D   Café\n');
fprintf('----   ----   -----   -----   -----   -----   ----\n');
fprintf('%3d   %.3f   %.3f   %.3f   %.3f   %.3f   %.3f\n', 0, X0m);

for k=1:num_steps
    Xnew = P' * state_hist(:,k);
    state_hist(:,k+1) = Xnew;
    if k<=10 || mod(k,5)==0
        fprintf('%3d   %.3f   %.3f   %.3f   %.3f   %.3f   %.3f\n', k, Xnew);
    end
end

% steady state via eigenvector of P'
[Vst, Dst] = eig(P');
[~, idx1] = min(abs(diag(Dst)-1));
steady_state = abs(real(Vst(:,idx1)));
steady_state = steady_state / sum(steady_state);

fprintf('\n=== STEADY-STATE ANALYSIS ===\n');
for i=1:ns, fprintf('%s: %.4f (%.2f%%)\n', states{i}, steady_state(i), 100*steady_state(i)); end
final_state = state_hist(:,end);
fprintf('\nFinal simulated distribution (after %d steps):\n', num_steps);
for i=1:ns, fprintf('%s: %.4f (%.2f%%)\n', states{i}, final_state(i), 100*final_state(i)); end
conv_err = norm(final_state - steady_state);
fprintf('\nConvergence error: %.6f\n', conv_err);

% Visualization
fig16_2a = figure('Name','E16.2 - Markov Chain');
tiledlayout(2,2);

nexttile; % state probabilities
cc = lines(ns);
for i=1:ns
    plot(0:num_steps, state_hist(i,:), 'Color', cc(i,:), 'LineWidth', 2); hold on;
end
xlabel('Step'); ylabel('Probability'); grid on; title('State Probabilities Over Time');
legend(states, 'Location','best');

nexttile; % convergence error
conv_e = zeros(1, num_steps+1);
for k=1:num_steps+1, conv_e(k) = norm(state_hist(:,k)-steady_state); end
semilogy(0:num_steps, conv_e, 'b-', 'LineWidth', 2);
xlabel('Step'); ylabel('Convergence Error (log)'); grid on; title('Convergence to Steady State');

nexttile; % bar comparison
xpos = 1:ns;
bar(xpos-0.2, final_state, 0.4, 'b'); hold on;
bar(xpos+0.2, steady_state, 0.4, 'r');
set(gca, 'XTick', xpos, 'XTickLabel', states); xtickangle(45);
xlabel('States'); ylabel('Probability'); grid on; title('Final vs Steady-State');
legend('Simulated','Theoretical','Location','best');

nexttile; % Home vs Café
plot(0:num_steps, state_hist(1,:), 'b-', 'LineWidth', 3); hold on;
plot(0:num_steps, state_hist(6,:), 'r-', 'LineWidth', 3);
plot([0 num_steps], steady_state([1 1]), 'b--', 'LineWidth', 2);
plot([0 num_steps], steady_state([6 6]), 'r--', 'LineWidth', 2);
xlabel('Step'); ylabel('Probability'); grid on;
title('Home vs Café Probabilities');
legend('Home (Sim)','Café (Sim)','Home (Steady)','Café (Steady)');

save_all(fig16_2a, 'e16_2_markov');

% multiple realizations (Monte Carlo)
fprintf('\n=== MULTIPLE REALIZATIONS ANALYSIS ===\n');
num_realizations = 1000;
final_states_sim = zeros(ns, num_realizations);
for r = 1:num_realizations
    cur = 1; % start at Home
    for k = 1:num_steps
        cp = cumsum(P(cur,:));
        rv = rand();
        nxt = find(cp >= rv, 1);
        cur = nxt;
    end
    v = zeros(ns,1); v(cur) = 1;
    final_states_sim(:,r) = v;
end
empirical_probs = mean(final_states_sim, 2);
fprintf('Empirical distribution (%d realizations):\n', num_realizations);
for i=1:ns, fprintf('%s: %.4f (%.2f%%)\n', states{i}, empirical_probs(i), 100*empirical_probs(i)); end

fig16_2b = figure('Name','E16.2 - Markov Empirical');
tiledlayout(1,2);

nexttile;
bar(xpos-0.3, empirical_probs, 0.3, 'g'); hold on;
bar(xpos,    final_state,     0.3, 'b');
bar(xpos+0.3,steady_state,    0.3, 'r');
set(gca,'XTick',xpos,'XTickLabel',states); xtickangle(45);
xlabel('States'); ylabel('Probability'); grid on;
title('Distribution Comparison');
legend('Empirical','Matrix Simulation','Theoretical');

nexttile;
se = sqrt(empirical_probs .* (1-empirical_probs) / num_realizations);
errorbar(xpos, empirical_probs, 1.96*se, 'go', 'LineWidth',2, 'MarkerSize',8); hold on;
plot(xpos, steady_state, 'ro', 'LineWidth',2, 'MarkerSize',8);
set(gca,'XTick',xpos,'XTickLabel',states); xtickangle(45);
xlabel('States'); ylabel('Probability'); grid on;
title('Empirical Results with 95% CI');
legend('Empirical ± CI','Theoretical');

save_all(fig16_2b, 'e16_2_markov_empirical');

fprintf('\n=== SUMMARY STATISTICS ===\n');
[~, idx_max] = max(steady_state);
fprintf('Probability of ending at Home: %.4f\n', steady_state(1));
fprintf('Probability of ending at Café: %.4f\n', steady_state(6));
fprintf('Most likely location: %s (%.2f%%)\n', states{idx_max}, 100*steady_state(idx_max));
fprintf('\nMean return times:\n');
for i=1:ns, fprintf('%s: %.2f steps\n', states{i}, 1/steady_state(i)); end

%% Experiment 16.3: Linear Equation Solving
A = [2 1 -1; -3 -1 2; -2 1 2];
b = [8; -11; -3];

x_sol = A \ b;
fprintf('\n=== LINEAR SYSTEMS ===\n');
fprintf('Solution x:\n'); disp(x_sol);

residual = A*x_sol - b;
fprintf('Residual norm: %e\n', norm(residual));

A_over = [A; 1 1 1]; b_over = [b; 1];
x_lstsq = A_over \ b_over;
fprintf('Least squares solution (overdetermined):\n'); disp(x_lstsq);

fprintf('Condition number cond(A): %f\n', cond(A));

% Ill-conditioned demo (Hilbert)
A_ill = hilb(5); b_ill = ones(5,1);
x_ill = A_ill \ b_ill; %#ok<NASGU>
fprintf('Ill-conditioned cond(Hilb(5)): %e\n', cond(A_ill));

%% ============================================================
%% Experiment 16.4: Sparse Matrix Operations
%% ============================================================
n = 6;
P_full = zeros(n,n);
P_full(1,[2,3]) = [0.5,0.5];
P_full(2,[1,4]) = [0.3,0.7];
P_full(3,[1,5]) = [0.4,0.6];
P_full(4,[2,6]) = [0.6,0.4];
P_full(5,[3,6]) = [0.5,0.5];
P_full(6,[4,5]) = [0.7,0.3];

P_sparse = sparse(P_full);
fprintf('\n=== SPARSE MATRIX OPS ===\n');
fprintf('Full matrix storage: %d elements\n', numel(P_full));
fprintf('Sparse matrix non-zeros: %d elements\n', nnz(P_sparse));

info_full = whos('P_full'); info_sparse = whos('P_sparse');
fprintf('Full matrix memory: %d bytes\n', info_full.bytes);
fprintf('Sparse matrix memory: %d bytes\n', info_sparse.bytes);
fprintf('Memory savings: %.1f%%\n', (1 - info_sparse.bytes/info_full.bytes)*100);

x0 = ones(n,1)/n; num_iter = 1000;

tic; for i=1:num_iter, xf = P_full' * x0; end, t_full = toc; %#ok<NASGU,ASGLU>
tic; for i=1:num_iter, xs = P_sparse' * x0; end, t_sparse = toc; %#ok<NASGU,ASGLU>
fprintf('Full matrix time:   %.4f s\n', t_full);
fprintf('Sparse matrix time: %.4f s\n', t_sparse);

fig16_4a = figure('Name','E16.4 - Sparsity Pattern');
spy(P_sparse); title('Sparsity Pattern of Transition Matrix'); grid on;
save_all(fig16_4a, 'e16_4_sparsity');

% Large sparse demo (no plots)
n_large = 1000;
P_large = sprand(n_large, n_large, 0.01);     % ~1% density
P_large = P_large + speye(n_large)*0.1;
P_large = spdiags(1./sum(P_large,2), 0, n_large, n_large) * P_large;
fprintf('Large sparse matrix (%dx%d) with %.2f%% density\n', n_large, n_large, 100*nnz(P_large)/(n_large^2));

%% Experiment 16.5: Gauss Elimination Implementation
fprintf('\n=== GAUSS ELIMINATION ===\n');

A_test = [4, -2, 1; -2, 4, -2; 1, -2, 4];
b_test = [11; -16; 17];

x_gauss = gauss_elimination(A_test, b_test);
fprintf('Gauss elimination solution:\n'); disp(x_gauss);

x_builtin = A_test \ b_test;
fprintf('MATLAB solution:\n'); disp(x_builtin);
fprintf('Difference norm: %e\n', norm(x_gauss - x_builtin));

% Stability sweep with controlled-condition SPD matrices (avoid gallery deps)
cond_numbers = [1e2, 1e6, 1e10, 1e14];
for c = cond_numbers
    A_cond = make_spd_with_condition(5, c);
    b_cond = rand(5,1);
    try
        x_g = gauss_elimination(A_cond, b_cond);
        x_b = A_cond \ b_cond;
        fprintf('Condition %.0e: Error norm = %e\n', c, norm(x_g - x_b));
    catch
        fprintf('Condition %.0e: Failed to solve\n', c);
    end
end

% Performance comparison
sizes = [100, 200, 500];
for nsz = sizes
    A_large = rand(nsz, nsz) + eye(nsz);
    b_large = rand(nsz, 1);

    tic; xg = gauss_elimination(A_large, b_large); tg = toc; %#ok<ASGLU,NASGU>
    tic; xb = A_large \ b_large; tb = toc;             %#ok<ASGLU,NASGU>
    fprintf('Size %dx%d - Gauss: %.4fs, MATLAB: %.4fs\n', nsz, nsz, tg, tb);
end

% Pivoting comparison
fprintf('\nTesting Gauss elimination with partial pivoting:\n');
A_pivot = [1e-20, 1; 1, 1];
b_pivot = [1; 2];

x_no_piv  = gauss_elimination(A_pivot, b_pivot);
x_piv     = gauss_elimination_pivot(A_pivot, b_pivot);
x_exact   = A_pivot \ b_pivot;

fprintf('Without pivoting: [%.6f, %.6f]\n', x_no_piv);
fprintf('With pivoting:    [%.6f, %.6f]\n', x_piv);
fprintf('MATLAB solution:  [%.6f, %.6f]\n', x_exact);

fprintf('\n--- Export Summary ---\nAll images saved as .fig and .png in:\n%s\n', OUTDIR);

%% ================= Local Functions =================
function save_all_fig_png(figHandle, baseName, outDir)
    if ~ishandle(figHandle), warning('Invalid figure handle for "%s".', baseName); return; end
    if ~exist(outDir, 'dir'), mkdir(outDir); end
    savefig(figHandle, fullfile(outDir, [baseName '.fig']));
    print(figHandle, fullfile(outDir, [baseName '.png']), '-dpng', '-r300');
end

function out = ternary(cond, a, b)
    if cond, out = a; else, out = b; end
end

function x = gauss_elimination(A, b)
    n = size(A,1); Ab = [A, b];
    for k = 1:n-1
        if Ab(k,k) == 0
            % simple swap with a nonzero pivot if available
            nz = find(Ab(k+1:end,k) ~= 0, 1);
            if ~isempty(nz)
                nz = nz + k;
                Ab([k nz],:) = Ab([nz k],:);
            end
        end
        for i = k+1:n
            if Ab(k,k) ~= 0
                m = Ab(i,k)/Ab(k,k);
                Ab(i,:) = Ab(i,:) - m*Ab(k,:);
            end
        end
    end
    x = zeros(n,1);
    for i = n:-1:1
        x(i) = (Ab(i,end) - Ab(i,1:i-1)*x(1:i-1)) / Ab(i,i);
    end
end

function x = gauss_elimination_pivot(A, b)
    n = size(A,1); Ab = [A, b];
    for k = 1:n-1
        [~, piv] = max(abs(Ab(k:n, k))); piv = piv + k - 1;
        if piv ~= k, Ab([k piv],:) = Ab([piv k],:); end
        for i = k+1:n
            if Ab(k,k) ~= 0
                m = Ab(i,k)/Ab(k,k);
                Ab(i,:) = Ab(i,:) - m*Ab(k,:);
            end
        end
    end
    x = zeros(n,1);
    for i = n:-1:1
        x(i) = (Ab(i,end) - Ab(i,1:i-1)*x(1:i-1)) / Ab(i,i);
    end
end

function A = make_spd_with_condition(n, condnum)
    % Create symmetric positive definite matrix with approximate condition number
    [Q,~] = qr(randn(n));                % random orthogonal
    s = logspace(0, log10(condnum), n);  % eigenvalues spanning condnum
    A = Q * diag(s) * Q';
    % Scale to improve numeric behavior
    A = A / norm(A, 2);
end
