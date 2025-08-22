%% Experiment 15 Suite (Optimized): Coins, Dice, Random Walk, Traffic, Radioactive Decay
clear; clc; close all;
rng(15);  % reproducible randomness for demo

%% ---------- Output Folder & Utilities ----------
OUTDIR = fullfile(pwd, 'Experiment15figures');
try
    if ~exist(OUTDIR, 'dir'), mkdir(OUTDIR); end
catch err
    error('Failed to create output folder "%s": %s', OUTDIR, err.message);
end

IMG_FORMATS = {'png','jpg','eps','pdf'};
save_all = @(fh, base) save_all_impl(fh, base, OUTDIR, IMG_FORMATS);

set(0, 'DefaultFigurePosition', [80 80 1200 800]);

%% Experiment 15.1: Coin Toss Simulation
num_tosses = 50;
num_experiments = 1000;

fprintf('=== COIN TOSS SIMULATION ===\n\n');

% Single experiment
random_numbers = rand(1, num_tosses);
coin_results   = random_numbers < 0.5;              % logical 1=head
coin_sequence  = repmat('T', 1, num_tosses);        % make string of T
coin_sequence(coin_results) = 'H';                  % set H where heads

fprintf('Coin Toss Sequence (50 tosses):\n');
for i = 1:10:num_tosses
    end_idx = min(i+9, num_tosses);
    fprintf('%s ', coin_sequence(i:end_idx));
    fprintf('\n');
end

num_heads = sum(coin_results);
num_tails = num_tosses - num_heads;
fprintf('\nResults:\nHeads: %d (%.1f%%)\nTails: %d (%.1f%%)\n', ...
        num_heads, 100*num_heads/num_tosses, num_tails, 100*num_tails/num_tosses);

% Visualization (single experiment)
fig15_1a = figure('Name','E15.1 - Coin Toss (Single)');
tiledlayout(2,2);

nexttile; % convergence of heads proportion
cumulative_heads = cumsum(coin_results);
cumulative_prop  = cumulative_heads ./ (1:num_tosses);
plot(1:num_tosses, cumulative_prop, 'b-', 'LineWidth', 2); hold on;
plot([1 num_tosses], [0.5 0.5], 'r--', 'LineWidth', 2);
xlabel('Number of Tosses'); ylabel('Proportion of Heads');
title('Convergence to Theoretical Probability'); grid on;
legend('Simulated','Theoretical (0.5)','Location','best');

nexttile; % bar chart heads/tails
bar([1 2], [num_heads num_tails]);
set(gca, 'XTickLabel', {'Heads','Tails'});
ylabel('Frequency'); title('Frequency of Heads and Tails'); grid on;
vals = [num_heads num_tails];
for ii = 1:2
    text(ii, vals(ii)+1, sprintf('%d\n(%.1f%%)', vals(ii), 100*vals(ii)/num_tosses), ...
         'HorizontalAlignment','center');
end

nexttile; % histogram of uniform(0,1)
histogram(random_numbers, 20);
xlabel('Random Number'); ylabel('Frequency'); title('Distribution of Random Numbers'); grid on;

nexttile; % deviation from 0.5
diff_from_half = abs(cumulative_prop - 0.5);
plot(1:num_tosses, diff_from_half, 'g-', 'LineWidth', 2);
xlabel('Number of Tosses'); ylabel('|Proportion - 0.5|');
title('Deviation from Theoretical Probability'); grid on;

save_all(fig15_1a, 'e15_1_coin_single');

% Statistical analysis across experiments
fprintf('\n=== STATISTICAL ANALYSIS ===\n');
heads_count = zeros(1, num_experiments);
for expi = 1:num_experiments
    heads_count(expi) = sum(rand(1, num_tosses) < 0.5);
end
mean_heads       = mean(heads_count);
std_heads        = std(heads_count);
theo_mean_heads  = num_tosses * 0.5;
theo_std_heads   = sqrt(num_tosses * 0.5 * 0.5);

