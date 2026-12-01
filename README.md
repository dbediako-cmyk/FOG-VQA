# FOG-VQA: Frequency-Oriented Gabor Video Quality Assessment

Official MATLAB reference implementation of **FOG-VQA** (*Frequency-Oriented Gabor Video Quality Assessment*), following the exact mathematical formulation and Algorithm 1 specification in the manuscript.

## Repository Structure

| File | Description |
| :--- | :--- |
| `fog_vqa.m` | Main entry-point function computing the objective perceptual video quality score `Q_FOG` between a reference and distorted video sequence. |
| `build_odd_gabor_filters.m` | Generates the 2D odd-symmetric cardinal Gabor filter banks $G_o^h(x,y)$ ($\theta = 0$) and $G_o^v(x,y)$ ($\theta = \pi/2$) across $M = 3$ frequency scales ($f \in \{0.25, 0.125, 0.0625\}$ cycles/px, $b = 1.0$ octave) via Eqs. (1)–(5). |
| `extract_sts_slices.m` | Extracts orthogonal Vertical–Temporal (V–T) and Horizontal–Temporal (H–T) spatiotemporal slices from luminance video volumes. |
| `compute_gabor_similarity.m` | Computes multi-scale odd-symmetric Gabor response magnitudes and contrast-weighted local similarity maps ($C = 250$, Eq. 8). |
| `adaptive_temporal_pooling.m` | Performs directional slice fusion ($\alpha = 0.60$, Eq. 9) and error-driven nonlinear Adaptive Temporal Weighting ($w_t = 1 + 10(1 - q_t)^2$, Eqs. 10–11). |
| `evaluate_dataset.m` | Evaluation harness to run FOG-VQA on **LIVE-VQA** or **CSIQ-VQA**, fit the standard VQEG 4-parameter logistic mapping, and compute SROCC, PLCC, KRCC, and RMSE. |
| `demo_fog_vqa.m` | Self-contained demonstration script that synthesizes a test video sequence, runs `fog_vqa`, and prints diagnostic outputs. |

## Quick Start

1. Open MATLAB (R2019b or newer; requires Image Processing Toolbox for `imfilter` / `rgb2ycbcr`, and Statistics and Machine Learning Toolbox if running logistic curve fitting in `evaluate_dataset.m`).
2. Add the repository folder to your MATLAB path:
   ```matlab
   addpath(genpath(pwd));
