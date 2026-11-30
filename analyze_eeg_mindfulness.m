%%% --- Longitudinal EEG Spectral & Frontal Asymmetry Analysis (MBSR) --- %%%
clear; clc; close all;

% Load dataset (requires 'EstimuloVisual_EEG.mat' in workspace/path)
load('EstimuloVisual_EEG.mat');

% Acquisition & filtering parameters
fs = 250;                  % Sampling frequency (Hz)
bandpass_range = [8 30];   % Alpha + Beta bands (Hz)
n_samples_10min = 10 * 60 * fs;

% Channels of interest: AF3 (col 3), AF4 (col 4), FC5 (col 10), FC6 (col 13)
channel_cols = [3, 4, 10, 13];
channel_labels = {'Channel 3 (AF3)', 'Channel 4 (AF4)', 'Channel 10 (FC5)', 'Channel 13 (FC6)'};

subjects = {'EvP10', 'EvP16', 'EvP20'};
sessions = {'S1', 'S2', 'S3', 'S4'}; % Pre, Mid, Post, 60-day Follow-up
results = struct();

%% 1. Signal Filtering, Welch PSD & Band Power Extraction
for s_idx = 1:length(subjects)
    for ses_idx = 1:length(sessions)
        var_name = [subjects{s_idx} sessions{ses_idx}];
        raw_table = eval(var_name);
        data = table2array(raw_table(:, channel_cols));
        
        % Extract last 10 minutes (visual stimulus segment)
        if size(data, 1) >= n_samples_10min
            data = data(end - n_samples_10min + 1:end, :);
        else
            warning('%s has fewer than 10 minutes of data; using full recording.', var_name);
        end
        
        % Bandpass filter (8-30 Hz)
        filtered_data = zeros(size(data));
        for ch = 1:4
            filtered_data(:, ch) = bandpass(data(:, ch), bandpass_range, fs);
        end
        
        % Compute Welch PSD and band energies
        figure('Name', ['PSD - ' var_name], 'Visible', 'off');
        alpha_energy = zeros(1, 4);
        beta_energy  = zeros(1, 4);
        total_energy = zeros(1, 4);
        
        for ch = 1:4
            [pxx, f] = pwelch(filtered_data(:, ch), 500, 250, 512, fs);
            df = f(2) - f(1);
            
            idx_alpha = f >= 8  & f < 13;
            idx_beta  = f >= 13 & f <= 30;
            idx_total = f >= 8  & f <= 30;
            
            alpha_energy(ch) = sum(pxx(idx_alpha)) * df;
            beta_energy(ch)  = sum(pxx(idx_beta)) * df;
            total_energy(ch) = sum(pxx(idx_total)) * df;
            
            beta_alpha_ratio = beta_energy(ch) / alpha_energy(ch);
            rel_alpha = alpha_energy(ch) / total_energy(ch);
            rel_beta  = beta_energy(ch) / total_energy(ch);
            
            % Store metrics
            results.(var_name).channel(ch).name = channel_labels{ch};
            results.(var_name).channel(ch).alpha_energy = alpha_energy(ch);
            results.(var_name).channel(ch).beta_energy  = beta_energy(ch);
            results.(var_name).channel(ch).beta_alpha_ratio = beta_alpha_ratio;
            results.(var_name).channel(ch).rel_alpha = rel_alpha;
            results.(var_name).channel(ch).rel_beta  = rel_beta;
            
            % Plot PSD
            subplot(2, 2, ch);
            plot(f, 10*log10(pxx), 'LineWidth', 1.2);
            xlim([8 30]); ylim([-10 60]);
            xlabel('Frequency (Hz)'); ylabel('PSD (dB/Hz)');
            title({[var_name ' - ' channel_labels{ch}], ...
                   sprintf('Alpha: %.2f | Beta: %.2f | B/A: %.2f', ...
                   alpha_energy(ch), beta_energy(ch), beta_alpha_ratio)});
        end
        
        % Frontal Asymmetry Index: log(AF4) - log(AF3)
        if all(alpha_energy(1:2) > 0)
            results.(var_name).frontal_asymmetry = log(alpha_energy(2)) - log(alpha_energy(1));
        else
            results.(var_name).frontal_asymmetry = NaN;
        end
    end
end

%% 2. Longitudinal Visualization (Beta/Alpha Ratio & Frontal Asymmetry)
figure('Name', 'Longitudinal Beta/Alpha Ratio');
for ch = 1:4
    subplot(2, 2, ch);
    for s_idx = 1:length(subjects)
        y = arrayfun(@(s) results.([subjects{s_idx} 'S' num2str(s)]).channel(ch).beta_alpha_ratio, 1:4);
        plot(1:4, y, '-o', 'LineWidth', 1.3, 'DisplayName', subjects{s_idx}); hold on;
    end
    title(['Beta/Alpha Evolution - ' channel_labels{ch}]);
    xlabel('Session'); ylabel('Beta/Alpha Ratio');
    xticks(1:4); xticklabels({'Pre', 'Mid', 'Post', 'Follow-up'});
    legend('show'); grid on;
end

figure('Name', 'Frontal Asymmetry Index (AF4 - AF3)');
for s_idx = 1:length(subjects)
    y = arrayfun(@(s) results.([subjects{s_idx} 'S' num2str(s)]).frontal_asymmetry, 1:4);
    plot(1:4, y, '-o', 'LineWidth', 1.3, 'DisplayName', subjects{s_idx}); hold on;
end
title('Frontal Asymmetry Index - log(AF4) - log(AF3)');
xlabel('Session'); ylabel('Asymmetry Index');
xticks(1:4); xticklabels({'Pre', 'Mid', 'Post', 'Follow-up'});
legend('show'); grid on;