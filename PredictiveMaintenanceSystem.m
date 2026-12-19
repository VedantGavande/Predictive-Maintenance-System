function PredictiveMaintenanceSystem

clc;
close all;

%% PROJECT SETTINGS

Fs = 1000;
T = 2;
t = 0:1/Fs:T-1/Fs;

% Real data storage
realTime = [];
realVibration = [];
realFileName = '';

%% MAIN DASHBOARD

fig = uifigure( ...
    'Name','Industrial Predictive Maintenance System', ...
    'Position',[100 80 1150 720], ...
    'Color',[0.94 0.95 0.97]);

main = uigridlayout(fig,[4 2]);

main.RowHeight = {55,55,'1x','1.2x'};
main.ColumnWidth = {'1x','1x'};
main.Padding = [15 15 15 15];
main.RowSpacing = 10;
main.ColumnSpacing = 12;

%% TITLE

titleLabel = uilabel(main, ...
    'Text','INDUSTRIAL MOTOR PREDICTIVE MAINTENANCE SYSTEM', ...
    'FontSize',19, ...
    'FontWeight','bold', ...
    'HorizontalAlignment','center');

titleLabel.Layout.Row = 1;
titleLabel.Layout.Column = [1 2];

%% DATA SOURCE CONTROLS

controlPanel = uipanel(main,'Title','Data Input');
controlPanel.Layout.Row = 2;
controlPanel.Layout.Column = [1 2];

controlGrid = uigridlayout(controlPanel,[1 4]);
controlGrid.ColumnWidth = {110,180,130,'1x'};

uilabel(controlGrid,'Text','Data Source:', ...
    'FontWeight','bold');

sourceDropdown = uidropdown(controlGrid, ...
    'Items',{'Simulation','Real CSV Data'}, ...
    'Value','Simulation', ...
    'ValueChangedFcn',@(~,~) updateDashboard());

loadButton = uibutton(controlGrid,'push', ...
    'Text','LOAD CSV FILE', ...
    'ButtonPushedFcn',@(~,~) loadCSV());

runButton = uibutton(controlGrid,'push', ...
    'Text','RUN ANALYSIS', ...
    'FontWeight','bold', ...
    'ButtonPushedFcn',@(~,~) updateDashboard());

%% STATUS PANEL

statusPanel = uipanel(main,'Title','Motor Health Status');
statusPanel.Layout.Row = 3;
statusPanel.Layout.Column = 1;

statusGrid = uigridlayout(statusPanel,[4 2]);
statusGrid.RowHeight = {'1x','1x','1x','1x'};
statusGrid.ColumnWidth = {'1x','1.5x'};

motorLabels = {'Normal','Imbalance','Misalignment','Bearing'};

statusLabels = gobjects(1,4);

for k = 1:4

    uilabel(statusGrid,'Text',motorLabels{k}, ...
        'FontWeight','bold');

    statusLabels(k) = uilabel(statusGrid, ...
        'Text','Waiting...', ...
        'FontWeight','bold');

end

%% FEATURE PANEL

featurePanel = uipanel(main,'Title','Vibration Measurements');
featurePanel.Layout.Row = 3;
featurePanel.Layout.Column = 2;

featureGrid = uigridlayout(featurePanel,[5 5]);
featureGrid.RowHeight = repmat({'1x'},1,5);
featureGrid.ColumnWidth = {'1x','1x','1x','1x','1x'};

headers = {'Motor','RMS','Peak','Crest','HF RMS'};

for j = 1:5
    uilabel(featureGrid,'Text',headers{j}, ...
        'FontWeight','bold', ...
        'HorizontalAlignment','center');
end

featureLabels = gobjects(4,4);

for k = 1:4

    uilabel(featureGrid,'Text',motorLabels{k});

    for j = 1:4

        featureLabels(k,j) = uilabel(featureGrid, ...
            'Text','--', ...
            'HorizontalAlignment','center');

    end

end

%% TIME DOMAIN GRAPH

ax1 = uiaxes(main);
ax1.Layout.Row = 4;
ax1.Layout.Column = 1;

title(ax1,'Vibration - Time Domain');
xlabel(ax1,'Time (seconds)');
ylabel(ax1,'Acceleration');
grid(ax1,'on');

%% FFT GRAPH

ax2 = uiaxes(main);
ax2.Layout.Row = 4;
ax2.Layout.Column = 2;

