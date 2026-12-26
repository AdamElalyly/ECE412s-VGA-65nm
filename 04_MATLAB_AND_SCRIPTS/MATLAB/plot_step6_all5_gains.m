%% ECE 412s VGA Design Project — Step 6 (0.1 V, t_r = 1 us) & AC Summary Across ALL 5 Gains (20-60 dB)
% Exports 300-DPI PNG + editable .fig into 06_DELIVERABLES/FIGURES/

clear; clc; close all;

scriptDir = fileparts(mfilename('fullpath'));
if isempty(scriptDir), scriptDir = pwd; end
projRoot  = fullfile(scriptDir, '..', '..');
rawDir    = fullfile(projRoot, '03_SIMULATION_DATA', 'RAW_EXPORTS');
figDir    = fullfile(projRoot, '06_DELIVERABLES', 'FIGURES');
if ~exist(figDir, 'dir'), mkdir(figDir); end

set(0, 'DefaultAxesFontName', 'Arial');
set(0, 'DefaultAxesFontSize', 10);
set(0, 'DefaultTextFontName', 'Arial');

%% ========================================================================
%  FIGURE 6B — Step 6: Exact 0.1 V Input Step (t_r = 1 us) Across ALL 5 Gains
%  ========================================================================
s20 = readtable(fullfile(rawDir, 'step6_vga_step_20dB.csv'));
s30 = readtable(fullfile(rawDir, 'step6_vga_step_30dB_uni.csv'));
s40 = readtable(fullfile(rawDir, 'step6_vga_step_40dB_sat.csv'));
s50 = readtable(fullfile(rawDir, 'step6_vga_step_50dB_sat.csv'));
s60 = readtable(fullfile(rawDir, 'step6_vga_step_60dB_sat.csv'));

cols = lines(5);

f6b = figure('Color', 'w', 'Position', [80 70 960 640]);

% Top: Full 0-8 us pulse across all 5 gains
subplot(2,1,1);
h = gobjects(6,1);
h(1) = plot(s20.time_us, s20.vout_diff_V, 'Color', cols(1,:), 'LineWidth', 2.0); hold on;
h(2) = plot(s30.time_us, s30.vout_diff_V, 'Color', cols(2,:), 'LineWidth', 2.0);
h(3) = plot(s40.time_us, s40.vout_diff_V, 'Color', cols(3,:), 'LineWidth', 1.9);
h(4) = plot(s50.time_us, s50.vout_diff_V, 'Color', cols(4,:), 'LineWidth', 1.8);
h(5) = plot(s60.time_us, s60.vout_diff_V, 'Color', cols(5,:), 'LineWidth', 1.8);
h(6) = plot(s20.time_us, s20.vin_diff_V * 10, 'k--', 'LineWidth', 1.2);
grid on; box on;
xlim([0 8]); ylim([-0.2 4.35]);
xlabel('Time (\mus)', 'FontWeight', 'bold');
ylabel('V_{out,diff} (V)', 'FontWeight', 'bold');
title('Step 6: Exact 0.1 V Input Step (t_r = t_f = 1 \mus) Across ALL 5 Gain Settings (20-60 dB)', 'FontWeight', 'bold');
legend(h, { ...
    '20 dB (10 V/V): Linear 0 \rightarrow 0.999 V', ...
    '30 dB (31.6 V/V): Linear 0 \rightarrow 3.13 V', ...
    '40 dB (100 V/V): Clamps @ 3.27 V', ...
    '50 dB (316 V/V): Clamps @ 3.27 V', ...
    '60 dB (1000 V/V): Clamps @ 3.27 V', ...
    'Ideal 10 \times V_{in} Reference'}, ...
    'Location', 'north', 'NumColumns', 2);

% Bottom: Zoomed rising edge (0.95 - 2.15 us) showing exact slope scaling
subplot(2,1,2);
hz = gobjects(5,1);
hz(1) = plot(s20.time_us, s20.vout_diff_V, 'Color', cols(1,:), 'LineWidth', 2.0); hold on;
hz(2) = plot(s30.time_us, s30.vout_diff_V, 'Color', cols(2,:), 'LineWidth', 2.0);
hz(3) = plot(s40.time_us, s40.vout_diff_V, 'Color', cols(3,:), 'LineWidth', 1.9);
hz(4) = plot(s50.time_us, s50.vout_diff_V, 'Color', cols(4,:), 'LineWidth', 1.8);
hz(5) = plot(s60.time_us, s60.vout_diff_V, 'Color', cols(5,:), 'LineWidth', 1.8);
grid on; box on;
xlim([0.95 2.15]); ylim([-0.1 3.7]);
xlabel('Time (\mus)', 'FontWeight', 'bold');
ylabel('V_{out,diff} (V)', 'FontWeight', 'bold');
title('Zoomed Rising Edge (0.95 - 2.15 \mus): Output Slope Scales 10\times Per 20 dB Until Rail Clamp', 'FontWeight', 'bold');
legend(hz, {'20 dB (~1.0 V/\mus)', '30 dB (~3.16 V/\mus)', '40 dB (~9.7 V/\mus)', ...
    '50 dB (~31 V/\mus)', '60 dB (~99 V/\mus)'}, 'Location', 'southeast');

