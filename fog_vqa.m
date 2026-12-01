function [Q_FOG, details] = fog_vqa(V_ref, V_dis, opts)
%FOG_VQA Frequency-Oriented Gabor Video Quality Assessment.
%
% Implements Algorithm 1 from the FOG-VQA manuscript:
%   Stage 1: Luminance extraction & orthogonal V-T / H-T STS slicing
%   Stage 2 & 3: Multi-scale odd-symmetric cardinal Gabor filtering (M=3, K=2)
%                and contrast-weighted similarity (C=250)
%   Stage 4: Directional fusion (alpha=0.60) & Adaptive Temporal Weighting (gamma=10)
%   Stage 5: Complementary 2D spatial stream & dual-stream fusion (w_st=0.75)
%
% Usage:
%   [Q_FOG, details] = fog_vqa(V_ref, V_dis)
%
% Inputs:
%   V_ref : H x W x T (grayscale/luminance) or H x W x 3 x T (RGB) reference video
%   V_dis : H x W x T (grayscale/luminance) or H x W x 3 x T (RGB) distorted video
%   opts  : optional struct overriding default fixed constants
%
% Outputs:
%   Q_FOG   : scalar objective perceptual video quality score in [0, 1]
%   details : struct containing Q_ST, Q_SP, q_VT, q_HT, q_t, w_t, and parameters

    if nargin < 3
        opts = struct();
    end
    C     = get_opt(opts, 'C', 250);
    alpha = get_opt(opts, 'alpha', 0.60);
    gamma = get_opt(opts, 'gamma', 10);
    w_st  = get_opt(opts, 'w_st', 0.75);

    % Convert inputs to double-precision luminance Y (H x W x T) in [0, 255]
    Y_ref = to_luminance_volume(V_ref);
    Y_dis = to_luminance_volume(V_dis);

    if ~isequal(size(Y_ref), size(Y_dis))
        error('fog_vqa:DimensionMismatch', ...
              'Reference and distorted videos must have identical dimensions.');
    end

    % Construct M = 3 scale, K = 2 cardinal odd-symmetric Gabor filters (Eqs. 1-5)
    [filters, filter_params] = build_odd_gabor_filters();

    % Stage 1: Orthogonal Spatiotemporal Slice Extraction
    [VT_ref, HT_ref] = extract_sts_slices(Y_ref);
    [VT_dis, HT_dis] = extract_sts_slices(Y_dis);

    % Stage 2 & 3: Spatiotemporal Gabor Filtering & Contrast-Weighted Similarity
    q_VT = compute_gabor_similarity(VT_ref, VT_dis, filters, C);
    q_HT = compute_gabor_similarity(HT_ref, HT_dis, filters, C);

    % Stage 4: Directional Fusion & Adaptive Temporal Weighting (Eqs. 9-11)
    [Q_ST, q_t, w_t] = adaptive_temporal_pooling(q_VT, q_HT, alpha, gamma);

    % Stage 5: Complementary 2D Spatial Odd-Symmetric Gabor Stream (M=3, K=2)
    q_SP_frames = compute_gabor_similarity(Y_ref, Y_dis, filters, C);
    Q_SP = mean(q_SP_frames);

    % Equation (12): Dual-Stream Quality Fusion
    Q_FOG = w_st * Q_ST + (1 - w_st) * Q_SP;

    if nargout > 1
        details.Q_FOG = Q_FOG;
        details.Q_ST = Q_ST;
        details.Q_SP = Q_SP;
        details.q_VT = q_VT;
        details.q_HT = q_HT;
        details.q_t = q_t;
        details.w_t = w_t;
        details.q_SP_frames = q_SP_frames;
        details.params = struct('C', C, 'alpha', alpha, 'gamma', gamma, ...
                                'w_st', w_st, 'filter_params', filter_params);
    end
end

function Y = to_luminance_volume(V)
    nd = ndims(V);
    if nd == 3
        Y = double(V);
    elseif nd == 4 && size(V, 3) == 3
        [H, W, ~, T] = size(V);
        Y = zeros(H, W, T);
        for t = 1:T
            frame = double(V(:, :, :, t));
            % ITU-R BT.601 luminance extraction
            Y(:, :, t) = 0.299 * frame(:, :, 1) + ...
                         0.587 * frame(:, :, 2) + ...
                         0.114 * frame(:, :, 3);
        end
    else
        error('fog_vqa:InvalidInput', ...
              'Input video must be HxWxT (luminance) or HxWx3xT (RGB).');
    end
    % Scale normalized [0, 1] inputs to [0, 255] so C = 250 remains calibrated
    if max(Y(:)) <= 1.0 + 1e-6
        Y = Y * 255.0;
    end
end

function val = get_opt(s, name, default_val)
    if isfield(s, name) && ~isempty(s.(name))
        val = s.(name);
    else
        val = default_val;
    end
end
