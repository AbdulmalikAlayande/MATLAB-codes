%% Experiment 17 Suite (Optimized): Root Finding, Integration, ODEs, Fitting
% All image figures are saved in ./Experiment17figures as .fig and .png only.

clear; clc; close all;

%% ---------- Output Folder & Utilities ----------
OUTDIR = fullfile(pwd, 'Experiment17figures');
if ~exist(OUTDIR, 'dir'), mkdir(OUTDIR); end
save_all = @(fh, base) save_all_fig_png(fh, base, OUTDIR);

set(0, 'DefaultFigurePosition', [80 80 1100 800]);

%% Experiment 17.1: Newton's Method for Nonlinear Equations
f  = @(x) x.^3 + x - 3;
df = @(x) 3*x.^2 + 1;

starting_points = [0, 1, 2, -1];
tol = 1e-10; max_iter = 100;

fprintf('Newton''s Method Results for f(x) = x^3 + x - 3:\n');
fprintf('Starting Point |   Root Found   | Iterations | Converged\n');
fprintf('---------------|----------------|------------|----------\n');

fig17_1a = figure('Name','E17.1 - Newton Overview');
x_plot = linspace(-2, 2, 1000);
plot(x_plot, f(x_plot), 'b-', 'LineWidth', 2); hold on;
plot(x_plot, 0*x_plot, 'k--', 'LineWidth', 1);
xlabel('x'); ylabel('f(x)'); title('f(x) = x^3 + x - 3 and Newton''s Method'); grid on;

clr = ['r','g','m','c'];
for i = 1:numel(starting_points)
    try
        [root, iter, x_hist] = newton_method(f, df, starting_points(i), tol, max_iter);
        converged = iter < max_iter;
        fprintf('%13.2f | %14.6f | %10d | %9s\n', starting_points(i), root, iter, mat2str(converged));
        plot(x_hist, f(x_hist), [clr(i) 'o-'], 'MarkerSize', 4);
        plot(root, f(root), [clr(i) 's'], 'MarkerSize', 9, 'MarkerFaceColor', clr(i));
    catch
        fprintf('%13.2f | %14s | %10s | %9s\n', starting_points(i), 'Failed', 'N/A', 'No');
    end
end
legend('f(x)','y=0','x0=0','x0=1','x0=2','x0=-1','Location','best');
save_all(fig17_1a, 'e17_1_newton_overview');

% Convergence analysis (from x0=1)
[root_final, ~, x_hist_analysis] = newton_method(f, df, 1, 1e-12, 50);
err = abs(x_hist_analysis - root_final); err = err(1:end-1);
fig17_1b = figure('Name','E17.1 - Newton Convergence');
semilogy(1:numel(err), err, 'bo-','LineWidth',1.5);
xlabel('Iteration'); ylabel('Absolute Error'); title('Newton''s Method Convergence Rate'); grid on;
save_all(fig17_1b, 'e17_1_newton_convergence');

%% Experiment 17.2: Bisection Method for Nonlinear Equations

f = @(x) x.^3 + x - 3;

% Auto-detect a sign-change interval on [-2,2]
x_test = linspace(-2, 2, 200);
y_test = f(x_test);
sg = find(diff(sign(y_test))~=0);
if ~isempty(sg)
    a_init = x_test(sg(1)); b_init = x_test(sg(1)+1);
else
    a_init = 1; b_init = 2; % fallback
end

fprintf('\nBisection Method for f(x) = x^3 + x - 3:\n');
fprintf('Initial interval: [%.3f, %.3f]\n', a_init, b_init);
fprintf('f(%.3f) = %.6f, f(%.3f) = %.6f\n', a_init, f(a_init), b_init, f(b_init));

tol = 0.05; max_iter = 100;
[root_bis, iter_bis, intervals] = bisection_method(f, a_init, b_init, tol, max_iter);

fprintf('\nResults:\n');
fprintf('Root found: %.8f\n', root_bis);
fprintf('f(root) = %.8e\n', f(root_bis));
fprintf('Iterations required: %d\n', iter_bis);
fprintf('Final interval width: %.8f\n', intervals(end,2)-intervals(end,1));

fig17_2 = figure('Name','E17.2 - Bisection');
tiledlayout(2,1);

