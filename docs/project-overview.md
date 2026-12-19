# Project Overview

## Project title
Industrial Motor Predictive Maintenance System Using MATLAB

## Objective
Create an educational MATLAB dashboard that demonstrates how vibration signals can be visualised and summarised using basic time-domain and frequency-domain features.

## Inputs
- Built-in synthetic examples representing normal-like, imbalance-like, misalignment-like, and bearing-impact-like signal patterns.
- Optional CSV data containing `Time_s` and `Acceleration_ms2`.

## Processing flow
1. Select simulation or load CSV measurements.
2. Validate CSV column names, numeric values, row count, and increasing timestamps.
3. Calculate RMS, peak amplitude, crest factor, and high-frequency RMS.
4. Calculate the single-sided FFT amplitude spectrum and inspect amplitudes nearest 30 Hz and 60 Hz.
5. Display the time waveform, spectrum, feature table, and assessment labels.

## Interpretation and scope
The simulation labels are produced by simple threshold rules for demonstration. They are not a trained AI system and should not be treated as verified fault diagnosis. Real CSV data is labelled `REQUIRES VALIDATION`.

## Validation plan before any diagnostic claim
- Collect representative, labelled measurements from the target machine population.
- Record sensor type, mounting location, calibration, sampling rate, machine speed, load, and operating state.
- Confirm sampling is uniform and inspect signal quality.
- Define fault labels using qualified inspection or maintenance records.
- Separate data used for rule/model development from independent test data.
- Report false positives and false negatives alongside precision and recall.
- Test across machines and operating conditions before considering deployment.

## Current limitations
- Simulated signals are synthetic and simplified.
- Thresholds and the selected 30 Hz / 60 Hz indicators are tailored to the demonstration.
- The CSV path estimates sampling frequency from median time spacing but does not enforce uniform sampling.
- No real-machine validation or performance metrics are included.

## Responsible use
This repository is for learning and demonstration. It is not a certified condition-monitoring product and must not be used as the sole basis for maintenance, safety, or operational decisions.