fprintf('Results from %d experiments of %d tosses each:\n', num_experiments, num_tosses);
fprintf('Mean number of heads: %.2f (Theoretical: %.1f)\n', mean_heads, theo_mean_heads);
fprintf('Standard deviation: %.2f (Theoretical: %.2f)\n', std_heads, theo_std_heads);

fig15_1b = figure('Name','E15.1 - Coin Toss (Multiple)');
tiledlayout(2,1);

nexttile;
histogram(heads_count, 20, 'Normalization','probability'); hold on;
xline(theo_mean_heads, 'r--', 'LineWidth', 2);
xlabel('Number of Heads'); ylabel('Probability');
title(sprintf('Distribution of Heads (%d Experiments × %d Tosses)', num_experiments, num_tosses));
legend('Simulated','Theoretical Mean'); grid on;

nexttile;
qqplot(heads_count); title('Q-Q Plot: Testing for Normal Distribution');

save_all(fig15_1b, 'e15_1_coin_stats');

%% Experiment 15.2: Dice Roll Simulation
num_rolls = 100;
num_sides = 6;

fprintf('\n=== DICE ROLL SIMULATION ===\n\n');
random_numbers = rand(1, num_rolls);
dice_rolls     = floor(num_sides * random_numbers) + 1;    % 1..6

fprintf('First 50 dice rolls:\n');
for i = 1:10:50
    end_idx = min(i+9, 50);
    fprintf('%d ', dice_rolls(i:end_idx));
    fprintf('\n');
end

mean_roll = mean(dice_rolls);
std_roll  = std(dice_rolls);
theo_mean = (1 + num_sides) / 2;
theo_var  = (num_sides^2 - 1) / 12;
theo_std  = sqrt(theo_var);

fprintf('\nStatistical Results:\n');
fprintf('Mean: %.2f (Theoretical: %.2f)\n', mean_roll, theo_mean);
fprintf('Standard Deviation: %.2f (Theoretical: %.2f)\n', std_roll, theo_std);

frequency = histcounts(dice_rolls, 0.5:1:(num_sides+0.5));
fprintf('\nFrequency of each number:\n');
for i = 1:num_sides
    fprintf('Number %d: %d times (%.1f%%)\n', i, frequency(i), 100*frequency(i)/num_rolls);
end

fig15_2a = figure('Name','E15.2 - Dice Rolls');
tiledlayout(2,2);

% distribution
nexttile;
histogram(dice_rolls, 0.5:1:(num_sides+0.5), 'Normalization','probability'); hold on;
plot(1:num_sides, ones(1,num_sides)/num_sides, 'ro', 'MarkerSize', 8, 'LineWidth', 2);
xlabel('Dice Value'); ylabel('Probability'); title('Distribution of Dice Rolls'); grid on;
legend('Simulated','Theoretical','Location','best');

% cumulative mean convergence
nexttile;
cum_mean = cumsum(dice_rolls) ./ (1:num_rolls);
plot(1:num_rolls, cum_mean, 'b-', 'LineWidth', 2); hold on;
plot([1 num_rolls], [theo_mean theo_mean], 'r--', 'LineWidth', 2);
xlabel('Number of Rolls'); ylabel('Cumulative Mean'); grid on;
title('Convergence to Theoretical Mean'); legend('Simulated','Theoretical (3.5)','Location','best');

% chi-square goodness-of-fit (simple)
nexttile;
expected_frequency = num_rolls / num_sides;
chi_square_stat = sum((frequency - expected_frequency).^2 / expected_frequency);
critical_value  = 11.07; % df=5, alpha=0.05 (approx)
bar(1:num_sides, frequency); hold on;
plot([0.5 num_sides+0.5], [expected_frequency expected_frequency], 'r--', 'LineWidth', 2);
xlabel('Dice Value'); ylabel('Frequency'); grid on;
title(sprintf('Frequency Analysis\\n\\chi^2 = %.2f (Critical = %.2f)', chi_square_stat, critical_value));
legend('Observed','Expected','Location','best');

