%% ECE 412s VGA Design Project (V3-Final) — Master 300-DPI Report Figure Generator
% Reads all V3-Final exported Spectre CSVs from 03_SIMULATION_DATA/RAW_EXPORTS/
% Exports 8 publication-grade 300-DPI PNG + editable .fig files into 06_DELIVERABLES/FIGURES/
% Follows IEEE / Ain Shams University thesis plotting standards.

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
%  FIGURE 1 — Step 2: Two-Stage OTA Open-Loop Bode (Unloaded vs Loaded)
%  ========================================================================
bu = readtable(fullfile(rawDir, 'step2_ota_bode_unloaded.csv'));
bl = readtable(fullfile(rawDir, 'step2_ota_bode_loaded.csv'));

f1 = figure('Color', 'w', 'Position', [80 80 860 580]);
subplot(2,1,1);
h1 = semilogx(bu.freq_Hz, bu.mag_dB, 'b-', 'LineWidth', 1.9); hold on;
h2 = semilogx(bl.freq_Hz, bl.mag_dB, 'r--', 'LineWidth', 1.7);
yline(0, 'k:', 'LineWidth', 1.0);
xline(1.3493e9, 'Color', [0 0.55 0], 'LineStyle', '--', 'LineWidth', 1.0);
grid on; box on;
xlim([10 1e10]); ylim([-25 90]);
ylabel('Magnitude (dB)', 'FontWeight', 'bold');
title('Step 2: V3-Final Two-Stage Fully Differential OTA Open-Loop Bode Plot', 'FontWeight', 'bold');
legend([h1 h2], ...
    {'Unloaded (C_L = 200 fF): A_{v0} = 79.34 dB, GBW = 1.415 GHz, UGF = 1.349 GHz', ...
     'Loaded (R_L = 4.74 k\Omega): A_{v0} = 75.93 dB, GBW = 1.401 GHz, UGF = 1.339 GHz'}, ...
    'Location', 'southwest');

subplot(2,1,2);
p1 = semilogx(bu.freq_Hz, bu.phase_deg, 'b-', 'LineWidth', 1.9); hold on;
p2 = semilogx(bl.freq_Hz, bl.phase_deg, 'r--', 'LineWidth', 1.7);
yline(-120, 'k:', 'LineWidth', 1.0);
xline(1.3493e9, 'Color', [0 0.55 0], 'LineStyle', '--', 'LineWidth', 1.0);
grid on; box on;
xlim([10 1e10]); ylim([-210 10]);
xlabel('Frequency (Hz)', 'FontWeight', 'bold');
ylabel('Phase (deg)', 'FontWeight', 'bold');
legend([p1 p2], ...
    {'Unloaded: PM = 61.44^\circ (>= 60^\circ Spec)', ...
     'Loaded (4.74 k\Omega): PM = 61.87^\circ (>= 60^\circ Spec)'}, ...
    'Location', 'southwest');

exportgraphics(f1, fullfile(figDir, 'Fig1_Step2_OTA_OpenLoop_Bode.png'), 'Resolution', 300);
savefig(f1, fullfile(figDir, 'Fig1_Step2_OTA_OpenLoop_Bode.fig'));

%% ========================================================================
%  FIGURE 2 — Step 2: V3-Final OTA DC Output Swing (M5-M8 Saturation)
%  ========================================================================
sw = readtable(fullfile(rawDir, 'step2_ota_swing.csv'));

f2 = figure('Color', 'w', 'Position', [100 100 820 460]);
patch([-500 500 500 -500], [0.40 0.40 2.90 2.90], [0.85 0.96 0.85], ...
    'EdgeColor', 'none', 'FaceAlpha', 0.45); hold on;
