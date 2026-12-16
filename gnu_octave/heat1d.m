1;  % файл-скрипт, не функция

function [x, T] = solve_heat(L, N, T_left, T_right, T_init_fun, t_end, rho, c, lambda)
  % L         - длина стержня, м
  % N         - число узлов сетки
  % T_left    - температура на левой границе
  % T_right   - температура на правой границе
  % T_init_fun- функция начального распределения T(x)
  % t_end     - время наблюдения, с
  % rho,c,lambda - физические параметры материала

  h = L / (N - 1);                 % шаг по пространству
  x = linspace(0, L, N)';          % сетка

  % Условие устойчивости явной схемы
  tau_max = rho * c * h^2 / (2 * lambda);
  tau = 0.9 * tau_max;             % берём с запасом
  nt = ceil(t_end / tau);          % число шагов по времени
  tau = t_end / nt;                % корректируем шаг

  r = lambda * tau / (rho * c * h^2);  % безразмерный коэффициент

  % Начальное условие
  T = T_init_fun(x);

  % Граничные условия
  T(1) = T_left;
  T(end) = T_right;

  T_next = T;

  % Основной цикл по времени
  for n = 1:nt
    for i = 2:N-1
      T_next(i) = T(i) + r * (T(i+1) - 2*T(i) + T(i-1));
    end
    T_next(1)   = T_left;
    T_next(end) = T_right;
    T = T_next;
  end
end

% Параметры
L = 0.1;            % 10 см
N = 101;            % число узлов

% Сталь
rho_steel = 7800;   c_steel = 460;   lambda_steel = 46;
% Алюминий
rho_al    = 2700;   c_al    = 900;   lambda_al    = 205;

% Пример 1
% Сталь, T_left=300, T_right=100, T0=20, t=60 c
T_init_const = @(x) 20 * ones(size(x));
[x1, T1] = solve_heat(L, N, 300, 100, T_init_const, 60, ...
                      rho_steel, c_steel, lambda_steel);

figure(1);
plot(x1*100, T1, 'k-', 'LineWidth', 1.5);
grid on;
xlabel('x, см'); ylabel('T, °C');
title('Конечное распределение температуры стали');
print -dpng example1.png

% Пример 2
% Сталь, начальное распределение 5x^3 + 3x^2, границы 0 и 100, t=60 c
T_init_poly = @(x) 5*x.^3 + 3*x.^2;
[x2, T2] = solve_heat(L, N, 0, 100, T_init_poly, 60, ...
                      rho_steel, c_steel, lambda_steel);

figure(2);
plot(x2*100, T2, 'r-', 'LineWidth', 2);
grid on;
xlabel('x, см'); ylabel('Т, °C');
title('Конечное распределение температуры стали');
print -dpng example2.png

%  Пример 3
% Алюминий, та же начальная функция, границы 0 и 100, t=60 и t=10
[x3a, T3a] = solve_heat(L, N, 0, 100, T_init_poly, 60, ...
                        rho_al, c_al, lambda_al);
[x3b, T3b] = solve_heat(L, N, 0, 100, T_init_poly, 10, ...
                        rho_al, c_al, lambda_al);

figure(3);
subplot(1,2,1);
plot(x3a*100, T3a, 'r-', 'LineWidth', 2); grid on;
xlabel('x, см'); ylabel('Т, °C');
title('Алюминий, t = 60 c');

subplot(1,2,2);
plot(x3b*100, T3b, 'r-', 'LineWidth', 2); grid on;
xlabel('x, см'); ylabel('Т, °C');
title('Алюминий, t = 10 c');
print -dpng example3.png
