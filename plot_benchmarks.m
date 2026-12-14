clear; clc; close all;

% Phase 1: DPT results from LTspice log (800V, ~15A, 25C)
% [Eon, Eoff] in mJ
e_si  = [1.9212, 0.2127];
e_sic = [0.1504, 0.0355];

etot_si  = sum(e_si);
etot_sic = sum(e_sic);

% per-FET switching loss at 100kHz and 250kHz (mJ * kHz = W)
f_khz   = [100; 250];
psw_si  = etot_si  * f_khz;
psw_sic = etot_sic * f_khz;

% Phase 2: 5kW full-bridge results from LTspice log (100kHz, 65C)
pin_si  = 5880.98;  pout_si  = 5718.00;  pfet_si  = 72.62;
pin_sic = 5052.05;  pout_sic = 4961.42;  pfet_sic = 7.08;

ploss_si  = pin_si - pout_si;
ploss_sic = pin_sic - pout_sic;

pother_si  = ploss_si - pfet_si;
pother_sic = ploss_sic - pfet_sic;

eff_si  = (pout_si / pin_si) * 100;
eff_sic = (pout_sic / pin_sic) * 100;

% waste heat scaled to a 1 MW rack (kW)
mw_si  = 1000 * (pin_si/pout_si - 1);
mw_sic = 1000 * (pin_sic/pout_sic - 1);

% Fig 1 line:
figure('Theme','light','Position',[100 100 1000 420]);

subplot(1,2,1);
b1 = bar([e_si; e_sic], 0.5, 'stacked');
b1(1).FaceColor = [0.85 0.33 0.1];
b1(2).FaceColor = [0.15 0.4 0.7];
xticks(1:2); xticklabels({'950V Si', '1200V SiC'});
ylabel('Switching Energy (mJ)');
title('Switching Energy per Cycle');
legend('E_{on}', 'E_{off}', 'Location', 'northeast');
ylim([0 2.5]); grid on; box off;

text(1, etot_si + 0.08, sprintf('%.2f mJ', etot_si), ...
    'HorizontalAlignment','center','FontWeight','bold');
text(2, etot_sic + 0.08, sprintf('%.2f mJ (%.1fx lower)', etot_sic, etot_si/etot_sic), ...
    'HorizontalAlignment','center','FontWeight','bold');

subplot(1,2,2);
b2 = bar([psw_si, psw_sic], 0.65);
b2(1).FaceColor = [0.85 0.33 0.1];
b2(2).FaceColor = [0.0 0.55 0.5];
xticks(1:2); xticklabels({'100 kHz', '250 kHz'});
ylabel('Switching Loss per FET (W)');
title('Switching Loss vs. Frequency');
legend('IPW95R060PFD7 (Si)', 'IMZA120R040M1H (SiC)', 'Location', 'northwest');
ylim([0 610]); grid on; box off;

for k = 1:2
    text(b2(k).XEndPoints, b2(k).YEndPoints + 16, ...
        compose('%.1f W', b2(k).YEndPoints), ...
        'HorizontalAlignment','center','FontSize',9,'FontWeight','bold');
end

sgtitle('Double-Pulse Test: 950V Si vs 1200V SiC (800V, 15A, 25\circC)');
exportgraphics(gcf, 'images/chart_dpt_switching.png', 'Resolution', 300);

% Fig 2 line:
figure('Theme','light','Position',[140 140 1000 420]);

subplot(1,2,1);
b3 = bar([pfet_si pother_si; pfet_sic pother_sic], 0.5, 'stacked');
b3(1).FaceColor = [0.85 0.33 0.1];
b3(2).FaceColor = [0.65 0.65 0.65];
xticks(1:2); xticklabels({sprintf('Si (%.2f%%)', eff_si), sprintf('SiC (%.2f%%)', eff_sic)});
ylabel('Power Loss (W)');
title('5 kW Converter Loss Split');
legend('Primary 4 FETs', 'Xfmr & Rectifier', 'Location', 'northeast');
ylim([0 195]); grid on; box off;

text(1, ploss_si + 6, sprintf('%.1f W', ploss_si), ...
    'HorizontalAlignment','center','FontWeight','bold');
text(2, ploss_sic + 6, sprintf('%.1f W', ploss_sic), ...
    'HorizontalAlignment','center','FontWeight','bold');

subplot(1,2,2);
b4 = bar([mw_si mw_sic], 0.45);
b4.FaceColor = 'flat';
b4.CData = [0.85 0.33 0.1; 0.0 0.55 0.5];
xticks(1:2); xticklabels({'950V Si', '1200V SiC'});
ylabel('Waste Heat per 1 MW Load (kW)');
title('1 MW Rack Cooling Load');
ylim([0 35]); grid on; box off;

drop_pct = (1 - mw_sic/mw_si) * 100;
text(1, mw_si + 1.1, sprintf('%.1f kW', mw_si), ...
    'HorizontalAlignment','center','FontWeight','bold');
text(2, mw_sic + 1.1, sprintf('%.1f kW (-%.0f%%)', mw_sic, drop_pct), ...
    'HorizontalAlignment','center','FontWeight','bold');

sgtitle('800V to 48V Full-Bridge Converter Losses (100 kHz, 65\circC)');
exportgraphics(gcf, 'images/chart_converter_losses.png', 'Resolution', 300);