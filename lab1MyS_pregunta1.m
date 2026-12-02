
clear;
clc;
close all;

%% 1. Representacion en espacio de estados

A = [0 1; -5 -2];
B = [0; 10];
C = [1 0];
D = 0;

% Creacion del sistema
sys = ss(A, B, C, D);

% Condiciones iniciales
x0 = [-2; 4];

% Vector de tiempo
t = (0:0.01:10)';

%% 2. Simulaciones numericas

% Respuesta de entrada cero (RENC)
y_renc_num = initial(sys, x0, t);

% Respuesta de estado cero (RESC)
y_resc_num = step(sys, t);

% Respuesta total mediante lsim
u = ones(size(t));
y_total_num = lsim(sys, u, t, x0);

%% 3. Respuestas analiticas

% RENC obtenida a mano
y_renc_teo = -2*exp(-t).*cos(2*t) ...
    + exp(-t).*sin(2*t);

% RESC obtenida a mano
y_resc_teo = 2 - 2*exp(-t).*cos(2*t) ...
    - exp(-t).*sin(2*t);

% Respuesta total obtenida a mano
y_total_teo = 2 - 4*exp(-t).*cos(2*t);

%% 4. Grafico comparativo RENC

figure;

plot(t, y_renc_teo, 'b-', 'LineWidth', 2);
hold on;
plot(t, y_renc_num, 'r--', 'LineWidth', 1.5);

title('Respuesta de Entrada Cero (RENC)');
xlabel('Tiempo [s]');
ylabel('Desviacion angular y(t)');
legend('Respuesta teorica', 'Respuesta numerica');
grid on;
hold off;

%% 5. Grafico comparativo RESC

figure;

plot(t, y_resc_teo, 'b-', 'LineWidth', 2);
hold on;
plot(t, y_resc_num, 'r--', 'LineWidth', 1.5);

title('Respuesta de Estado Cero (RESC)');
xlabel('Tiempo [s]');
ylabel('Desviacion angular y(t)');
legend('Respuesta teorica', 'Respuesta numerica');
grid on;
hold off;

%% 6. Grafico comparativo respuesta total

figure;

plot(t, y_total_teo, 'b-', 'LineWidth', 2);
hold on;
plot(t, y_total_num, 'r--', 'LineWidth', 1.5);

title('Respuesta Total');
xlabel('Tiempo [s]');
ylabel('Desviacion angular y(t)');
legend('Respuesta teorica', 'Respuesta numerica');
grid on;
hold off;