% sequence plot
nexttile;
plot(1:num_rolls, dice_rolls, 'b.-'); ylim([0.5 num_sides+0.5]);
xlabel('Roll Number'); ylabel('Dice Value'); grid on; title('Sequence of Dice Rolls');

save_all(fig15_2a, 'e15_2_dice_single');

% extended analysis of sample means
num_experiments = 1000;
experiment_means = zeros(1, num_experiments);
for expi = 1:num_experiments
    rolls = floor(num_sides * rand(1, num_rolls)) + 1;
    experiment_means(expi) = mean(rolls);
end

fig15_2b = figure('Name','E15.2 - Sample Means');
histogram(experiment_means, 30, 'Normalization','probability'); hold on;
xline(theo_mean, 'r--', 'LineWidth', 2);
xlabel('Mean of 100 Rolls'); ylabel('Probability');
title(sprintf('Distribution of Sample Means (%d Experiments)', num_experiments));
legend('Sample Means','Theoretical Mean'); grid on;
save_all(fig15_2b, 'e15_2_dice_samplemeans');

fprintf('Distribution of sample means:\nMean: %.3f\nStd of means: %.3f\nTheoretical std of means: %.3f\n', ...
        mean(experiment_means), std(experiment_means), theo_std/sqrt(num_rolls));

%% Experiment 15.3: Random Walk Simulation
jetty_length = 20;
start_position = 0;
max_steps = 1000;
num_walks = 1000;

fprintf('\n=== RANDOM WALK SIMULATION ===\n\n');
% Single walk demo
position = start_position; steps = 0; trajectory = position;
fprintf('Demonstrating one random walk:\n');
while position > -jetty_length && position < jetty_length && steps < max_steps
    steps = steps + 1;
    r = rand();
    if     r < 1/3, step = -1;
    elseif r < 2/3, step = 0;
    else            step = 1;
    end
    position = position + step;
    trajectory(end+1) = position; %#ok<AGROW>
    if steps <= 20
        fprintf('Step %d: Move %+d, Position = %d\n', steps, step, position);
    end
end
if position >= jetty_length
    fprintf('SUCCESS: Sailor reached the ship after %d steps!\n', steps); success = true; %#ok<NASGU>
elseif position <= -jetty_length
    fprintf('FAILURE: Sailor fell off the jetty after %d steps.\n', steps); success = false; %#ok<NASGU>
else
    fprintf('TIMEOUT: Sailor didn''t reach either end after %d steps.\n', max_steps); success = false; %#ok<NASGU>
end

% Multiple walks
fprintf('\n=== MULTIPLE WALK ANALYSIS ===\n');
successful_walks = 0;
walk_lengths     = zeros(1, num_walks);
final_positions  = zeros(1, num_walks);
sample_trajectories = cell(1, min(10, num_walks));

for w = 1:num_walks
    pos = start_position; stp = 0;
    if w <= 10, traj = pos; end
    while pos > -jetty_length && pos < jetty_length && stp < max_steps
        stp = stp + 1;
        r = rand();
        if     r < 1/3, step = -1;
        elseif r < 2/3, step = 0;
        else            step = 1;
        end
        pos = pos + step;
        if w <= 10, traj(end+1) = pos; end %#ok<AGROW>
    end
    walk_lengths(w)    = stp;
    final_positions(w) = pos;
    if pos >= jetty_length, successful_walks = successful_walks + 1; end
    if w <= 10, sample_trajectories{w} = traj; end
end

success_probability = successful_walks / num_walks;
mean_steps          = mean(walk_lengths);
successful_indices  = final_positions >= jetty_length;
failed_indices      = final_positions <= -jetty_length;

fprintf('Results from %d random walks:\n', num_walks);
fprintf('Successful walks: %d\nFailed walks: %d\nTimeout walks: %d\n', ...
        successful_walks, sum(failed_indices), sum(~successful_indices & ~failed_indices));
fprintf('Estimated P(success): %.3f\nAverage steps: %.1f\n', success_probability, mean_steps);

