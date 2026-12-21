% 他励直流电动机机械特性分析
clear; clc; close all;

% 初始化电动机参数
U_N = 220;      % 额定电压(V)
P_N = 22000;    % 额定功率(W)
I_N = 115;      % 额定电流(A)
n_N = 1500;     % 额定转速(r/min)
R_a = 0.18;     % 电枢电阻(Ω)
R_f = 628;      % 励磁电阻(Ω)

% 计算导出参数
Ea = U_N - I_N * R_a;            % 反电动势(V)
C_ePHI = Ea / n_N;                % 电动势常数(V·min/r)
T_N = P_N / (2*pi*n_N/60);       % 额定转矩(N·m)
C_tPHI = T_N / I_N;               % 转矩常数(N·m/A)

% 固有机械特性变量定义
Tem = linspace(0, 2*T_N, 100);  % 转矩范围
n = U_N/(C_ePHI) - R_a/(C_ePHI*C_tPHI)*Tem; % 转速计算

% 可视化函数绘制固有机械特性
figure;
plot(Tem, n, 'b', 'LineWidth', 2);
xlabel('电磁转矩 Tem (N·m)');
ylabel('转速 n (r/min)');
title('他励直流电动机固有机械特性');
grid on;
hold on;
plot(T_N, n_N, 'ro', 'MarkerSize', 8, 'MarkerFaceColor', 'r');
legend('固有机械特性', '额定工作点', 'Location', 'best');

% 电枢串电阻人为特性（对应任务1第三点）-----------------------------------
R_add1 = 0.68;  % 初始化串接电阻1(Ω)
R_add2 = 1.68;  % 初始化串接电阻2(Ω)

%串接电阻1时的人为机械特性
n_R1 = U_N/(C_ePHI) - (R_a + R_add1)/(C_ePHI*C_tPHI)*Tem;
%串接电阻2时的人为机械特性
n_R2 = U_N/(C_ePHI) - (R_a + R_add2)/(C_ePHI*C_tPHI)*Tem;

%可视化函数绘制串电阻时的人为机械特性
figure;
plot(Tem, n, 'b', Tem, n_R1, 'b--', Tem, n_R2, 'b-.', 'LineWidth', 2);
xlabel('电磁转矩 Tem (N·m)');
ylabel('转速 n (r/min)');
title('不同电枢电阻下的机械特性比较');
legend(['固有特性(Radd=0Ω)'], ['串电阻Radd=',num2str(R_add1),'Ω'],...
       ['串电阻Radd=',num2str(R_add2),'Ω'], 'Location', 'best');
grid on;

% 改变电枢电压人为特性（对应任务1第三点）---------------------------------
U1 = 110;       % 电压1(V)
U2 = 55;        % 电压2(V)

%改变电压为110V时的人为机械特性
n_U1 = U1/(C_ePHI) - R_a/(C_ePHI*C_tPHI)*Tem;
%改变电压为55V时的人为机械特性
n_U2 = U2/(C_ePHI) - R_a/(C_ePHI*C_tPHI)*Tem;

%可视化绘图函数绘制改变电枢电压时的人为机械特性
figure;
plot(Tem, n, 'b', Tem, n_U1, 'b--', Tem, n_U2, 'b-.', 'LineWidth', 2);
xlabel('电磁转矩 Tem (N·m)');
ylabel('转速 n (r/min)');
title('不同电枢电压下的机械特性比较');
legend(['U=220V'], ['U=110V'], ['U=55V'], 'Location', 'best');
grid on;

% 改变磁通人为特性（对应任务1第三点）-------------------------------------
alpha1 = 0.75;  % 磁通系数1
alpha2 = 0.5;   % 磁通系数2

%改变磁通系数为0.75时的人为机械特性
n_phi1 = U_N/(alpha1*C_ePHI) - R_a/(alpha1^2*C_ePHI*C_tPHI)*Tem;
%改变磁通系数为0.5时的人为机械特性
n_phi2 = U_N/(alpha2*C_ePHI) - R_a/(alpha2^2*C_ePHI*C_tPHI)*Tem;

%可视化绘图函数绘制改变磁通时的人为机械特性
figure;
plot(Tem, n, 'b', Tem, n_phi1, 'b--', Tem, n_phi2, 'b-.', 'LineWidth', 2);
xlabel('电磁转矩 Tem (N·m)');
ylabel('转速 n (r/min)');
title('不同磁通下的机械特性比较');
legend(['Φ=ΦN'], ['Φ=0.75ΦN'], ['Φ=0.5ΦN'], 'Location', 'best');
grid on;

