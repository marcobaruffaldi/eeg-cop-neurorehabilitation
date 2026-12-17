# EEG and center-of-pressure analysis for neurorehabilitation

University group project for **Bioengineering for Neurorehabilitation**, University of Padua (UNIPD), academic year **2024–2025**, Project 1.

**Authors:** Marco Baruffaldi, Alessandro Mazzapica and Camilla Sabbion.

MATLAB analysis of EEG and center-of-pressure (**CoP**) recordings before (**T0**) and after (**T1**) a treatment, during standing on a foam surface with eyes closed. The coursework combines spectral EEG features, Higuchi fractal dimension and postural-sway descriptors.

## Analysis workflow

- Compute EEG amplitude spectra with FFT and estimate average spectral power using Welch's method.
- Calculate absolute and relative power in delta, theta, alpha and beta bands, with scalp maps through EEGLAB.
- Estimate **Higuchi fractal dimension** on **4 s epochs with 50% overlap**, using `klin = 6` and `kmax = 70`, and visualize its topography.
- Preprocess CoP coordinates with a fourth-order **10 Hz low-pass Butterworth filter** and detrending, then select the analysis interval.
- Compute displacement, variability, sway length and average velocity in medio-lateral and antero-posterior directions.
- Estimate a **95% confidence ellipse** and display stabilograms and the CoP trajectory.

The [final report](report/Project1_final_report.pdf) contains the original T0/T1 figures, methods and interpretation. It is preserved unchanged; its results have not been independently regenerated for this repository. The coursework describes an individual before/after comparison.

## Contents

```text
Project1_T0.m            Main analysis before treatment
Project1_T1.m            Main analysis after treatment
setup_project.m          Local input/path and dependency checks
functions/
  featuresExtraction2.m  Epoch-wise feature extraction
  hfd.m                  Higuchi computation
  ellipseArea.m          Confidence ellipse calculation
config/                 Generic 61-electrode layout used by the scripts
data/README.md          External-input specification
report/                 Original final report (12 pages)
```

## Run

Requirements: **MATLAB**, **Signal Processing Toolbox**, **Statistics and Machine Learning Toolbox**, and **EEGLAB** (`readlocs`, `topoplot`). The recovered project uses an EEGLAB 2024.2 installation. EEGLAB is installed separately and must be available on the MATLAB path.

1. Provide the authorized local inputs described in [data/README.md](data/README.md).
2. Make EEGLAB's functions available on the MATLAB path.
3. Open this repository in MATLAB and run either script:

```matlab
Project1_T0
% or
Project1_T1
```

The scripts display EEG spectra/topographies and postural plots, with computed descriptors retained in the MATLAB workspace. The setup function checks the required input files and key dependencies before analysis.

## Provenance

The T0/T1 pair comes from the recovered `project1` download package; the duplicate `project1-2` package contains identical scripts. The three analysis functions are preserved unchanged from the local MATLAB course folder.

For this repository, the scripts use paths relative to their location and the shared setup function. CoP interval endpoints are explicitly rounded to integer sample indices, including the fractional endpoints in the recovered T1 script. The remaining analysis is preserved from the recovered code. Earlier variants and the second PDF copy remain in the local archive.

The report is the original Desktop PDF. A later-processed PDF from Downloads has the same extracted text and is retained locally as a separate version.

## Input availability

Participant EEG and CoP MAT files, intermediate recordings and derived data exports are **not included**. The electrode-layout file is configuration metadata for the acquisition montage, not an EEG recording. The report retains the original coursework figures and results.

Reproducing the analysis requires the corresponding externally supplied data. The repository is intended for inspecting the methods, code and documented coursework results.

Original group materials retain their authorship. No redistribution license is asserted for the original coursework or participant data.