title(ax2,'Frequency Spectrum - FFT');
xlabel(ax2,'Frequency (Hz)');
ylabel(ax2,'Amplitude');
grid(ax2,'on');

%% CSV IMPORT FUNCTION

    function loadCSV()

        [file,path] = uigetfile('*.csv', ...
            'Select Real Motor Vibration Data');

        if isequal(file,0)
            return;
        end

        try

            data = readtable(fullfile(path,file));

            % Required CSV column names

            if ~all(ismember( ...
                    {'Time_s','Acceleration_ms2'}, ...
                    data.Properties.VariableNames))

                uialert(fig, ...
                    ['CSV must contain columns named:' newline ...
                    'Time_s and Acceleration_ms2'], ...
                    'Incorrect CSV Format');

                return;

            end

            newTime = data.Time_s;
            newVibration = data.Acceleration_ms2;

            % Convert to column vectors

            newTime = newTime(:);
            newVibration = newVibration(:);

            % Check missing or invalid data

            if ~isnumeric(newTime) || ~isnumeric(newVibration) || ...
                    length(newTime) ~= length(newVibration) || ...
                    length(newTime) < 10 || ...
                    any(~isfinite(newTime)) || ...
                    any(~isfinite(newVibration))

                uialert(fig, ...
                    'CSV contains invalid or insufficient numeric data.', ...
                    'Invalid Data');

                return;

            end

            % Check time sequence

            dt = diff(newTime);

            if any(dt <= 0)

                uialert(fig, ...
                    'Time values must be strictly increasing.', ...
                    'Invalid Time Data');

                return;

            end

            realTime = newTime;
            realVibration = newVibration;
            realFileName = file;

            sourceDropdown.Value = 'Real CSV Data';

            updateDashboard();

        catch ME

            uialert(fig,ME.message,'CSV Import Error');

        end

    end