nexttile;
xx = linspace(a_init-0.5, b_init+0.5, 1000);
plot(xx, f(xx), 'b-', 'LineWidth', 2); hold on; plot(xx, 0*xx, 'k--');
plot([a_init b_init], [f(a_init) f(b_init)], 'ro', 'MarkerSize', 8);
plot(root_bis, f(root_bis), 'gs', 'MarkerSize', 10, 'MarkerFaceColor','g');
xlabel('x'); ylabel('f(x)'); title('Bisection Method'); legend('f(x)','y=0','Initial points','Root','Location','best'); grid on;

nexttile;
w = intervals(:,2)-intervals(:,1);
semilogy(0:numel(w)-1, w, 'bo-'); xlabel('Iteration'); ylabel('Interval Width'); title('Bisection Convergence'); grid on;
save_all(fig17_2, 'e17_2_bisection');

theoretical_iters = ceil(log2((b_init - a_init)/tol));
fprintf('Theoretical minimum iterations: %d\n', theoretical_iters);
fprintf('Actual iterations: %d\n', iter_bis);

%% Experiment 17.3: Numerical Integration (Trapezoidal Rule)
f = @(x) x.^2; a = 0; b = 1; exact = 1/3;

fprintf('\nNumerical Integration of ∫_0^1 x^2 dx (Trapezoidal):\n');
fprintf('Exact solution: %.10f\n\n', exact);

% h = 1 (n=1)
n_h1 = 1;
I_h1 = trapezoidal_rule(f, a, b, n_h1);
err_h1 = abs(I_h1 - exact);
fprintf('With h = 1 (n = %d): Approx = %.10f | AbsErr = %.10f | RelErr = %.6f%%\n\n', ...
        n_h1, I_h1, err_h1, 100*err_h1/exact);

% Multiple step sizes
step_sizes = [1, 0.5, 0.25, 0.1, 0.05, 0.01, 0.005];
n_values   = round((b-a)./step_sizes);
vals = zeros(size(step_sizes)); errs = zeros(size(step_sizes));

fprintf('Step Size Analysis:\n');
fprintf('   h    |    n    | Approximation | Absolute Error | Relative Error\n');
fprintf('--------|---------|---------------|----------------|---------------\n');
for i = 1:numel(step_sizes)
    vals(i) = trapezoidal_rule(f, a, b, n_values(i));
    errs(i) = abs(vals(i) - exact);
    fprintf('%7.3f | %7.0f | %13.10f | %14.2e | %12.6f%%\n', ...
        step_sizes(i), n_values(i), vals(i), errs(i), 100*errs(i)/exact);
end

fig17_3 = figure('Name','E17.3 - Trapezoidal');
tiledlayout(2,2);

% (1) single interval visualization
nexttile;
xf = linspace(a,b,1000); yf = f(xf);
plot(xf,yf,'b-','LineWidth',2); hold on;
plot([a b],[f(a) f(b)],'r-','LineWidth',2);
fill([a a b b],[0 f(a) f(b) 0],'r','FaceAlpha',0.3);
xlabel('x'); ylabel('f(x)'); title('Trapezoidal Rule (h=1)'); grid on; legend('x^2','trap approx');

% (2) demo with n=4
nexttile;
n_demo=4; x_demo=linspace(a,b,n_demo+1); y_demo=f(x_demo);
plot(xf,yf,'b-','LineWidth',2); hold on;
for k=1:n_demo
    xs=[x_demo(k) x_demo(k+1)]; ys=[y_demo(k) y_demo(k+1)];
    plot(xs,ys,'r-','LineWidth',2);
    fill([xs fliplr(xs)],[0 0 fliplr(ys)],'r','FaceAlpha',0.3);
end
xlabel('x'); ylabel('f(x)'); title(sprintf('Trapezoidal Rule (n=%d)',n_demo)); grid on;

% (3) error vs h (log-log)
nexttile;
loglog(step_sizes, errs, 'bo-','MarkerSize',8,'LineWidth',2); hold on;
h_th = logspace(-2,0,100); err_th = 0.01*h_th.^2;
loglog(h_th, err_th, 'r--','LineWidth',1);
xlabel('Step Size (h)'); ylabel('Absolute Error'); title('Error vs Step Size'); legend('Computed','O(h^2) ref'); grid on;

% (4) integral vs n
nexttile;
semilogx(n_values, vals, 'go-','MarkerSize',8,'LineWidth',2); hold on;
semilogx(n_values, exact+0*n_values, 'r--','LineWidth',2);
xlabel('Number of Intervals (n)'); ylabel('Integral Value'); title('Convergence to Exact'); legend('Trapezoidal','Exact'); grid on;
save_all(fig17_3, 'e17_3_trapezoidal');