fig15_3a = figure('Name','E15.3 - Random Walk');
tiledlayout(2,2);

% sample trajectories
nexttile;
cols = lines(10);
for i = 1:min(10, num_walks)
    tr = sample_trajectories{i};
    if ~isempty(tr)
        plot(0:numel(tr)-1, tr, 'Color', cols(i,:), 'LineWidth', 1.5); hold on;
    end
end
plot([0 max_steps], [jetty_length jetty_length], 'g--', 'LineWidth', 2);
plot([0 max_steps], [-jetty_length -jetty_length], 'r--', 'LineWidth', 2);
plot([0 max_steps], [0 0], 'k:', 'LineWidth', 1);
xlabel('Steps'); ylabel('Position'); grid on;
title('Sample Random Walk Trajectories');
legend('Walks','Ship (Success)','Jetty End (Failure)','Start','Location','best');

% histogram of final positions
nexttile;
histogram(final_positions, -25:2:25); hold on;
xline(jetty_length, 'g--', 'LineWidth', 2);
xline(-jetty_length, 'r--', 'LineWidth', 2);
xlabel('Final Position'); ylabel('Frequency'); grid on; title('Distribution of Final Positions');

% success probability convergence
nexttile;
cum_success = cumsum(successful_indices) ./ (1:num_walks);
plot(1:num_walks, cum_success, 'b-', 'LineWidth', 2);
xlabel('Number of Walks'); ylabel('Cumulative Success Probability'); grid on;
title('Convergence of Success Probability');

% distribution of walk lengths
nexttile;
histogram(walk_lengths, 50);
xlabel('Number of Steps'); ylabel('Frequency'); grid on; title('Distribution of Walk Lengths');

save_all(fig15_3a, 'e15_3_random_walk');

fprintf('\n=== THEORETICAL COMPARISON ===\n');
theoretical_prob = 0.5; % approximate for symmetric, large domains
fprintf('Theoretical P(success): %.3f | Simulation: %.3f | Diff: %.3f\n', ...
        theoretical_prob, success_probability, abs(success_probability - theoretical_prob));
std_error = sqrt(success_probability*(1-success_probability)/num_walks);
CI = [success_probability - 1.96*std_error, success_probability + 1.96*std_error];
fprintf('95%% Confidence Interval: [%.3f, %.3f]\n', CI(1), CI(2));

%% ============================================================
%% Experiment 15.4: Traffic Flow Simulation (single-lane light)
%% ============================================================
simulation_time   = 300;   % s
green_duration    = 30;    % s
red_duration      = 40;    % s
arrival_probability = 0.3; % per second
display_interval  = 10;    % s

fprintf('\n=== TRAFFIC FLOW SIMULATION ===\n\n');
time = 0; light_state = 1; light_timer = green_duration;
queue_length = 0; cars_passed = 0; total_arrivals = 0;

time_log = []; queue_log = []; light_log = []; arrivals_log = []; departures_log = [];

fprintf('Simulation Parameters:\nGreen: %ds | Red: %ds | Arrival p: %.1f/s | Total: %ds\n\n', ...
        green_duration, red_duration, arrival_probability, simulation_time);
fprintf('Time  Light  Queue  New Cars  Cars Passed\n');
fprintf('----  -----  -----  --------  -----------\n');

while time < simulation_time
    time = time + 1;
    light_timer = light_timer - 1;

    % arrivals
    new_arrival = rand() < arrival_probability;
    if new_arrival
        queue_length = queue_length + 1; total_arrivals = total_arrivals + 1;
    end

    % light toggle
    if light_timer <= 0
        if light_state == 1
            light_state = 0; light_timer = red_duration;
        else
            light_state = 1; light_timer = green_duration;
        end
    end

    % service (1 car/s on green)
    cars_passing = 0;
    if light_state == 1 && queue_length > 0
        cars_passing = 1;
        queue_length = queue_length - 1;
        cars_passed  = cars_passed + 1;
    end

    % logs
    time_log(end+1)     = time; %#ok<AGROW>
    queue_log(end+1)    = queue_length; %#ok<AGROW>
    light_log(end+1)    = light_state; %#ok<AGROW>
    arrivals_log(end+1) = new_arrival; %#ok<AGROW>
    departures_log(end+1) = cars_passing; %#ok<AGROW>

    if mod(time, display_interval) == 0
        light_str = {'RED  ','GREEN'};
        fprintf('%3d   %s    %2d       %d         %d\n', ...
                time, light_str{light_state+1}, queue_length, new_arrival, cars_passing);
    end
