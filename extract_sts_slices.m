function [VT_slices, HT_slices] = extract_sts_slices(V)
%EXTRACT_STS_SLICES Extracts orthogonal Vertical-Temporal (V-T) and
%Horizontal-Temporal (H-T) spatiotemporal slices from a luminance video.
%
% Input:
%   V : H x W x T double luminance video sequence
%
% Outputs:
%   VT_slices : H x T x W array, where VT_slices(:, :, x) = squeeze(V(:, x, :))
%   HT_slices : W x T x H array, where HT_slices(:, :, y) = squeeze(V(y, :, :))

    [H, W, T] = size(V);

    % Vertical-Temporal slices: fix horizontal column x in {1..W} -> H x T
    VT_slices = permute(V, [1, 3, 2]);  % H x T x W

    % Horizontal-Temporal slices: fix vertical row y in {1..H} -> W x T
    HT_slices = permute(V, [2, 3, 1]);  % W x T x H
end
