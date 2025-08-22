%% Chapter 20 — Complex Engineering Problem
% Optimal Design & Operation of a Hybrid Renewable Microgrid
% - Deterministic LP for joint sizing+dispatch (Asolar, Cwind, Ebatt)
% - Optional PSO for meta-heuristic sizing that calls LP dispatch for evaluation
% - Figures saved ONLY as .fig and .png (robust saver)
clear; clc; close all; rng(20);

OUTDIR = 'Figures_Chapter20';
if exist(OUTDIR,'dir') ~= 7, mkdir(OUTDIR); end

%% Time & profiles (24 hours, hourly)
T = 24; dt = 1; t = (0:T-1)';

G = max(0, sin((pi/12)*(t-6)));                      % solar irradiance ~ [0,1]
V = 6 + 2*sin(2*pi*(t-3)/24) + 1.0*randn(T,1);       % wind speed (m/s)
V = max(0, V);

D = zeros(T,1);                                      % demand (kW)
for k=1:T
    hr = mod(k-1,24);
    if hr>=6 && hr<12,  D(k) = 0.3 + (0.6-0.3)*rand;        % morning
    elseif hr>=12 && hr<18, D(k) = 0.8 + (1.2-0.8)*rand;    % afternoon
    elseif hr>=18 && hr<24, D(k) = 1.5 + (2.0-1.5)*rand;    % evening
    else,                    D(k) = 0.2 + (0.5-0.2)*rand;   % night
    end
end

%% Tech params & costs
eta_solar   = 0.20;            % panel eff.
eta_wind    = 0.35;            % turbine eff.
Vcap_scale  = 1/10;            % scale for V^3
eta_c = 0.95;  eta_d = 0.95;   % battery charge/discharge eff.
c_rate = 0.5;                  % kW per kWh capacity

cost_per_kW_solar = 1500;      % $/kW
cost_per_kW_wind  = 1800;      % $/kW
cost_per_kWh_batt = 200;       % $/kWh

lambda_emissions = 0.0;        % ~0 for renewables
pen_unmet = 1e5;               % unmet load penalty

Asolar_max = 80;   % m^2
Cwind_max  = 8;    % kW
Ebatt_max  = 50;   % kWh

%% Deterministic LP (joint sizing + dispatch)
[designLP, dispatchLP, costLP] = solve_microgrid_LP( ...
    T, dt, D, G, V, ...
    eta_solar, eta_wind, Vcap_scale, eta_c, eta_d, c_rate, ...
    cost_per_kW_solar, cost_per_kW_wind, cost_per_kWh_batt, ...
    pen_unmet, lambda_emissions, Asolar_max, Cwind_max, Ebatt_max);

fprintf('=== Deterministic LP Result ===\n');
fprintf('Asolar = %.2f m^2,  Cwind = %.2f kW,  Ebatt = %.2f kWh\n', ...
    designLP.Asolar, designLP.Cwind, designLP.Ebatt);
fprintf('Total cost = $%.2f\n', costLP.total);
fprintf('  Investment: $%.2f  | Unmet penalty: $%.2f  | Emissions: $%.2f\n', ...
    costLP.invest, costLP.unmet_pen, costLP.emiss);

% Plots
fig1 = figure('Name','Profiles');
tH = 0:T-1;
subplot(3,1,1); plot(tH,G,'LineWidth',2); grid on; ylabel('G (kW/m^2)'); title('Solar Irradiance');
subplot(3,1,2); plot(tH,V,'LineWidth',2); grid on; ylabel('V (m/s)'); title('Wind Speed');
subplot(3,1,3); stairs(tH,D,'LineWidth',2); grid on; ylabel('kW'); xlabel('Hour'); title('Demand');
saveFig20(fig1, OUTDIR, 'ch20_profiles');

fig2 = figure('Name','Dispatch');
stairs(tH,dispatchLP.Psolar,'LineWidth',2); hold on;
stairs(tH,dispatchLP.Pwind,'LineWidth',2);
stairs(tH,dispatchLP.Pdis,'LineWidth',2);
stairs(tH,-dispatchLP.Pch,'LineWidth',2);     % charge plotted negative
stairs(tH,dispatchLP.unmet,'LineWidth',2);
legend('P_{solar}','P_{wind}','P_{bat,dis}','-P_{bat,ch}','Unmet','Location','best');
grid on; xlabel('Hour'); ylabel('kW'); title('Power Dispatch');
saveFig20(fig2, OUTDIR, 'ch20_dispatch');

