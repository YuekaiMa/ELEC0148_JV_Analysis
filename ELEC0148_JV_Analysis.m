%% -------------------------------------------------------
% ELEC0148 – Perovskite Solar Cell JV Analysis (Final Version)
% Complete script: reads Excel, plots all JV curves, extracts PV parameters
% -------------------------------------------------------

clear; close all; clc;

%% ===== 1. Load Excel Data =====
opts = detectImportOptions('XLSX Data File.xlsx','VariableNamingRule','preserve');
T = readtable('XLSX Data File.xlsx', opts);

area_cm2 = 0.045;   % Device area (cm^2)

% There are 12 JV curves in the sheet, arranged as:
% Voltage_V , MeasuredCurrent_A , Var , Var , Voltage_V_1 , MeasuredCurrent_A_1 , Var , Var , ... etc.

vCols = 1:4: (4*12 - 3);   % Voltage columns (1,5,9,...)
iCols = 2:4: (4*12 - 2);   % Current columns (2,6,10,...)

% Corresponding light intensities:
allIntensities = [1 3 10 16 25 32 40 50 63 79 93 100];

%% ===== 2. Plot all JV curves (Correct Orientation, J < 0) =====
figure; hold on;
colors = lines(length(vCols));

for k = 1:length(vCols)

    V = T{:, vCols(k)};
    I = T{:, iCols(k)};  % Keep negative ISC
    
    mask = ~isnan(V) & ~isnan(I);
    V = V(mask);
    I = I(mask);

    J = I/area_cm2 * 1000;   % mA/cm^2, negative
    
    plot(V, J, 'LineWidth', 1.1, 'Color', colors(k,:));
end

xlabel('Voltage (V)');
ylabel('Current density (mA/cm^2)');
title('JV Curves at Different Light Intensities');
grid on;
legend(strcat(string(allIntensities), '%'), 'Location', 'SouthWest');

%% ===== 3. Extract PV parameters for 100%, 50%, 10% =====
target = [10 50 100];
Pin_values = [10 50 100];   % mW/cm^2 according to lab brief

results = table();
rowIndex = 1;

for k = 1:length(allIntensities)
    
    if ismember(allIntensities(k), target)
        
        V = T{:, vCols(k)};
        I = T{:, iCols(k)};
        
        mask = ~isnan(V) & ~isnan(I);
        V = V(mask);
        I = I(mask);
        
        % Compute J
        J = I/area_cm2 * 1000;   % mA/cm^2 (negative)
        
        % === ISC ===
        [~, idx0] = min(abs(V));
        Isc = I(idx0);   % A (negative)
        Jsc = J(idx0);   % mA/cm^2
        
        % === VOC ===
        [~, idxVoc] = min(abs(I));
        Voc = V(idxVoc);

        % === Maximum Power Point (correct sign: P negative in 4th quadrant) ===
        P = V .* I;
        [~, idxPmp] = min(P);  % Most negative power = highest output
        Vmp = V(idxPmp);
        Imp = I(idxPmp);
        Pmp = -P(idxPmp);  % Make positive for power output
        
        % === Fill Factor ===
        FF = Pmp / (Voc * Isc * -1);  % denominator negative, multiply by -1
        
        % === Efficiency ===
        Pin_total = Pin_values(target == allIntensities(k)) * area_cm2; % mW/cm^2 → mW
        Eta = (Pmp*1000) / Pin_total * 100;  % Convert W→mW
        
        % === Store result ===
        results(rowIndex,:) = table(allIntensities(k), Voc, Jsc, Vmp, Imp, FF, Eta);
        rowIndex = rowIndex + 1;
    end
end

results.Properties.VariableNames = ...
    {'Intensity_percent','Voc_V','Jsc_mAcm2','Vmp_V','Imp_A','FF','Efficiency_percent'};

disp('===== Extracted PV Parameters =====');
disp(results);
