%% Experiment 19 — Meta-heuristic Optimization (Constrained)

clear; clc; close all;
rng(42);
FIGDIR = 'Figures_Exp19';                       % use char to avoid string/char issues
if exist(FIGDIR,'dir') ~= 7, mkdir(FIGDIR); end

%% ============ 19.1 Genetic Algorithm (GA): f(x,y) with constraints ============
% Problem:
%   Minimize f(x,y) = x^2 + y^2 + 10*sin(x)
%   s.t.  g1(x,y) = x^2 + y^2 - 1 <= 0       (inside unit circle)
%         g2(x)   = 0.5 - x   <= 0           (x >= 0.5)
%         g3(y)   = 0.5 - y   <= 0           (y >= 0.5)
% Bounds used: [-1.5, 1.5] for both x and y
fprintf('\n=== 19.1 GA (2D) ===\n');

obj19_1 = @(z) (z(1).^2 + z(2).^2 + 10*sin(z(1)));
con19_1 = @(z) [z(1).^2 + z(2).^2 - 1, 0.5 - z(1), 0.5 - z(2)]; % <= 0
lb = [-1.5; -1.5]; ub = [1.5; 1.5];

paramsGA = struct('pop', 60, 'iters', 120, 'pc', 0.8, 'pm', 0.15, 'wpen', 1e4);

[best19_1, bestf19_1, histGA] = simpleGA2D(obj19_1, con19_1, lb, ub, paramsGA);

fig = figure('Name','19.1 GA Convergence');
plot(histGA.best_f,'LineWidth',2); grid on;
xlabel('Generation'); ylabel('Best Penalized f');
title('19.1 GA: Convergence');
saveFig19(fig, FIGDIR, 'exp19_1_ga_convergence');

fig = figure('Name','19.1 GA Scatter (last gen)');
scatter(histGA.last_pop(:,1), histGA.last_pop(:,2), 24, 'filled'); hold on;
th = linspace(0,2*pi,200);
plot(cos(th), sin(th),'k--'); % unit circle
xline(0.5,'r--'); yline(0.5,'r--');
plot(best19_1(1),best19_1(2),'gp','MarkerSize',12,'MarkerFaceColor','g');
axis equal; grid on; xlabel('x'); ylabel('y');
title(sprintf('19.1 GA: Best (%.4f, %.4f)',best19_1(1),best19_1(2)));
saveFig19(fig, FIGDIR, 'exp19_1_ga_scatter');

fprintf('Best 19.1: x=%.6f, y=%.6f, f=%.6f\n', best19_1(1),best19_1(2), obj19_1(best19_1));

%% ============ 19.2 PSO: constrained multivariable (2D) =======================
% Problem:
%   Minimize f(x,y) = x^2 + y^2 + 10*sin(x) + 10*sin(y)
%   s.t.  g1 = x + y - 2 <= 0
%         g2 = -1.5 - x  <= 0   (x >= -1.5)
%         g3 = y - 1.5   <= 0   (y <= 1.5)
fprintf('\n=== 19.2 PSO (2D) ===\n');

obj19_2 = @(z) (z(1).^2 + z(2).^2 + 10*sin(z(1)) + 10*sin(z(2)));
con19_2 = @(z) [z(1)+z(2)-2, -1.5 - z(1), z(2)-1.5]; % <=0
lb = [-2; -2];  ub = [2; 2];

paramsPSO = struct('swarm', 50, 'iters', 150, 'w', 0.72, 'c1', 1.5, 'c2', 1.5, 'wpen', 5e4);

[gbest19_2, gbval19_2, histPSO] = simplePSO2D(obj19_2, con19_2, lb, ub, paramsPSO);

fig = figure('Name','19.2 PSO Convergence');
plot(histPSO.gbest_f, 'LineWidth',2); grid on;
xlabel('Iteration'); ylabel('Best Penalized f');
title('19.2 PSO: Convergence');
saveFig19(fig, FIGDIR, 'exp19_2_pso_convergence');

