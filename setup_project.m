function paths = setup_project(phase)
% Configure local paths and check the external inputs for T0 or T1.
root = fileparts(mfilename('fullpath'));
addpath(fullfile(root, 'functions'));
phase = validatestring(phase, {'T0','T1'});
paths.eegFile = fullfile(root, 'data', ['EEG_Patient3_foamCE_' phase '.mat']);
paths.copFile = fullfile(root, 'data', ['CoP_Patient3_foamCE_' phase '.mat']);
paths.channelFile = fullfile(root, 'config', 'channel_location_61antneuro.ced');
requiredFiles = {paths.eegFile, paths.copFile, paths.channelFile};
for k = 1:numel(requiredFiles)
    if ~isfile(requiredFiles{k})
        error('neurorehab:MissingInput', ...
            'Input file not found: %s. See data/README.md.', requiredFiles{k});
    end
end
requiredFunctions = {'readlocs','topoplot','pwelch','butter','filtfilt','chi2inv'};
for k = 1:numel(requiredFunctions)
    if isempty(which(requiredFunctions{k}))
        error('neurorehab:MissingDependency', ...
            'Required function not found: %s. See README.md for EEGLAB and MATLAB toolbox requirements.', ...
            requiredFunctions{k});
    end
end
end