% Observed order
fprintf('\nOrder of Convergence Analysis:\n');
for i=2:numel(errs)
    if errs(i)>0 && errs(i-1)>0
        p = log(errs(i-1)/errs(i)) / log(step_sizes(i-1)/step_sizes(i));
        fprintf('Between h=%.3f and h=%.3f: Order ≈ %.2f\n', step_sizes(i-1), step_sizes(i), p);
    end
end

%% Experiment 17.4: First-Order ODE with Euler's Method
a = 0.1; N0 = 1000; t_final = 10; exactN = @(t) N0*exp(a*t);
fN = @(t,N) a*N;

step_sizes = [2, 1, 0.5];
fprintf('\nEuler''s Method for dN/dt = %.2f*N, N(0) = %d:\n\n', a, N0);
fprintf('Step Size | Final Value | Exact Value | Absolute Error | Relative Error\n');
fprintf('----------|-------------|-------------|----------------|---------------\n');

fig17_4a = figure('Name','E17.4 - Euler Population');
t_exact = linspace(0,t_final,1000); N_exact = exactN(t_exact);
plot(t_exact, N_exact, 'k-','LineWidth',3); hold on;
leg = {'Exact Solution'};
for i=1:numel(step_sizes)
    h=step_sizes(i);
    [t_eul, N_eul] = euler_scalar(fN, 0, N0, h, t_final);
    Nfe = exactN(t_final); Nnum = N_eul(end);
    abse = abs(Nnum - Nfe); rele = 100*abse/Nfe;
    fprintf('%9.1f | %11.2f | %11.2f | %14.2f | %12.4f%%\n', h, Nnum, Nfe, abse, rele);
    col = {'r','g','b'}; plot(t_eul, N_eul, [col{i} '-'],'LineWidth',2);
    if i<=2, plot(t_eul, N_eul, 'o','Color',col{i},'MarkerSize',4); end
    leg{end+1} = sprintf('Euler h=%.1f', h);
end
xlabel('Time (years)'); ylabel('Population N(t)'); title('Population Growth by Euler''s Method'); legend(leg,'Location','northwest'); grid on;
save_all(fig17_4a, 'e17_4_euler_population');

% Error evolution for each h
fig17_4b = figure('Name','E17.4 - Euler Error Evolution');
tiledlayout(numel(step_sizes),1);
tf = linspace(0,t_final,100); Nfex = exactN(tf);
for i=1:numel(step_sizes)
    h=step_sizes(i); [t_eul, N_eul]=euler_scalar(fN,0,N0,h,t_final);
    N_interp = interp1(t_eul, N_eul, tf, 'linear');
    errt = abs(N_interp - Nfex);
    nexttile; semilogy(tf, errt, [col{i} '-'],'LineWidth',2);
    xlabel('Time (years)'); ylabel('Abs Error'); title(sprintf('Error Evolution (h=%.1f)',h)); grid on;
end
save_all(fig17_4b, 'e17_4_euler_error_evolution');

% Global error vs h
h_vals = logspace(-2,0,20); gerr = zeros(size(h_vals));
for i=1:numel(h_vals)
    [~, Ntmp] = euler_scalar(fN,0,N0,h_vals(i),t_final);
    gerr(i) = abs(Ntmp(end)-exactN(t_final));
end
fig17_4c = figure('Name','E17.4 - Euler Global Error');
loglog(h_vals, gerr, 'bo-','MarkerSize',6,'LineWidth',2); hold on;
ref = gerr(end) * (h_vals/h_vals(end));
loglog(h_vals, ref, 'r--','LineWidth',2);
xlabel('Step Size h'); ylabel('Global Error at t=10'); title('Global Error vs Step Size'); legend('Computed','O(h) ref','Location','best'); grid on;
save_all(fig17_4c, 'e17_4_euler_global_error');

% Stability mini-study
a_vals=[0.1,0.5,1.0,2.0]; h_test=1.0; t_test=5;
fig17_4d = figure('Name','E17.4 - Euler Stability');
tiledlayout(2,2);
for i=1:numel(a_vals)
    a_c = a_vals(i); f_c=@(t,N) a_c*N; exact_c=@(t) N0*exp(a_c*t);
    [t_s,N_s] = euler_scalar(f_c,0,N0,h_test,t_test);
    tx = linspace(0,t_test,200); Nx = exact_c(tx);
    nexttile; plot(tx,Nx,'k-','LineWidth',2); hold on; plot(t_s,N_s,'ro-','MarkerSize',4);
    xlabel('Time'); ylabel('Population'); title(sprintf('a=%.1f, h=%.1f',a_c,h_test)); legend('Exact','Euler'); grid on;
    fprintf('a = %.1f: Stability factor a*h = %.2f\n', a_c, a_c*h_test);
