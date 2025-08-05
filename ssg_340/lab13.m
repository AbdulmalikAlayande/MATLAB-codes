%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% EXPERIMENT 13.1: SIMPLE TIME DISPLAY GUI
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

function time_display_gui()
    % Create figure and button
    fig = figure('Position', [300 300 200 100], 'Name', 'Time Display');
    btn = uicontrol('Style', 'pushbutton',...
                   'Position', [50 30 100 40],...
                   'String', 'Get Time',...
                   'Callback', @update_time);
    
    % Callback function
    function update_time(~, ~)
        current_time = datestr(now, 'HH:MM:SS PM');
        set(btn, 'String', current_time);
    end
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% EXPERIMENT 13.2: NEWTON'S METHOD FOR SQUARE ROOTS
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

function newton_sqrt_gui()
    % Create GUI layout
    fig = figure('Position', [300 300 400 200], 'Name', 'Square Root Calculator');
    
    % Input controls
    uicontrol('Style', 'text',...
             'Position', [20 150 100 20],...
             'String', 'Enter number:');
    edit_box = uicontrol('Style', 'edit',...
                        'Position', [120 150 100 20]);
    
    % Output display
    output_text = uicontrol('Style', 'text',...
                          'Position', [20 100 200 20],...
                          'String', 'Result will appear here');
    
    % Calculate button
    uicontrol('Style', 'pushbutton',...
             'Position', [20 50 100 30],...
             'String', 'Calculate',...
             'Callback', @calculate_sqrt);
    
    % Newton's method implementation
    function calculate_sqrt(~, ~)
        S = str2double(get(edit_box, 'String'));
        if isnan(S)
            set(output_text, 'String', 'Invalid input');
            return;
        end
        
        x = S;
        results = cell(8,1);
        for iter = 1:8
            x = (x + S/x)/2;
            results{iter} = sprintf('Iter %d: %.10f', iter, x);
        end
        
        set(output_text, 'String', results);
    end
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% EXPERIMENT 13.3: PLOTTING GRAPHS IN GUI AXES
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

function plotting_gui()
    % Create figure with axes
    fig = figure('Position', [300 300 500 400], 'Name', 'Graph Plotter');
    ax = axes('Position', [0.1 0.3 0.8 0.6]);
    
    % Plot controls
    uicontrol('Style', 'pushbutton',...
             'Position', [50 50 100 30],...
             'String', 'Plot sin(x)',...
             'Callback', @plot_sin);
    
    uicontrol('Style', 'pushbutton',...
             'Position', [200 50 100 30],...
             'String', 'Toggle Grid',...
             'Callback', @toggle_grid);
    
    uicontrol('Style', 'pushbutton',...
             'Position', [350 50 100 30],...
             'String', 'Clear',...
             'Callback', @clear_plot);
    
    % Callback functions
    function plot_sin(~, ~)
        x = linspace(0, 2*pi, 100);
        plot(ax, x, sin(x), 'b-', 'LineWidth', 2);
        title(ax, 'Sine Function');
        xlabel(ax, 'x');
        ylabel(ax, 'sin(x)');
        grid(ax, 'on');
    end

    function toggle_grid(~, ~)
        if strcmp(get(ax, 'XGrid'), 'on')
            grid(ax, 'off');
        else
            grid(ax, 'on');
        end
    end

    function clear_plot(~, ~)
        cla(ax);
    end
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% EXPERIMENT 13.4: CUSTOM BUTTON COLOR WITH IMAGE
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

function color_button_gui()
    % Create figure and button
    fig = figure('Position', [300 300 200 150], 'Name', 'Color Button');
    btn = uicontrol('Style', 'pushbutton',...
                   'Position', [50 50 100 50],...
                   'String', 'Change Color',...
                   'Callback', @change_color);
    
    % Initial random color
    change_color();
    
    % Callback function
    function change_color(~, ~)
        % Create 100x50x3 random RGB image
        cdata = rand(50, 100, 3);
        set(btn, 'CData', cdata);
    end
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% GUI TESTING SCRIPT
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Uncomment to test each GUI:
% time_display_gui();      % Experiment 13.1
% newton_sqrt_gui();       % Experiment 13.2
% plotting_gui();          % Experiment 13.3
% color_button_gui();      % Experiment 13.4