end

fprintf('\n=== SIMULATION RESULTS ===\n');
fprintf('Total arrived: %d | Passed: %d | In queue: %d\n', total_arrivals, cars_passed, queue_length);
fprintf('Average queue length: %.2f | Max queue: %d\n', mean(queue_log), max(queue_log));

cycle_duration = green_duration + red_duration;
num_cycles     = floor(simulation_time / cycle_duration);
green_ratio    = green_duration / cycle_duration;

fprintf('\nTraffic Light Stats: Cycle=%ds | Green ratio=%.2f | Complete cycles=%d\n', ...
        cycle_duration, green_ratio, num_cycles);

fig15_4a = figure('Name','E15.4 - Traffic Flow');
tiledlayout(3,1);

% queue length
nexttile;
plot(time_log, queue_log, 'b-', 'LineWidth', 2);
xlabel('Time (s)'); ylabel('Queue Length'); title('Traffic Queue Length Over Time'); grid on;

% light state area plot
nexttile;
area(time_log, light_log*5, 'FaceColor','green', 'FaceAlpha',0.3); hold on;
area(time_log, (~logical(light_log))*5, 'FaceColor','red', 'FaceAlpha',0.3);
ylim([0 6]); ylabel('Light State'); title('Traffic Light Status'); grid on;
set(gca,'YTick',[0 5],'YTickLabel',{'Red','Green'});

% cumulative arrivals/departures
nexttile;
cum_arr = cumsum(arrivals_log);
cum_dep = cumsum(departures_log);
plot(time_log, cum_arr, 'r-', 'LineWidth', 2); hold on;
plot(time_log, cum_dep, 'g-', 'LineWidth', 2);
xlabel('Time (s)'); ylabel('Cumulative Count');
title('Cumulative Arrivals and Departures'); legend('Arrivals','Departures','Location','northwest'); grid on;

save_all(fig15_4a, 'e15_4_traffic');

% Parameter analysis
fprintf('\n=== PARAMETER ANALYSIS ===\n');
green_durations = [20, 30, 40, 50, 60];
avg_queue_lengths = zeros(size(green_durations));
fig15_4b = figure('Name','E15.4 - Parameter Analysis'); colors = lines(numel(green_durations));
tiledlayout(2,1);

nexttile;
for i = 1:numel(green_durations)
    g = green_durations(i);
    r = 70 - g; % keep cycle time ~ constant as original intent
    [t_test, q_test] = simulate_traffic(simulation_time, g, r, arrival_probability);
    avg_queue_lengths(i) = mean(q_test);
    plot(t_test, q_test, 'Color', colors(i,:), 'LineWidth', 1.5); hold on;
end
xlabel('Time (s)'); ylabel('Queue Length'); grid on;
title('Effect of Green Light Duration on Queue Length');
legend(arrayfun(@(x)sprintf('Green: %ds',x), green_durations, 'UniformOutput',false),'Location','best');

nexttile;
bar(green_durations, avg_queue_lengths); grid on;
xlabel('Green Light Duration (s)'); ylabel('Average Queue Length');
title('Average Queue Length vs Green Duration');
for i = 1:numel(green_durations)
    text(green_durations(i), avg_queue_lengths(i)+0.1, sprintf('%.2f', avg_queue_lengths(i)), ...
         'HorizontalAlignment','center');
end

[~, idx_opt] = min(avg_queue_lengths);
fprintf('Optimal green duration: %d seconds (lowest average queue: %.2f)\n', ...
        green_durations(idx_opt), avg_queue_lengths(idx_opt));