fig3 = figure('Name','Battery SoE');
stairs(tH,dispatchLP.E,'LineWidth',2); grid on; xlabel('Hour'); ylabel('kWh'); title('Battery Energy (SoE)');
saveFig20(fig3, OUTDIR, 'ch20_battery_soe');

%% Optional: PSO sizing (Asolar, Cwind, Ebatt) using LP dispatch as inner loop
usePSO = true;
if usePSO
    pso.n = 30; pso.iters = 60; pso.w = 0.72; pso.c1 = 1.4; pso.c2 = 1.4;
    lb = [0,           0,         0         ];
    ub = [Asolar_max,  Cwind_max, Ebatt_max];

    objSizing = @(x) sizing_objective_with_LP(x, T, dt, D, G, V, ...
        eta_solar, eta_wind, Vcap_scale, eta_c, eta_d, c_rate, ...
        cost_per_kW_solar, cost_per_kW_wind, cost_per_kWh_batt, ...
        pen_unmet, lambda_emissions);

    [xbest, fbest, histPSO] = simplePSO(@(x)objSizing(x), lb, ub, pso);

    fprintf('\n=== PSO Sizing Result (with LP dispatch) ===\n');
    fprintf('Asolar = %.2f m^2,  Cwind = %.2f kW,  Ebatt = %.2f kWh\n', xbest(1), xbest(2), xbest(3));
    fprintf('Total cost (PSO) = $%.2f\n', fbest);

    fig4 = figure('Name','PSO Convergence');
    plot(histPSO.gbest,'LineWidth',2); grid on; xlabel('Iter'); ylabel('Cost ($)');
    title('PSO Sizing Convergence');
    saveFig20(fig4, OUTDIR, 'ch20_pso_convergence');

    [~, dispatchPSO, costPSO] = dispatch_LP_fixed_sizes(xbest, ...
        T, dt, D, G, V, eta_solar, eta_wind, Vcap_scale, eta_c, eta_d, c_rate, ...
        cost_per_kW_solar, cost_per_kW_wind, cost_per_kWh_batt, ...
        pen_unmet, lambda_emissions);

    fig5 = figure('Name','Dispatch (PSO design)');
    stairs(tH,dispatchPSO.Psolar,'LineWidth',2); hold on;
    stairs(tH,dispatchPSO.Pwind,'LineWidth',2);
    stairs(tH,dispatchPSO.Pdis,'LineWidth',2);
    stairs(tH,-dispatchPSO.Pch,'LineWidth',2);
    stairs(tH,dispatchPSO.unmet,'LineWidth',2);
    legend('P_{solar}','P_{wind}','P_{bat,dis}','-P_{bat,ch}','Unmet','Location','best');
    grid on; xlabel('Hour'); ylabel('kW'); title(sprintf('Dispatch (PSO Best), Cost=%.2f',costPSO.total));
    saveFig20(fig5, OUTDIR, 'ch20_dispatch_pso');

    fig6 = figure('Name','Battery SoE (PSO design)');
    stairs(tH,dispatchPSO.E,'LineWidth',2); grid on; xlabel('Hour'); ylabel('kWh');
    title('Battery SoE (PSO design)');
    saveFig20(fig6, OUTDIR, 'ch20_battery_soe_pso');
end

disp('Done. (Figures saved as .fig and .png)');

%% ============================== FUNCTIONS ================================= %%
function saveFig20(figHandle, outdir, base)
    if isstring(outdir), outdir = char(outdir); end
    if isstring(base),   base   = char(base);   end
    if isempty(outdir) || isempty(base)
        error('saveFig20:InvalidName','Output folder or base name is empty.');
    end
    if exist(outdir,'dir') ~= 7, mkdir(outdir); end
    figpath = fullfile(outdir, [base '.fig']);
    pngpath = fullfile(outdir, [base '.png']);
    try
        saveas(figHandle, figpath);
    catch
        hgsave(figHandle, figpath);
    end
    drawnow;
    try
        exportgraphics(figHandle, pngpath, 'Resolution', 200);
    catch
        print(figHandle, pngpath, '-dpng', '-r200');
    end