exportgraphics(f6b, fullfile(figDir, 'Fig6B_Step6_0p1V_1us_All5Gains.png'), 'Resolution', 300);
savefig(f6b, fullfile(figDir, 'Fig6B_Step6_0p1V_1us_All5Gains.fig'));

%% ========================================================================
%  FIGURE 6C — All 5 Gain Steps AC Metrics Summary (Matching ADE XL Table)
%  ========================================================================
gains_nom = [20 30 40 50 60];
gain_dc   = [19.995 29.986 39.976 49.953 59.922];
gain_20M  = [22.55  31.85  41.13  49.06  56.94];
err_pct   = [0.059  0.162  0.274  0.543  0.891];
bw_mhz    = [36.392 34.749 32.794 26.871 19.996];
peak_db   = [2.707  1.880  1.172  0.008  0.000];
xlbls     = {'20 dB','30 dB','40 dB','50 dB','60 dB'};

f6c = figure('Color', 'w', 'Position', [100 80 1060 600]);

subplot(2,2,1);
hb1 = bar(1:5, [gain_dc' gain_20M'], 'grouped'); grid on; box on;
hb1(1).FaceColor = [0.18 0.48 0.78];
hb1(2).FaceColor = [0.85 0.45 0.15];
xticks(1:5); xticklabels(xlbls); ylim([0 72]);
ylabel('Gain (dB)', 'FontWeight', 'bold');
title('DC Gain vs. Gain @ 20 MHz (All 5 Settings)', 'FontWeight', 'bold');
legend(hb1, {'Gain_{DC} (dB)', 'Gain @ 20 MHz (dB)'}, 'Location', 'northwest');

subplot(2,2,2);
hb2 = bar(1:5, err_pct, 0.55, 'FaceColor', [0.20 0.65 0.35]); hold on;
yline(1.0, 'r--', 'LineWidth', 1.5);
grid on; box on;
xticks(1:5); xticklabels(xlbls); ylim([0 1.25]);
ylabel('|Static Gain Error| (%)', 'FontWeight', 'bold');
title('Static Closed-Loop Error (All 5 < 1.0% Spec)', 'FontWeight', 'bold');
for i = 1:5
    text(i, err_pct(i) + 0.05, sprintf('%.3f%%', err_pct(i)), ...
        'HorizontalAlignment', 'center', 'FontWeight', 'bold', 'FontSize', 9);
end
text(2.2, 1.08, '1.0% Spec Limit', 'Color', [0.8 0 0], 'FontWeight', 'bold');

subplot(2,2,3);
hb3 = bar(1:5, bw_mhz, 0.55, 'FaceColor', [0.25 0.45 0.85]); hold on;
yline(20.0, 'r--', 'LineWidth', 1.5);
grid on; box on;
xticks(1:5); xticklabels(xlbls); ylim([0 44]);
ylabel('f_{-3dB} Bandwidth (MHz)', 'FontWeight', 'bold');
title('-3 dB Bandwidth Across All 5 Gains (60 dB = 20.00 MHz)', 'FontWeight', 'bold');
for i = 1:5
    text(i, bw_mhz(i) + 1.4, sprintf('%.2f MHz', bw_mhz(i)), ...
        'HorizontalAlignment', 'center', 'FontWeight', 'bold', 'FontSize', 8.8);
end

subplot(2,2,4);
hb4 = bar(1:5, peak_db, 0.55, 'FaceColor', [0.60 0.35 0.75]); grid on; box on;
xticks(1:5); xticklabels(xlbls); ylim([0 3.4]);
ylabel('Peaking (dB)', 'FontWeight', 'bold');
title('In-Band Peaking With C_2 = 27.8 fF (3.61 \mum)', 'FontWeight', 'bold');
for i = 1:5
    text(i, peak_db(i) + 0.14, sprintf('%.2f dB', peak_db(i)), ...
        'HorizontalAlignment', 'center', 'FontWeight', 'bold', 'FontSize', 9);
end

exportgraphics(f6c, fullfile(figDir, 'Fig6C_All5Gains_AC_Summary.png'), 'Resolution', 300);
savefig(f6c, fullfile(figDir, 'Fig6C_All5Gains_AC_Summary.fig'));

fprintf('Saved Fig6B_Step6_0p1V_1us_All5Gains and Fig6C_All5Gains_AC_Summary to %s\n', figDir);
