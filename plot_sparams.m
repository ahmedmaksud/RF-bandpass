%% plot_sparams.m
% Plot the ngspice S-parameter output (sparams.dat) of the 4th-order band-pass filter,
% in the same style as the MATLAB ABCD figures.
%
% Run from this folder AFTER generating sparams.dat:
%   ngspice -b rf_bandpass.cir      % writes sparams.dat (3001-point sweep)
%   matlab -batch plot_sparams      % writes ngspice-sparams.png
%
% wrdata column layout: [freq  S11(dB)  freq  S21(dB)]

clear; clc; close all;

D = load('sparams.dat');
f = D(:, 1) / 1e9; % GHz
S11 = D(:, 2); % dB
S21 = D(:, 4); % dB

[s11min, i11] = min(S11);
[s21max, i21] = max(S21);

figure('Color', 'w', 'Position', [100 100 780 520]); hold on; grid on;
plot(f, S21, 'LineWidth', 1.5, 'DisplayName', 'S_{21}');
plot(f, S11, 'LineWidth', 1.5, 'DisplayName', 'S_{11}');
plot(f(i11), s11min, 'v', 'MarkerSize', 8, 'LineWidth', 1.2, ...
    'HandleVisibility', 'off');
text(f(i11) + 0.05, s11min, sprintf('S_{11} null %.1f dB @ %.3f GHz', ...
    s11min, f(i11)), 'FontSize', 9, 'VerticalAlignment', 'middle');
xlabel('freq (GHz)'); ylabel('S-parameters (dB)');
title('ngspice S-parameters, 4th-order band-pass (3001-point sweep)');
legend('Location', 'east'); xlim([1 4]);

exportgraphics(gcf, 'ngspice-sparams.png', 'Resolution', 200);

fprintf('ngspice  S21 @ 1 GHz = %.2f dB\n', S21(1));
fprintf('ngspice  S21 @ 4 GHz = %.2f dB\n', S21(end));
fprintf('ngspice  S21 peak    = %.2f dB @ %.3f GHz\n', s21max, f(i21));
fprintf('ngspice  S11 null    = %.2f dB @ %.3f GHz\n', s11min, f(i11));