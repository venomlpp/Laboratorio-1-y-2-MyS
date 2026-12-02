%% Pregunta 2: Modelo de Estados en Estanques
clear; clc; close all;

% 1. Parámetros físicos del sistema
A1  = 2.0;  % Área Estanque 1 [m^2]
A2  = 1.0;  % Área Estanque 2 [m^2]
R12 = 2.0;  % Resistencia hidráulica de interconexión [s/m^2]
Rs1 = 2.0;  % Resistencia hidráulica de descarga Estanque 1 [s/m^2]
Rs2 = 2.0;  % Resistencia hidráulica de descarga Estanque 2 [s/m^2]

% 2. Matrices del Modelo en Espacio de Estados
A = [-(1/A1)*(1/Rs1 + 1/R12),  1/(A1*R12);
    1/(A2*R12),             -(1/A2)*(1/R12 + 1/Rs2)];

B = [1/A1;
    0];

C = [1, 0;
    0, 1];

D = [0;
    0];

% Creación del objeto sistema en espacio de estados (SLI)
sys = ss(A, B, C, D);

% Vector de tiempo común para todas las simulaciones (0 <= t <= 25 [s])
t = 0:0.01:25;

% 3. Simulación 1: Respuesta al Escalón u(t) = 1 [m^3/s]
opt_step = stepDataOptions('StepAmplitude', 1);
[y_step, t_step] = step(sys, t, opt_step);

figure('Name', 'Respuesta al Escalon');
plot(t_step, y_step(:,1), 'b-', 'LineWidth', 1.8); hold on;
plot(t_step, y_step(:,2), 'r--', 'LineWidth', 1.8);
grid on;
title('Respuesta al Escalón Unitario (u(t) = 1 [m^3/s])');
xlabel('Tiempo [s]');
ylabel('Nivel de líquido [m]');
legend('Estanque 1: h_1(t)', 'Estanque 2: h_2(t)', 'Location', 'southeast');

% 4. Simulación 2: Respuesta al Impulso (Purga repentina)
[y_imp, t_imp] = impulse(sys, t);

figure('Name', 'Respuesta al Impulso');
plot(t_imp, y_imp(:,1), 'b-', 'LineWidth', 1.8); hold on;
plot(t_imp, y_imp(:,2), 'r--', 'LineWidth', 1.8);
grid on;
title('Respuesta al Impulso (Purga Repentina)');
xlabel('Tiempo [s]');
ylabel('Nivel de líquido [m]');
legend('Estanque 1: h_1(t)', 'Estanque 2: h_2(t)', 'Location', 'northeast');

% 5. Simulación 3: Respuesta ante régimen variable u(t) = 2*sin(0.4t) + 2.5
u_var = 2*sin(0.4*t) + 2.5;
[y_var, t_var] = lsim(sys, u_var, t);

figure('Name', 'Respuesta ante Entrada Variable');
yyaxis left
plot(t_var, y_var(:,1), 'b-', 'LineWidth', 1.8); hold on;
plot(t_var, y_var(:,2), 'r--', 'LineWidth', 1.8);
ylabel('Nivel de líquido [m]');

yyaxis right
plot(t_var, u_var, 'k:', 'LineWidth', 1.4);
ylabel('Caudal de entrada u(t) [m^3/s]');

grid on;
title('Simulación Temporal ante Régimen Variable (0 \leq t \leq 25 [s])');
xlabel('Tiempo [s]');
legend('Estanque 1: h_1(t)', 'Estanque 2: h_2(t)', 'Entrada: u(t)', 'Location', 'best');

%% ========================================================================
%  6. Análisis de Sensibilidad Hidráulica (Figuras 4 y 5)
%  ========================================================================

% Vector de tiempo extendido para apreciar bien el nuevo tiempo de establecimiento
t_sens = 0:0.01:40;

% Referencia: Sistema nominal (R12 = 2, Rs1 = 2, Rs2 = 2)
[y_nom, ~] = step(sys, t_sens, opt_step);

% -------------------------------------------------------------------------
% FIGURA 4: Efecto de incrementar las resistencias de descarga (Rs1, Rs2)
% -------------------------------------------------------------------------
Rs1_alto = 4.0;  % Se duplican las resistencias de descarga [s/m^2]
Rs2_alto = 4.0;

A_Rs = [-(1/A1)*(1/Rs1_alto + 1/R12),  1/(A1*R12);
    1/(A2*R12),                  -(1/A2)*(1/R12 + 1/Rs2_alto)];
sys_Rs = ss(A_Rs, B, C, D);
[y_Rs, ~] = step(sys_Rs, t_sens, opt_step);

% Cálculo de tiempos de establecimiento (criterio del 2%)
info_nom = stepinfo(y_nom, t_sens);
info_Rs  = stepinfo(y_Rs,  t_sens);

fig4 = figure('Name', 'Sensibilidad: Aumento de Resistencias de Descarga');
theme(fig4, "dark");