end

function [design, dispatch, costs] = solve_microgrid_LP( ...
    T, dt, D, G, V, ...
    eta_solar, eta_wind, Vcap_scale, eta_c, eta_d, c_rate, ...
    c_solar, c_wind, c_batt, pen_unmet, lambda_em, ...
    As_max, Cw_max, Eb_max)

% index map
idx.As = 1; idx.Cw = 2; idx.Eb = 3; offset = 3;
idx.Psol = offset + (1:T); offset = offset + T;
idx.Pwin = offset + (1:T); offset = offset + T;
idx.Pch  = offset + (1:T); offset = offset + T;
idx.Pdis = offset + (1:T); offset = offset + T;
idx.E    = offset + (1:T); offset = offset + T;
idx.Unmet= offset + (1:T); offset = offset + T;
nVar = offset;                        % <<< FIX: total variables = 3 + 6*T

% objective
f = zeros(nVar,1);
f(idx.As)      = c_solar*eta_solar;
f(idx.Cw)      = c_wind;
f(idx.Eb)      = c_batt;
f(idx.Unmet)   = pen_unmet;

% inequalities
A1 = sparse(T,nVar); b1 = zeros(T,1);         % Psol <= eta*As*G
for k=1:T, A1(k,idx.Psol(k))=1; A1(k,idx.As) = -eta_solar*G(k); end

A2 = sparse(T,nVar); b2 = zeros(T,1);         % Pwin <= eta*Cw*(V^3*scale)
for k=1:T, A2(k,idx.Pwin(k))=1; A2(k,idx.Cw) = -eta_wind*(V(k)^3*Vcap_scale); end

A3 = sparse(T,nVar); b3 = zeros(T,1);         % Pwin <= Cw
for k=1:T, A3(k,idx.Pwin(k))=1; A3(k,idx.Cw) = -1; end

A4 = sparse(T,nVar); b4 = zeros(T,1);         % Pch <= c_rate*Eb
A5 = sparse(T,nVar); b5 = zeros(T,1);         % Pdis <= c_rate*Eb
for k=1:T
    A4(k,idx.Pch(k)) = 1;  A4(k,idx.Eb) = -c_rate;
    A5(k,idx.Pdis(k))= 1;  A5(k,idx.Eb) = -c_rate;
end

A6 = sparse(T,nVar); b6 = zeros(T,1);         % E - Eb <= 0
A7 = sparse(T,nVar); b7 = zeros(T,1);         % -E <= 0
for k=1:T
    A6(k,idx.E(k)) = 1; A6(k,idx.Eb) = -1;
    A7(k,idx.E(k)) = -1;
end

A = [A1; A2; A3; A4; A5; A6; A7];
b = [b1; b2; b3; b4; b5; b6; b7];

% equalities
Aeq1 = sparse(T,nVar); beq1 = D;              % balance
for k=1:T
    Aeq1(k,idx.Psol(k))=1;
    Aeq1(k,idx.Pwin(k))=1;
    Aeq1(k,idx.Pdis(k))=1;
    Aeq1(k,idx.Pch(k)) =-1;
    Aeq1(k,idx.Unmet(k))=1;
end

if T>=2
    Aeq2 = sparse(T-1,nVar); beq2 = zeros(T-1,1);  % SoE dynamics
    for k=1:T-1
        Aeq2(k,idx.E(k+1))=1; Aeq2(k,idx.E(k))=-1;
        Aeq2(k,idx.Pch(k))=-eta_c*dt; Aeq2(k,idx.Pdis(k))=(1/eta_d)*dt;
    end
else
    Aeq2 = sparse(0,nVar); beq2 = zeros(0,1);
end

Aeq3 = sparse(1,nVar); beq3 = 0;              % cyclic SoE
Aeq3(1,idx.E(1)) = 1; Aeq3(1,idx.E(T)) = -1;

Aeq = [Aeq1; Aeq2; Aeq3];
beq = [beq1; beq2; beq3];

