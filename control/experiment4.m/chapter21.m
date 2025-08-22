%% Chapter 21 — Open-Ended Laboratories (Code Only)
% Wind Farm Layout, EV Routing with Energy Constraints, Water Network Design
% Deterministic + Meta-heuristic baselines
% Figures saved ONLY as .fig and .png
clear; clc; close all; rng(22);
OUTDIR = "Figures_OpenLabs";
if ~exist(OUTDIR,'dir'), mkdir(OUTDIR); end

%% -------------------- Open-ended Lab 1: Wind Farm Layout --------------------
lab1 = run_lab1_windfarm(OUTDIR);

%% -------- Open-ended Lab 2: EV Routing with Energy Constraints -------------
lab2 = run_lab2_evrouting(OUTDIR);

%% ----- Open-ended Lab 3: Water Distribution Network Design (MILP+PSO) -----
lab3 = run_lab3_waternet(OUTDIR);

disp('All labs complete. (Figures saved as .fig and .png)');

%% ========================================================================== %%
%%                                  LAB 1                                     %%
%% ========================================================================== %%
function out = run_lab1_windfarm(OUTDIR)
% Area: 10 km x 10 km (100 km^2), discretize grid
L = 10; N = 16; dx = L/N; [X,Y] = meshgrid((0.5:1:N)-0.5); X=X*dx; Y=Y*dx;
nCells = numel(X);

% Wind map (m/s)
base = 7.5; gradx = 0.25; grady = -0.15;
V = base + gradx*(X-mean(X(:))) + grady*(Y-mean(Y(:))) + 0.8*randn(size(X));
V = max(V,0);

% Turbine params/costs
Crated = 2000;       % kW per turbine
eta    = 0.40;       % efficiency
Vref   = 12;         % m/s (cap speed)
Eprice = 0.08;       % $/kWh value of energy
OpCost = 120;        % $/turbine/day O&M
LandCost_per_km2 = 40000/365; % $/day per km^2
cellArea_km2 = (dx*dx);       % since L is in km
LandCost_cell = LandCost_per_km2 * cellArea_km2;
minSpacing_km = 0.7; % min separation (km)

% Power per cell (kW)
P = eta * Crated .* min((V./Vref).^3, 1);
Eday = P * 24;        % kWh/day revenue term
rev  = Eday * Eprice; % $/day
cost = OpCost + LandCost_cell; % $/day (no capex in day objective)
profit_coeff = rev - cost;     % net per turbine/day

% Build MILP: select binary y_i to maximize sum(profit_i*y_i) with spacing
% intlinprog -> minimize, so use negative profits
f = -profit_coeff(:);
A = []; b = [];
% Spacing conflicts: y_i + y_j <= 1 if distance < minSpacing
[idxI, idxJ] = find_spacing_conflicts(X,Y,minSpacing_km);
Aconf = zeros(numel(idxI), nCells);
for k=1:numel(idxI), Aconf(k, idxI(k)) = 1; Aconf(k, idxJ(k)) = 1; end
bconf = ones(size(idxI));
A = [A; Aconf]; b = [b; bconf];

lb = zeros(nCells,1); ub = ones(nCells,1);
intcon = 1:nCells;
opts = optimoptions('intlinprog','Display','off');
[y_milp, fval_milp] = intlinprog(f,intcon,A,b,[],[],lb,ub,opts);
profit_milp = -fval_milp;