end
save_all(fig17_4d, 'e17_4_euler_stability');

%% Experiment 17.5: Bacteria Growth Model (Euler)
r = 0.8; N0 = 1000; t_final = 5; exactB = @(t) N0*exp(r*t);
fB = @(t,N) r*N;

fprintf('\nBacteria Growth: dN/dt = %.1f*N, N(0) = %d\n\n', r, N0);
fprintf('Step Size | Final Value | Exact Value | Absolute Error | Relative Error\n');
fprintf('----------|-------------|-------------|----------------|---------------\n');

step_sizes = [0.5, 0.25, 0.1, 0.05];
fig17_5a = figure('Name','E17.5 - Bacteria Growth');
tx = linspace(0,t_final,1000); Nx = exactB(tx);
plot(tx, Nx, 'k-','LineWidth',3); hold on;
leg = {'Exact Solution'};
cols = {'r','g','b','m'};
for i=1:numel(step_sizes)
    h = step_sizes(i);
    [tE, NE] = euler_scalar(fB,0,N0,h,t_final);
    Nfe = exactB(t_final); Nnum = NE(end);
    ae = abs(Nnum-Nfe); re = 100*ae/Nfe;
    fprintf('%9.2f | %11.2f | %11.2f | %14.2f | %12.4f%%\n', h, Nnum, Nfe, ae, re);
    plot(tE, NE, [cols{i} '-'],'LineWidth',2);
    if h >= 0.25, plot(tE, NE, 'o','Color',cols{i}(1),'MarkerSize',4); end
    leg{end+1} = sprintf('Euler h=%.2f',h);
end
xlabel('Time'); ylabel('Population N(t)'); title('Bacteria Growth Model Comparison'); legend(leg,'Location','northwest'); grid on;
save_all(fig17_5a, 'e17_5_bacteria_growth');

% Error vs h and error evolution
fig17_5b = figure('Name','E17.5 - Bacteria Errors');
tiledlayout(2,1);

% top: global error vs h
nexttile;
h_range = logspace(-2,-0.3,30);
errs = zeros(size(h_range));
for i=1:numel(h_range)
    [~, Ntest] = euler_scalar(fB,0,N0,h_range(i),t_final);
    errs(i) = abs(Ntest(end) - exactB(t_final));
end
loglog(h_range, errs, 'bo-','MarkerSize',4); hold on;
loglog(h_range, errs(end)*(h_range/h_range(end)), 'r--','LineWidth',2);
xlabel('Step Size h'); ylabel('Global Error'); title('Error vs Step Size'); legend('Computed Error','O(h) ref'); grid on;

% bottom: error evolution for h=0.1
nexttile;
h_demo = 0.1; [tD, ND] = euler_scalar(fB,0,N0,h_demo,t_final); N_exact_demo = exactB(tD);
plot(tD, abs(ND - N_exact_demo), 'ro-','MarkerSize',6);
xlabel('Time'); ylabel('Absolute Error'); title(sprintf('Error Evolution (h = %.2f)', h_demo)); grid on;
save_all(fig17_5b, 'e17_5_bacteria_errors');

fprintf('\nDetailed Results for h = 0.1:\n');
fprintf('Time | Euler Value | Exact Value | Error\n');
fprintf('-----|-------------|-------------|------\n');
for i=1:min(11,numel(tD))
    fprintf('%4.1f | %11.2f | %11.2f | %5.2f\n', tD(i), ND(i), N_exact_demo(i), abs(ND(i)-N_exact_demo(i)));
end

%% Experiment 17.6: System of First-Order ODEs (returns figs)
figs_176 = Experiment17_6();
save_all(figs_176(1), 'e17_6_xyz_time');
save_all(figs_176(2), 'e17_6_phase_traj');
save_all(figs_176(3), 'e17_6_phase_multi');

%% Experiment 17.7: Heat Conduction (Crank-Nicolson)
figs_177 = experiment_17_7();
save_all(figs_177(1), 'e17_7_heat_profiles');
save_all(figs_177(2), 'e17_7_heat_surface');

%% Experiment 17.8: Runge-Kutta Methods (Van der Pol)
figs_178 = experiment_17_8();
save_all(figs_178(1), 'e17_8_timeseries_phase');
save_all(figs_178(2), 'e17_8_behavior_vs_c');

