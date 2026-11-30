# EEG Signal Analysis & Mindfulness Meditation (MBSR)

MATLAB signal processing pipeline developed for the **Biomedical Signal Analysis** course (MSc in Biomedical Engineering, NOVA FCT). This project evaluates longitudinal changes in cortical activity and emotional regulation across a Mindfulness-Based Stress Reduction (MBSR) program during visual emotional stimulation.

## Overview & Methodology
- **Acquisition Setup:** 32-channel g.Nautilus EEG system sampled at **250 Hz** across 4 longitudinal sessions (*Pre-MBSR, Mid-MBSR, Post-MBSR, and 60-day Follow-up*).
- **Channel Selection:** Anterior-frontal (`AF3`, `AF4`) and fronto-central (`FC5`, `FC6`) electrodes selected to capture frontal lateralization while avoiding high-noise frontal channels (`F3`, `F4`).
- **Signal Processing:**
  - Bandpass filtering (**8–30 Hz**) isolating **Alpha (8–13 Hz)** and **Beta (13–30 Hz)** bands.
  - Power Spectral Density (**PSD**) estimation via **Welch's method** (`pwelch`).
  - Extraction of absolute/relative band energies, **Beta/Alpha (beta/alpha) arousal ratios**, and **Frontal Asymmetry Index** (log(P_AF4) - log(P_AF3)).
- **Key Findings:** Longitudinal tracking showed reduced inter-hemispheric asymmetry and stabilized beta/alpha ratios in responsive participants during the intervention, while also highlighting inter-individual variability and late-session motion/ocular artifacts.

## Repository Contents
- `analyze_eeg_mindfulness.m` — Main MATLAB processing, spectral analysis, and plotting script.
- `Report_EEG_Mindfulness_Analysis.pdf` — Full technical report, methodology, and results discussion (in Portuguese).

*Note: Raw `.mat` participant recordings are excluded for data privacy.*