fig = figure('Name','19.2 PSO Swarm (last iter)');
scatter(histPSO.last_pos(:,1), histPSO.last_pos(:,2), 24, 'filled'); hold on;
plot(gbest19_2(1), gbest19_2(2), 'gp','MarkerSize',12,'MarkerFaceColor','g');
line([lb(1),lb(1)],[lb(2),ub(2)],'LineStyle','--'); line([ub(1),ub(1)],[lb(2),ub(2)],'LineStyle','--');
line([lb(1),ub(1)],[lb(2),lb(2)],'LineStyle','--'); line([lb(1),ub(1)],[ub(2),ub(2)],'LineStyle','--');
grid on; xlabel('x'); ylabel('y');
title(sprintf('19.2 PSO: Best (%.4f, %.4f)', gbest19_2(1), gbest19_2(2)));
saveFig19(fig, FIGDIR, 'exp19_2_pso_swarm');

fprintf('Best 19.2: x=%.6f, y=%.6f, f=%.6f\n', gbest19_2(1),gbest19_2(2), obj19_2(gbest19_2));

%% ============ 19.3 Simulated Annealing (SA): 1D constrained ================
% Problem:
%   Minimize f(x) = x^2 + 10*sin(x)
%   s.t.  1 - x <= 0 (x >= 1),  x - 2 <= 0 (x <= 2)
fprintf('\n=== 19.3 SA (1D) ===\n');

obj19_3 = @(x) (x.^2 + 10*sin(x));
con19_3 = @(x) [1 - x, x - 2]; % <=0
lb = 0; ub = 3;

paramsSA = struct('iters', 2000, 'T0', 2.5, 'alpha', 0.995, 'step', 0.2, 'wpen', 1e4);
[x19_3, f19_3, traceSA] = simpleSA1D(obj19_3, con19_3, lb, ub, paramsSA);

fig = figure('Name','19.3 SA Convergence');
plot(traceSA.f,'LineWidth',1.5); grid on;
xlabel('Iteration'); ylabel('Penalized f'); title('19.3 SA: Convergence');
saveFig19(fig, FIGDIR, 'exp19_3_sa_convergence');

fprintf('Best 19.3: x=%.6f, f=%.6f\n', x19_3, obj19_3(x19_3));

%% ============ 19.4 Differential Evolution (DE): 1D constrained =============
% Problem:
%   Minimize f(x) = x^2 + 10*sin(x)
%   s.t. g1 = 0.2 - x.^2 <= 0 (|x| >= sqrt(0.2)), g2 = x - 2 <= 0 (x <= 2)
fprintf('\n=== 19.4 DE (1D) ===\n');

obj19_4 = @(x) (x.^2 + 10*sin(x));
con19_4 = @(x) [0.2 - x.^2, x - 2]; % <=0
lb = -3; ub = 3;

paramsDE = struct('pop', 40, 'iters', 150, 'F', 0.8, 'CR', 0.9, 'wpen', 8e3);
[x19_4, f19_4, histDE] = simpleDE1D(obj19_4, con19_4, lb, ub, paramsDE);

fig = figure('Name','19.4 DE Convergence');
plot(histDE.best_f,'LineWidth',2); grid on;
xlabel('Generation'); ylabel('Best Penalized f'); title('19.4 DE: Convergence');
saveFig19(fig, FIGDIR, 'exp19_4_de_convergence');

fprintf('Best 19.4: x=%.6f, f=%.6f\n', x19_4, obj19_4(x19_4));

%% ============ 19.5 Ant Colony Optimization (ACO): 1D constrained ===========
% Problem:
%   Minimize f(x) = x^2 + 10*sin(x)
%   s.t. -1 - x <= 0 (x >= -1),  3 - x >= 0 -> x - 3 <= 0
fprintf('\n=== 19.5 ACO (1D) ===\n');

obj19_5 = @(x) (x.^2 + 10*sin(x));
con19_5 = @(x) [-1 - x, x - 3]; % <=0
lb = -2; ub = 4;

