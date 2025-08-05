%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% EXPERIMENT 5.1: MATHEMATICAL FUNCTIONS AND DATA PLOTTING
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% --- Data Generation ---
x = -1:0.1:1;  % Range from manual

% --- Absolute Value Plot ---
figure;
subplot(2,2,1);
plot(x, abs(x), 'LineWidth', 2);
title('Absolute Value Function');
xlabel('x'); ylabel('abs(x)');
grid on;

% --- Arccosine Plot ---
subplot(2,2,2);
plot(x, acos(x), 'LineWidth', 2);
title('Arccosine Function');
xlabel('x'); ylabel('acos(x)');
grid on;

% --- Arcsine Plot ---
subplot(2,2,3);
plot(x, asin(x), 'LineWidth', 2);
title('Arcsine Function');
xlabel('x'); ylabel('asin(x)');
grid on;

% --- Arctangent Plot ---
subplot(2,2,4);
plot(x, atan(x), 'LineWidth', 2);
title('Arctangent Function');
xlabel('x'); ylabel('atan(x)');
grid on;

% --- Comparison Plot ---
figure;
plot(x, acos(x), 'r-', 'LineWidth', 2); hold on;
plot(x, asin(x), 'b--', 'LineWidth', 2);
plot(x, atan(x), 'g:', 'LineWidth', 2);
title('Inverse Trig Function Comparison');
xlabel('x'); ylabel('Output');
legend('acos(x)', 'asin(x)', 'atan(x)');
grid on;
hold off;

% --- Error Handling ---
x_invalid = -2:0.1:2;
try
    acos(x_invalid);
catch ME
    disp(['Error: ', ME.message]);
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% EXPERIMENT 5.2: DATA IMPORT AND EXPORT
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% --- Create Sample Data File ---
time = (0:0.5:10)';
measurement = sin(time);
writetable(table(time, measurement), 'sample_data.csv');

% --- Import Data ---
data = readtable('sample_data.csv');

% --- Process and Plot ---
figure;
plot(data.time, data.measurement, 'bo-');
title('Imported Data Plot');
xlabel('Time (s)'); ylabel('Measurement');
grid on;

% --- Export Data ---
save('exported_data.mat', 'data');  % Binary format
writetable(data, 'exported_data.txt');  % ASCII format

% --- Binary Data Handling ---
function data = load_binary(filename)
    data = load(filename, '-mat');
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% EXPERIMENT 5.3: LOW-LEVEL FILE I/O
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% --- Write Binary Records ---
fid = fopen('student_records.bin', 'w');
students = {'John', 85; 'Alice', 92; 'Bob', 78};
for i = 1:size(students,1)
    fwrite(fid, pad(students{i,1}, 10), 'char*1');
    fwrite(fid, single(students{i,2}), 'float32');
end
fclose(fid);

% --- Read and Display Records ---
fid = fopen('student_records.bin', 'r');
disp('Student Records:');
while ~feof(fid)
    name = char(fread(fid, 10, 'char*1')');
    mark = fread(fid, 1, 'float32');
    fprintf('%s: %.1f\n', strtrim(name), mark);
end
fclose(fid);

% --- Modify Record ---
function update_record(filename, rec_num, new_mark)
    fid = fopen(filename, 'r+');
    fseek(fid, 10 + (rec_num-1)*14, 'bof');
    fwrite(fid, single(new_mark), 'float32');
    fclose(fid);
end

% --- Calculate Average ---
fid = fopen('student_records.bin', 'r');
marks = [];
while ~feof(fid)
    fseek(fid, 10, 'cof');
    marks = [marks, fread(fid, 1, 'float32')];
end
fclose(fid);
fprintf('\nAverage Mark: %.2f\n', mean(marks));