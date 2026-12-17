# External inputs

EEG and CoP data are not distributed in this repository. Place the corresponding authorized MAT files in this directory:

```text
data/EEG_Patient3_foamCE_T0.mat
data/EEG_Patient3_foamCE_T1.mat
data/CoP_Patient3_foamCE_T0.mat
data/CoP_Patient3_foamCE_T1.mat
```

Each script requires the EEG/CoP pair for its selected time point.

| Input | Required variable | Structure used by the scripts |
|---|---|---|
| EEG MAT | `DATA_avgref` | Samples × 61 EEG channels, sampled at 500 Hz; filtered and average-referenced input |
| CoP MAT | `CoP` | Samples × 2 coordinates (ML, AP), sampled at 1000 Hz |

The shared setup also locates the included `config/channel_location_61antneuro.ced` montage. The electrode ordering in the data must match that configuration.

The scripts retain the acquisition-specific time intervals and parameters of the coursework; arbitrary recordings require reviewing those settings. `.gitignore` excludes MAT files and common recording/export formats.