paramsACO = struct('ants', 40, 'iters', 120, 'rho', 0.85, 'Q', 1, 'bins', 80, 'wpen', 6e3);
[x19_5, f19_5, histACO] = simpleACO1D(obj19_5, con19_5, lb, ub, paramsACO);

fig = figure('Name','19.5 ACO Convergence');
plot(histACO.best_f,'LineWidth',2); grid on;
xlabel('Iteration'); ylabel('Best Penalized f'); title('19.5 ACO: Convergence');
saveFig19(fig, FIGDIR, 'exp19_5_aco_convergence');

fprintf('Best 19.5: x=%.6f, f=%.6f\n', x19_5, obj19_5(x19_5));

%% ============ 19.6 Firefly Algorithm (FA): 1D constrained ==================
% Problem:
%   Minimize f(x) = x^2 + 10*sin(x)
%   s.t. -1.5 - x <= 0 (x >= -1.5),  x - 1.2 <= 0 (x <= 1.2)
fprintf('\n=== 19.6 FA (1D) ===\n');

obj19_6 = @(x) (x.^2 + 10*sin(x));
con19_6 = @(x) [-1.5 - x, x - 1.2];
lb = -2; ub = 2;

paramsFA = struct('n', 35, 'iters', 150, 'beta0', 1.0, 'gamma', 1.0, 'alpha', 0.25, 'wpen', 5e3);
[x19_6, f19_6, histFA] = simpleFA1D(obj19_6, con19_6, lb, ub, paramsFA);

fig = figure('Name','19.6 FA Convergence');
plot(histFA.best_f,'LineWidth',2); grid on;
xlabel('Iteration'); ylabel('Best Penalized f'); title('19.6 FA: Convergence');
saveFig19(fig, FIGDIR, 'exp19_6_fa_convergence');

fprintf('Best 19.6: x=%.6f, f=%.6f\n', x19_6, obj19_6(x19_6));

%% ============ 19.7 Bat Algorithm (BA): 1D constrained ======================
% Problem:
%   Minimize f(x) = x^2 + 10*sin(x)
%   s.t. 2 - x >= 0 -> x - 2 <= 0, and x within bounds [-3, 3]
fprintf('\n=== 19.7 BA (1D) ===\n');

obj19_7 = @(x) (x.^2 + 10*sin(x));
con19_7 = @(x) [x - 2]; % <=0
lb = -3; ub = 3;

paramsBA = struct('n', 30, 'iters', 150, 'fmin', 0, 'fmax', 2, 'A', 0.9, 'r', 0.5, 'wpen', 8e3);
[x19_7, f19_7, histBA] = simpleBA1D(obj19_7, con19_7, lb, ub, paramsBA);

fig = figure('Name','19.7 BA Convergence');
plot(histBA.best_f,'LineWidth',2); grid on;
xlabel('Iteration'); ylabel('Best Penalized f'); title('19.7 BA: Convergence');
saveFig19(fig, FIGDIR, 'exp19_7_ba_convergence');

fprintf('Best 19.7: x=%.6f, f=%.6f\n', x19_7, obj19_7(x19_7));

%% ============ 19.8 Grey Wolf Optimizer (GWO): 1D constrained ===============
% Problem:
%   Minimize f(x) = x^2 + 10*sin(x)
%   s.t. x within [ -1.5, 2.5 ]  (robust feasible range for demo)
fprintf('\n=== 19.8 GWO (1D) ===\n');

obj19_8 = @(x) (x.^2 + 10*sin(x));
con19_8 = @(x) [(-1.5 - x), (x - 2.5)]; % <=0
lb = -2; ub = 3;

paramsGWO = struct('n', 30, 'iters', 150, 'wpen', 8e3);
[x19_8, f19_8, histGWO] = simpleGWO1D(obj19_8, con19_8, lb, ub, paramsGWO);