hs1 = plot(sw.vin_diff_uV, sw.voutp_V, 'b-', 'LineWidth', 2.0);
hs2 = plot(sw.vin_diff_uV, sw.voutn_V, 'r-', 'LineWidth', 2.0);
hs3 = plot(sw.vin_diff_uV, sw.vout_cm_V, 'k-.', 'LineWidth', 1.4);
yline(1.65, 'k:', 'LineWidth', 0.9);
grid on; box on;
xlim([-500 500]); ylim([0 3.3]);
xlabel('Differential Input Voltage V_{in,diff} (\muV)', 'FontWeight', 'bold');
ylabel('Output Voltage (V)', 'FontWeight', 'bold');
title('Step 2: V3-Final OTA DC Output Swing (0.323 V - 2.977 V = 2.654 V_{pp} SE / 5.308 V_{pp,diff})', 'FontWeight', 'bold');
legend([hs1 hs2 hs3], {'V_{out+}', 'V_{out-}', 'V_{out,cm} (Regulated \approx 1.650 V)'}, 'Location', 'east');

exportgraphics(f2, fullfile(figDir, 'Fig2_Step2_OTA_Output_Swing.png'), 'Resolution', 300);
savefig(f2, fullfile(figDir, 'Fig2_Step2_OTA_Output_Swing.fig'));

%% ========================================================================
%  FIGURE 3 — Step 2: Standalone V3-Final OTA Large-Signal Slew Rate
%  ========================================================================
sr_ota = readtable(fullfile(rawDir, 'step2_ota_slew.csv'));

f3 = figure('Color', 'w', 'Position', [110 90 860 560]);
subplot(2,1,1);
ho1 = plot(sr_ota.time_ns, sr_ota.vstep_V, 'k--', 'LineWidth', 1.3); hold on;
ho2 = plot(sr_ota.time_ns, sr_ota.vout_diff_V, 'b-', 'LineWidth', 2.0);
grid on; box on;
xlim([15 100]); ylim([-1.35 1.35]);
ylabel('V_{diff} (V)', 'FontWeight', 'bold');
title('Step 1 & 2: Standalone V3-Final OTA Slew Rate (Unity-Gain Diff Feedback, 2.0 V Step)', 'FontWeight', 'bold');
legend([ho1 ho2], {'Input Step V_{step} (\pm1.0 V, t_r = 0.2 ns)', ...
    'V_{out,diff}: SR^+ = 2463 V/\mus, SR^- = 2466 V/\mus (Spec >= 0.1 V/\mus)'}, ...
    'Location', 'south');

subplot(2,1,2);
ho3 = plot(sr_ota.time_ns, sr_ota.voutp_V, 'b-', 'LineWidth', 1.9); hold on;
ho4 = plot(sr_ota.time_ns, sr_ota.voutn_V, 'r-', 'LineWidth', 1.9);
yline(1.65, 'k:', 'LineWidth', 1.0);
grid on; box on;
xlim([15 100]); ylim([1.0 2.3]);
xlabel('Time (ns)', 'FontWeight', 'bold');
ylabel('V_{out} SE (V)', 'FontWeight', 'bold');
legend([ho3 ho4], {'V_{out+} (SE SR^+ = 1074 V/\mus, SR^- = 1841 V/\mus)', 'V_{out-}'}, ...
    'Location', 'north');

exportgraphics(f3, fullfile(figDir, 'Fig3_Step2_OTA_Standalone_SlewRate.png'), 'Resolution', 300);
savefig(f3, fullfile(figDir, 'Fig3_Step2_OTA_Standalone_SlewRate.fig'));

%% ========================================================================
%  FIGURE 4 — Step 3 (Bonus): CMFB Standalone & Closed-Loop STB Stability
%  ========================================================================
cm_sa  = readtable(fullfile(rawDir, 'step3_cmfb_standalone_bode.csv'));
cm_su  = readtable(fullfile(rawDir, 'step3_cmfb_stb_unloaded.csv'));
cm_sl  = readtable(fullfile(rawDir, 'step3_cmfb_stb_loaded.csv'));

