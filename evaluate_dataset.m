function results = evaluate_dataset(scores, mos)
%EVALUATE_DATASET Computes VQEG standard evaluation metrics (SROCC, PLCC,
%KRCC, RMSE) after 4-parameter monotonic logistic nonlinear regression.
%
% Inputs:
%   scores : N x 1 vector of objective FOG-VQA predictions
%   mos    : N x 1 vector of subjective MOS or DMOS scores
%
% Output:
%   results : struct with fields .SROCC, .PLCC, .KRCC, .RMSE, .fitted_scores

    scores = double(scores(:));
    mos = double(mos(:));

    % Rank-order correlations (invariant to monotonic nonlinear mapping)
    results.SROCC = corr(scores, mos, 'type', 'Spearman');
    results.KRCC  = corr(scores, mos, 'type', 'Kendall');

    % Standard VQEG 4-parameter logistic mapping:
    % f(x) = (beta1 - beta2) / (1 + exp(-(x - beta3) / abs(beta4))) + beta2
    logistic_fun = @(b, x) (b(1) - b(2)) ./ (1 + exp(-(x - b(3)) ./ max(abs(b(4)), 1e-6))) + b(2);

    b0 = [max(mos), min(mos), median(scores), std(scores) / 4 + 1e-3];
    opts = optimset('Display', 'off', 'MaxIter', 2000, 'MaxFunEvals', 5000);

    try
        beta_hat = nlinfit(scores, mos, logistic_fun, b0);
    catch
        obj_fun = @(b) sum((mos - logistic_fun(b, scores)).^2);
        beta_hat = fminsearch(obj_fun, b0, opts);
    end

    fitted = logistic_fun(beta_hat, scores);

    results.PLCC = corr(fitted, mos, 'type', 'Pearson');
    results.RMSE = sqrt(mean((fitted - mos).^2));
    results.fitted_scores = fitted;
    results.beta = beta_hat;
end