fig = figure('Name','19.8 GWO Convergence');
plot(histGWO.best_f,'LineWidth',2); grid on;
xlabel('Iteration'); ylabel('Best Penalized f'); title('19.8 GWO: Convergence');
saveFig19(fig, FIGDIR, 'exp19_8_gwo_convergence');

fprintf('Best 19.8: x=%.6f, f=%.6f\n', x19_8, obj19_8(x19_8));

%% ============ 19.9 Artificial Bee Colony (ABC): 1D constrained ============
% Problem:
%   Minimize f(x) = x^2 + 10*sin(x)
%   s.t.  x in [ -1.5, 2 ]  (two simple boundary constraints)
fprintf('\n=== 19.9 ABC (1D) ===\n');

obj19_9 = @(x) (x.^2 + 10*sin(x));
con19_9 = @(x) [(-1.5 - x), (x - 2)]; % <=0
lb = -2; ub = 3;

paramsABC = struct('SN', 25, 'iters', 200, 'limit', 40, 'wpen', 8e3);
[x19_9, f19_9, histABC] = simpleABC1D(obj19_9, con19_9, lb, ub, paramsABC);

fig = figure('Name','19.9 ABC Convergence');
plot(histABC.best_f,'LineWidth',2); grid on;
xlabel('Cycle'); ylabel('Best Penalized f'); title('19.9 ABC: Convergence');
saveFig19(fig, FIGDIR, 'exp19_9_abc_convergence');

fprintf('Best 19.9: x=%.6f, f=%.6f\n', x19_9, obj19_9(x19_9));

%% ============ 19.10 Memetic Algorithm (GA + Local Search): 1D =============
% Problem:
%   Minimize f(x) = x^2 + 10*sin(x)
%   s.t.  x in [0.5, 1]  (two simple boundary constraints)
fprintf('\n=== 19.10 Memetic (GA + LS, 1D) ===\n');

obj19_10 = @(x) (x.^2 + 10*sin(x));
con19_10 = @(x) [(0.5 - x), (x - 1)]; % <=0
lb = 0; ub = 2;

paramsMeme = struct('pop', 40, 'iters', 120, 'pc', 0.8, 'pm', 0.15, ...
                    'ls_every', 5, 'ls_steps', 25, 'ls_step', 0.05, 'wpen', 9e3);

[x19_10, f19_10, histMEME] = simpleMemetic1D(obj19_10, con19_10, lb, ub, paramsMeme);

fig = figure('Name','19.10 Memetic Convergence');
plot(histMEME.best_f,'LineWidth',2); hold on;
yline(min(histMEME.best_f),'r--');
grid on; xlabel('Generation'); ylabel('Best Penalized f');
title('19.10 Memetic (GA + Local Search): Convergence');
saveFig19(fig, FIGDIR, 'exp19_10_memetic_convergence');

fprintf('Best 19.10: x=%.6f, f=%.6f\n', x19_10, obj19_10(x19_10));

disp('=== Experiment 19 complete. Figures saved as .fig and .png ===');

%% ====================== LOCAL FUNCTIONS (helpers) ===========================
function saveFig19(figHandle, outdir, base)
    % Safe figure saver (no shadowing of built-in savefig, no strings required)
    if isstring(outdir), outdir = char(outdir); end
    if isstring(base),   base   = char(base);   end
    if isempty(outdir) || isempty(base)
        error('saveFig19:InvalidName','Output folder or base name is empty.');
    end
    if exist(outdir,'dir') ~= 7, mkdir(outdir); end
    figpath = fullfile(outdir, [base '.fig']);
    pngpath = fullfile(outdir, [base '.png']);
    % Save .fig using saveas to avoid any custom savefig shadowing on path
    saveas(figHandle, figpath);
    drawnow;
    % Save PNG (prefer exportgraphics if available, else print)
    try
        exportgraphics(figHandle, pngpath, 'Resolution', 200);
    catch
        print(figHandle, pngpath, '-dpng', '-r200');
    end
end

function pen = penaltyFromCons(cvals, wpen)
    % cvals must be a row or col vector of inequalities in <= 0 form
    v = max(0, cvals);
    pen = wpen * sum(v(:).^2);
