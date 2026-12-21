% 他励直流电动机起动过程仿真
clear; clc; close all;

%% 电机参数设置
U_N = 220;       % 额定电压 (V)
I_N = 115;       % 额定电流 (A)
R_a = 0.18;      % 电枢电阻 (Ω)
P_N = 22000;     % 额定功率 (W)
n_N = 1500;      % 额定转速 (r/min)
% 起动电流限制
I1 = 1.82 * I_N; % 最大起动电流 (209.3A)
I2 = 1.18 * I_N; % 最小切换电流 (135.7A)

% 起动电阻设计参数
lambda = 1.43;   % 电流比
m = 6;           % 总级数（含无变阻器级）
segments = [0.324, 0.226, 0.158, 0.111, 0.077]; % 电阻段值 (Ω)

% 初始总电阻
R_total = R_a + sum(segments); % 1.076 Ω

%% 电机动态参数（根据额定值计算）
% 计算反电动势常数C_e
E_a = U_N - I_N * R_a;         % 额定反电动势 (199.3V)
C_e = E_a / n_N;               % 反电动势常数 (0.1329 V/(r/min))

% 计算转矩常数C_t (9.55 ≈ 60/(2π))
C_t = 9.55 * C_e;              % 转矩常数 (1.269 N·m/A)

% 估算转动惯量（假设空载起动时间约10秒）
T_N = 9.55 * P_N / n_N;        % 额定转矩 (140.07 N·m)
T_L = T_N;                     % 负载转矩
J = 10;                        % 转动惯量 (kg·m²) - 经验值
L_a = 0.01;                    % 电枢电感 (H) - 经验值

%% 仿真参数设置
t_sim = 40;                    % 总仿真时间 (秒)
dt = 0.001;                    % 时间步长 (秒)
steps = t_sim / dt;            % 总步数
t = 0:dt:t_sim;                % 时间向量

% 初始化状态变量
Ia = zeros(1, length(t));      % 电枢电流 (A)
n = zeros(1, length(t));       % 转速 (r/min)
E = zeros(1, length(t));       % 反电动势 (V)

% 初始条件
Ia(1) = U_N / R_total;         % 初始起动电流 (204.46A)
n(1) = 0;                      % 初始转速
E(1) = 0;                      % 初始反电动势

% 电阻切除控制
current_segment = 1;           % 当前电阻段索引
R_ext = sum(segments);         % 当前外部电阻 (Ω)
segments_remaining = segments; % 剩余电阻段
cut_events = [];               % 记录切除事件时间

%% 主仿真循环
for k = 1:length(t)-1
    % 计算当前总电阻
    R_current = R_a + R_ext;
    
    % 状态更新 (欧拉法)
    E(k) = C_e * n(k);
    dIa_dt = (U_N - E(k) - Ia(k) * R_current) / L_a;
    dn_dt = (C_t * Ia(k) - T_L) * (60/(2*pi*J)); 
    
    Ia(k+1) = Ia(k) + dIa_dt * dt;
    n(k+1) = n(k) + dn_dt * dt;
    
    % 电阻切除逻辑
    if (Ia(k+1) <= I2 && current_segment <= length(segments))
        % 切除电阻段
        R_ext = R_ext - segments(current_segment);
        current_segment = current_segment + 1;
        cut_events = [cut_events, t(k+1)];
        
        % 电流瞬时变化（电阻突变）
        Ia(k+1) = (U_N - E(k)) / (R_a + R_ext);
    end
end

%% 结果可视化
figure('Position', [100, 100, 1200, 800], 'Color', 'white')

% 电流曲线
subplot(2, 1, 1);
plot(t, Ia, 'b', 'LineWidth', 1.5);
hold on;
yline(I1, '--r', 'LineWidth', 1.5, 'Label', 'I_1=209.3A');
yline(I2, '--g', 'LineWidth', 1.5, 'Label', 'I_2=135.7A');
yline(I_N, '--m', 'LineWidth', 1.5, 'Label', 'I_N=115A');

% 标记电阻切除点
for i = 1:length(cut_events)
    xline(cut_events(i), '--k', 'LineWidth', 1.2);
    text(cut_events(i), 220, sprintf('切除R%d', i), ...
        'VerticalAlignment', 'top', 'HorizontalAlignment', 'center', ...
        'BackgroundColor', 'white');
end

title('电枢电流起动过程', 'FontSize', 14, 'FontWeight', 'bold');
xlabel('时间 (s)', 'FontSize', 12);
ylabel('电流 (A)', 'FontSize', 12);
grid on;
legend('电枢电流', 'Location', 'southeast');
ylim([0, 250]);

% 转速曲线
subplot(2, 1, 2);
plot(t, n, 'r', 'LineWidth', 1.5);
hold on;
yline(n_N, '--m', 'LineWidth', 1.5, 'Label', 'n_N=1500r/min');

% 标记电阻切除点
for i = 1:length(cut_events)
    xline(cut_events(i), '--k', 'LineWidth', 1.2);
end

title('转速变化过程', 'FontSize', 14, 'FontWeight', 'bold');
xlabel('时间 (s)', 'FontSize', 12);
ylabel('转速 (r/min)', 'FontSize', 12);
grid on;
legend('电机转速', 'Location', 'southeast');

%% 显示电阻切除时间
fprintf('=== 电阻切除时间点 ===\n');
for i = 1:length(cut_events)
    fprintf('切除R%d (%.3fΩ) 在 t = %.2f 秒\n', ...
            i, segments(i), cut_events(i));
end
fprintf('最终转速: %.2f r/min (额定转速: %d r/min)\n', n(end), n_N);
fprintf('最终电流: %.2f A (额定电流: %d A)\n', Ia(end), I_N);