% bounds
lb = -inf(nVar,1); ub = inf(nVar,1);
lb(idx.As) = 0; ub(idx.As) = As_max;
lb(idx.Cw) = 0; ub(idx.Cw) = Cw_max;
lb(idx.Eb) = 0; ub(idx.Eb) = Eb_max;
lb(idx.Psol)  = 0; lb(idx.Pwin) = 0;
lb(idx.Pch)   = 0; lb(idx.Pdis) = 0; lb(idx.Unmet) = 0;
lb(idx.E)     = 0;

opts = optimoptions('linprog','Display','none','Algorithm','dual-simplex');
[x,~,exitflag] = linprog(f, A,b, Aeq,beq, lb,ub, opts);
if exitflag<=0, error('LP failed (exitflag=%d).', exitflag); end

As = x(idx.As); Cw = x(idx.Cw); Eb = x(idx.Eb);
Psol = x(idx.Psol); Pwin = x(idx.Pwin);
Pch  = x(idx.Pch);  Pdis = x(idx.Pdis);
E    = x(idx.E);    Unmet = x(idx.Unmet);

invest    = c_solar*(eta_solar*As) + c_wind*Cw + c_batt*Eb;
emiss     = lambda_em*sum(Psol+Pwin)*dt;
unmet_pen = pen_unmet*sum(Unmet)*dt;

design   = struct('Asolar',As,'Cwind',Cw,'Ebatt',Eb);
dispatch = struct('Psolar',Psol,'Pwind',Pwin,'Pch',Pch,'Pdis',Pdis,'E',E,'unmet',Unmet);
costs    = struct('total',invest+emiss+unmet_pen,'invest',invest,'emiss',emiss,'unmet_pen',unmet_pen);
end

function J = sizing_objective_with_LP(x, T, dt, D, G, V, ...
    eta_solar, eta_wind, Vcap_scale, eta_c, eta_d, c_rate, ...
    c_solar, c_wind, c_batt, pen_unmet, lambda_em)

x = max(x,0);
[~, ~, costs] = dispatch_LP_fixed_sizes(x, T, dt, D, G, V, ...
    eta_solar, eta_wind, Vcap_scale, eta_c, eta_d, c_rate, ...
    c_solar, c_wind, c_batt, pen_unmet, lambda_em);
J = costs.total;
end

function [design, dispatch, costs] = dispatch_LP_fixed_sizes(xsizes, T, dt, D, G, V, ...
    eta_solar, eta_wind, Vcap_scale, eta_c, eta_d, c_rate, ...
    c_solar, c_wind, c_batt, pen_unmet, lambda_em)

As = xsizes(1); Cw = xsizes(2); Eb = xsizes(3);

nVar = 6*T;
idx.Psol  = 1:T;
idx.Pwin  = T + (1:T);
idx.Pch   = 2*T + (1:T);
idx.Pdis  = 3*T + (1:T);
idx.E     = 4*T + (1:T);
idx.Unmet = 5*T + (1:T);

f = zeros(nVar,1); f(idx.Unmet) = pen_unmet;

A1 = sparse(T,nVar); b1 = zeros(T,1);   % Psol <= eta*As*G
for k=1:T, A1(k,idx.Psol(k))=1; b1(k) = eta_solar*As*G(k); end

A2 = sparse(T,nVar); b2 = zeros(T,1);   % Pwin <= eta*Cw*(V^3*scale)
A3 = sparse(T,nVar); b3 = zeros(T,1);   % Pwin <= Cw
for k=1:T
    A2(k,idx.Pwin(k))=1; b2(k) = eta_wind*Cw*(V(k)^3*Vcap_scale);
    A3(k,idx.Pwin(k))=1; b3(k) = Cw;
end

A4 = sparse(T,nVar); b4 = c_rate*Eb*ones(T,1);  % Pch <= c_rate*Eb
A5 = sparse(T,nVar); b5 = c_rate*Eb*ones(T,1);  % Pdis <= c_rate*Eb
for k=1:T, A4(k,idx.Pch(k))=1; A5(k,idx.Pdis(k))=1; end

A6 = sparse(T,nVar); b6 = Eb*ones(T,1);         % E <= Eb
A7 = sparse(T,nVar); b7 = zeros(T,1);           % -E <= 0
for k=1:T, A6(k,idx.E(k))=1; A7(k,idx.E(k))=-1; end

