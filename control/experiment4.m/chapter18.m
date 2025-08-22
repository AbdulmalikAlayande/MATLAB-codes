function experiment18()
    % Experiment 18 suite — images saved as .fig and .png only
    clear; clc; close all;
    
    OUTDIR = fullfile(pwd,'Experiment18figures');
    if ~exist(OUTDIR,'dir'), mkdir(OUTDIR); end
    set(0,'DefaultFigurePosition',[100 80 1100 800]);
    
    % ---- Run all experiments, saving their figures ----
    fhs = {};
    
    fhs = [fhs, Experiment18_1_mod(OUTDIR)];      % LP
    fhs = [fhs, Experiment18_2_mod(OUTDIR)];      % Integer programming
    fhs = [fhs, Experiment18_3_mod(OUTDIR)];      % Convex (CVX vs quadprog)
    fhs = [fhs, Experiment18_4_mod(OUTDIR)];      % QP portfolio
    fhs = [fhs, Experiment18_5_mod(OUTDIR)];      % DP shortest path
    fhs = [fhs, Experiment18_6_mod(OUTDIR)];      % Duality & sensitivity
    
    fprintf('\nSaved %d figures to:\n%s\n', numel(fhs), OUTDIR);
    
    end
    
    %% ===================== Experiment 18.1 =====================
    function figHandles = Experiment18_1_mod(OUTDIR)
    % Linear Programming for Resource Allocation
    c = [-4; -5];           % maximize 4x1+5x2 -> minimize -4x1-5x2
    A = [2 1; 1 2];
    b = [10; 8];
    lb = [0; 0];
    ub = [];
    
    opts = optimoptions('linprog','Display','off');
    [x,fval,exitflag,~] = linprog(c, A,b, [],[], lb,ub, opts);
    
    fprintf('=== E18.1 Linear Programming Results ===\n');
    fprintf('x* = [%.4f, %.4f],  fmax = %.4f,  exitflag = %d\n', x(1),x(2), -fval, exitflag);
    
    fh1 = visualize_feasible_region_mod(A,b,c,x); save_all(fh1, OUTDIR, 'e18_1_feasible');
    sensitivity_analysis_mod(A,b,c);                     % prints only
    test_different_algorithms_mod(c,A,b,lb,ub);          % prints only
    
    figHandles = fh1;
    end
    
    function fh = visualize_feasible_region_mod(A, b, c, x_opt)
    fh = figure('Name','E18.1 - Feasible Region');
    x1 = linspace(0,8,200);
    x2_c1 = (b(1) - A(1,1)*x1)/A(1,2);
    x2_c2 = (b(2) - A(2,1)*x1)/A(2,2);
    plot(x1, x2_c1,'r-','LineWidth',2,'DisplayName','2x_1 + x_2 = 10'); hold on;
    plot(x1, x2_c2,'b-','LineWidth',2,'DisplayName','x_1 + 2x_2 = 8');
    
    % feasible polygon for this tiny LP
    x1_feas = [0, 4, 2, 0, 0];
    x2_feas = [0, 2, 4, 0, 0];
    fill(x1_feas, x2_feas, 'y','FaceAlpha',0.3,'EdgeColor','none','DisplayName','Feasible');
    
    plot(x_opt(1), x_opt(2), 'ko','MarkerSize',9,'MarkerFaceColor','k','DisplayName',sprintf('Opt (%.2f, %.2f)',x_opt(1),x_opt(2)));
    
    [X1,X2] = meshgrid(linspace(0,6,60));
    Z = -c(1)*X1 - c(2)*X2; contour(X1,X2,Z,10,'--k');
    
    xlabel('x_1'); ylabel('x_2'); title('LP Feasible Region & Optimum');
    legend('Location','best'); grid on; axis([0 6 0 6]);
    end
    
    function sensitivity_analysis_mod(A,b,c)
    fprintf('\n=== E18.1 Sensitivity (RHS multipliers) ===\n');
    m = [0.9 0.95 1 1.05 1.1];
    for i=1:numel(m)
        bt = b*m(i);
        [~, fval,exitflag] = linprog(c,A,bt,[],[],[0;0],[],optimoptions('linprog','Display','off'));
        if exitflag>0
            fprintf('b * %.2f: fmax = %.4f\n', m(i), -fval);
        else
            fprintf('b * %.2f: infeasible/failed\n', m(i));
        end
    end
    end
    
    function test_different_algorithms_mod(c,A,b,lb,ub)
    fprintf('\n=== E18.1 Algorithm Comparison ===\n');
    algos = {'interior-point','dual-simplex'};
    for i=1:numel(algos)
        opts = optimoptions('linprog','Algorithm',algos{i},'Display','off');
        t=tic; [x,fval,exitflag] = linprog(c,A,b,[],[],lb,ub,opts); dt=toc(t);
        fprintf('%-14s: x=[%.4f %.4f], f=%.4f, exit=%d, time=%.6fs\n', algos{i}, x(1),x(2), -fval, exitflag, dt);
    end
    end
    
    %% ===================== Experiment 18.2 =====================
    function figHandles = Experiment18_2_mod(OUTDIR)
    % Integer Programming for Scheduling Optimization
    c = [3;2];
    A = [-1 -1]; b = -4;       % x1+x2 >= 4
    intcon = [1 2];
    lb=[0;0]; ub=[10;10];
    
    optsILP = optimoptions('intlinprog','Display','off');
    [x_int, fval_int] = intlinprog(c,intcon,A,b,[],[],lb,ub,optsILP);
    
    [x_lp, fval_lp] = linprog(c,A,b,[],[],lb,ub,optimoptions('linprog','Display','off'));
    fprintf('\n=== E18.2 Integer Programming ===\n');
    fprintf('ILP: x=[%g %g], f=%.4f | LP relax: x=[%.4f %.4f], f=%.4f | gap=%.4f\n', x_int(1),x_int(2), fval_int, x_lp(1),x_lp(2), fval_lp, fval_int-fval_lp);
    
    fh1 = visualize_integer_solution_mod(A,b,c,x_int,x_lp); save_all(fh1, OUTDIR, 'e18_2_ilp_vs_lp');
    test_different_objectives_mod();
    investigate_bounds_mod(c,A,b,intcon);
    
    figHandles = fh1;
    end
    
    function fh = visualize_integer_solution_mod(A,b,~,x_int,x_lp)
    fh = figure('Name','E18.2 - ILP vs LP');
    x1 = linspace(0,8,200);
    x2 = -b - A(1)*x1;  % x1+x2=4
    plot(x1,x2,'r-','LineWidth',2,'DisplayName','x_1 + x_2 = 4'); hold on;
    
    % feasible region (x1+x2>=4, x>=0)
    x1_fill = [4 8 8 4]; x2_fill = [0 0 4 4];
    fill(x1_fill,x2_fill,'b','FaceAlpha',0.25,'EdgeColor','none','DisplayName','Feasible');
    
    for i=0:8, for j=0:8, if i+j>=4, plot(i,j,'k.'); end, end, end
    
    plot(x_lp(1),x_lp(2),'bo','MarkerFaceColor','b','DisplayName',sprintf('LP (%.2f, %.2f)',x_lp(1),x_lp(2)));
    plot(x_int(1),x_int(2),'ro','MarkerFaceColor','r','DisplayName',sprintf('ILP (%d, %d)',x_int(1),x_int(2)));
    
    xlabel('x_1'); ylabel('x_2'); title('Integer Programming vs LP Relaxation');
    legend('Location','best'); grid on; axis([0 8 0 8]);
    end
    
    function test_different_objectives_mod()
    fprintf('\n=== E18.2 Different Objectives (ILP) ===\n');
    A = [-1 -1]; b = -4; intcon=[1 2]; lb=[0;0]; ub=[10;10];
    goals = {[1;1],[2;1],[1;3],[5;1]}; names={'x1+x2','2x1+x2','x1+3x2','5x1+x2'};
    for i=1:numel(goals)
        c = goals{i};
        [x,f] = intlinprog(c,intcon,A,b,[],[],lb,ub,optimoptions('intlinprog','Display','off'));
        fprintf('%-10s -> x=[%d %d], f=%.2f\n', names{i}, x(1),x(2), f);
    end
    end
    
    function investigate_bounds_mod(c,A,b,intcon)
    fprintf('\n=== E18.2 Bound Effects (ILP) ===\n');
    lbs = [0;0];
    ubs = {[5;5],[10;10],[20;20],[Inf;Inf]};
    for i=1:numel(ubs)
        [x,f] = intlinprog(c,intcon,A,b,[],[],lbs,ubs{i},optimoptions('intlinprog','Display','off'));
        fprintf('ub=[%g %g] -> x=[%d %d], f=%.2f\n', ubs{i}(1),ubs{i}(2), x(1),x(2), f);
    end
    end
    
    %% ===================== Experiment 18.3 =====================
    function figHandles = Experiment18_3_mod(OUTDIR)
    % Convex Optimization with CVX vs quadprog
    fprintf('\n=== E18.3 Convex Optimization ===\n');
    
    hasCVX = exist('cvx_begin','file')==2;
    x_cvx = [NaN;NaN]; obj_cvx = NaN;
    if hasCVX
        cvx_begin quiet
            variables x1 x2
            minimize(x1^2 + x2^2)
            subject to
                x1 + x2 == 4
                x1 >= 0
                x2 >= 0
        cvx_end
        x_cvx = [x1;x2]; obj_cvx = cvx_optval;
        fprintf('CVX: x=[%.4f %.4f], f=%.4f\n', x_cvx(1),x_cvx(2), obj_cvx);
    else
        fprintf('CVX not found; skipping CVX solve.\n');
    end
    
    [x_quad, obj_quad] = solve_with_quadprog_mod();
    fprintf('quadprog: x=[%.4f %.4f], f=%.4f\n', x_quad(1),x_quad(2), obj_quad);
    if hasCVX
        fprintf('Difference |f_cvx - f_qp| = %.6f\n', abs(obj_cvx - obj_quad));
    end
    
    fh1 = visualize_convex_solution_mod(x_cvx, x_quad, hasCVX);
    save_all(fh1, OUTDIR, 'e18_3_cvx_vs_quadprog');
    
    % Optional extra tests only if CVX available (prints)
    test_different_convex_functions_mod();
    constraint_tightening_analysis_mod();
    
    figHandles = fh1;
    end
    
    function [x, obj] = solve_with_quadprog_mod()
    H = 2*eye(2); f = [0;0];
    Aeq = [1 1]; beq = 4; lb = [0;0];
    [x, fval] = quadprog(H,f,[],[],Aeq,beq,lb,[],[],optimoptions('quadprog','Display','off'));
    obj = fval;
    end
    
    function fh = visualize_convex_solution_mod(x_cvx, x_quad, hasCVX)
    fh = figure('Name','E18.3 - CVX vs quadprog');
    x1 = linspace(0,5,200); x2 = 4 - x1; plot(x1,x2,'r-','LineWidth',2,'DisplayName','x_1 + x_2 = 4'); hold on;
    [X1,X2] = meshgrid(linspace(0,5,80)); Z = X1.^2 + X2.^2; contour(X1,X2,Z,20,'--k');
    plot([0 4 0],[4 0 0],'b-','LineWidth',2,'DisplayName','Feasible Edge');
    
    if hasCVX
        plot(x_cvx(1),x_cvx(2),'ro','MarkerSize',9,'MarkerFaceColor','r','DisplayName',sprintf('CVX (%.2f,%.2f)',x_cvx(1),x_cvx(2)));
    end
    plot(x_quad(1),x_quad(2),'bo','MarkerSize',9,'MarkerFaceColor','b','DisplayName',sprintf('quadprog (%.2f,%.2f)',x_quad(1),x_quad(2)));
    xlabel('x_1'); ylabel('x_2'); title('Convex Optimization'); legend('Location','best'); grid on; axis([0 5 0 5]);
    end
    
    function test_different_convex_functions_mod()
    if exist('cvx_begin','file')~=2, return; end
    fprintf('\n=== E18.3 Other Convex Objectives (CVX) ===\n');
    names = {'x1^2+x2^2','|x1|+|x2|','max(x1,x2)','||[x1;x2]||_2'};
    for i=1:4
        cvx_begin quiet
            variables x1 x2
            switch i
                case 1, minimize(x1^2 + x2^2)
                case 2, minimize(abs(x1) + abs(x2))
                case 3, minimize(max(x1,x2))
                case 4, minimize(norm([x1;x2],2))
            end
            subject to
                x1 + x2 == 4
                x1 >= 0
                x2 >= 0
        cvx_end
        fprintf('%-14s -> x=[%.4f %.4f], f=%.4f\n', names{i}, x1,x2, cvx_optval);
    end
    end
    
    function constraint_tightening_analysis_mod()
    if exist('cvx_begin','file')~=2, return; end
    fprintf('\n=== E18.3 Constraint Tightening (CVX) ===\n');
    for rhs=[2 3 4 5 6]
        cvx_begin quiet
            variables x1 x2
            minimize(x1^2 + x2^2)
            subject to
                x1 + x2 == rhs
                x1 >= 0
                x2 >= 0
        cvx_end
        fprintf('sum=%d -> x=[%.2f %.2f], f=%.4f\n', rhs, x1,x2, cvx_optval);
    end
    end
    
    %% ===================== Experiment 18.4 =====================
    function figHandles = Experiment18_4_mod(OUTDIR)
    % Quadratic Programming for Portfolio Optimization
    n=4; rng(42); A = randn(n); Q = A'*A + 0.1*eye(n);
    mu = [0.08; 0.12; 0.10; 0.06];
    
    fprintf('\n=== E18.4 Portfolio Optimization ===\n');
    fprintf('Q (covariance):\n'); disp(Q);
    fprintf('mu (returns):  '); disp(mu');
    
    [x_minvar, risk_minvar] = solve_minimum_variance_mod(Q);
    fprintf('MinVar risk σ = %.4f (%.2f%%)\n', risk_minvar, risk_minvar*100);
    
    [fh_frontier, fh_behavior] = generate_efficient_frontier_mod(Q, mu, x_minvar);
    save_all(fh_frontier, OUTDIR, 'e18_4_efficient_frontier');
    save_all(fh_behavior,  OUTDIR, 'e18_4_minvar_marker');
    
    analyze_portfolio_compositions_mod(Q, mu); % prints
    test_different_covariance_matrices_mod(mu); % prints
    figHandles = [fh_frontier, fh_behavior];
    end
    
    function [x, risk] = solve_minimum_variance_mod(Q)
    n = size(Q,1); H = Q; f = zeros(n,1); Aeq = ones(1,n); beq=1; lb=zeros(n,1);
    [x, fval] = quadprog(H,f,[],[],Aeq,beq,lb,[],[],optimoptions('quadprog','Display','off'));
    risk = sqrt(2*fval);
    fprintf('\nMin-Variance Portfolio:\n');
    for i=1:n, fprintf(' w%d = %.4f (%.1f%%)\n', i, x(i), 100*x(i)); end
    end
    
    function [fh1, fh2] = generate_efficient_frontier_mod(Q, mu, x_minvar)
    n = size(Q,1); npts=60;
    tgt = linspace(min(mu), max(mu), npts);
    risks = nan(npts,1); rets = nan(npts,1);
    H=Q; f=zeros(n,1); lb=zeros(n,1);
    
    for i=1:npts
        Aeq = [ones(1,n); mu'];
        beq = [1; tgt(i)];
        [x,fval,exitflag] = quadprog(H,f,[],[],Aeq,beq,lb,[],[],optimoptions('quadprog','Display','off'));
        if exitflag>0
            risks(i) = sqrt(2*fval); rets(i) = mu'*x;
        end
    end
    
    fh1 = figure('Name','E18.4 - Efficient Frontier');
    valid = ~isnan(risks);
    plot(risks(valid), rets(valid), 'b-','LineWidth',2,'DisplayName','Frontier'); hold on;
    for i=1:n
        plot(sqrt(Q(i,i)), mu(i), 'ro','MarkerSize',8,'MarkerFaceColor','r','DisplayName',sprintf('Asset %d',i));
    end
    r_min = mu'*x_minvar;
    plot(sqrt(x_minvar'*Q*x_minvar), r_min, 'go','MarkerSize',10,'MarkerFaceColor','g','DisplayName','MinVar');
    xlabel('Risk (σ)'); ylabel('Expected Return'); title('Efficient Frontier'); grid on; legend('Location','best');
    
    fh2 = figure('Name','E18.4 - MinVar Marker Only');
    plot(sqrt(x_minvar'*Q*x_minvar), r_min, 'go','MarkerSize',10,'MarkerFaceColor','g'); grid on;
    xlabel('Risk (σ)'); ylabel('Return'); title('Minimum Variance Portfolio');
    assignin('base','efficient_frontier_risks',risks(valid));
    assignin('base','efficient_frontier_returns',rets(valid));
    end
    
    function analyze_portfolio_compositions_mod(Q, mu)
    fprintf('\n=== E18.4 Composition (λ trade-off) ===\n');
    n = size(Q,1);
    for lambda=[0.1 1 10 100]
        H=Q; f=-lambda*mu; Aeq=ones(1,n); beq=1; lb=zeros(n,1);
        x = quadprog(H,f,[],[],Aeq,beq,lb,[],[],optimoptions('quadprog','Display','off'));
        r = mu'*x; s = sqrt(x'*Q*x);
        fprintf('λ=%-5.1f -> return=%.4f, risk=%.4f, w=['); fprintf('%.3f ',x); fprintf(']\n');
    end
    end
    
    function test_different_covariance_matrices_mod(mu)
    fprintf('\n=== E18.4 Different Covariance Structures ===\n');
    n=numel(mu); sig = 0.2*ones(n,1);
    for rho=[0 0.3 0.6 0.9]
        Q = diag(sig.^2);
        for i=1:n, for j=1:n, if i~=j, Q(i,j)=rho*sig(i)*sig(j); end, end, end
        H=Q; f=zeros(n,1); Aeq=ones(1,n); beq=1; lb=zeros(n,1);
        [x,fval] = quadprog(H,f,[],[],Aeq,beq,lb,[],[],optimoptions('quadprog','Display','off'));
        risk = sqrt(2*fval); divers = sum(x)/max(x);
        fprintf('ρ=%.1f -> risk=%.4f, diversification=%.2f\n', rho, risk, divers);
    end
    end
    
    %% ===================== Experiment 18.5 =====================
    function figHandles = Experiment18_5_mod(OUTDIR)
    fprintf('\n=== E18.5 DP Shortest Path ===\n');
    
    % simple graph
    adj1 = [0 2 4 Inf; Inf 0 1 5; Inf Inf 0 3; Inf Inf Inf 0];
    [distF1, pathF1] = forward_dp_mod(adj1);
    [distB1, pathB1] = backward_dp_mod(adj1);
    fprintf('Simple: Fwd=%.2f %s | Bwd=%.2f %s\n', distF1, mat2str(pathF1), distB1, mat2str(pathB1));
    fh1 = visualize_graph_solution_mod(adj1, pathF1, 'E18.5 Simple Graph');
    
    % complex graph
    adj2 = [0 7 9 Inf Inf 14; 7 0 10 15 Inf Inf; 9 10 0 11 Inf 2; Inf 15 11 0 6 Inf; Inf Inf Inf 6 0 9; 14 Inf 2 Inf 9 0];
    [distF2, pathF2] = forward_dp_mod(adj2);
    fprintf('Complex: dist=%.2f, path=%s\n', distF2, mat2str(pathF2));
    fh2 = visualize_graph_solution_mod(adj2, pathF2, 'E18.5 Complex Graph');
    
    % all-pairs (prints)
    all_pairs_analysis_mod(adj2);
    
    % random graphs (prints a few)
    test_random_graphs_mod();
    
    % perf compare (prints)
    performance_comparison_mod();
    
    save_all(fh1, OUTDIR, 'e18_5_simple_graph');
    save_all(fh2, OUTDIR, 'e18_5_complex_graph');
    
    figHandles = [fh1, fh2];
    end
    
    function [shortest_distance, optimal_path] = forward_dp_mod(adj)
    n = size(adj,1); f = Inf(n,1); prev = zeros(n,1); f(1)=0;
    for i=1:n
        if f(i)<Inf
            for j=1:n
                if adj(i,j)<Inf
                    nc = f(i)+adj(i,j);
                    if nc < f(j), f(j)=nc; prev(j)=i; end
                end
            end
        end
    end
    optimal_path=[]; cur=n;
    while cur>0, optimal_path=[cur optimal_path]; cur=prev(cur); end %#ok<AGROW>
    shortest_distance = f(n);
    end
    
    function [shortest_distance, optimal_path] = backward_dp_mod(adj)
    n=size(adj,1); g=Inf(n,1); nxt=zeros(n,1); g(n)=0;
    for i=n:-1:1
        for j=1:n
            if adj(i,j)<Inf
                nc = adj(i,j)+g(j);
                if nc<g(i), g(i)=nc; nxt(i)=j; end
            end
        end
    end
    optimal_path=[]; cur=1;
    while cur>0 && cur<=n
        optimal_path=[optimal_path cur]; %#ok<AGROW>
        if nxt(cur)==0, break; end
        cur=nxt(cur);
    end
    shortest_distance=g(1);
    end
    
    function fh = visualize_graph_solution_mod(adj, path, ttl)
    n=size(adj,1); fh=figure('Name',ttl);
    th = linspace(0,2*pi,n+1); th=th(1:n);
    xp = cos(th); yp = sin(th); hold on;
    for i=1:n
      for j=1:n
        if adj(i,j)<Inf && i~=j
            plot([xp(i) xp(j)],[yp(i) yp(j)],'k-','LineWidth',1);
            tx=(xp(i)+xp(j))/2; ty=(yp(i)+yp(j))/2;
            text(tx,ty,sprintf('%.1f',adj(i,j)),'BackgroundColor','w','FontSize',8);
        end
      end
    end
    for k=1:max(1,numel(path)-1)
        i=path(k); j=path(min(k+1,end));
        plot([xp(i) xp(j)],[yp(i) yp(j)],'r-','LineWidth',3);
    end
    plot(xp,yp,'bo','MarkerSize',12,'MarkerFaceColor','b');
    for i=1:n
        text(xp(i),yp(i),sprintf('%d',i),'FontWeight','bold','HorizontalAlignment','center'); end %#ok<NBRAK>
    plot(xp(1),yp(1),'go','MarkerSize',14,'MarkerFaceColor','g');
    plot(xp(end),yp(end),'ro','MarkerSize',14,'MarkerFaceColor','r');
    title(ttl); axis equal off; grid on;
    end
    
    function all_pairs_analysis_mod(adj)
    fprintf('\n--- All-Pairs Shortest Paths (Floyd-Warshall) ---\n');
    n=size(adj,1); dist=adj;
    for k=1:n
      for i=1:n
        for j=1:n
          if dist(i,k)+dist(k,j) < dist(i,j)
            dist(i,j)=dist(i,k)+dist(k,j);
          end
        end
      end
    end
    for i=1:n
      for j=1:n
        if isinf(dist(i,j)), fprintf('%8s','Inf'); else, fprintf('%8.1f',dist(i,j)); end
      end
      fprintf('\n');
    end
    end
    
    function test_random_graphs_mod()
    fprintf('\n--- Random Graphs ---\n');
    for n=[5 10 15]
        rng(42); adj=Inf(n); for i=1:n-1, adj(i,i+1)=rand()*10+1; end
        for e=1:round(n*(n-1)*0.3)
            i=randi(n); j=randi(n); if i~=j, adj(i,j)=rand()*10+1; end
        end
        t=tic; [d,p]=forward_dp_mod(adj); dt=toc(t);
        fprintf('n=%d: dist=%.2f, pathlen=%d, time=%.6fs\n', n,d,numel(p),dt);
    end
    end
    
    function performance_comparison_mod()
    fprintf('\n--- DP Forward vs Backward (random n=20) ---\n');
    n=20; rng(123); adj=Inf(n);
    for i=1:n-1, adj(i,i+1)=rand()*5+1; end
    for e=1:round(n*2)
        i=randi(n); j=randi(n); if i~=j, adj(i,j)=rand()*10+1; end
    end
    t=tic; [d1,~]=forward_dp_mod(adj); tf=toc(t);
    t=tic; [d2,~]=backward_dp_mod(adj); tb=toc(t);
    fprintf('Forward: d=%.2f, t=%.6fs | Backward: d=%.2f, t=%.6fs | match=%s\n', d1,tf,d2,tb, mat2str(abs(d1-d2)<1e-10));
    end
    
    %% ===================== Experiment 18.6 =====================
    function figHandles = Experiment18_6_mod(OUTDIR)
    fprintf('\n=== E18.6 LP Duality & Sensitivity ===\n');
    
    c = [-4; -5]; A=[2 1; 1 2]; b=[10; 8]; lb=[0;0];
    [ x, fval, ~, ~, lambda ] = linprog(c,A,b,[],[],lb,[],optimoptions('linprog','Display','off'));
    fprintf('Primal x=[%.4f %.4f], fmax=%.4f\n', x(1),x(2), -fval);
    shadow = lambda.ineqlin;
    fprintf('Shadow prices λ=[%.4f %.4f]\n', shadow(1),shadow(2));
    
    solve_dual_problem_mod(A,b,c);                 % prints
    verify_duality_conditions_mod(x, shadow, A,b,c); % prints
    sensitivity_analysis_detailed_mod(A,b,c);        % prints
    
    fh1 = visualize_primal_dual_mod(A,b,c,x,shadow);
    save_all(fh1, OUTDIR, 'e18_6_primal_dual');
    
    shadow_price_interpretation_mod(A,b,c,shadow);  % prints
    figHandles = fh1;
    end
    
    function solve_dual_problem_mod(A,b,c)
    fprintf('\n--- Dual Problem ---\n');
    fprintf('min %gy1 + %gy2 s.t. 2y1+y2>=4, y1+2y2>=5, y>=0\n', b(1),b(2));
    c_dual=b; A_dual=-A'; b_dual=c; lb=[0;0];
    [y,fv] = linprog(c_dual,A_dual,b_dual,[],[],lb,[],optimoptions('linprog','Display','off'));
    fprintf('Dual y=[%.4f %.4f], value=%.4f\n', y(1),y(2), fv);
    end
    
    function verify_duality_conditions_mod(x, y, A,b,c)
    fprintf('\n--- Duality Check ---\n');
    pr = -c'*x; du = b'*y; fprintf('Primal=%.6f, Dual=%.6f, gap=%.8f\n', pr,du,abs(pr-du));
    slack = b - A*x; fprintf('Primal slack: [% .6f % .6f]\n', slack(1), slack(2));
    for i=1:numel(y)
        fprintf('λ%d*slack%d = %.6f*%.6f = %.8f\n', i,i,y(i),slack(i), y(i)*slack(i));
    end
    dslack = A'*y + c; fprintf('Dual slack: [% .6f % .6f]\n', dslack(1), dslack(2));
    end
    
    function sensitivity_analysis_detailed_mod(A,b,c)
    fprintf('\n=== Detailed Sensitivity ===\n');
    fprintf('\nRHS perturbations Δb1,Δb2:\n');
    for db1=[-1 0 1]
        for db2=[-1 0 1]
            bt=b+[db1;db2];
            [x,fv,ef] = linprog(c,A,bt,[],[],[0;0],[],optimoptions('linprog','Display','off'));
            if ef>0, fprintf('Δ=[%2.0f,%2.0f] -> f=%.4f, x=[%.4f %.4f]\n', db1,db2, -fv,x(1),x(2));
            else,    fprintf('Δ=[%2.0f,%2.0f] -> infeasible\n', db1,db2); end
        end
    end
    fprintf('\nObjective coeff. perturbations Δc1,Δc2:\n');
    for dc1=[-1 0 1]
        for dc2=[-1 0 1]
            cnew = c + [-dc1; -dc2]; % still in minimization form
            [x,fv,ef]=linprog(cnew,A,b,[],[],[0;0],[],optimoptions('linprog','Display','off'));
            if ef>0, fprintf('Δc=[%2.0f,%2.0f] -> f=%.4f, x=[%.4f %.4f]\n', dc1,dc2, -fv,x(1),x(2)); end
        end
    end
    end
    
    function fh = visualize_primal_dual_mod(A,b,c,x_pr, y_dual)
    fh = figure('Name','E18.6 - Primal & Dual');
    tiledlayout(1,2);
    
    % Primal
    nexttile;
    x1 = linspace(0,8,200);
    x2_c1 = (b(1) - A(1,1)*x1)/A(1,2);
    x2_c2 = (b(2) - A(2,1)*x1)/A(2,2);
    plot(x1,x2_c1,'r-','LineWidth',2,'DisplayName','2x_1+x_2\le10'); hold on;
    plot(x1,x2_c2,'b-','LineWidth',2,'DisplayName','x_1+2x_2\le8');
    fill([0 4 2 0 0],[0 2 4 0 0],'y','FaceAlpha',0.3,'EdgeColor','none','DisplayName','Feasible');
    plot(x_pr(1),x_pr(2),'ko','MarkerFaceColor','k','DisplayName',sprintf('Opt (%.2f, %.2f)',x_pr(1),x_pr(2)));
    xlabel('x_1'); ylabel('x_2'); title('Primal'); legend('Location','best'); grid on; axis([0 6 0 6]);
    
    % Dual
    nexttile;
    y1 = linspace(0,8,200);
    % inequalities: 2y1+y2 >= 4, y1+2y2 >= 5
    y2_d1 = 4 - 2*y1;
    y2_d2 = (5 - y1)/2;
    plot(y1,y2_d1,'r-','LineWidth',2,'DisplayName','2y_1+y_2 \ge 4'); hold on;
    plot(y1,y2_d2,'b-','LineWidth',2,'DisplayName','y_1+2y_2 \ge 5');
    % feasible is above both lines; draw a crude patch
    yp = [0 0 8 8]; xp = [5 4 0 8]; % (just a rough visual cue)
    fill(xp,yp,'c','FaceAlpha',0.2,'EdgeColor','none','DisplayName','Dual Feasible (indicative)');
    plot(y_dual(1),y_dual(2),'ko','MarkerFaceColor','k','DisplayName',sprintf('Opt (%.2f, %.2f)',y_dual(1),y_dual(2)));
    xlabel('y_1'); ylabel('y_2'); title('Dual'); legend('Location','best'); grid on; axis([0 6 0 6]);
    end
    
    function shadow_price_interpretation_mod(A,b,c,lambda)
    fprintf('\n=== Shadow Price Interpretation ===\n');
    base = solve_lp_value_mod(A,b,c);
    for i=1:numel(b)
        bp=b; bp(i)=bp(i)+1;
        new = solve_lp_value_mod(A,bp,c);
        fprintf('Increase b%d by 1: predicted Δ≈λ%d=%.4f | actual Δ=%.4f\n', i,i,lambda(i), new-base);
    end
    end
    
    function obj = solve_lp_value_mod(A,b,c)
    [~, fval] = linprog(c,A,b,[],[],[0;0],[],optimoptions('linprog','Display','off'));
    obj = -fval;
    end
    
    %% ===================== Saving utility =====================
    function save_all(figHandle, outDir, base)
    if ~ishandle(figHandle), return; end
    savefig(figHandle, fullfile(outDir, [base '.fig']));
    print(figHandle, fullfile(outDir, [base '.png']), '-dpng','-r300');
    end
    