function [Q_ST, q_t, w_t] = adaptive_temporal_pooling(q_VT, q_HT, alpha, gamma)
%ADAPTIVE_TEMPORAL_POOLING Performs directional slice fusion and error-driven
%nonlinear Adaptive Temporal Weighting (ATW).
%
% Implements Equations (9)-(11):
%   q_t  = alpha * q_VT(t) + (1 - alpha) * q_HT(t)         (Eq. 9)
%   w_t  = 1 + gamma * (1 - q_t)^2                         (Eq. 10)
%   Q_ST = sum(w_t .* q_t) / sum(w_t)                      (Eq. 11)
%
% Inputs:
%   q_VT  : 1 x T frame-level Vertical-Temporal similarity trajectory
%   q_HT  : 1 x T frame-level Horizontal-Temporal similarity trajectory
%   alpha : directional fusion weight (default: 0.60)
%   gamma : nonlinear temporal error gain (default: 10)
%
% Outputs:
%   Q_ST  : scalar temporally pooled spatiotemporal quality score
%   q_t   : 1 x T fused frame-level quality trajectory
%   w_t   : 1 x T adaptive temporal weights

    if nargin < 3 || isempty(alpha)
        alpha = 0.60;
    end
    if nargin < 4 || isempty(gamma)
        gamma = 10;
    end

    % Equation (9): Asymmetric directional slice fusion
    q_t = alpha .* q_VT + (1 - alpha) .* q_HT;

    % Equation (10): Error-driven nonlinear temporal importance weight
    w_t = 1 + gamma .* (1 - q_t).^2;

    % Equation (11): Temporally pooled spatiotemporal score
    Q_ST = sum(w_t .* q_t) / sum(w_t);
end