%% DASHBOARD UPDATE FUNCTION

    function updateDashboard()

        %% SELECT DATA SOURCE

        if strcmp(sourceDropdown.Value,'Simulation')

            currentTime = 0:1/Fs:T-1/Fs;
            currentFs = Fs;

            normal = 0.25*sin(2*pi*30*currentTime) ...
                + 0.06*randn(size(currentTime));

            imbalance = 0.70*sin(2*pi*30*currentTime) ...
                + 0.08*randn(size(currentTime));

            misalignment = 0.25*sin(2*pi*30*currentTime) ...
                + 0.40*sin(2*pi*60*currentTime) ...
                + 0.06*randn(size(currentTime));

            bearing = 0.20*sin(2*pi*30*currentTime) ...
                + 0.05*randn(size(currentTime));

            for pulseTime = 0.05:0.05:1.95

                bearing = bearing + ...
                    0.65*exp(-((currentTime-pulseTime)/0.003).^2);

            end

            signals = {normal,imbalance,misalignment,bearing};

            names = motorLabels;

            isReal = false;

        else

            if isempty(realVibration)

                loadCSV();
                return;

            end

            currentTime = realTime;
            currentFs = 1/median(diff(realTime));

            signals = {realVibration};
            names = {realFileName};

            isReal = true;

        end

        %% CALCULATE FEATURES

        numberOfSignals = length(signals);

        RMS = zeros(1,numberOfSignals);
        Peak = zeros(1,numberOfSignals);
        Crest = zeros(1,numberOfSignals);
        HFRMS = zeros(1,numberOfSignals);

        A30 = zeros(1,numberOfSignals);
        A60 = zeros(1,numberOfSignals);

        classifications = strings(1,numberOfSignals);

        for k = 1:numberOfSignals

            x = signals{k}(:);
            N = length(x);

            RMS(k) = sqrt(mean(x.^2));

            Peak(k) = max(abs(x));

            Crest(k) = Peak(k)/max(RMS(k),eps);

            % Remove mean before FFT analysis

            xFFT = x - mean(x);

            Y = fft(xFFT);

            P2 = abs(Y/N);

            P1 = P2(1:floor(N/2)+1);

            if mod(N,2) == 0
                P1(2:end-1) = 2*P1(2:end-1);
            else
                P1(2:end) = 2*P1(2:end);
            end

            f = currentFs*(0:floor(N/2))/N;

            [~,i30] = min(abs(f-30));
            [~,i60] = min(abs(f-60));

            A30(k) = P1(i30);
            A60(k) = P1(i60);

            % High-frequency RMS

            frequency = (0:N-1)*currentFs/N;

            frequency(frequency > currentFs/2) = ...
                frequency(frequency > currentFs/2)-currentFs;

            highSignal = Y;

            cutoff = min(300,0.8*currentFs/2);

            highSignal(abs(frequency) < cutoff) = 0;

            highFiltered = real(ifft(highSignal));

            HFRMS(k) = sqrt(mean(highFiltered.^2));

        end

        %% CLASSIFICATION

        for k = 1:numberOfSignals

            if isReal

                % Real-data fault diagnosis needs validation
                % against labelled machine measurements.

                classifications(k) = "REQUIRES VALIDATION";

            elseif A60(k)/max(A30(k),eps) > 0.65

                classifications(k) = "MISALIGNMENT-LIKE";

            elseif HFRMS(k) > 0.05

                classifications(k) = "BEARING-IMPACT-LIKE";

            elseif A30(k) > 0.45

                classifications(k) = "IMBALANCE-LIKE";

            else

                classifications(k) = "NORMAL";

            end

        end

        %% UPDATE DASHBOARD LABELS

        for k = 1:4

            if k <= numberOfSignals

                statusLabels(k).Text = classifications(k);

                featureLabels(k,1).Text = sprintf('%.3f',RMS(k));
                featureLabels(k,2).Text = sprintf('%.3f',Peak(k));
                featureLabels(k,3).Text = sprintf('%.2f',Crest(k));
                featureLabels(k,4).Text = sprintf('%.3f',HFRMS(k));

                if classifications(k) == "NORMAL"

                    statusLabels(k).FontColor = [0 0.55 0];

                elseif isReal

                    statusLabels(k).FontColor = [0.8 0.4 0];

                else

                    statusLabels(k).FontColor = [0.85 0.15 0.1];

                end

            else

                statusLabels(k).Text = 'Not loaded';

                for j = 1:4
                    featureLabels(k,j).Text = '--';
                end

                statusLabels(k).FontColor = [0.4 0.4 0.4];

            end

        end

        %% TIME DOMAIN GRAPH

        cla(ax1);
        hold(ax1,'on');

        for k = 1:numberOfSignals

            plot(ax1,currentTime,signals{k}, ...
                'DisplayName',names{k});

        end

        hold(ax1,'off');

        legend(ax1,'Location','best');
        title(ax1,'Motor Vibration - Time Domain');
        xlabel(ax1,'Time (seconds)');
        ylabel(ax1,'Acceleration');
        grid(ax1,'on');

        %% FFT GRAPH

        cla(ax2);
        hold(ax2,'on');

        for k = 1:numberOfSignals

            x = signals{k}(:);
            N = length(x);

            Y = fft(x-mean(x));

            P2 = abs(Y/N);

            P1 = P2(1:floor(N/2)+1);

            if mod(N,2) == 0
                P1(2:end-1) = 2*P1(2:end-1);
            else
                P1(2:end) = 2*P1(2:end);
            end

            f = currentFs*(0:floor(N/2))/N;

            plot(ax2,f,P1, ...
                'DisplayName',names{k});

        end

        hold(ax2,'off');

        if currentFs > 0
            xlim(ax2,[0 currentFs/2]);
        end

        legend(ax2,'Location','best');
        title(ax2,'Motor Frequency Spectrum');
        xlabel(ax2,'Frequency (Hz)');
        ylabel(ax2,'Amplitude');
        grid(ax2,'on');

        %% COMMAND WINDOW RESULTS

        disp('--------------------------------------');
        disp('PREDICTIVE MAINTENANCE TEST RESULTS');
        disp('--------------------------------------');

        fprintf('Data source: %s\n',sourceDropdown.Value);

        fprintf('Sampling frequency: %.2f Hz\n',currentFs);

        for k = 1:numberOfSignals

            fprintf('\n%s\n',names{k});
            fprintf('RMS: %.4f\n',RMS(k));
            fprintf('Peak: %.4f\n',Peak(k));
            fprintf('Crest Factor: %.4f\n',Crest(k));
            fprintf('High Frequency RMS: %.4f\n',HFRMS(k));
            fprintf('Assessment: %s\n',classifications(k));

        end

        disp('--------------------------------------');

    end

%% INITIAL DASHBOARD RUN

updateDashboard();

end