%% Experiment 17.9: Radioactive Decay Chain
figs_179 = Experiment17_9();
save_all(figs_179(1), 'e17_9_decay_components');
save_all(figs_179(2), 'e17_9_mass_conservation');

%% Experiment 17.10: Cubic Polynomial Fitting (non-interactive)
figs_1710 = experiment_17_10();
save_all(figs_1710(1), 'e17_10_cubic_fit_and_metrics');
save_all(figs_1710(2), 'e17_10_residual_hist');

% Optional demo (no plots saved)
demo_polynomial_operations();

fprintf('\n--- Export Summary ---\nAll images saved as .fig and .png in:\n%s\n', OUTDIR);

%% ========================= Local Functions =========================
function save_all_fig_png(figHandle, baseName, outDir)
    if ~ishandle(figHandle), warning('Invalid figure handle for "%s".', baseName); return; end
    if ~exist(outDir,'dir'), mkdir(outDir); end
    savefig(figHandle, fullfile(outDir, [baseName '.fig']));
    print(figHandle, fullfile(outDir, [baseName '.png']), '-dpng', '-r300');
end

function [root, iterations, x_history] = newton_method(f, df, x0, tol, max_iter)
    x_history = x0; x_current = x0;
    for i = 1:max_iter
        fx = f(x_current); dfx = df(x_current);
        if abs(dfx) < eps, error('Derivative too small - possible stationary point'); end
        x_next = x_current - fx/dfx;
        x_history(end+1) = x_next; %#ok<AGROW>
        if abs(x_next - x_current) < tol
            root = x_next; iterations = i; return;
        end
        x_current = x_next;
    end
    root = x_current; iterations = max_iter; warning('Maximum iterations reached');
end

function [root, iterations, interval_history] = bisection_method(f, a, b, tol, max_iter)
    if f(a)*f(b) > 0, error('f(a) and f(b) must have opposite signs'); end
    interval_history = [a b];
    for i = 1:max_iter
        c = (a+b)/2; fc = f(c);
        interval_history(end+1,:) = [a b]; %#ok<AGROW>
        if abs(fc) < tol || (b-a)/2 < tol
            root = c; iterations = i; return;
        end
        if f(a)*fc < 0, b = c; else, a = c; end
    end
    root = (a+b)/2; iterations = max_iter; warning('Maximum iterations reached');
end

function I = trapezoidal_rule(f, a, b, n)
    x = linspace(a,b,n+1); y = f(x); h = (b-a)/n;
    I = h * (y(1)/2 + sum(y(2:end-1)) + y(end)/2);
end

function [t, y] = euler_scalar(f, t0, y0, h, t_final)
    t = t0:h:t_final; n = numel(t); y = zeros(1,n); y(1) = y0;
    for i=1:n-1, y(i+1) = y(i) + h * f(t(i), y(i)); end
end

function figs = Experiment17_6()
    % System (as given in the prompt)
    odefun = @(t, v) [10*(v(2)-v(1));
                      27*v(1) - v(2);      % from -x + 28x - y
                      v(1)*v(2) - (8/3)*v(3)];
    t_span = [0 20]; ic = [1;1;1];

    [t, sol] = ode23(odefun, t_span, ic);
    x=sol(:,1); y=sol(:,2); z=sol(:,3);

    figs(1) = figure('Name','E17.6 - x,y,z vs t');
    tiledlayout(3,1); nexttile; plot(t,x,'r-','LineWidth',2); grid on; xlabel('t'); ylabel('x(t)'); title('x(t)');
    nexttile; plot(t,y,'g-','LineWidth',2); grid on; xlabel('t'); ylabel('y(t)'); title('y(t)');
    nexttile; plot(t,z,'b-','LineWidth',2); grid on; xlabel('t'); ylabel('z(t)'); title('z(t)');

    figs(2) = figure('Name','E17.6 - Phase Space');
    plot3(x,y,z,'k-','LineWidth',1.5); grid on; xlabel('x'); ylabel('y'); zlabel('z'); title('Phase Space Trajectory');

    figs(3) = figure('Name','E17.6 - Phase, Different ICs');
    hold on;
    colors = ['r','g','b','m','c'];
    ICs = [1 1 1; 2 2 2; 0.5 0.5 0.5; -1 -1 -1; 3 1 2];
    for i=1:size(ICs,1)
        [~, soli] = ode23(odefun, t_span, ICs(i,:));
        plot3(soli(:,1),soli(:,2),soli(:,3), colors(i), 'LineWidth',1.5);
    end
    xlabel('x'); ylabel('y'); zlabel('z'); title('Phase Trajectories for Different ICs'); legend('IC: [1,1,1]','[2,2,2]','[0.5,0.5,0.5]','[-1,-1,-1]','[3,1,2]'); grid on;