save_all(fig15_4b, 'e15_4_traffic_params');

%% Experiment 15.5: Radioactive Decay Simulation
initial_atoms   = 100;
simulation_time = 100;
decay_rate      = 0.0338;  % per minute
num_simulations = 1000;

fprintf('\n=== RADIOACTIVE DECAY SIMULATION ===\n\n');
atoms = ones(1, initial_atoms);
undecayed_count = zeros(1, simulation_time+1);
undecayed_count(1) = initial_atoms;

fprintf('Simulating decay of %d atoms over %d minutes (rate=%.2f%%/min)\n\n', ...
        initial_atoms, simulation_time, 100*decay_rate);
fprintf('Time  Undecayed  Decayed  Decay Events\n');
fprintf('----  ---------  -------  ------------\n');

for minute = 1:simulation_time
    decay_events = 0;
    alive_idx = find(atoms == 1);
    r = rand(size(alive_idx)) < decay_rate;
    atoms(alive_idx(r)) = 0;
    decay_events = sum(r);
    cur_undecayed = sum(atoms);
    undecayed_count(minute+1) = cur_undecayed;

    if mod(minute,10)==0 || minute <= 10
        fprintf('%3d      %3d       %3d         %d\n', ...
                minute, cur_undecayed, initial_atoms - cur_undecayed, decay_events);
    end
end

time_points = 0:simulation_time;
theoretical_undecayed = initial_atoms * exp(-decay_rate * time_points);

% Single simulation visualization
fig15_5a = figure('Name','E15.5 - Decay (Single)');
tiledlayout(2,2);

nexttile; % sim vs theory
stairs(time_points, undecayed_count, 'b-', 'LineWidth', 2); hold on;
plot(time_points, theoretical_undecayed, 'r--', 'LineWidth', 2);
xlabel('Time (min)'); ylabel('Undecayed Atoms'); grid on;
title('Radioactive Decay: Single Simulation'); legend('Simulated','Theoretical','Location','northeast');

nexttile; % semi-log
semilogy(time_points, undecayed_count, 'b-', 'LineWidth', 2); hold on;
semilogy(time_points, theoretical_undecayed, 'r--', 'LineWidth', 2);
xlabel('Time (min)'); ylabel('Undecayed (log)'); grid on; title('Exponential Decay (Log Scale)');
legend('Simulated','Theoretical','Location','northeast');

decay_events_per_min = -diff(undecayed_count);
eff_rate = decay_events_per_min(1:end-1) ./ max(undecayed_count(1:end-2), 1);

nexttile; % effective rate
plot(1:numel(eff_rate), 100*eff_rate, 'g-', 'LineWidth', 2); hold on;
plot([1 numel(eff_rate)], 100*[decay_rate decay_rate], 'r--', 'LineWidth', 2);
xlabel('Time (min)'); ylabel('Effective Decay Rate (%)'); grid on; title('Decay Rate Variation');
legend('Observed','Theoretical','Location','best');

nexttile; % histogram of events per minute
histogram(decay_events_per_min, 'Normalization','probability');
xlabel('Decay Events per Minute'); ylabel('Probability'); grid on; title('Distribution of Decay Events');

save_all(fig15_5a, 'e15_5_decay_single');

% Multiple simulations
fprintf('\n=== MULTIPLE SIMULATION ANALYSIS ===\n');
all_sim = zeros(num_simulations, simulation_time+1);
final_counts = zeros(1, num_simulations);

for s = 1:num_simulations
    a = ones(1, initial_atoms);
    uc = zeros(1, simulation_time+1); uc(1) = initial_atoms;
    for minute = 1:simulation_time
        alive_idx = find(a == 1);
        r = rand(size(alive_idx)) < decay_rate;
        a(alive_idx(r)) = 0;
        uc(minute+1) = sum(a);
    end
    all_sim(s,:) = uc;
    final_counts(s) = uc(end);
end

