%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% EXPERIMENT 11.1: TEMPERATURE MODELING WITH UPDATE PROCESS
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Parameters
T0 = 25;    % Initial temperature (°C)
F = 10;     % Ambient temperature (°C)
K = 0.1;    % Cooling constant
dt = 1;     % Time step (min)
total_time = 100; % Total simulation time (min)

% Initialize
T = T0;
time = 0:dt:total_time;
T_history = zeros(size(time));
T_history(1) = T0;

% Update process
for i = 2:length(time)
    T = T - K*(T - F)*dt;
    T_history(i) = T;
end

% Theoretical solution
t_theoretical = linspace(0,total_time,1000);
T_theoretical = F + (T0 - F)*exp(-K*t_theoretical);

% Plot comparison
figure;
plot(time, T_history, 'bo-', 'LineWidth', 1.5, 'MarkerSize', 4);
hold on;
plot(t_theoretical, T_theoretical, 'r--', 'LineWidth', 1.5);
xlabel('Time (minutes)');
ylabel('Temperature (°C)');
title('Temperature Cooling: Numerical vs Theoretical');
legend('Numerical', 'Theoretical', 'Location', 'best');
grid on;
hold off;

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% EXPERIMENT 11.2: RANDOM WALK SIMULATION
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Parameters
num_steps = 1000;
num_walks = 1000;
start_pos = 40;
ship_pos = 50;
water_pos = 30;

% Simulate multiple walks
success_count = 0;
final_positions = zeros(1, num_walks);

for walk = 1:num_walks
    pos = start_pos;
    for step = 1:num_steps
        % Random movement: 0.5 forward, 0.25 left/right
        r = rand();
        if r < 0.5
            pos = pos + 1; % Forward
        elseif r < 0.75
            pos = pos - 1; % Left
        else
            pos = pos + 1; % Right
        end
        
        % Check boundaries
        if pos >= ship_pos
            success_count = success_count + 1;
            break;
        elseif pos <= water_pos
            break;
        end
    end
    final_positions(walk) = pos;
end

% Calculate probability
success_prob = success_count / num_walks;
fprintf('Probability of reaching ship: %.4f\n', success_prob);

% Plot position distribution
figure;
histogram(final_positions, 'BinMethod', 'integers');
xlabel('Final Position');
ylabel('Frequency');
title('Distribution of Final Positions in Random Walk');
grid on;

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% EXPERIMENT 11.3: HISTOGRAM AND DATA VISUALIZATION
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Generate student marks (normally distributed)
marks = round(50 + 10*randn(1,100));
marks = min(max(marks,0),100); % Clip to 0-100 range

% Plot with different bin counts
figure;
subplot(2,1,1);
histogram(marks, 10, 'FaceColor', 'b');
title('Student Marks Distribution (10 bins)');
xlabel('Marks');
ylabel('Count');
grid on;

subplot(2,1,2);
histogram(marks, 20, 'FaceColor', 'g');
title('Student Marks Distribution (20 bins)');
xlabel('Marks');
ylabel('Count');
grid on;

% Frequency table
edges = 0:10:100;
counts = histcounts(marks, edges);
fprintf('\nMark Range\tCount\n');
for i = 1:length(edges)-1
    fprintf('%d-%d\t\t%d\n', edges(i), edges(i+1), counts(i));
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% EXPERIMENT 11.4: BUBBLE SORT IMPLEMENTATION
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Generate random data
data = randi(100,1,20);

% Bubble sort implementation
function sorted_data = bubble_sort(data)
    n = length(data);
    for i = 1:n-1
        for j = 1:n-i
            if data(j) > data(j+1)
                % Swap elements
                temp = data(j);
                data(j) = data(j+1);
                data(j+1) = temp;
            end
        end
    end
    sorted_data = data;
end

% Time comparison
fprintf('\nSorting Performance Comparison:\n');
tic;
sorted_bubble = bubble_sort(data);
bubble_time = toc;
fprintf('Bubble Sort: %.6f seconds\n', bubble_time);

tic;
sorted_builtin = sort(data);
builtin_time = toc;
fprintf('Built-in Sort: %.6f seconds\n', builtin_time);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% EXPERIMENT 11.5: DATA STRUCTURES (STRUCTURES AND CELL ARRAYS)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Create student structure array
students(1).name = 'Alice';
students(1).id = 'S001';
students(1).marks = [85, 90, 78];

students(2).name = 'Bob';
students(2).id = 'S002';
students(2).marks = [72, 88, 91];

% Add more students using varargin
function students = add_students(varargin)
    students = varargin;
end

new_students = add_students(students(1), students(2));

% Create cell array with mixed data
class_data = {'CS101', 42, students, rand(3)};

% Access and display data
fprintf('\nStudent Data:\n');
for i = 1:length(students)
    fprintf('Name: %s, ID: %s, Avg Mark: %.2f\n', ...
            students(i).name, ...
            students(i).id, ...
            mean(students(i).marks));
end

% Cell array operations
fprintf('\nCell Array Contents:\n');
disp(class_data{1}); % Course code
disp(class_data{3}(1).name); % First student name