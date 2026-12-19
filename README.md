# Industrial Motor Predictive Maintenance System (MATLAB)

A MATLAB dashboard prototype for exploring vibration-based condition monitoring of industrial motors. It generates illustrative vibration signals, extracts basic signal features, displays time- and frequency-domain plots, and accepts vibration measurements from a CSV file.

> **Project status:** Educational prototype. The simulated labels are rule-based examples, not a trained machine-learning model. Real CSV measurements are intentionally marked **REQUIRES VALIDATION**; this project does not provide verified fault diagnosis or maintenance decisions.

## Dashboard

The application presents:
- A selectable data source: built-in simulation or a user-provided CSV file.
- A motor-health status panel for the simulated signal examples.
- Vibration measurements: RMS, peak amplitude, crest factor, and high-frequency RMS.
- A time-domain vibration plot.
- A single-sided FFT amplitude spectrum.
- Basic CSV validation for required columns, numeric values, sufficient rows, and strictly increasing timestamps.

Add your own genuine screenshots to the `screenshots/` folder when available. Do not use generated or illustrative screenshots as evidence of a live run.

## Requirements

- MATLAB with support for App Designer-style UI components (`uifigure`, `uigridlayout`, `uiaxes`, `uipanel`, and related UI functions).
- Base MATLAB functions used by the project include `fft`, `ifft`, `readtable`, and `uigetfile`.
- No external dataset is needed for the built-in simulation.

## Run the project

1. Download or clone this repository.
2. Open MATLAB and set the Current Folder to the repository directory.
3. Open `PredictiveMaintenanceSystem.m`.
4. Run the function:

   ```matlab
   PredictiveMaintenanceSystem
   ```

5. The dashboard opens in Simulation mode. Select **RUN ANALYSIS** to refresh the simulated signals.
6. To inspect a CSV file, choose **LOAD CSV FILE** and select a correctly formatted file.

## CSV format

The CSV file must contain these exact column names:

| Column | Meaning | Expected format |
|---|---|---|
| `Time_s` | Time in seconds | Numeric, strictly increasing |
| `Acceleration_ms2` | Vibration acceleration | Numeric |

A small illustrative example is provided at [`sample-data/sample-vibration.csv`](sample-data/sample-vibration.csv). It is synthetic and must not be presented as a measurement from a real motor. The project methodology and validation considerations are described in [`docs/project-overview.md`](docs/project-overview.md).

The application estimates the sampling frequency from the median time interval:

`Fs = 1 / median(diff(Time_s))`

For meaningful frequency analysis, use consistently sampled measurements and document the sensor, mounting location, units, sampling rate, and machine operating condition. The current code checks that timestamps increase, but does not verify perfectly uniform sampling.

## Signal-processing overview

### Time-domain features

- **RMS:** `sqrt(mean(x.^2))`; a measure of signal magnitude.
- **Peak:** maximum absolute sample value.
- **Crest factor:** peak divided by RMS (with a small numerical safeguard).
- **High-frequency RMS:** RMS of a signal reconstructed after removing FFT components below the selected cutoff.

### Frequency-domain analysis

The code removes the signal mean, computes the FFT, and plots a single-sided amplitude spectrum. It also reads the amplitudes nearest to 30 Hz and 60 Hz for the illustrative simulation rules.

## Important limitations

- The four simulated signals are hand-designed examples, not recordings from industrial motors.
- The condition labels use fixed thresholds and simplified rules. They are not a validated diagnostic model.
- The 30 Hz and 60 Hz checks are specific to the current illustrative signal setup; real machines may have different running speeds and fault-frequency characteristics.
- Real CSV data is displayed with **REQUIRES VALIDATION** because reliable diagnosis requires labelled measurements and validation against the relevant machine, sensor, speed, load, and installation conditions.
- The current implementation does not validate uniform sampling, sensor calibration, units, sensor placement, or operating-state changes.
- Do not use this prototype as the sole basis for safety, maintenance, or operational decisions.

## Suggested future improvements

1. Add configurable sampling and machine operating parameters.
2. Validate uniform sampling and handle missing or irregular measurements.
3. Add configurable frequency bands and machine-speed-aware features.
4. Build a labelled dataset from documented measurements.
5. Evaluate diagnostic rules or models using separate training and test data, confusion matrix, precision, recall, and false-alarm analysis.
6. Add trend history, alert logging, and exportable reports.
7. Validate the system with qualified engineering supervision before any real-world use.

## Repository structure

```text
Predictive-Maintenance-System/
├── PredictiveMaintenanceSystem.m
├── README.md
├── LICENSE
├── .gitignore
├── docs/
│   └── project-overview.md
├── sample-data/
│   └── sample-vibration.csv
└── screenshots/
    └── README.md
```

## Author / project

A student engineering project demonstrating introductory vibration analysis and MATLAB dashboard development.

## License

This project is shared under the MIT License. See [LICENSE](LICENSE).