f4 = figure('Color', 'w', 'Position', [70 80 1100 580]);
% Left Top: Standalone CMFB Magnitude
subplot(2,2,1);
hc1 = semilogx(cm_sa.freq_Hz, cm_sa.mag_dB, 'b-', 'LineWidth', 1.9); hold on;
yline(0, 'k:', 'LineWidth', 1.0);
xline(1e6, 'r--', 'LineWidth', 1.1);
grid on; box on;
xlim([10 1e7]); ylim([-45 16]);
ylabel('Magnitude (dB)', 'FontWeight', 'bold');
title('Standalone CMFB OTA (A_{v0} = 10.52 dB, GBW = 40.5 kHz < 1 MHz)', 'FontWeight', 'bold');
legend(hc1, {'CMFB OTA Standalone Gain'}, 'Location', 'southwest');

% Left Bottom: Standalone CMFB Phase
subplot(2,2,3);
hc2 = semilogx(cm_sa.freq_Hz, cm_sa.phase_deg, 'b-', 'LineWidth', 1.9); hold on;
yline(-120, 'k:', 'LineWidth', 1.0);
grid on; box on;
xlim([10 1e7]); ylim([-130 10]);
xlabel('Frequency (Hz)', 'FontWeight', 'bold');
ylabel('Phase (deg)', 'FontWeight', 'bold');
legend(hc2, {'Standalone PM = 107.3^\circ (> 60^\circ Spec)'}, 'Location', 'southwest');

% Right Top: Closed-Loop CMFB stb Loop Gain
subplot(2,2,2);
hs_u = semilogx(cm_su.freq_Hz, cm_su.mag_dB, 'b-', 'LineWidth', 1.9); hold on;
hs_l = semilogx(cm_sl.freq_Hz, cm_sl.mag_dB, 'r--', 'LineWidth', 1.7);
yline(0, 'k:', 'LineWidth', 1.0);
grid on; box on;
xlim([10 1e8]); ylim([-40 55]);
ylabel('Loop Gain |T_{CM}| (dB)', 'FontWeight', 'bold');
title('Closed-Loop CMFB Stability (stb): V_{out,cm} = 1.650 V', 'FontWeight', 'bold');
legend([hs_u hs_l], {'Unloaded (C_L = 200 fF): GM = 12.79 dB', ...
                     'Loaded (R_L = 4.74 k\Omega): GM = 15.77 dB'}, 'Location', 'southwest');

% Right Bottom: Closed-Loop CMFB stb Phase
subplot(2,2,4);
hp_u = semilogx(cm_su.freq_Hz, cm_su.phase_deg, 'b-', 'LineWidth', 1.9); hold on;
hp_l = semilogx(cm_sl.freq_Hz, cm_sl.phase_deg, 'r--', 'LineWidth', 1.7);
yline(-120, 'k:', 'LineWidth', 1.0);
yline(-180, 'r:', 'LineWidth', 1.0);
grid on; box on;
xlim([10 1e8]); ylim([-220 20]);
xlabel('Frequency (Hz)', 'FontWeight', 'bold');
ylabel('Loop Phase (deg)', 'FontWeight', 'bold');
legend([hp_u hp_l], {'Unloaded: PM = 86.50^\circ @ 1.19 MHz', ...
                     'Loaded: PM = 87.80^\circ @ 985 kHz'}, 'Location', 'southwest');

exportgraphics(f4, fullfile(figDir, 'Fig4_Step3_CMFB_Standalone_and_ClosedLoop_STB.png'), 'Resolution', 300);
savefig(f4, fullfile(figDir, 'Fig4_Step3_CMFB_Standalone_and_ClosedLoop_STB.fig'));

%% ========================================================================
%  FIGURE 5 — Step 5: Complete 2-Stage VGA AC Response (With vs Without C2)
%  ========================================================================
vw = readtable(fullfile(rawDir, 'step5_vga_withC2_all5.csv'));
vn = readtable(fullfile(rawDir, 'step5_vga_noC2_all5.csv'));
cols = lines(5);

