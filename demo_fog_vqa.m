%DEMO_FOG_VQA Self-contained verification demo for FOG-VQA.
% Generates a synthetic moving-edge test sequence, applies three levels of
% spatiotemporal degradation, computes FOG-VQA scores, and prints results.

clear; clc;
fprintf('=== FOG-VQA Reference Implementation Verification ===\n');

H = 128; W = 160; T = 40;
[X, Y] = meshgrid(1:W, 1:H);

% Build synthetic reference video with moving structured edges
V_ref = zeros(H, W, T);
for t = 1:T
    cx = 40 + 1.5 * t;
    cy = 64 + 10 * sin(2 * pi * t / 20);
    circle_edge = double(((X - cx).^2 + (Y - cy).^2) < 24^2) * 180 + 35;
    bar_edge = double(abs(X - (20 + 2.2 * t)) < 6) * 200;
    V_ref(:, :, t) = min(255, circle_edge + 0.3 * bar_edge);
end

% Create three distorted versions (mild blur, moderate noise+blur, severe degradation)
rng(42);
V_dis_mild = zeros(H, W, T);
V_dis_mod  = zeros(H, W, T);
V_dis_sev  = zeros(H, W, T);

h_blur_mild = fspecial('gaussian', [5 5], 1.0);
h_blur_sev  = fspecial('gaussian', [11 11], 2.8);

for t = 1:T
    V_dis_mild(:, :, t) = imfilter(V_ref(:, :, t), h_blur_mild, 'symmetric') + 3 * randn(H, W);
    V_dis_mod(:, :, t)  = imfilter(V_ref(:, :, t), h_blur_mild, 'symmetric') + 15 * randn(H, W);
    V_dis_sev(:, :, t)  = imfilter(V_ref(:, :, t), h_blur_sev, 'symmetric')  + 30 * randn(H, W);
end

[q_ident, ~]      = fog_vqa(V_ref, V_ref);
[q_mild, d_mild]  = fog_vqa(V_ref, V_dis_mild);
[q_mod,  d_mod]   = fog_vqa(V_ref, V_dis_mod);
[q_sev,  d_sev]   = fog_vqa(V_ref, V_dis_sev);

fprintf('Identical Reference Score : %.4f (Expected: 1.0000)\n', q_ident);
fprintf('Mild Degradation Score    : %.4f (Q_ST = %.4f, Q_SP = %.4f)\n', q_mild, d_mild.Q_ST, d_mild.Q_SP);
fprintf('Moderate Degradation Score: %.4f (Q_ST = %.4f, Q_SP = %.4f)\n', q_mod,  d_mod.Q_ST,  d_mod.Q_SP);
fprintf('Severe Degradation Score  : %.4f (Q_ST = %.4f, Q_SP = %.4f)\n', q_sev,  d_sev.Q_ST,  d_sev.Q_SP);