end

function z = clamp(z, lb, ub)
    z = min(max(z, lb), ub);
end

%% ------------------------- 19.1 GA (2D) -------------------------------------
function [bestx, bestf, hist] = simpleGA2D(obj, cons, lb, ub, P)
    D = 2;
    pop = rand(P.pop, D).*(ub'-lb') + lb';
    fitness = zeros(P.pop,1);
    hist.best_f = zeros(P.iters,1);
    for g=1:P.iters
        for i=1:P.pop
            pen = penaltyFromCons(cons(pop(i,:)), P.wpen);
            fitness(i) = obj(pop(i,:)) + pen;
        end
        [bestf, idx] = min(fitness);
        bestx = pop(idx,:);
        hist.best_f(g) = bestf;

        % Selection (tournament) - no ternary operator in MATLAB
        mating = zeros(P.pop, D);
        for k=1:P.pop
            i1 = randi(P.pop); 
            i2 = randi(P.pop);
            if fitness(i1) < fitness(i2)
                mating(k, :) = pop(i1, :);
            else
                mating(k, :) = pop(i2, :);
            end
        end

        % Crossover (single-parameter blend for 2D)
        newpop = mating;
        for k=1:2:P.pop-1
            if rand < P.pc
                alpha = rand;
                child1 = alpha*mating(k,:) + (1-alpha)*mating(k+1,:);
                child2 = alpha*mating(k+1,:) + (1-alpha)*mating(k,:);
                newpop(k,:) = child1; newpop(k+1,:) = child2;
            end
        end

        % Mutation (Gaussian) — avoid implicit expansion issues
        sigma   = (0.15*(ub - lb))';                  % 1xD
        mutmask = rand(P.pop, D) < P.pm;              % P.pop x D logical
        noise   = bsxfun(@times, randn(P.pop, D), sigma); % P.pop x D
        newpop  = newpop + mutmask .* noise;

        % Elitism + bounds
        newpop = clamp(newpop, lb', ub');
        pop = newpop; pop(1,:) = bestx; % keep elite
    end
    hist.last_pop = pop;
end

%% ------------------------- 19.2 PSO (2D) ------------------------------------
function [gbest, gbestf, hist] = simplePSO2D(obj, cons, lb, ub, P)
    D = 2;
    X = rand(P.swarm, D).*(ub'-lb') + lb';
    V = zeros(P.swarm, D);
    pbest = X; pbestf = inf(P.swarm,1);
    gbest = X(1,:); gbestf = inf;

    hist.gbest_f = zeros(P.iters,1);

    for it = 1:P.iters
        for i=1:P.swarm
            f = obj(X(i,:)) + penaltyFromCons(cons(X(i,:)), P.wpen);
            if f < pbestf(i), pbestf(i)=f; pbest(i,:)=X(i,:); end
            if f < gbestf, gbestf=f; gbest=X(i,:); end
        end
        hist.gbest_f(it) = gbestf;

        rp = rand(P.swarm, D); rg = rand(P.swarm, D);
        V = P.w*V + P.c1.*rp.*(pbest - X) + P.c2.*rg.*(gbest - X);
        X = clamp(X + V, lb', ub');
    end
    hist.last_pos = X;
end

%% ------------------------- 19.3 SA (1D) -------------------------------------
function [xbest, fbest, trace] = simpleSA1D(obj, cons, lb, ub, P)
    x = lb + (ub-lb)*rand;
    f = obj(x) + penaltyFromCons(cons(x), P.wpen);
    xbest = x; fbest = f;
    trace.f = zeros(P.iters,1);
    T = P.T0;
    for k=1:P.iters
        xnew = x + P.step*randn;
        xnew = clamp(xnew, lb, ub);
        fnew = obj(xnew) + penaltyFromCons(cons(xnew), P.wpen);
        if (fnew < f) || (rand < exp(-(fnew-f)/max(1e-12,T)))
            x = xnew; f = fnew;
            if f < fbest, xbest=x; fbest=f; end
        end
        trace.f(k) = f;
        T = P.alpha*T;
    end
