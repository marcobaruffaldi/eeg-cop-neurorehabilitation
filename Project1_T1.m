%% Baruffaldi Marco, Mazzapica Alessandro, Sabbion Camilla
% Project #1
% After treatment (T1)

clearvars
close all
clc

%% 1) Load the filtered data
projectPaths = setup_project('T1');
load(projectPaths.eegFile);

% Sampling rate
fs=500;         % [Hz]

%% 2) Compute the average spectrum

% Computer the fast Fourier transform
data = DATA_avgref;             % Data
L = size(data,1);               % Signals' length
time = 0: 1/fs : (L-1)/fs;      % [s]
f = fs*(0:(L/2))/L;             % [Hz]
Y = fft(data);                  % fast Fourier transform
F = abs(Y/L);                   % normalized spectrum                   
% Plot signals
figure
plot(time,data)
xlabel('Time [s]')
ylabel('EEG [\muV]'), ylim([-50 50])
% PLot spectrum with fft
figure()
plot(f, 2*F(1:L/2+1,:))
xline(4), xline(8), xline(13), xline(24)        % Frequency ranges
xlabel('Frequency [Hz]')
xlim([0 30])
ylim([0 7])
ylabel('\muV^2 / Hz')
title('FFT')

% Welch's power spectral density estimate: average spectrum
window = fs;
noverlap = 0.5 * window;                        
[pxx,f] = pwelch(data,window,noverlap,f,fs,"power");    % power spectral density (PSD) estimate
figure()
% Plot power spectral density for each channels
plot(f,pxx)
xline(4), xline(8), xline(13), xline(24) 
xlabel('Frequenza [Hz]')
xlim([0 30])
ylim([0 60])
ylabel('\muV^2 / Hz')
title('Spectrum')
%  Average spectrum
pxx_avg = mean(pxx, 2);
figure
plot(f,pxx_avg,'LineWidth',3)
xlabel('Frequency [Hz]')
xlim([0 30])
ylim([0 6])
ylabel('\muV^2 / Hz')
title('Average spectrum')
xline(4), xline(8), xline(13), xline(24) 

%% 3-4) Compute the relative and absolute power spectra in the canonical EEG frequency band

% Absolute power spectra
f1 = find(f > 1, 1, "first");   f2 = find(f > 4, 1, "first");   % Delta (1-4 Hz)
power_delta = trapz(f1:f2, pxx(f1:f2, :));                      % [muV^2 / Hz]

f1 = find(f > 4, 1, "first");   f2 = find(f > 8, 1, "first");   % Theta (4-8 Hz)
power_theta = trapz(f1:f2, pxx(f1:f2, :));                      % [muV^2 / Hz]

f1 = find(f > 8, 1, "first");   f2 = find(f > 13, 1, "first");  % Alpha (8-13 Hz)
power_alpha = trapz(f1:f2, pxx(f1:f2, :));                      % [muV^2 / Hz]

f1 = find(f > 14, 1, "first");  f2 = find(f > 24, 1, "first");  % Beta (14-24 Hz)
power_beta = trapz(f1:f2, pxx(f1:f2, :));                       % [muV^2 / Hz]

figure;
chan_locs = readlocs(projectPaths.channelFile);
subplot(2,2,1);
topoplot(power_delta, chan_locs, 'style', 'both', 'electrodes', 'labelpoint');
title('Absolute power spectra Delta [1-4] Hz');
colormap('jet'); colorbar;
clim([-1000 1000]);

subplot(2,2,2);
topoplot(power_theta, chan_locs, 'style', 'both', 'electrodes', 'labelpoint');
title('Absolute power spectra Theta [4-8] Hz');
colormap('jet'); colorbar;
clim([-1000 1000]);

subplot(2,2,3);
topoplot(power_alpha, chan_locs, 'style', 'both', 'electrodes', 'labelpoint');
title('Absolute power spectra Alpha [8-13] Hz');
colormap('jet'); colorbar;
clim([-1000 1000]);

subplot(2,2,4);
topoplot(power_beta, chan_locs, 'style', 'both', 'electrodes', 'labelpoint');
title('Absolute power spectra Beta [14-24] Hz');
colormap('jet'); colorbar;
clim([-1000 1000]);

% Relative power

% Total power in range [1-30] Hz
f1 = find(f > 1, 1, "first");   f2 = find(f > 24, 1, "first");
power_tot = trapz(f1:f2, pxx(f1:f2, :));                        % [muV^2 / Hz]               

%  Compute the relative power spectra for each frequency band
power_rel_delta = power_delta ./ power_tot;                     % [unitless]
power_rel_theta = power_theta ./ power_tot;                     % [unitless]
power_rel_alpha = power_alpha ./ power_tot;                     % [unitless]
power_rel_beta  = power_beta  ./ power_tot;                     % [unitless]

figure;
chan_locs = readlocs(projectPaths.channelFile);
subplot(2,2,1);
topoplot(power_rel_delta, chan_locs, 'style', 'both', 'electrodes', 'labelpoint');
title('Relative power spectra Delta [1-4] Hz');
colormap('jet'); colorbar;
clim([-0.6 0.6]);

subplot(2,2,2);
topoplot(power_rel_theta, chan_locs, 'style', 'both', 'electrodes', 'labelpoint');
title('Potenza Relativa Theta [4-8] Hz');
colormap('jet'); colorbar;
clim([-0.6 0.6]);

subplot(2,2,3);
topoplot(power_rel_alpha, chan_locs, 'style', 'both', 'electrodes', 'labelpoint');
title('Potenza Relativa Alpha [8-13] Hz');
colormap('jet'); colorbar;
clim([-0.6 0.6]);