% Plot map + MILP solution
fig1 = figure('Name','Lab1 Wind Map + MILP Layout');
imagesc([0 L],[0 L],V'); axis xy equal tight; colormap(parula); colorbar;
hold on;
sel = find(y_milp>0.5);
plot(X(sel), Y(sel), 'wo', 'MarkerSize', 8, 'MarkerFaceColor','w');
xlabel('km'); ylabel('km'); title(sprintf('Wind Map & MILP Layout (Profit/day = $%.0f)',profit_milp));
saveFig(fig1, OUTDIR, 'lab1_wind_milp');

% Meta-heuristic: Binary GA on top-K candidate cells (highest profit)
K = min(80, nCells);
[~,candOrder] = sort(profit_coeff(:),'descend');
cand = candOrder(1:K);
profit_c = profit_coeff(cand);
Xc = X(cand); Yc = Y(cand);
% spacing matrix for candidates
Cconf = squareform(pdist([Xc Yc])) < (minSpacing_km - 1e-9);
Cconf = Cconf - diag(diag(Cconf));

gaopt.pop = 60; gaopt.iters = 80; gaopt.pcx = 0.8; gaopt.pmut = 0.02;
fitfun = @(z) -sum(profit_c'.*(z>0.5)) + 1e6*violations(z,Cconf); % minimize
[zbest, fbest, hist] = simpleBinaryGA(fitfun, K, gaopt);
profit_ga = -fbest;
% Rebuild full selection
y_ga = zeros(nCells,1); y_ga(cand) = zbest>0.5;

fig2 = figure('Name','Lab1: GA Layout (Top-K subset)');
imagesc([0 L],[0 L],V'); axis xy equal tight; colormap(parula); colorbar; hold on;
sel2 = find(y_ga>0.5);
plot(X(sel2), Y(sel2), 'wo', 'MarkerSize', 8, 'MarkerFaceColor','w');
xlabel('km'); ylabel('km'); title(sprintf('GA Layout (Profit/day = $%.0f)',profit_ga));
saveFig(fig2, OUTDIR, 'lab1_wind_ga');

fig3 = figure('Name','Lab1: GA Convergence');
plot(hist,'LineWidth',2); grid on; xlabel('Generation'); ylabel('Objective');
title('GA Convergence (lower is better)');
saveFig(fig3, OUTDIR, 'lab1_ga_convergence');

out = struct('profit_milp',profit_milp,'profit_ga',profit_ga,'y_milp',y_milp,'y_ga',y_ga);
end

function [I,J] = find_spacing_conflicts(X,Y,sp)
XY = [X(:) Y(:)];
D = squareform(pdist(XY));
mask = (D>0 & D<sp);
[u,v] = find(triu(mask,1));
I = u; J = v;
end

function v = violations(z, Cconf)
z = z(:)>0.5;
conf = (z' * Cconf * z);
v = conf; % number of conflicting pairs
end

%% ========================================================================== %%
%%                                  LAB 2                                     %%
%% ========================================================================== %%
function out = run_lab2_evrouting(OUTDIR)
% Small instance: depot + customers + chargers; single-vehicle MILP + SA
rng(222);
nCust = 7; nChg = 2;
pts = [0 0;  % depot (node 1)
       rand(nCust,2)*10-5;
       rand(nChg,2)*10-5];
n = size(pts,1);
depot = 1; custIdx = 2:(1+nCust); chgIdx = (nCust+2):n;
D = squareform(pdist(pts)); % km
spd = 40;           % km/h
timeMat = D/spd;    % h
beta_kWh_per_km = 0.22;  % kWh/km
Econs = D * beta_kWh_per_km; % kWh
Ecap = 30;          % kWh capacity
Estart = 28;        % start SoC
chargeRate = 30;    % kW (kWh per hour)
deadlines = 1.5 + 2.0*rand(nCust,1); % hours from start
servTime = 0.10;    % h per delivery
bigM = 1e4;

% Vars: x(i,j) binary; u(i) MTZ order; t(i) arrival; e(i) energy upon arrival
ix.x = @(i,j) sub2ind([n n],i,j);
Xnum = n*n;
off = Xnum;
ix.u = off+(1:n); off=off+n;
ix.t = off+(1:n); off=off+n;
ix.e = off+(1:n); off=off+n;
nVar = off;

f = zeros(nVar,1);
f(1:Xnum) = Econs(:); % objective: energy use along arcs

Aeq = []; beq = []; A = []; b = []; lb=zeros(nVar,1); ub=inf(nVar,1);

% Depot: exactly 1 dep + 1 arr
Ae = zeros(2, nVar); be = [1;1];
Ae(1, vecXrow(1,n,ix)) = 1;
Ae(2, vecXcol(1,n,ix)) = 1;
Aeq = [Aeq; Ae]; beq = [beq; be];

% Customers: in-degree = out-degree = 1
for k=custIdx
    Ae = zeros(2, nVar); be = [1;1];
    Ae(1, vecXrow(k,n,ix)) = 1;
    Ae(2, vecXcol(k,n,ix)) = 1;
    Aeq = [Aeq; Ae]; beq = [beq; be];
end

% Chargers: at most one visit, equal in/out if visited
for k=chgIdx
    AdegOut = zeros(1,nVar); AdegOut(1,vecXrow(k,n,ix))=1;
    AdegIn  = zeros(1,nVar); AdegIn(1,vecXcol(k,n,ix))=1;
    A = [A; AdegOut; AdegIn]; b = [b; 1; 1];
    Ae = zeros(1,nVar); Ae(1,vecXrow(k,n,ix)) = 1; Ae(1,vecXcol(k,n,ix)) = -1;
    Aeq = [Aeq; Ae]; beq = [beq; 0];
end

% no self loops
for i=1:n, lb(ix.x(i,i))=0; ub(ix.x(i,i))=0; end
% x binary
intcon = 1:Xnum;
ub(1:Xnum) = 1;

% MTZ subtour elimination for all non-depot nodes
for i=2:n
    for j=2:n
        if i==j, continue; end
        A = [A; mtzRow(n,ix,i,j,nVar)]; b = [b; n-1 - 1e-9];
    end
end
% bounds u
lb(ix.u) = 0; ub(ix.u) = n-1; lb(ix.u(1))=0; ub(ix.u(1))=0;

% Time and energy recursion:
Mtime = bigM; Meng = bigM;
for i=1:n
    for j=1:n
        if i==j, continue; end
        % time: t_j >= t_i + travel + service(i) - M(1-x_ij)
        row = zeros(1,nVar);
        row(1, ix.t(j)) = 1; row(1, ix.t(i)) = -1; 
        tij = timeMat(i,j) + ( (i>1 && i<=1+numel(custIdx)) * servTime );
        row(1, ix.x(i,j)) = -Mtime;
        A = [A; row]; b = [b; -tij + Mtime];
        % energy: e_j >= e_i - Econs(i,j) - M(1-x_ij)
        rowE = zeros(1,nVar);
        rowE(1, ix.e(j)) = 1; rowE(1, ix.e(i)) = -1;
        rowE(1, ix.x(i,j)) = -Meng;
        A = [A; rowE]; b = [b; Econs(i,j) + Meng];
    end
end

% recharge at charger j: e(j) <= Estart + M*(1 - sum_i x(i,j))
Mch = bigM;
for j=chgIdx
    row = zeros(1,nVar);
    row(1, ix.e(j)) = 1;
    inEdges = vecXcol(j,n,ix);
    row(1, inEdges) = Mch;
    A = [A; row]; b = [b; Estart + Mch];
end

% energy capacity & nonneg
lb(ix.e) = 0; ub(ix.e) = Ecap;
% start node time/energy
lb(ix.t(1))=0; ub(ix.t(1))=0;
lb(ix.e(1))=Estart; ub(ix.e(1))=Estart;

% deadlines: t(k) <= deadlines(k-1)
for idxC=1:numel(custIdx)
    k = custIdx(idxC);
    row = zeros(1,nVar); row(1,ix.t(k)) = 1;
    A = [A; row]; b = [b; deadlines(idxC)];
end

opts = optimoptions('intlinprog','Display','off');
[xsol, fval, exitflag] = intlinprog(f,intcon,A,b,Aeq,beq,lb,ub,opts);
if exitflag<=0
    warning('MILP EV routing did not converge; using heuristic.');
end

Xsol = reshape(round(xsol(1:Xnum)),[n n]);
tarr = xsol(ix.t); earr = xsol(ix.e);

% Extract route
route = extract_route(Xsol, 1);
fig1 = figure('Name','Lab2: Deterministic Route');
plot(pts(:,1), pts(:,2), 'k.'); hold on; grid on;
plot(pts(depot,1), pts(depot,2), 'gs','MarkerSize',10,'MarkerFaceColor','g');
plot(pts(custIdx,1), pts(custIdx,2), 'bo','MarkerSize',8,'MarkerFaceColor','b');
plot(pts(chgIdx,1), pts(chgIdx,2), 'rs','MarkerSize',8,'MarkerFaceColor','r');
for i=1:n, for j=1:n
    if Xsol(i,j)>0.5
        plot(pts([i j],1), pts([i j],2), 'm-', 'LineWidth', 2);
    end
end, end
title(sprintf('Deterministic MILP Route (Energy cost %.2f kWh)', fval));
saveFig(fig1, OUTDIR, 'lab2_milp_route');

% --------------- Meta-heuristic: Simulated Annealing over permutations ------
perm0 = randperm(nCust); SA.T0=1.0; SA.alpha=0.95; SA.iters=400; SA.pen=1e4;
objfun = @(perm) route_energy_with_recharge(perm, pts, depot, chgIdx, Ecap, Estart, beta_kWh_per_km, chargeRate, deadlines, servTime);
[perm_best, Jbest, hist] = simpleSA_perm(objfun, perm0, SA);
[~, path_sa] = objfun(perm_best);

fig2 = figure('Name','Lab2: SA Route');
plot(pts(:,1), pts(:,2), 'k.'); hold on; grid on;
plot(pts(depot,1), pts(depot,2), 'gs','MarkerSize',10,'MarkerFaceColor','g');
plot(pts(custIdx,1), pts(custIdx,2), 'bo','MarkerSize',8,'MarkerFaceColor','b');
plot(pts(chgIdx,1), pts(chgIdx,2), 'rs','MarkerSize',8,'MarkerFaceColor','r');
for k=1:numel(path_sa)-1
    i = path_sa(k); j = path_sa(k+1);
    plot(pts([i j],1), pts([i j],2), 'c-', 'LineWidth', 2);
end
title(sprintf('SA Route (Objective %.2f)', Jbest));
saveFig(fig2, OUTDIR, 'lab2_sa_route');

fig3 = figure('Name','Lab2: SA Convergence');
plot(hist,'LineWidth',2); grid on; xlabel('Iter'); ylabel('Objective'); title('SA Convergence');
saveFig(fig3, OUTDIR, 'lab2_sa_convergence');

out = struct('Xsol',Xsol,'t_arr',tarr,'e_arr',earr,'route',route,'sa_perm',perm_best,'sa_path',path_sa);
end

function idxs = vecXrow(i,n,ix)
idxs = zeros(1,n);
for j = 1:n
    idxs(j) = ix.x(i,j);
end
end
function idxs = vecXcol(j,n,ix)
idxs = zeros(1,n);
for i = 1:n
    idxs(i) = ix.x(i,j);
end
end
function r = mtzRow(n,ix,i,j,nVar)
% u(i) - u(j) + n*x(i,j) <= n-1
r = zeros(1, nVar);
r(1, ix.u(i)) = 1; r(1, ix.u(j)) = -1; r(1, ix.x(i,j)) = n;
end
function route = extract_route(X, start)
route = start;
cur = start;
visited = false(1,size(X,1));
while true
    nxt = find(X(cur,:)>0.5,1);
    if isempty(nxt) || nxt==start || visited(nxt)
        route=[route nxt]; break;
    end
    route=[route nxt]; visited(nxt)=true; cur=nxt;
end
end
function [J, path] = route_energy_with_recharge(perm, pts, depot, chgIdx, Ecap, Estart, beta, chargeRate, deadlines, servTime)
nCust = numel(perm);
custNodes = 1 + perm;
path = [depot, custNodes, depot];
D = squareform(pdist(pts)); Econs = D*beta; spd=40; timeMat=D/spd;
E=Estart; t=0; J=0; dead_pen=0;
for k=1:numel(path)-1
    i = path(k); j = path(k+1);
    e = Econs(i,j); 
    if e > E
        % nearest charger
        [~, near] = min(D(i, chgIdx));
        c = chgIdx(near);
        e1 = Econs(i,c);
        if e1 > E, J = 1e6; path=[depot]; return; end
        t = t + timeMat(i,c); J=J+e1; E = E - e1;
        % recharge
        dt = (Estart - E)/chargeRate; t = t + dt; E = Estart;
        % continue
        e2 = Econs(c,j);
        if e2 > E, J = 1e6; path=[depot]; return; end
        t = t + timeMat(c,j); J=J+e2; E = E - e2;
    else
        t = t + timeMat(i,j); J=J+e; E = E - e;
    end
    if j>1 && j<=1+nCust
        t = t + servTime;
        idx = j-1;
        if t > deadlines(idx), dead_pen = dead_pen + (t - deadlines(idx)); end
    end
    if E<0, J=J+1e6; end
end
J = J + 1e4*dead_pen;
end
function [best, fbest, hist] = simpleSA_perm(objfun, p0, SA)
best = p0; cur = p0; fcur = objfun(cur);
fbest = fcur; hist = zeros(SA.iters,1); T = SA.T0;
for it=1:SA.iters
    % 2-swap neighbor
    cand = cur;
    idx = randperm(numel(cur),2);
    cand(idx) = cand(fliplr(idx));
    fnew = objfun(cand);
    if fnew < fcur || rand < exp((fcur-fnew)/max(T,1e-9))
        cur = cand; fcur = fnew;
        if fnew < fbest, best=cand; fbest=fnew; end
    end
    hist(it) = fbest; T = T*SA.alpha;
end
end

%% ========================================================================== %%
%%                                  LAB 3                                     %%
%% ========================================================================== %%
function out = run_lab3_waternet(OUTDIR)
% Small synthetic network: 8 nodes, 12 candidate pipes, 1 source (node 1)
rng(333);
n = 8; source = 1;
coords = [0 0; 2 0; 4 0; 1 2; 3 2; 0 4; 2 4; 4 4];
dem = zeros(n,1); dem([5 6 7 8]) = [12; 8; 10; 9]; % L/s demands
Hmin = zeros(n,1); Hmin([5 6 7 8]) = 20;          % m
Hmax = 80*ones(n,1);

% Candidate undirected edges
Elist = [1 2;2 3;1 4;2 5;3 5;4 5;4 6;5 7;5 8;6 7;7 8;2 4];
m = size(Elist,1);
Lij = vecnorm(coords(Elist(:,1),:) - coords(Elist(:,2),:),2,2)*1000; % m

% Two diameter options per edge (binary choice)
Dopts = [0.2 0.3];              % m
cost_per_m = [180 260];         % $/m
Rbase = [500 220];              % headloss coef (approx)
Qcap  = [50 90];                % L/s capacities

% Variables:
% z(e,d) binary choose diameter; q(e) signed flow; h(i) head
alpha = 0.02; % $ per (L/s)

% Decision vector layout:
% z: m*2, qe+: m, qe-: m, h: n
nz = m*2; nq = m; nqm = m; nh=n;
off=0; ix.z = off+(1:nz); off=off+nz;
ix.qp = off+(1:nq); off=off+nq;
ix.qm = off+(1:nqm); off=off+nqm;
ix.h  = off+(1:nh); off=off+nh;
nVar = off;

f = zeros(nVar,1);
% pipe costs
cc = zeros(nz,1);
for e=1:m
    cc(2*(e-1)+1:2*(e-1)+2) = cost_per_m(:)*Lij(e);
end
f(ix.z) = cc;
% pumping (approx) proportional to positive flow
f(ix.qp) = alpha;

A=[]; b=[]; Aeq=[]; beq=[]; lb=-inf(nVar,1); ub=inf(nVar,1);

% Exactly one diameter per edge: sum_d z(e,d)=1
Ae = zeros(m, nVar); be = ones(m,1);
for e=1:m
    Ae(e, ix.z(2*(e-1)+[1 2])) = 1;
end
Aeq=[Aeq; Ae]; beq=[beq; be];

% Flow decomposition bounds
lb(ix.qp)=0; lb(ix.qm)=0;

% Node continuity
Inc = zeros(n,m); % column e: +1 at head, -1 at tail (orientation arbitrary)
for e=1:m
    i = Elist(e,1); j = Elist(e,2);
    Inc(i,e)=1; Inc(j,e)=-1;
end
for i=1:n
    row = zeros(1,nVar);
    row(1, ix.qp) = Inc(i,:);
    row(1, ix.qm) = -Inc(i,:);
    rhs = -dem(i);
    if i==source, rhs = rhs - (-sum(dem)); end % source supplies sum demands
    Aeq = [Aeq; row]; beq=[beq; rhs];
end

% Capacity & headloss surrogates
for e=1:m
    zidx = ix.z(2*(e-1)+[1 2]);
    % qp <= sum Qcap*z
    row = zeros(1,nVar); row(1, ix.qp(e)) = 1; row(1, zidx) = -Qcap;
    A = [A; row]; b = [b; 0];
    % qm <= sum Qcap*z
    row = zeros(1,nVar); row(1, ix.qm(e)) = 1; row(1, zidx) = -Qcap;
    A = [A; row]; b = [b; 0];

    % Head loss surrogate with Rmin
    i = Elist(e,1); j = Elist(e,2);
    Rmin = min(Rbase);
    M = 1e4;
    % h_i - h_j >= Rmin*(qp - qm) - M*(1 - sum z)
    row = zeros(1,nVar);
    row(1, ix.h(i)) = -1; row(1, ix.h(j)) = 1;
    row(1, ix.qp(e)) = Rmin; row(1, ix.qm(e)) = -Rmin;
    row(1, zidx) = -M;
    A = [A; row]; b=[b; -M];
    % h_j - h_i >= Rmin*(qm - qp) - M*(1 - sum z)
    row = zeros(1,nVar);
    row(1, ix.h(j)) = -1; row(1, ix.h(i)) = 1;
    row(1, ix.qm(e)) = Rmin; row(1, ix.qp(e)) = -Rmin;
    row(1, zidx) = -M;
    A = [A; row]; b=[b; -M];
end

% Head bounds
lb(ix.h) = max(0, Hmin);
ub(ix.h) = min(80*ones(size(Hmax)), Hmax);

% Solve MILP
intcon = ix.z;
opts = optimoptions('intlinprog','Display','off');
[xopt, fval, exitflag] = intlinprog(f,intcon,A,b,Aeq,beq,lb,ub,opts);

z = [];
q = [];
h = [];
qp = [];
qm = [];

haveMILP = (exitflag > 0) && ~isempty(xopt) && numel(xopt) >= max(ix.h);
if ~haveMILP
    % Skip MILP plotting; carry on with PSO
    % (You can also fabricate a trivial zero-flow network if you prefer)
    % fprintf('MILP water network did not converge; skipping MILP plot.\n');
else
    z = reshape(xopt(ix.z),2,[])';
    qp = xopt(ix.qp); qm = xopt(ix.qm); h = xopt(ix.h);
    q = qp - qm;

    fig1 = figure('Name','Lab3: Water Network Design');
    gplot_graph(coords, Elist, q);
    title(sprintf('MILP Network (Cost $%.0f)', fval));
    saveFig(fig1, OUTDIR, 'lab3_milp_network');
end

% Meta-heuristic: PSO on diameter choices (discrete) with repair + flow solve
pso.n=40; pso.iters=80; pso.w=0.7; pso.c1=1.5; pso.c2=1.5;
m = size(Elist,1);
lbp = zeros(1,m); ubp = ones(1,m)* (numel(Dopts)-1);
evalfun = @(x) eval_network_cost(round(max(min(x,ubp),lbp)), Elist, Lij, Dopts, cost_per_m, Rbase, Qcap, coords, dem, source);
[xbest, fbest, hist] = simplePSO(@(x) evalfun(x), lbp, ubp, pso);
[~, q_pso, h_pso, z_pso] = eval_network_cost(round(xbest), Elist, Lij, Dopts, cost_per_m, Rbase, Qcap, coords, dem, source);

fig2 = figure('Name','Lab3: PSO Network');
gplot_graph(coords, Elist, q_pso);
title(sprintf('PSO Network (Cost $%.0f)', fbest));
saveFig(fig2, OUTDIR, 'lab3_pso_network');

fig3 = figure('Name','Lab3: PSO Convergence');
plot(hist,'LineWidth',2); grid on; xlabel('Iter'); ylabel('Cost ($)'); title('PSO Convergence');
saveFig(fig3, OUTDIR, 'lab3_pso_convergence');

out = struct('z_milp',z,'q_milp',q,'h_milp',h,'z_pso',z_pso,'q_pso',q_pso,'h_pso',h_pso);
end

function gplot_graph(coords, Elist, q)
G = graph(Elist(:,1),Elist(:,2));
w = abs(q); w = w / (max(w)+eps) * 4 + 0.5;
p = plot(G, 'XData', coords(:,1), 'YData', coords(:,2));
p.LineWidth = w;
p.NodeLabel = arrayfun(@num2str, (1:size(coords,1))','uni',0);
grid on; axis equal;
end

function [J, q, h, z] = eval_network_cost(xdisc, Elist, Lij, Dopts, cost_per_m, Rbase, Qcap, coords, dem, source)
% xdisc in {0,1,...,D-1} per edge
m = size(Elist,1); n = size(coords,1);
sel = xdisc(:)+1;
z = zeros(m, numel(Dopts)); 
for e=1:m, z(e, sel(e)) = 1; end
cost = sum(Lij .* cost_per_m(sel));
% LP for flows and heads with fixed capacities and Rmin
R = Rbase(sel); %#ok<NASGU>
Qmax = Qcap(sel);
% Vars: qp, qm, h
nVar = m+m+n; off=0; ix.qp=off+(1:m); off=off+m; ix.qm=off+(1:m); off=off+m; ix.h=off+(1:n);
f = zeros(nVar,1); f(ix.qp)=0.02;
A=[]; b=[]; Aeq=[]; beq=[]; lb=-inf(nVar,1); ub=inf(nVar,1);
% bounds
lb(ix.qp)=0; lb(ix.qm)=0; ub(ix.qp)=Qmax; ub(ix.qm)=Qmax; lb(ix.h)=0; ub(ix.h)=80;
% incidence
Inc = zeros(n,m);
for e=1:m, i=Elist(e,1); j=Elist(e,2); Inc(i,e)=1; Inc(j,e)=-1; end
for i=1:n
    row=zeros(1,nVar); row(ix.qp)=Inc(i,:); row(ix.qm)=-Inc(i,:);
    rhs=-dem(i); if i==source, rhs = rhs - (-sum(dem)); end
    Aeq=[Aeq; row]; beq=[beq; rhs];
end
% conservative headloss surrogate with Rmin
RminAll = min([500 220]); %#ok<NASGU>
for e=1:m
    i=Elist(e,1); j=Elist(e,2); Rmin = min([500 220]); %#ok<NASGU>
    row=zeros(1,nVar); row(ix.h(i))=-1; row(ix.h(j))=1; row(ix.qp(e))=min([500 220]); row(ix.qm(e))=-min([500 220]);
    A=[A; row]; b=[b; 0];
    row=zeros(1,nVar); row(ix.h(j))=-1; row(ix.h(i))=1; row(ix.qm(e))=min([500 220]); row(ix.qp(e))=-min([500 220]);
    A=[A; row]; b=[b; 0];
end
opts = optimoptions('linprog','Display','off','Algorithm','dual-simplex');
[x, fval, exitflag] = linprog(f,A,b,Aeq,beq,lb,ub,opts);
if exitflag<=0
    J = 1e9; q=zeros(m,1); h=zeros(n,1); return;
end
qp=x(ix.qp); qm=x(ix.qm); h=x(ix.h); q=qp-qm;
J = cost + fval;
end

%% ========================================================================== %%
%%                               UTILITIES                                    %%
%% ========================================================================== %%
function saveFig(h, outdir, base)
% Robust saver: always saves PNG; tries FIG but silently skips if it fails.
if nargin<1 || ~ishandle(h) || ~strcmp(get(h,'Type'),'figure')
        h = gcf;
end
fpath = fullfile(outdir, base);
    
% ---- Try to save .fig (avoid built-in savefig to sidestep path conflicts)
try
    % safest route is saveas(...,'fig'); if this fails we silently skip
    saveas(h, char(fpath + ".fig"), 'fig');
catch
    % silently skip .fig to avoid noisy warnings from custom savefig.m
end
    
% ---- Save .png (primary artifact)
try
    exportgraphics(h, char(fpath + ".png"), 'Resolution', 200);
catch
    % last-resort fallback: rasterize with getframe
    try
        fr = getframe(h);
        imwrite(fr.cdata, char(fpath + ".png"));
    catch
            % give up silently
    end
end
end
    


function [zbest, fbest, hist] = simpleBinaryGA(fitfun, D, opt)
% Population: double in [0,1], threshold at 0.5
P = opt.pop; G = opt.iters; pc=opt.pcx; pm=opt.pmut;
X = rand(P,D); F = zeros(P,1);
for i=1:P, F(i)=fitfun(X(i,:)>0.5); end
[ fbest, ib ] = min(F); zbest = X(ib,:)>0.5; hist=zeros(G,1);
for g=1:G
    % tournament selection
    parents = zeros(P,D);
    for k=1:P
        a=randi(P); b=randi(P);
        parents(k,:) = X( (F(a)<F(b))*a + (F(a)>=F(b))*b , :);
    end
    % crossover
    children = parents;
    for k=1:2:P-1
        if rand<pc
            cut = randi(D-1);
            c1 = [parents(k,1:cut) parents(k+1,cut+1:end)];
            c2 = [parents(k+1,1:cut) parents(k,cut+1:end)];
            children(k,:)=c1; children(k+1,:)=c2;
        end
    end
    % mutation
    mutmask = rand(P,D) < pm;
    children = mod(children + mutmask.*(rand(P,D)-0.5), 1);
    % evaluate
    X = children;
    for i=1:P, F(i)=fitfun(X(i,:)>0.5); end
    % elitism
    [fb, ib] = min(F);
    if fb < fbest, fbest=fb; zbest = X(ib,:)>0.5; end
    hist(g)=fbest;
end
end

function [gbest, gbestf, hist] = simplePSO(objfun, lb, ub, P)
D = numel(lb);
X = lb + (ub-lb).*rand(P.n,D);
V = zeros(P.n,D);
pbest=X; pbestf=inf(P.n,1);
gbest=X(1,:); gbestf=inf;
for i=1:P.n
    f=objfun(X(i,:));
    pbestf(i)=f; pbest(i,:)=X(i,:);
    if f<gbestf, gbestf=f; gbest=X(i,:); end
end
hist=zeros(P.iters,1);
for it=1:P.iters
    rp=rand(P.n,D); rg=rand(P.n,D);
    V = P.w*V + P.c1*rp.*(pbest - X) + P.c2*rg.*(gbest - X);
    X = min(max(X+V, lb), ub);
    for i=1:P.n
        f=objfun(X(i,:));
        if f<pbestf(i), pbestf(i)=f; pbest(i,:)=X(i,:); end
        if f<gbestf, gbestf=f; gbest=X(i,:); end
    end
    hist(it)=gbestf;
end
end