% Curvas nominales (punteadas) vs. Rs aumentado (continuas)
plot(t_sens, y_nom(:,1), '--', 'Color', [0.30 0.75 0.93], 'LineWidth', 1.4); hold on;
plot(t_sens, y_nom(:,2), '--', 'Color', [1.00 0.45 0.45], 'LineWidth', 1.4);
plot(t_sens, y_Rs(:,1),  '-',  'Color', [0.30 0.75 0.93], 'LineWidth', 2.0);
plot(t_sens, y_Rs(:,2),  '-',  'Color', [1.00 0.45 0.45], 'LineWidth', 2.0);

% Marcadores verticales de tiempo de establecimiento para h1
xline(info_nom(1).SettlingTime, ':', 'Color', [0.7 0.7 0.7], ...
    'Label', sprintf('t_s nom = %.1f s', info_nom(1).SettlingTime), ...
    'LabelVerticalAlignment', 'bottom', 'HandleVisibility', 'off');
xline(info_Rs(1).SettlingTime, ':', 'Color', [0.95 0.85 0.30], ...
    'Label', sprintf('t_s (R_s alto) = %.1f s', info_Rs(1).SettlingTime), ...
    'LabelVerticalAlignment', 'bottom', 'HandleVisibility', 'off');

grid on;
title('Efecto del Incremento en Resistencias de Descarga (R_{s1}, R_{s2}: 2 \rightarrow 4 [s/m^2])');
xlabel('Tiempo [s]');
ylabel('Nivel de líquido [m]');
legend('h_1(t) Nominal (R_s = 2)', ...
    'h_2(t) Nominal (R_s = 2)', ...
    'h_1(t) Aumentado (R_s = 4)', ...
    'h_2(t) Aumentado (R_s = 4)', ...
    'Location', 'southeast');

% Exportar en alta resolución conservando el modo oscuro
exportgraphics(fig4, 'figura4_resistencias_descarga.png', 'BackgroundColor', 'current', 'Resolution', 300);

% -------------------------------------------------------------------------
% FIGURA 5: Efecto de disminuir la resistencia de interconexión (R12)
% -------------------------------------------------------------------------
R12_bajo = 0.5;  % Se reduce R12 a una cuarta parte [s/m^2]

A_R12 = [-(1/A1)*(1/Rs1 + 1/R12_bajo),  1/(A1*R12_bajo);
    1/(A2*R12_bajo),             -(1/A2)*(1/R12_bajo + 1/Rs2)];
sys_R12 = ss(A_R12, B, C, D);

t_r12 = 0:0.01:25;
[y_nom25, ~] = step(sys,     t_r12, opt_step);
[y_R12,   ~] = step(sys_R12, t_r12, opt_step);

fig5 = figure('Name', 'Sensibilidad: Disminucion de Resistencia de Interconexion');
theme(fig5, "dark");

% Curvas nominales (punteadas) vs. R12 reducido (continuas)
plot(t_r12, y_nom25(:,1), '--', 'Color', [0.30 0.75 0.93], 'LineWidth', 1.4); hold on;
plot(t_r12, y_nom25(:,2), '--', 'Color', [1.00 0.45 0.45], 'LineWidth', 1.4);
plot(t_r12, y_R12(:,1),   '-',  'Color', [0.30 0.75 0.93], 'LineWidth', 2.0);
plot(t_r12, y_R12(:,2),   '-',  'Color', [1.00 0.45 0.45], 'LineWidth', 2.0);

grid on;
title('Efecto de Disminuir la Resistencia de Interconexión (R_{12}: 2 \rightarrow 0.5 [s/m^2])');
xlabel('Tiempo [s]');
ylabel('Nivel de líquido [m]');
legend('h_1(t) Nominal (R_{12} = 2)', ...
    'h_2(t) Nominal (R_{12} = 2)', ...
    'h_1(t) Reducido (R_{12} = 0.5)', ...
    'h_2(t) Reducido (R_{12} = 0.5)', ...
    'Location', 'southeast');

% Exportar en alta resolución conservando el modo oscuro
exportgraphics(fig5, 'figura5_resistencia_interconexion.png', 'BackgroundColor', 'current', 'Resolution', 300);

% -------------------------------------------------------------------------
% Resumen numérico en consola para citar en el análisis del informe
% -------------------------------------------------------------------------
fprintf('\n--- RESUMEN COMPARATIVO (Escalón u = 1 [m^3/s]) ---\n');
fprintf('Nominal (Rs=2, R12=2)  : h1_ss = %.2f m | h2_ss = %.2f m | dh = %.2f m | ts(h1) = %.2f s\n', ...
    y_nom(end,1), y_nom(end,2), y_nom(end,1)-y_nom(end,2), info_nom(1).SettlingTime);
fprintf('Rs alto (Rs=4, R12=2)  : h1_ss = %.2f m | h2_ss = %.2f m | dh = %.2f m | ts(h1) = %.2f s\n', ...
    y_Rs(end,1),  y_Rs(end,2),  y_Rs(end,1)-y_Rs(end,2),   info_Rs(1).SettlingTime);
fprintf('R12 bajo (Rs=2, R12=0.5): h1_ss = %.2f m | h2_ss = %.2f m | dh = %.2f m\n', ...
    y_R12(end,1), y_R12(end,2), y_R12(end,1)-y_R12(end,2));