end

%% ------------------------- 19.4 DE (1D) -------------------------------------
function [xbest, fbest, hist] = simpleDE1D(obj, cons, lb, ub, P)
    pop = lb + (ub-lb)*rand(P.pop,1);
    fit = obj(pop) + arrayfun(@(z) penaltyFromCons(cons(z),P.wpen), pop);
    hist.best_f = zeros(P.iters,1);

    for g=1:P.iters
        for i=1:P.pop
            idx = randperm(P.pop,3);
            while any(idx==i), idx = randperm(P.pop,3); end
            a=pop(idx(1)); b=pop(idx(2)); c=pop(idx(3));
            v = a + P.F*(b-c);
            u = (rand< P.CR)*v + (rand>=P.CR)*pop(i);
            u = clamp(u, lb, ub);
            fu = obj(u) + penaltyFromCons(cons(u), P.wpen);
            if fu < fit(i), pop(i)=u; fit(i)=fu; end
        end
        [fbest, id] = min(fit); xbest = pop(id);
        hist.best_f(g)=fbest;
    end
end

%% ------------------------- 19.5 ACO (1D, continuous via bins) ---------------
function [xbest, fbest, hist] = simpleACO1D(obj, cons, lb, ub, P)
    % Discretize domain into bins; ants choose bins with prob ~ pheromone
    edges = linspace(lb, ub, P.bins+1);
    centers = 0.5*(edges(1:end-1)+edges(2:end));
    tau = ones(1,P.bins); % pheromone
    hist.best_f = zeros(P.iters,1);
    xbest = centers(1); fbest = inf;

    for it=1:P.iters
        xs = zeros(P.ants,1); fs = zeros(P.ants,1);
        prob = tau / sum(tau);
        for k=1:P.ants
            % sample bin without Statistics Toolbox
            r = rand; c = cumsum(prob); b = find(r <= c, 1, 'first');
            if isempty(b), b = P.bins; end
            x = centers(b);
            f = obj(x) + penaltyFromCons(cons(x), P.wpen);
            xs(k)=x; fs(k)=f;
            if f < fbest, fbest=f; xbest=x; end
        end
        % Update pheromone
        tau = P.rho*tau;
        [~, bestIdx] = min(fs);
        goodBin = findClosestBin(centers, xs(bestIdx));
        goodBin = max(1, min(P.bins, goodBin));
        tau(goodBin) = tau(goodBin) + P.Q / (1+fs(bestIdx));
        hist.best_f(it) = fbest;
    end
end

function b = findClosestBin(centers, x)
    [~,b]=min(abs(centers - x));
end

%% ------------------------- 19.6 Firefly (1D) --------------------------------
function [xbest, fbest, hist] = simpleFA1D(obj, cons, lb, ub, P)
    x = lb + (ub-lb)*rand(P.n,1);
    f = obj(x) + arrayfun(@(z) penaltyFromCons(cons(z), P.wpen), x);
    [fbest, id] = min(f); xbest = x(id);
    hist.best_f = zeros(P.iters,1);

    for t=1:P.iters
        for i=1:P.n
            for j=1:P.n
                if f(j)<f(i)
                    r = abs(x(i)-x(j));
                    beta = P.beta0*exp(-P.gamma*r^2);
                    x(i) = x(i) + beta*(x(j)-x(i)) + P.alpha*(ub-lb)*randn;
                    x(i) = clamp(x(i), lb, ub);
                    f(i) = obj(x(i)) + penaltyFromCons(cons(x(i)), P.wpen);
                end
            end
        end
        [fbest, id] = min(f); xbest = x(id);
        hist.best_f(t) = fbest;
    end
end