A = [A1; A2; A3; A4; A5; A6; A7];
b = [b1; b2; b3; b4; b5; b6; b7];

Aeq1 = sparse(T,nVar); beq1 = D;                 % balance
for k=1:T
    Aeq1(k,idx.Psol(k))=1; Aeq1(k,idx.Pwin(k))=1;
    Aeq1(k,idx.Pdis(k))=1; Aeq1(k,idx.Pch(k)) =-1;
    Aeq1(k,idx.Unmet(k))=1;
end

if T>=2
    Aeq2 = sparse(T-1,nVar); beq2 = zeros(T-1,1); % SoE dynamics
    for k=1:T-1
        Aeq2(k,idx.E(k+1))=1; Aeq2(k,idx.E(k))=-1;
        Aeq2(k,idx.Pch(k))=-eta_c*dt; Aeq2(k,idx.Pdis(k))=(1/eta_d)*dt;
    end
else
    Aeq2 = sparse(0,nVar); beq2 = zeros(0,1);
end

Aeq3 = sparse(1,nVar); beq3 = 0;                 % cyclic SoE
Aeq3(1,idx.E(1))=1; Aeq3(1,idx.E(T))=-1;

Aeq = [Aeq1; Aeq2; Aeq3]; beq = [beq1; beq2; beq3];

lb = zeros(nVar,1); ub = inf(nVar,1);            % nonneg, E bounded by A
opts = optimoptions('linprog','Display','off','Algorithm','dual-simplex');
[x,fval,exitflag] = linprog(f, A,b, Aeq,beq, lb,ub, opts);
if exitflag<=0
    invest = c_solar*(eta_solar*As) + c_wind*Cw + c_batt*Eb;
    J = invest + 1e8;
    design = struct('Asolar',As,'Cwind',Cw,'Ebatt',Eb);
    dispatch = struct('Psolar',zeros(T,1),'Pwind',zeros(T,1),...
        'Pch',zeros(T,1),'Pdis',zeros(T,1),'E',zeros(T,1),'unmet',D);
    costs = struct('total',J,'invest',invest,'unmet_pen',1e8,'emiss',0);
    return;
end

Psol = x(idx.Psol); Pwin = x(idx.Pwin);
Pch  = x(idx.Pch);  Pdis = x(idx.Pdis);
E    = x(idx.E);    Unmet = x(idx.Unmet);

invest    = c_solar*(eta_solar*As) + c_wind*Cw + c_batt*Eb;
emiss     = lambda_em*sum(Psol+Pwin)*dt;
unmet_pen = fval;

design   = struct('Asolar',As,'Cwind',Cw,'Ebatt',Eb);
dispatch = struct('Psolar',Psol,'Pwind',Pwin,'Pch',Pch,'Pdis',Pdis,'E',E,'unmet',Unmet);
costs    = struct('total',invest+emiss+unmet_pen,'invest',invest,'emiss',emiss,'unmet_pen',unmet_pen);
end

function [gbest, gbestf, hist] = simplePSO(objfun, lb, ub, P)
lb = lb(:)'; ub = ub(:)'; D = numel(lb);
X = repmat(lb, P.n, 1) + rand(P.n, D).*repmat((ub-lb), P.n, 1);
V = zeros(P.n, D);

pbest = X; pbestf = inf(P.n,1);
gbest = X(1,:); gbestf = inf;

for i=1:P.n
    f = objfun(X(i,:));
    pbestf(i) = f; pbest(i,:) = X(i,:);
    if f < gbestf, gbestf = f; gbest = X(i,:); end
end

hist.gbest = zeros(P.iters,1);
for it=1:P.iters
    rp = rand(P.n,D); rg = rand(P.n,D);
    V = P.w*V + P.c1.*rp.*(pbest - X) + P.c2.*rg.*(repmat(gbest,P.n,1) - X);
    X = X + V;
    X = min(max(X, repmat(lb,P.n,1)), repmat(ub,P.n,1));
    for i=1:P.n
        f = objfun(X(i,:));
        if f < pbestf(i), pbestf(i)=f; pbest(i,:)=X(i,:); end
        if f < gbestf, gbestf=f; gbest=X(i,:); end
    end
    hist.gbest(it) = gbestf;
end
end
