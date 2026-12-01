function [filters, params] = build_odd_gabor_filters()
%BUILD_ODD_GABOR_FILTERS Constructs 2D odd-symmetric cardinal Gabor filters.
%
% Implements Equations (1)-(5) from the FOG-VQA manuscript:
%   - M = 3 spatial frequency scales: f in {0.25, 0.125, 0.0625} cycles/px
%     (wavelengths lambda = 1./f in {4, 8, 16} pixels)
%   - Half-response bandwidth b = 1.0 octave:
%     sigma = (lambda / pi) * sqrt(log(2)/2) * (2^b + 1) / (2^b - 1)
%   - K = 2 cardinal orientations: theta = 0 (G_o^h) and theta = pi/2 (G_o^v)
%
% Outputs:
%   filters : struct array of size [M x 1] with fields:
%               .f      - center frequency (cycles/pixel)
%               .lambda - center wavelength (pixels)
%               .sigma  - isotropic Gaussian standard deviation (pixels)
%               .Go_h   - horizontal odd-symmetric Gabor kernel (theta = 0)
%               .Go_v   - vertical odd-symmetric Gabor kernel (theta = pi/2)
%   params  : struct containing the fixed filter bank hyperparameters

    params.M = 3;
    params.K = 2;
    params.freqs = [0.25, 0.125, 0.0625];   % cycles/pixel
    params.lambdas = 1 ./ params.freqs;      % [4, 8, 16] pixels
    params.bandwidth = 1.0;                  % octaves
    params.thetas = [0, pi/2];               % cardinal orientations (rad)

    % Bandwidth-to-sigma conversion factor for b = 1.0 octave (~0.5622)
    bw_factor = (1 / pi) * sqrt(log(2) / 2) * ...
                ((2^params.bandwidth + 1) / (2^params.bandwidth - 1));

    filters = repmat(struct('f', [], 'lambda', [], 'sigma', [], ...
                            'Go_h', [], 'Go_v', []), params.M, 1);

    for s = 1:params.M
        f = params.freqs(s);
        lambda = params.lambdas(s);
        sigma = bw_factor * lambda;

        % Kernel support radius covers +/- 3 standard deviations
        half_size = max(3, ceil(3 * sigma));
        [x, y] = meshgrid(-half_size:half_size, -half_size:half_size);

        % Isotropic Gaussian envelope: (1 / (2*pi*sigma^2)) * exp(-0.5 * ((x/sigma)^2 + (y/sigma)^2))
        gauss_env = (1 / (2 * pi * sigma^2)) .* ...
                    exp(-0.5 * ((x ./ sigma).^2 + (y ./ sigma).^2));

        % Equation (4): Horizontal odd-symmetric Gabor filter (theta = 0)
        Go_h = gauss_env .* sin(2 * pi * f .* x);

        % Equation (5): Vertical odd-symmetric Gabor filter (theta = pi/2)
        Go_v = gauss_env .* sin(2 * pi * f .* y);

        % Enforce zero DC response
        Go_h = Go_h - mean(Go_h(:));
        Go_v = Go_v - mean(Go_v(:));

        filters(s).f = f;
        filters(s).lambda = lambda;
        filters(s).sigma = sigma;
        filters(s).Go_h = Go_h;
        filters(s).Go_v = Go_v;
    end
end