f5 = figure('Color', 'w', 'Position', [70 100 1120 470]);
subplot(1,2,1);
hw = gobjects(5,1);
hw(1) = semilogx(vw.freq_Hz, vw.G60_dB, 'Color', cols(1,:), 'LineWidth', 1.9); hold on;
hw(2) = semilogx(vw.freq_Hz, vw.G50_dB, 'Color', cols(2,:), 'LineWidth', 1.9);
hw(3) = semilogx(vw.freq_Hz, vw.G40_dB, 'Color', cols(3,:), 'LineWidth', 1.9);
hw(4) = semilogx(vw.freq_Hz, vw.G30_dB, 'Color', cols(4,:), 'LineWidth', 1.9);
hw(5) = semilogx(vw.freq_Hz, vw.G20_dB, 'Color', cols(5,:), 'LineWidth', 1.9);
xline(20e6, 'k--', 'LineWidth', 1.1);
grid on; box on;
xlim([1e3 5e8]); ylim([-10 68]);
xlabel('Frequency (Hz)', 'FontWeight', 'bold');
ylabel('Closed-Loop Gain (dB)', 'FontWeight', 'bold');
title('Complete 2-Stage VGA WITH C_2 = 27.8 fF (3.61 \mum)', 'FontWeight', 'bold');
legend(hw, ...
    {'60 dB: 59.92 dB (-0.89%), BW = 20.00 MHz, 0.00 dB pk', ...
     '50 dB: 49.95 dB (-0.54%), BW = 26.87 MHz', ...
     '40 dB: 39.98 dB (-0.27%), BW = 32.79 MHz', ...
     '30 dB: 29.99 dB (-0.16%), BW = 34.75 MHz', ...
     '20 dB: 20.00 dB (-0.06%), BW = 36.39 MHz'}, 'Location', 'southwest');

subplot(1,2,2);
hn = gobjects(5,1);
hn(1) = semilogx(vn.freq_Hz, vn.G60_dB, 'Color', cols(1,:), 'LineWidth', 1.9); hold on;
hn(2) = semilogx(vn.freq_Hz, vn.G50_dB, 'Color', cols(2,:), 'LineWidth', 1.9);
hn(3) = semilogx(vn.freq_Hz, vn.G40_dB, 'Color', cols(3,:), 'LineWidth', 1.9);
hn(4) = semilogx(vn.freq_Hz, vn.G30_dB, 'Color', cols(4,:), 'LineWidth', 1.9);
hn(5) = semilogx(vn.freq_Hz, vn.G20_dB, 'Color', cols(5,:), 'LineWidth', 1.9);
xline(20e6, 'k--', 'LineWidth', 1.1);
grid on; box on;
xlim([1e3 5e8]); ylim([-10 68]);
xlabel('Frequency (Hz)', 'FontWeight', 'bold');
ylabel('Closed-Loop Gain (dB)', 'FontWeight', 'bold');
title('Complete 2-Stage VGA WITHOUT C_2 (Severe Peaking)', 'FontWeight', 'bold');
legend(hn, ...
    {'60 dB (+5.99 dB pk)', ...
     '50 dB (+13.61 dB pk)', ...
     '40 dB (+21.99 dB pk)', ...
     '30 dB (+28.80 dB pk)', ...
     '20 dB (+35.50 dB pk)'}, 'Location', 'southwest');

exportgraphics(f5, fullfile(figDir, 'Fig5_Step5_VGA_With_vs_Without_C2.png'), 'Resolution', 300);
savefig(f5, fullfile(figDir, 'Fig5_Step5_VGA_With_vs_Without_C2.fig'));