%% ------------------------- 19.7 Bat Algorithm (1D) --------------------------
function [xbest, fbest, hist] = simpleBA1D(obj, cons, lb, ub, P)
    n = P.n;
    x = lb + (ub-lb)*rand(n,1);
    v = zeros(n,1);
    f = obj(x) + arrayfun(@(z) penaltyFromCons(cons(z), P.wpen), x);
    [fbest, id] = min(f); xbest = x(id);
    A = P.A*ones(n,1); r = P.r*ones(n,1);
    hist.best_f = zeros(P.iters,1);

    for t=1:P.iters
        freq = P.fmin + (P.fmax - P.fmin)*rand(n,1);
        v = v + (x - xbest).*freq;
        s = x + v;
        s = clamp(s, lb, ub);
        fs = obj(s) + arrayfun(@(z) penaltyFromCons(cons(z), P.wpen), s);
        u = s;
        for i=1:n
            if rand > r(i) % local random walk
                u(i) = xbest + 0.001*randn*(ub-lb);
                u(i) = clamp(u(i), lb, ub);
                fs(i) = obj(u(i)) + penaltyFromCons(cons(u(i)), P.wpen);
            end
            if (fs(i) <= f(i)) && (rand < A(i))
                x(i) = u(i); f(i) = fs(i);
                A(i) = 0.9*A(i); r(i) = 0.9*(1 - exp(-t/P.iters)); % damp
            end
        end
        [fbest, id] = min(f); xbest = x(id);
        hist.best_f(t) = fbest;
    end
end

%% ------------------------- 19.8 Grey Wolf Optimizer (1D) --------------------
function [xbest, fbest, hist] = simpleGWO1D(obj, cons, lb, ub, P)
    n = P.n;
    X = lb + (ub-lb)*rand(n,1);
    fit = obj(X) + arrayfun(@(z) penaltyFromCons(cons(z), P.wpen), X);
    [falpha, ia] = min(fit); alpha = X(ia);
    fit(ia) = inf; [fbeta, ib] = min(fit); beta = X(ib);
    fit(ib) = inf; [fdelta, id] = min(fit); delta = X(id);
    hist.best_f = zeros(P.iters,1);

    for t=1:P.iters
        a = 2 - 2*(t/P.iters); % linearly decreased from 2 to 0
        for i=1:n
            A1 = 2*a*rand - a; C1 = 2*rand;
            A2 = 2*a*rand - a; C2 = 2*rand;
            A3 = 2*a*rand - a; C3 = 2*rand;
            Dalpha = abs(C1*alpha - X(i));
            Dbeta  = abs(C2*beta  - X(i));
            Ddelta = abs(C3*delta - X(i));
            X1 = alpha - A1.*Dalpha;
            X2 = beta  - A2.*Dbeta;
            X3 = delta - A3.*Ddelta;
            X(i) = clamp(mean([X1 X2 X3]), lb, ub);
        end
        fit = obj(X) + arrayfun(@(z) penaltyFromCons(cons(z), P.wpen), X);
        [falpha, ia] = min(fit); alpha = X(ia);
        fit2 = fit; fit2(ia) = inf; [fbeta, ib] = min(fit2); beta = X(ib);
        fit3 = fit2; fit3(ib) = inf; [fdelta, id] = min(fit3); delta = X(id);
        xbest = alpha; fbest = falpha;
        hist.best_f(t) = fbest;
    end
end