end

function figs = experiment_17_7()
    L=1; T_final=0.1; nx=51; nt=100;
    dx = L/(nx-1); dt = T_final/nt; x = linspace(0,L,nx);
    alpha=1; r = alpha*dt/(dx^2);

    u = zeros(nx, nt+1);
    for i=1:nx
        if x(i) <= 0.5, u(i,1) = 2*x(i); else, u(i,1) = 2*(1-x(i)); end
    end
    u(1,:) = 0; u(end,:) = 0;

    A = zeros(nx-2); B = zeros(nx-2);
    for i=1:nx-2
        if i>1,  A(i,i-1) = -r/2;  B(i,i-1) =  r/2; end
        A(i,i)   = 1 + r;          B(i,i)   = 1 - r;
        if i<nx-2, A(i,i+1) = -r/2;  B(i,i+1) =  r/2; end
    end

    for n=1:nt
        rhs = B * u(2:end-1, n);
        u(2:end-1, n+1) = A \ rhs;
    end

    figs(1) = figure('Name','E17.7 - Temperature Profiles');
    ts = [1, 26, 51, 101];
    for i=1:numel(ts)
        subplot(2,2,i); plot(x, u(:,ts(i)), 'b-','LineWidth',2);
        xlabel('x'); ylabel('u(x,t)'); title(sprintf('t = %.3f', (ts(i)-1)*dt)); grid on; ylim([0 1]);
    end

    figs(2) = figure('Name','E17.7 - Heat Surface');
    [X,T] = meshgrid(x, 0:dt:T_final); surf(X,T,u'); xlabel('x'); ylabel('t'); zlabel('u'); title('Heat Conduction: Temperature Evolution'); colorbar;
end

function figs = experiment_17_8()
    % Van der Pol oscillator studies
    c_values = [0.1, 1, 5];

    figs(1) = figure('Name','E17.8 - Time Series & Phase');
    tiledlayout(3,2);
    for idx=1:numel(c_values)
        c = c_values(idx);
        odefun = @(t,x) [x(2); c*(1 - x(1)^2)*x(2) - x(1)];
        t_span=[0 20]; x0=[2;0];

        [t45, x45] = ode45(odefun, t_span, x0);
        [tr4, xr4] = runge_kutta_4(odefun, t_span, x0, 0.01);

        nexttile; plot(t45, x45(:,1),'r-','LineWidth',2); hold on; plot(tr4, xr4(:,1),'b--','LineWidth',1);
        xlabel('t'); ylabel('x_1'); title(sprintf('Time Series, c = %.1f',c)); legend('ode45','RK4'); grid on;

        nexttile; plot(x45(:,1), x45(:,2),'r-','LineWidth',2); hold on; plot(xr4(:,1), xr4(:,2),'b--','LineWidth',1);
        xlabel('x_1'); ylabel('x_2'); title(sprintf('Phase Portrait, c = %.1f',c)); legend('ode45','RK4'); grid on;
    end

    figs(2) = figure('Name','E17.8 - Behavior vs c');
    c_range = linspace(0.1,10,50); maxdisp = zeros(size(c_range));
    for i=1:numel(c_range)
        c = c_range(i); of=@(t,x)[x(2); c*(1-x(1)^2)*x(2)-x(1)];
        [~, xs] = ode45(of, [0 50], [2;0]);
        K = max(1, size(xs,1)-100);
        maxdisp(i) = max(abs(xs(K:end,1)));
    end
    plot(c_range, maxdisp, 'b-','LineWidth',2); xlabel('c'); ylabel('max |x_1|'); title('System Behavior vs c'); grid on;
end

function [t, x] = runge_kutta_4(odefun, t_span, x0, h)
    t = t_span(1):h:t_span(2); n = numel(t); m = numel(x0);
    x = zeros(n,m); x(1,:) = x0.';
    for i=1:n-1
        k1 = odefun(t(i), x(i,:)');
        k2 = odefun(t(i)+h/2, x(i,:)'+h*k1/2);
        k3 = odefun(t(i)+h/2, x(i,:)'+h*k2/2);
        k4 = odefun(t(i)+h,   x(i,:)'+h*k3);
        x(i+1,:) = x(i,:) + (h/6)*(k1'+2*k2'+2*k3'+k4');
    end
end

function figs = Experiment17_9()
    % Sr92 -> Y92 -> Zr92
    lambda1 = 0.693/2.66; lambda2 = 0.693/3.54;
    odefun = @(t,N)[-lambda1*N(1); lambda1*N(1)-lambda2*N(2); lambda2*N(2)];
    N0=[1000;0;0]; t_span=[0 20];

    tA = linspace(0,20,1000);
    N1 = N0(1)*exp(-lambda1*tA);
    N2 = N0(1)*lambda1/(lambda2-lambda1) * (exp(-lambda1*tA)-exp(-lambda2*tA));
    N3 = N0(1)*(1 - exp(-lambda1*tA) - lambda1/(lambda2-lambda1)*(exp(-lambda1*tA)-exp(-lambda2*tA)));

    [t23, N23] = ode23(odefun, t_span, N0);
    [t45, N45] = ode45(odefun, t_span, N0);
    [tE, NE]   = euler_system(odefun, t_span, N0, 0.1);

    figs(1) = figure('Name','E17.9 - Decay Components');
    tiledlayout(3,1);

    nexttile; plot(tA,N1,'k-','LineWidth',2); hold on; plot(t23,N23(:,1),'r--','LineWidth',1.5); plot(t45,N45(:,1),'b:','LineWidth',1.5); plot(tE,NE(:,1),'g-.','LineWidth',1.5);
    xlabel('Time (h)'); ylabel('N_1'); title('Strontium-92'); legend('Analytical','ode23','ode45','Euler'); grid on;

    nexttile; plot(tA,N2,'k-','LineWidth',2); hold on; plot(t23,N23(:,2),'r--','LineWidth',1.5); plot(t45,N45(:,2),'b:','LineWidth',1.5); plot(tE,NE(:,2),'g-.','LineWidth',1.5);
    xlabel('Time (h)'); ylabel('N_2'); title('Yttrium-92'); legend('Analytical','ode23','ode45','Euler'); grid on;

    nexttile; plot(tA,N3,'k-','LineWidth',2); hold on; plot(t23,N23(:,3),'r--','LineWidth',1.5); plot(t45,N45(:,3),'b:','LineWidth',1.5); plot(tE,NE(:,3),'g-.','LineWidth',1.5);
    xlabel('Time (h)'); ylabel('N_3'); title('Zirconium-92'); legend('Analytical','ode23','ode45','Euler'); grid on;

    figs(2) = figure('Name','E17.9 - Mass Conservation');
    tot23 = sum(N23,2); tot45 = sum(N45,2); totE = sum(NE,2);
    plot(t23, tot23, 'r-','LineWidth',2); hold on; plot(t45, tot45,'b--','LineWidth',2); plot(tE, totE, 'g:','LineWidth',2);
    plot([0 20], [N0(1) N0(1)], 'k--','LineWidth',1);
    xlabel('Time (h)'); ylabel('Total Atoms'); title('Conservation of Mass Check'); legend('ode23','ode45','Euler','Theoretical'); grid on;

    % Small table-like print
    fprintf('\nComparison at t = 0:0.1:1.0 (N1 component):\n');
    fprintf('t\tAnalytical\tode23\t\tode45\t\tEuler\t\t|ode23-Anal|\n');
    for tt = 0:0.1:1.0
        N1ex = N0(1)*exp(-lambda1*tt);
        if tt<=max(t23)
            N1_23 = interp1(t23,N23(:,1),tt);
            N1_45 = interp1(t45,N45(:,1),tt);
            N1_E  = interp1(tE, NE(:,1), tt);
            fprintf('%.1f\t%8.2f\t%8.2f\t%8.2f\t%8.2f\t%8.2f\n', tt, N1ex, N1_23, N1_45, N1_E, abs(N1_23-N1ex));
        end
    end
end

function [t, y] = euler_system(odefun, t_span, y0, h)
    t = t_span(1):h:t_span(2); n = numel(t); m = numel(y0);
    y = zeros(n,m); y(1,:) = y0.';
    for i=1:n-1
        dydt = odefun(t(i), y(i,:)');
        y(i+1,:) = y(i,:) + h*dydt.';
    end
end

function figs = experiment_17_10()
    % Non-interactive: always use sample data
    fprintf('\nCubic Polynomial Fitting to Sample Data (auto mode)\n');
    x_true = linspace(0,10,11);
    y_true = 2*x_true.^3 - 5*x_true.^2 + 3*x_true + 1;
    noise  = 50*randn(size(x_true));
    x_data = x_true(:); 
    y_data = (y_true + noise)
    y_data= y_data(:) ;

    n_points = numel(x_data);
    max_degree = min(n_points-1, 6);
    degrees = 1:max_degree;

    coeffs = cell(numel(degrees),1); r2 = zeros(size(degrees)); rmse = zeros(size(degrees)); aic = zeros(size(degrees));
    for i=1:numel(degrees)
        p = polyfit(x_data, y_data, degrees(i));
        coeffs{i} = p;
        y_fit = polyval(p, x_data);
        ss_res = sum((y_data - y_fit).^2);
        ss_tot = sum((y_data - mean(y_data)).^2);
        r2(i)   = 1 - ss_res/ss_tot;
        rmse(i) = sqrt(mean((y_data - y_fit).^2));
        n = numel(y_data); k = degrees(i)+1; aic(i) = n*log(ss_res/n) + 2*k;
    end
    [~, idx_r2]  = max(r2);
    [~, idx_rmse]= min(rmse);
    [~, idx_aic] = min(aic);

    fprintf('\nFit Quality:\nDegree\tR^2\t\tRMSE\t\tAIC\n');
    for i=1:numel(degrees), fprintf('%d\t%.4f\t\t%.4f\t\t%.2f\n', degrees(i), r2(i), rmse(i), aic(i)); end
    fprintf('Best degree by R^2: %d | by RMSE: %d | by AIC: %d\n', degrees(idx_r2), degrees(idx_rmse), degrees(idx_aic));

    if max_degree >= 3
        p3 = coeffs{degrees==3};
        fprintf('\nCubic: y = %.4fx^3 + %.4fx^2 + %.4fx + %.4f\n', p3);

        xs = linspace(min(x_data), max(x_data), 200);
        y3s = polyval(p3, xs);
        y3d = polyval(p3, x_data);

        figs(1) = figure('Name','E17.10 - Fit & Metrics');
        tiledlayout(2,2);

        nexttile; plot(x_data, y_data, 'ro','MarkerSize',8,'MarkerFaceColor','r'); hold on; plot(xs, y3s, 'b-','LineWidth',2);
        xlabel('X'); ylabel('Y'); title('Cubic Polynomial Fit'); legend('Data','Cubic Fit'); grid on;

        nexttile; res = y_data - y3d; plot(x_data, res, 'go','MarkerSize',6); hold on; plot([min(x_data) max(x_data)],[0 0],'k--');
        xlabel('X'); ylabel('Residuals'); title('Residuals'); grid on;

        nexttile; plot(degrees, r2, 'b-o','LineWidth',2,'MarkerSize',6); xlabel('Degree'); ylabel('R^2'); title('R^2 vs Degree'); grid on;
        nexttile; plot(degrees, rmse, 'r-s','LineWidth',2,'MarkerSize',6); xlabel('Degree'); ylabel('RMSE'); title('RMSE vs Degree'); grid on;

        figs(2) = figure('Name','E17.10 - Residual Histogram');
        histogram(res, 'Normalization','probability'); xlabel('Residual'); ylabel('Probability'); title('Residual Distribution'); grid on;
    else
        % Fallback if too few points (won't happen with sample data)
        figs(1) = figure('Name','E17.10 - Not Enough Data'); plot(x_data,y_data,'ro'); title('Insufficient Data'); grid on;
        figs(2) = figs(1);
    end

    results.x_data = x_data; results.y_data = y_data; results.degrees=degrees;
    results.coefficients = coeffs; results.r_squared = r2; results.rmse = rmse; results.aic = aic;
    assignin('base','polynomial_fit_results',results);
    fprintf('Results saved to workspace as ''polynomial_fit_results''.\n');
end

function demo_polynomial_operations()
    fprintf('\nDemo: polynomial operations\n');
    p = [2 -3 1 -5]; fprintf('Polynomial: 2x^3 - 3x^2 + x - 5\n');
    for xv = [0 1 2 -1]
        fprintf('f(%.1f) = %.2f\n', xv, polyval(p, xv));
    end
    rts = roots(p); fprintf('\nRoots:\n');
    for k=1:numel(rts)
        if isreal(rts(k)), fprintf('x = %.4f\n', rts(k));
        else, fprintf('x = %.4f + %.4fi\n', real(rts(k)), imag(rts(k)));
        end
    end
    pd = polyder(p); fprintf('\nDerivative: %.1fx^2 + %.1fx + %.1f\n', pd(1), pd(2), pd(3));
end