%% ========================================================================
%  FIGURE 6 — Step 6: Input Step 0.1 V (t_r = 1 us) Output Time Response
%  ========================================================================
s20 = readtable(fullfile(rawDir, 'step6_vga_step_20dB.csv'));
s30 = readtable(fullfile(rawDir, 'step6_vga_step_30dB.csv'));
s40 = readtable(fullfile(rawDir, 'step6_vga_step_40dB_sat.csv'));
s60 = readtable(fullfile(rawDir, 'step6_vga_step_60dB_2mV.csv'));

f6 = figure('Color', 'w', 'Position', [60 60 1120 620]);

subplot(2,2,1);
h6a1 = plot(s20.time_us, s20.vin_diff_V * 10, 'k--', 'LineWidth', 1.3); hold on;
h6a2 = plot(s20.time_us, s20.vout_diff_V, 'b-', 'LineWidth', 2.0);
grid on; box on;
xlim([0 8]); ylim([-0.15 1.48]);
xlabel('Time (\mus)', 'FontWeight', 'bold');
ylabel('V_{out,diff} (V)', 'FontWeight', 'bold');
title('20 dB: 0.1 V Input Step (t_r = 1 \mus) \rightarrow 0.999 V Out', 'FontWeight', 'bold');
legend([h6a1 h6a2], {'Ideal 10 \times V_{in}', 'Sim V_{out,diff} (OS = 0.25%, 1.00 V/\mus)'}, 'Location', 'north');

subplot(2,2,2);
h6b1 = plot(s30.time_us, s30.vin_diff_V * 31.6228, 'k--', 'LineWidth', 1.3); hold on;
h6b2 = plot(s30.time_us, s30.vout_diff_V, 'r-', 'LineWidth', 2.0);
grid on; box on;
xlim([0 8]); ylim([-2.0 2.75]);
xlabel('Time (\mus)', 'FontWeight', 'bold');
ylabel('V_{out,diff} (V)', 'FontWeight', 'bold');
title('30 dB: 0.1 V Sym Step (t_r = 1 \mus) \rightarrow 3.157 V_{pp} Swing', 'FontWeight', 'bold');
legend([h6b1 h6b2], {'Ideal 31.62 \times V_{in}', 'Sim V_{out,diff} (OS = 0.25%, 3.16 V/\mus)'}, 'Location', 'north');

subplot(2,2,3);
h6c1 = plot(s40.time_us, s40.vout_diff_V, 'Color', [0.85 0.33 0.10], 'LineWidth', 2.0); hold on;
h6c2 = plot(s40.time_us, s40.voutp_V, 'b--', 'LineWidth', 1.3);
h6c3 = plot(s40.time_us, s40.voutn_V, 'm--', 'LineWidth', 1.3);
grid on; box on;
xlim([0 8]); ylim([-0.2 4.6]);
xlabel('Time (\mus)', 'FontWeight', 'bold');
ylabel('Voltage (V)', 'FontWeight', 'bold');
title('40 dB: 0.1 V Input Step (t_r = 1 \mus) — Rail Saturation & Recovery', 'FontWeight', 'bold');
legend([h6c1 h6c2 h6c3], {'V_{out,diff} (Clamps @ 3.27 V, 9.74 V/\mus)', 'V_{out+}', 'V_{out-}'}, 'Location', 'north', 'NumColumns', 2);

subplot(2,2,4);
h6d1 = plot(s60.time_us, s60.vin_diff_V * 1000, 'k--', 'LineWidth', 1.3); hold on;
h6d2 = plot(s60.time_us, s60.vout_diff_V, 'Color', [0 0.55 0], 'LineWidth', 2.0);
h6d3 = plot(s60.time_us, s60.vout_cm_V, 'b-.', 'LineWidth', 1.3);
grid on; box on;
xlim([0 8]); ylim([-0.15 2.95]);
xlabel('Time (\mus)', 'FontWeight', 'bold');
ylabel('Voltage (V)', 'FontWeight', 'bold');
title('60 dB (Max Gain): 2 mV Step (t_r = 1 \mus) \rightarrow 1.980 V Linear Out', 'FontWeight', 'bold');
legend([h6d1 h6d2 h6d3], {'Ideal 1000 \times V_{in}', 'Sim V_{out,diff} (OS = 0.05%)', 'V_{out,cm} \approx 1.65 V'}, 'Location', 'north', 'NumColumns', 2);