%% ------------------------- 19.9 Artificial Bee Colony (1D) ------------------
function [xbest, fbest, hist] = simpleABC1D(obj, cons, lb, ub, P)
    SN = P.SN;
    X = lb + (ub-lb)*rand(SN,1);
    F = obj(X) + arrayfun(@(z) penaltyFromCons(cons(z), P.wpen), X);
    trial = zeros(SN,1);
    hist.best_f = zeros(P.iters,1);

    [fbest, id] = min(F); xbest = X(id);

    for it=1:P.iters
        % Employed bees
        for i=1:SN
            k=i; while k==i, k=randi(SN); end
            phi = (2*rand - 1);
            v = X(i) + phi*(X(i) - X(k));
            v = clamp(v, lb, ub);
            fv = obj(v) + penaltyFromCons(cons(v), P.wpen);
            if fv < F(i), X(i)=v; F(i)=fv; trial(i)=0; else, trial(i)=trial(i)+1; end
        end
        % Onlooker bees (prob. proportional to fitness quality)
        fitq = max(F) - F + eps; prob = fitq/sum(fitq);
        for i=1:SN
            % choose an index by roulette-wheel selection
            r = rand; c = cumsum(prob); idx = find(r<=c,1,'first'); if isempty(idx), idx = SN; end
            k=idx; while k==idx, k=randi(SN); end
            phi = (2*rand - 1);
            v = X(idx) + phi*(X(idx) - X(k));
            v = clamp(v, lb, ub);
            fv = obj(v) + penaltyFromCons(cons(v), P.wpen);
            if fv < F(idx), X(idx)=v; F(idx)=fv; trial(idx)=0; else, trial(idx)=trial(idx)+1; end
        end
        % Scout bees
        for i=1:SN
            if trial(i) > P.limit
                X(i) = lb + (ub-lb)*rand; F(i)=obj(X(i))+penaltyFromCons(cons(X(i)),P.wpen);
                trial(i)=0;
            end
        end
        [fbest, id] = min(F); xbest = X(id);
        hist.best_f(it) = fbest;
    end
end

%% ------------------------- 19.10 Memetic (1D) -------------------------------
function [xbest, fbest, hist] = simpleMemetic1D(obj, cons, lb, ub, P)
    pop = lb + (ub-lb)*rand(P.pop,1);
    fit = obj(pop) + arrayfun(@(z) penaltyFromCons(cons(z), P.wpen), pop);
    hist.best_f = zeros(P.iters,1);

    for g=1:P.iters
        % Selection (tournament)
        mating = zeros(P.pop,1);
        for k=1:P.pop
            i1=randi(P.pop); i2=randi(P.pop);
            if fit(i1) < fit(i2)
                mating(k) = pop(i1);
            else
                mating(k) = pop(i2);
            end
        end

        % Crossover
        newpop = mating;
        for k=1:2:P.pop-1
            if rand < P.pc
                alpha = rand;
                c1 = alpha*mating(k) + (1-alpha)*mating(k+1);
                c2 = alpha*mating(k+1) + (1-alpha)*mating(k);
                newpop(k)=c1; newpop(k+1)=c2;
            end
        end

        % Mutation
        sigma = 0.15*(ub-lb);
        mutmask = rand(P.pop,1) < P.pm;
        newpop = newpop + mutmask.*(sigma.*randn(P.pop,1));
        newpop = clamp(newpop, lb, ub);

        % Local search (every ls_every generations on top k)
        pop = newpop;
        fit = obj(pop) + arrayfun(@(z) penaltyFromCons(cons(z), P.wpen), pop);
        [~, order] = sort(fit, 'ascend');
        if mod(g, P.ls_every)==0
            kLS = max(3, round(0.15*P.pop));
            for j=1:kLS
                idx = order(j);
                pop(idx) = bounded1D_HillClimb(pop(idx), obj, cons, lb, ub, P.wpen, P.ls_steps, P.ls_step);
            end
            fit = obj(pop) + arrayfun(@(z) penaltyFromCons(cons(z), P.wpen), pop);
        end

        [fbest, id] = min(fit); xbest = pop(id);
        hist.best_f(g) = fbest;
        % Elitism
        pop(1) = xbest;
    end
end

function xbest = bounded1D_HillClimb(x0, obj, cons, lb, ub, wpen, steps, step)
    xbest = x0;
    fbest = obj(xbest) + penaltyFromCons(cons(xbest), wpen);
    for s=1:steps
        cand = xbest + step*(2*rand-1);
        cand = clamp(cand, lb, ub);
        f = obj(cand) + penaltyFromCons(cons(cand), wpen);
        if f < fbest
            xbest = cand; fbest = f;
        else
            step = 0.9*step; % reduce step if no improvement
        end
    end
end