mean_traj = mean(all_sim,1);
std_traj  = std(all_sim,0,1);
upper_b   = mean_traj + 1.96*std_traj;
lower_b   = mean_traj - 1.96*std_traj;

fprintf('Results from %d simulations:\n', num_simulations);
fprintf('Mean final count: %.2f atoms (Theoretical: %.2f)\n', mean(final_counts), theoretical_undecayed(end));
fprintf('Std dev of finals: %.2f atoms\n', std(final_counts));

fig15_5b = figure('Name','E15.5 - Decay (Multiple)');
tiledlayout(2,2);

nexttile; % mean + CI
fill([time_points, fliplr(time_points)], [upper_b, fliplr(lower_b)], ...
     'b', 'FaceAlpha', 0.3, 'EdgeColor','none'); hold on;
plot(time_points, mean_traj, 'b-', 'LineWidth', 3);
plot(time_points, theoretical_undecayed, 'r--', 'LineWidth', 2);
xlabel('Time (min)'); ylabel('Undecayed Atoms'); grid on;
title('Average Decay with 95% Confidence Bounds');
legend('95% Confidence','Simulated Mean','Theoretical','Location','northeast');

nexttile; % distribution of finals
histogram(final_counts, 20, 'Normalization','probability'); hold on;
xline(mean(final_counts), 'b--', 'LineWidth', 2);
xline(theoretical_undecayed(end), 'r--', 'LineWidth', 2);
xlabel('Final Undecayed Atoms'); ylabel('Probability'); grid on;
title('Distribution of Final Atom Counts');
legend('Histogram','Simulated Mean','Theoretical','Location','best');

nexttile; % sample trajectories
for i = 1:min(20, num_simulations)
    plot(time_points, all_sim(i,:), 'Color', [0.7 0.7 0.7], 'LineWidth', 0.5); hold on;
end
plot(time_points, mean_traj, 'b-', 'LineWidth', 3);
plot(time_points, theoretical_undecayed, 'r--', 'LineWidth', 2);
xlabel('Time (min)'); ylabel('Undecayed Atoms'); grid on; title('Sample Decay Trajectories');
legend('Individual Simulations','Mean','Theoretical','Location','northeast');

% half-life analysis
half_life_theo = log(2)/decay_rate;
half_life_obs  = nan(1, num_simulations);
for s = 1:num_simulations
    half_idx = find(all_sim(s,:) <= initial_atoms/2, 1);
    if ~isempty(half_idx), half_life_obs(s) = time_points(half_idx); end
end
valid_hl = half_life_obs(~isnan(half_life_obs));

nexttile; % distribution of observed half-lives
histogram(valid_hl, 15, 'Normalization','probability'); hold on;
xline(mean(valid_hl), 'b--', 'LineWidth', 2);
xline(half_life_theo, 'r--', 'LineWidth', 2);
xlabel('Half-life (min)'); ylabel('Probability'); grid on;
title('Distribution of Observed Half-lives');
legend('Histogram','Observed Mean','Theoretical','Location','best');

save_all(fig15_5b, 'e15_5_decay_multiple');

% stats & fit
fprintf('\n=== STATISTICAL ANALYSIS ===\n');
fprintf('Half-life: Theoretical %.2f min | Observed Mean %.2f ± %.2f min\n', ...
        half_life_theo, mean(valid_hl), std(valid_hl));
test_times = [10 20 30 40 50];
fprintf('\nGoodness of Fit at Specific Times:\nTime  Simulated  Theoretical  Difference\n');
for k = 1:numel(test_times)
    t = test_times(k);
    if t <= simulation_time
        sim_mean = mean(all_sim(:, t+1));
        th_val   = theoretical_undecayed(t+1);
        fprintf('%3d    %7.2f     %7.2f       %6.2f\n', t, sim_mean, th_val, abs(sim_mean - th_val));
    end
end
final_theo = theoretical_undecayed(end);
final_sim  = mean(final_counts);
rel_err    = abs(final_sim - final_theo)/final_theo * 100;
fprintf('\nFinal: Theoretical %.2f | Simulated %.2f ± %.2f | Rel. error %.2f%%\n', ...
        final_theo, final_sim, std(final_counts), rel_err);