exportgraphics(f6, fullfile(figDir, 'Fig6_Step6_VGA_Step_Response_0p1V_1us.png'), 'Resolution', 300);
savefig(f6, fullfile(figDir, 'Fig6_Step6_VGA_Step_Response_0p1V_1us.fig'));

%% ========================================================================
%  FIGURE 7 — Total 2-Stage Closed-Loop VGA Large-Signal Slew Rate
%  ========================================================================
ts20 = readtable(fullfile(rawDir, 'step6_vga_total_slew_20dB.csv'));
ts60 = readtable(fullfile(rawDir, 'step6_vga_total_slew_60dB.csv'));

f7 = figure('Color', 'w', 'Position', [90 80 920 620]);
subplot(2,1,1);
h7a1 = plot(ts20.time_ns, ts20.vin_diff_V * 10, 'k--', 'LineWidth', 1.2); hold on;
h7a2 = plot(ts20.time_ns, ts20.vmid_diff_V, 'Color', [0.4 0.4 0.4], 'LineStyle', '-.', 'LineWidth', 1.4);
h7a3 = plot(ts20.time_ns, ts20.vout_diff_V, 'b-', 'LineWidth', 2.0);
grid on; box on;
xlim([10 155]); ylim([-2.15 2.55]);
ylabel({'20 dB VGA', 'V_{diff} (V)'}, 'Rotation', 0, ...
    'HorizontalAlignment', 'right', 'VerticalAlignment', 'middle', 'FontWeight', 'bold');
pos = get(gca, 'Position'); set(gca, 'Position', [0.16 pos(2) 0.80 pos(4)]);
title('Total 2-Stage Closed-Loop VGA Slew Rate (Fast 0.5 ns Step \rightarrow 2.50 V_{pp,diff} Swing)', 'FontWeight', 'bold');
legend([h7a1 h7a2 h7a3], {'Ideal 10 \times V_{in} (t_r = 0.5 ns)', ...
    'Stage-1 Output V_{mid,diff}', ...
    'Total VGA V_{out,diff}: SR^+ = 201.6 V/\mus, SR^- = 200.5 V/\mus (SE: 101 V/\mus)'}, ...
    'Location', 'north');

subplot(2,1,2);
h7b1 = plot(ts60.time_ns, ts60.vin_diff_V * 1000, 'k--', 'LineWidth', 1.2); hold on;
h7b2 = plot(ts60.time_ns, ts60.vout_diff_V, 'r-', 'LineWidth', 2.0);
h7b3 = plot(ts60.time_ns, ts60.voutp_V - 1.65, 'b-.', 'LineWidth', 1.3);
grid on; box on;
xlim([10 155]); ylim([-1.65 2.45]);
xlabel('Time (ns)', 'FontWeight', 'bold');
ylabel({'60 dB VGA', 'Voltage (V)'}, 'Rotation', 0, ...
    'HorizontalAlignment', 'right', 'VerticalAlignment', 'middle', 'FontWeight', 'bold');
pos = get(gca, 'Position'); set(gca, 'Position', [0.16 pos(2) 0.80 pos(4)]);
legend([h7b1 h7b2 h7b3], {'Ideal 1000 \times V_{in} (t_r = 0.5 ns)', ...
    'Total VGA V_{out,diff}: SR^+ = 113.7 V/\mus, SR^- = 113.7 V/\mus (t_r = 17.4 ns)', ...
    'Single-Ended (V_{out+} - V_{CM}): SR = 57.6 V/\mus (BW-Limited, >1100\times Spec)'}, ...
    'Location', 'north');

