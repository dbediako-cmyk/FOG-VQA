function q_traj = compute_gabor_similarity(slices_ref, slices_dis, filters, C)
%COMPUTE_GABOR_SIMILARITY Computes frame-wise contrast-weighted odd-symmetric
%Gabor similarity across M = 3 frequencies and K = 2 cardinal orientations.
%
% Inputs:
%   slices_ref : U x T x N stack of 2D slices (U = H or W, T = frames, N = slice count)
%   slices_dis : U x T x N stack of distorted 2D slices
%   filters    : struct array from build_odd_gabor_filters()
%   C          : similarity stability constant (default: 250)
%
% Output:
%   q_traj     : 1 x T frame-level similarity trajectory in [0, 1]

    if nargin < 4 || isempty(C)
        C = 250;
    end

    [U, T, N] = size(slices_ref);
    M = numel(filters);

    num_acc = zeros(1, T);
    den_acc = zeros(1, T);

    for n = 1:N
        S_r = slices_ref(:, :, n);
        S_d = slices_dis(:, :, n);

        for s = 1:M
            % Cardinal filter 1: horizontal odd-symmetric Gabor (theta = 0)
            R_rh = abs(imfilter(S_r, filters(s).Go_h, 'symmetric', 'conv'));
            R_dh = abs(imfilter(S_d, filters(s).Go_h, 'symmetric', 'conv'));

            % Cardinal filter 2: vertical odd-symmetric Gabor (theta = pi/2)
            R_rv = abs(imfilter(S_r, filters(s).Go_v, 'symmetric', 'conv'));
            R_dv = abs(imfilter(S_d, filters(s).Go_v, 'symmetric', 'conv'));

            % Equation (8): Local Gabor response similarity
            sim_h = (2 .* R_rh .* R_dh + C) ./ (R_rh.^2 + R_dh.^2 + C);
            sim_v = (2 .* R_rv .* R_dv + C) ./ (R_rv.^2 + R_dv.^2 + C);

            % Contrast envelope weighting (perceptual edge salience)
            w_h = max(R_rh, R_dh) + eps;
            w_v = max(R_rv, R_dv) + eps;

            num_acc = num_acc + sum(sim_h .* w_h + sim_v .* w_v, 1);
            den_acc = den_acc + sum(w_h + w_v, 1);
        end
    end

    q_traj = num_acc ./ max(den_acc, eps);
    q_traj = min(max(q_traj, 0), 1);
end
