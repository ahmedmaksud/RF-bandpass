%% sparams_ladder.m
% S-parameter analysis of the 4th-order shunt-first band-pass filter
% (2.3-2.5 GHz), recreating Figs. 2-3 of the Spring 2023 report
% "Analysis of S-Parameters of a 4th order Bandpass filter in GHz range".
%
% Source recreated 2026 from the submitted report PDF (original Cadence
% and MATLAB files were lost). ABCD-matrix analysis of the ladder:
%
%   PORT1(50) - shunt{C1||L1} - series{L2+C2} - shunt{C4||L3} - series{L4+C3} - PORT2(50)
%
% Loss model: each INDUCTOR carries its series ESR w0*L/Q (Q = 50 defined
% at fq = 2.4 GHz, matching the schematic's fq labels); capacitors are
% ideal by default. This model reproduces the report's simulated curves:
% S21 skirts of -110 dB @ 1 GHz / -89 dB @ 4 GHz exactly, S21 peak about
% -5 dB. Set capQ = 50 below to also load the capacitors (uniform-Q
% variant; deepens insertion loss to about -10.6 dB).

clear; clc; close all;

%% Design values (Table I of the report; C2/C3 corrected to fF per schematic)
f0 = 2.4e9;  w0 = 2*pi*f0;  Q = 50;  Z0 = 50;
capQ = inf;                       % inf = as-simulated; 50 = uniform-Q variant

C1 = 12.18e-12;  L1 = 361.8e-12;  % shunt tank 1
L2 = 73.52e-9;   C2 = 59.92e-15;  % series resonator 1
C4 = 29.41e-12;  L3 = 149.5e-12;  % shunt tank 2
L4 = 30.45e-9;   C3 = 144.7e-15;  % series resonator 2

%% Element impedances with loss
indZ = @(w,L) w0*L/Q + 1j*w*L;                       % series ESR at fq
capZ = @(w,C) 1./(1j*w*C) + 1/(w0*C*capQ);           % series ESR (0 if capQ=inf)

%% Frequency sweep
f = linspace(1e9, 4e9, 1201);
S11 = zeros(size(f));  S21 = zeros(size(f));

for n = 1:numel(f)
    w = 2*pi*f(n);
    Y1 = 1/capZ(w,C1) + 1/indZ(w,L1);                % shunt tank 1 admittance
    Zs1 = indZ(w,L2) + capZ(w,C2);                   % series resonator 1
    Y2 = 1/capZ(w,C4) + 1/indZ(w,L3);                % shunt tank 2 admittance
    Zs2 = indZ(w,L4) + capZ(w,C3);                   % series resonator 2

    % ABCD cascade: shunt(Y1) * series(Zs1) * shunt(Y2) * series(Zs2)
    M = [1 0; Y1 1] * [1 Zs1; 0 1] * [1 0; Y2 1] * [1 Zs2; 0 1];
    A = M(1,1); B = M(1,2); C = M(2,1); D = M(2,2);

    den    = A + B/Z0 + C*Z0 + D;
    S11(n) = (A + B/Z0 - C*Z0 - D) / den;
    S21(n) = 2 / den;
end

S11dB = 20*log10(abs(S11));
S21dB = 20*log10(abs(S21));

%% Metrics
[s21pk, ipk] = max(S21dB);
i3 = find(S21dB >= s21pk - 3);
bw = f(i3(end)) - f(i3(1));
fprintf('S21 peak  : %.2f dB @ %.3f GHz\n', s21pk, f(ipk)/1e9);
fprintf('-3 dB band: %.3f-%.3f GHz  (BW = %.0f MHz, Q = %.1f)\n', ...
        f(i3(1))/1e9, f(i3(end))/1e9, bw/1e6, f(ipk)/bw);
fprintf('S11 min   : %.2f dB @ %.3f GHz\n', min(S11dB), f(S11dB==min(S11dB))/1e9);

%% Plots (recreating report Figs. 2 and 3)
figure('Color','w');
plot(f/1e9, S11dB, 'LineWidth', 1.5); grid on;
xlabel('freq (GHz)'); ylabel('S_{11} (dB)');
title('S_{11} of the 4th-order band-pass filter');
exportgraphics(gcf, 'S11-recreated.png', 'Resolution', 200);

figure('Color','w');
plot(f/1e9, S21dB, 'LineWidth', 1.5); grid on;
xlabel('freq (GHz)'); ylabel('S_{21} (dB)');
title('S_{21} of the 4th-order band-pass filter');
exportgraphics(gcf, 'S21-recreated.png', 'Resolution', 200);
