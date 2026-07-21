%% compare_orders.m
% Magnitude response of band-pass filters of order 1, 2, and 4,
% with a 2.3-2.5 GHz passband, showing how filter order sharpens selectivity.
% Writes matlab-orders.png.

clear; clc; close all;

f1 = 2.3e9; f2 = 2.5e9; % passband edges (Hz)
f = linspace(0, 5e9, 4001); % plot grid, 0-5 GHz
w = 2 * pi * f;

orders = [1 2 4];
figure('Color', 'w'); hold on; grid on;

for n = orders
    [b, a] = butter(n, 2 * pi * [f1 f2], 'bandpass', 's'); % analog prototype
    H = freqs(b, a, w);
    plot(f / 1e9, abs(H), 'LineWidth', 1.8, ...
        'DisplayName', sprintf('Order %d', n));
end

xlabel('Frequency (GHz)'); ylabel('Magnitude');
title('Band-pass Filter Magnitude Response for Different Orders');
legend('Location', 'northeast'); ylim([0 1.2]);
exportgraphics(gcf, 'matlab-orders.png', 'Resolution', 200);