fprintf('\n=== EXPONENTIAL FIT ANALYSIS ===\n');
fit_coeffs = polyfit(time_points, log(mean_traj + eps), 1);
fit_decay  = -fit_coeffs(1);
fit_init   = exp(fit_coeffs(2));
fprintf('Fitted initial: %.2f (Actual: %d)\n', fit_init, initial_atoms);
fprintf('Fitted decay rate: %.4f/min (Actual: %.4f/min)\n', fit_decay, decay_rate);
fprintf('Fitted half-life: %.2f min (Actual: %.2f min)\n', log(2)/fit_decay, half_life_theo);

% Summary figure
fig15_5c = figure('Name','E15.5 - Summary');
plot(time_points, theoretical_undecayed, 'r-', 'LineWidth', 3); hold on;
plot(time_points, mean_traj, 'b--', 'LineWidth', 2);
sample_idx = randperm(num_simulations, min(5, num_simulations));
for i = 1:numel(sample_idx)
    plot(time_points, all_sim(sample_idx(i),:), 'Color', [0.8 0.8 0.8], 'LineWidth', 1);
end
hl_y = initial_atoms/2;
plot([0 half_life_theo], [hl_y hl_y], 'k:', 'LineWidth', 1);
plot([half_life_theo half_life_theo], [0 hl_y], 'k:', 'LineWidth', 1);
plot(half_life_theo, hl_y, 'ko', 'MarkerSize', 8, 'MarkerFaceColor','y');
xlabel('Time (min)'); ylabel('Undecayed Atoms'); grid on;
title(sprintf('Radioactive Decay Summary  |  %d atoms, %.2f%%/min', initial_atoms, 100*decay_rate));
legend('Theoretical','Simulation Mean','Sample Runs','Half-life','Location','northeast');
text(half_life_theo + 5, hl_y, sprintf('Half-life: %.1f min', half_life_theo), 'VerticalAlignment','middle');

save_all(fig15_5c, 'e15_5_decay_summary');

fprintf('\n=== SIMULATION COMPLETE ===\n');

%% ================= Local Functions =================
function save_all_impl(figHandle, baseName, outDir, formats)
    if ~ishandle(figHandle)
        warning('Invalid figure handle for "%s". Skipping save.', baseName);
        return;
    end
    if ~exist(outDir, 'dir')
        mkdir(outDir);
    end
    % .fig
    savefig(figHandle, fullfile(outDir, [baseName '.fig']));
    % other formats
    for k = 1:numel(formats)
        fmt = lower(formats{k});
        outPath = fullfile(outDir, [baseName '.' fmt]);
        switch fmt
            case 'png'
                print(figHandle, outPath, '-dpng',  '-r300');
            case 'jpg'
                print(figHandle, outPath, '-djpeg', '-r200');
            case 'eps'
                print(figHandle, outPath, '-depsc', '-r300');
            case 'pdf'
                print(figHandle, outPath, '-dpdf',  '-r300');
            otherwise
                warning('Unknown format "%s" for "%s". Skipping.', fmt, baseName);
        end
    end
end

function [time_log, queue_log] = simulate_traffic(sim_time, green_dur, red_dur, arrival_prob)
    % Helper for 15.4 parameter sweep
    time = 0; light_state = 1; light_timer = green_dur; queue_length = 0;
    time_log = zeros(1, sim_time); queue_log = zeros(1, sim_time);
    for t = 1:sim_time
        time = time + 1; light_timer = light_timer - 1;
        if rand() < arrival_prob, queue_length = queue_length + 1; end
        if light_timer <= 0
            if light_state == 1, light_state = 0; light_timer = red_dur;
            else,               light_state = 1; light_timer = green_dur;
            end
        end
        if light_state == 1 && queue_length > 0
            queue_length = queue_length - 1;
        end
        time_log(t)  = time;
        queue_log(t) = queue_length;
    end
end