exportgraphics(f7, fullfile(figDir, 'Fig7_Step6_Total_VGA_SlewRate.png'), 'Resolution', 300);
savefig(f7, fullfile(figDir, 'Fig7_Step6_Total_VGA_SlewRate.fig'));

%% ========================================================================
%  FIGURE 8 — Linearity & THD Verification (< 1% Spec across 20-60 dB)
%  ========================================================================
thd = readtable(fullfile(rawDir, 'step6_vga_thd_summary.csv'));
fft_h = readtable(fullfile(rawDir, 'step6_vga_fft_harmonics.csv'));

f8 = figure('Color', 'w', 'Position', [80 100 1080 460]);

subplot(1,2,1);
% Plot harmonics 1..9 MHz (clip floor at -150 dBc for readable axis)
h_idx = fft_h.harmonic_n(1:9);
h20 = max(fft_h.H_20dB_dBc(1:9), -145);
h40 = max(fft_h.H_40dB_dBc(1:9), -145);
h60 = max(fft_h.H_60dB_dBc(1:9), -145);
hb = bar(h_idx, [h20 h40 h60], 'grouped', 'BaseValue', -150); hold on;
hb(1).FaceColor = [0.20 0.45 0.85];
hb(2).FaceColor = [0.15 0.65 0.35];
hb(3).FaceColor = [0.85 0.25 0.20];
yline(-40, 'r--', 'LineWidth', 1.4);
grid on; box on;
xticks(1:9); xlim([0.4 9.6]); ylim([-150 10]);
xlabel('Harmonic Order (f_{fund} = 1 MHz)', 'FontWeight', 'bold');
ylabel('Relative Amplitude (dBc)', 'FontWeight', 'bold');
title('Output Harmonic Spectrum (2.0 V_{pp,diff} @ 1 MHz)', 'FontWeight', 'bold');
legend(hb, {'20 dB (HD3 = -82.7 dBc)', '40 dB (HD3 = -82.1 dBc)', '60 dB (HD3 = -78.7 dBc)'}, ...
    'Location', 'northeast');
text(5.2, -33, '1% Spec Limit (-40 dBc)', 'Color', [0.8 0 0], 'FontWeight', 'bold');

subplot(1,2,2);
htb = bar(1:3, thd.THD_pct, 0.55, 'FaceColor', [0.18 0.48 0.78]); hold on;
yline(1.0, 'r--', 'LineWidth', 1.5);
grid on; box on;
set(gca, 'YScale', 'log');
xticks(1:3); xticklabels({'20 dB', '40 dB', '60 dB'});
ylim([1e-3 2.5]);
xlabel('VGA Gain Setting', 'FontWeight', 'bold');
ylabel('Total Harmonic Distortion — THD (%)', 'FontWeight', 'bold');
title('VGA Linearity Across Gain Settings (86\times - 135\times Margin)', 'FontWeight', 'bold');
for i = 1:3
    text(i, thd.THD_pct(i)*1.35, sprintf('%.4f%%', thd.THD_pct(i)), ...
        'HorizontalAlignment', 'center', 'FontWeight', 'bold', 'FontSize', 9.5);
end
text(2.0, 1.35, 'Project Spec: THD < 1.0%', 'HorizontalAlignment', 'center', ...
    'Color', [0.8 0 0], 'FontWeight', 'bold');

exportgraphics(f8, fullfile(figDir, 'Fig8_Step6_VGA_Linearity_THD.png'), 'Resolution', 300);
savefig(f8, fullfile(figDir, 'Fig8_Step6_VGA_Linearity_THD.fig'));

fprintf('\nALL 8 V3-FINAL 300-DPI PNG + .fig REPORT FIGURES SAVED TO:\n  %s\n', figDir);