subplot(2,2,4);
topoplot(power_rel_beta, chan_locs, 'style', 'both', 'electrodes', 'labelpoint');
title('Potenza Relativa Beta [14-24] Hz');
colormap('jet'); colorbar;
clim([-0.6 0.6]);

%% 5) Compute Higuchi fractal measure for alla electrods and visualize its topographical distribution

epoch_length = 4 * fs;          % Epoch length (2000 samples)
overlap = 2 * fs;               % Overlap (50%)
step = epoch_length - overlap;  % Window step

% Parameters for Higuchi Fractal Dimension
klin = 6;  
kmax = 70;  

% Dimensions of EEG data
[n_samples, n_channels] = size(DATA_avgref);
num_epochs = floor((n_samples - epoch_length) / step) + 1;

% Initialize the variable
hfd_mean = zeros(1, n_channels);

for ch = 1:n_channels
    segment_matrix = zeros(num_epochs, epoch_length); % matrix for each epoch

    for ep = 0:num_epochs-1
        start_sample = ep * step + 1;
        end_sample = start_sample + epoch_length - 1; 
        segment_matrix(ep+1, :) = DATA_avgref(start_sample:end_sample, ch);
    end

    % Compute the Higuchi Fractal Dimension for each channel
    [Higuchi, ~] = featuresExtraction2(segment_matrix, klin, kmax);
    
    
    % Higuchi fractal measurament
    hfd_mean(ch) = mean(Higuchi);
end

% Plot topographical distribution
figure;
topoplot(hfd_mean, chan_locs, 'style', 'both', 'electrodes', 'labelpoint');
title('Topographical distribution of Higuchi Fractal Dimension')
colormap('jet');
clim([0.8 1.2]);
colorbar;

%% 6) Load CoP data and apply pre-processing

load(projectPaths.copFile);

Fs = 1000;                      % [Hz]
N = size(CoP,1);
time = 0 : 1/Fs : (N-1)/Fs;     % [s]

% Pre-processing

% Filtering
fc = 10;
[b,a] = butter(4, fc/(Fs/2), "low");
CoP_filt(:,1) = filtfilt(b,a,CoP(:,1));  % ML
CoP_filt(:,2) = filtfilt(b,a,CoP(:,2));  % AP

% Detrending
CoP_detrend(:,1) = detrend(CoP_filt(:,1));  % ML
CoP_detrend(:,2) = detrend(CoP_filt(:,2));  % AP

% select central 30 sec
CoP_preprocessed = CoP_detrend(round(1.8295*Fs):round((33.66-1.8295)*Fs),:);

%% 7) Visualize the pre-processed data
N1 = size(CoP_preprocessed,1);
time1 = 0: 1/Fs : (N1- 1/Fs)/Fs;
figure()
subplot(121)
plot(time1,CoP_preprocessed(:,1))
ylim([-28 28])
title('ML')
xlabel('time (s)')
ylabel('Amplitude (mm)')
subplot(122)
plot(time1,CoP_preprocessed(:,2))
ylim([-28 28])
title('AP')
xlabel('time (s)')
ylabel('Amplitude (mm)')

%% 8) Compute parameters
% Average distance of the CoP from the centre of the trajectory
mean_dist_ML = mean(abs(CoP_preprocessed(:,1)));    % [mm]
mean_dist_AP = mean(abs(CoP_preprocessed(:,2)));    % [mm]

% Standard deviation of the trajectory
rms_ML = std(CoP_preprocessed(:,1));                % [mm]
rms_AP = std(CoP_preprocessed(:,2));                % [mm]

% Maximum distance between two stabilogram
max_distance_ML = 0;                                % [mm]
for i = 1:(N1-1)
    for j = (i+1):N1
        distance = abs(CoP_preprocessed(j,1) - CoP_detrend(i,1));
        if distance > max_distance_ML
            max_distance_ML = distance;
        end
    end
end

max_distance_AP = 0;                                % [mm]
for i = 1:(N1-1)
    for j = (i+1):N1
        distance = abs(CoP_preprocessed(j,2) - CoP_detrend(i,2));
        if distance > max_distance_AP
            max_distance_AP = distance;
        end
    end
end

% Sway length
sw_length_ML = 0;                                   % [mm]
for n = 1:(N1-1)
    sw_length_ML = sw_length_ML + abs(CoP_preprocessed(n+1,1) - CoP_preprocessed(n,1));
end

sw_length_AP = 0;                                   % [mm]
for n = 1:(N1-1)
    sw_length_AP = sw_length_AP + abs(CoP_preprocessed(n+1,2) - CoP_preprocessed(n,2));
end

sw_length = 0;                                      % Both direction [mm]
for n = 1:(N1-1)
    sw_length = sw_length + sqrt((CoP_preprocessed(n+1,1) - CoP_preprocessed(n,1)).^2+(CoP_preprocessed(n+1,2) - CoP_preprocessed(n,2)).^2);
end

% Average velocity
T = length(time1) / 1000;           % 30 s
sw_path_ML = sw_length_ML / T;      % [mm/s]
sw_path_AP = sw_length_AP / T;      % [mm/s]
sw_path = sw_length / T;            % Both direction [mm/s]

% Area of ellipse 
[area, translated_ellipse] = ellipseArea(CoP_preprocessed(:,1), CoP_preprocessed(:,2));     % [mm^2]

%% 9) Plot the CoP ststokinesiogram and the ellipse
figure
plot(CoP_preprocessed(:,1), CoP_preprocessed(:,2))
hold on
plot(translated_ellipse(1,:), translated_ellipse(2,:))
title('CoP statokinesiogram')
xlabel('ML displacement (mm)')
xlim([-50 50])
ylabel('AP displacement (mm)')
ylim([-50 50])
legend('Original trajectory', 'Confidence ellipse')