%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% EXPERIMENT 8.1: NUMERICAL MODELING WITH LOOPS
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% --- Binomial Coefficient Calculation ---
function result = binomial_coeff(n, r)
    numerator = 1;
    for k = 0:r-1
        numerator = numerator * (n - k);
    end
    result = numerator / factorial(r);
end

% Test case:
n = 10; r = 3;
fprintf('C(%d,%d) = %d\n', n, r, binomial_coeff(n,r));

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% EXPERIMENT 8.2: BINOMIAL COEFFICIENT CALCULATION
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% --- Temperature Change Modeling ---
function temp_model(T0, F, K, dt, total_time)
    T = T0;
    time = 0;
    while abs(T - F) > 0.01
        T = T - K * (T - F) * dt;
        time = time + dt;
        fprintf('Time: %.1f min, Temp: %.2f°C\n', time, T);
    end
end

% Example usage:
temp_model(25, 10, 0.1, 0.5, 60);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% EXPERIMENT 8.3: PROJECTILE MOTION SIMULATION
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

function projectile_motion(theta_deg, u)
    g = 9.81;
    theta = deg2rad(theta_deg);
    t = 0;
    dt = 0.01;
    x = 0;
    y = 0;
    
    while y >= 0
        x = u * cos(theta) * t;
        y = u * sin(theta) * t - 0.5 * g * t^2;
        fprintf('Time: %.2fs, x=%.2fm, y=%.2fm\n', t, x, y);
        t = t + dt;
    end
end

% Test case:
projectile_motion(45, 60);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% EXPERIMENT 8.4: NUMERICAL APPROXIMATION OF PI
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

function pi_approx = estimate_pi(n_terms)
    pi_approx = 0;
    sign = 1;
    for k = 0:n_terms-1
        term = sign / (2*k + 1);
        pi_approx = pi_approx + term;
        sign = -sign;
    end
    pi_approx = 4 * pi_approx;
end

% Compare with built-in pi:
fprintf('Estimated π: %.8f, Actual π: %.8f\n', estimate_pi(10000), pi);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% EXPERIMENT 8.5: INVESTMENT DOUBLING TIME
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

function years = doubling_time(initial, rate, target)
    balance = initial;
    years = 0;
    while balance < target
        balance = balance * (1 + rate/100);
        years = years + 1;
        fprintf('Year %d: %.2f\n', years, balance);
    end
end

% Example usage:
doubling_time(1000, 5, 2000);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% EXPERIMENT 8.6: TEMPERATURE CHANGE MODELING (WHILE LOOP)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

function temp_change_while(T0, F, K, dt, opint)
    if mod(opint, dt) ~= 0
        error('Output interval must be multiple of time step');
    end
    
    T = T0;
    time = 0;
    next_output = 0;
    
    while abs(T - F) > 0.01
        T = T - K * (T - F) * dt;
        time = time + dt;
        
        if time >= next_output
            fprintf('Time: %.1f, Temp: %.2f\n', time, T);
            next_output = next_output + opint;
        end
    end
end

% Test case:
temp_change_while(25, 10, 0.1, 0.1, 0.5);