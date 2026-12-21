%速度调节器ASR和电流调节器ACR给定值最大值设定
Unmset = 10;         %转速调节器最大给定值U*nm
Uimset = 10;         %电流调节器最大给定值U*im
Ucm = 10;            %控制电压最大值
%他励直流电动机参数
UN = 220;            %额定电压
In = 115;            %额定电流
nN = 1500;           %额定转速
Ra = 0.18;           %电枢电阻
R  = 0.33;           %电枢回路总电阻
Lambda = 1.5;        %电流过载能力
Ce = 0.133;          %电动势常数
Cm = 30*Ce/pi;       %转矩常数
Tl = 0.0144;         %电枢回路电磁时间常数
Tm = 0.18;           %电磁时间常数
J = 0.05;            %自定转动惯量
La = 0.00475;        %自定电枢电感
Rf = 628;            %励磁电阻
Lf = 120;            %自定励磁电感
%PWM装置系数
Ks = 107.5;          %放大倍数
Ts = 0.000125;       %PWM滞后时间常数
Toi = 0.000125;      %电流环滤波时间常数
Ton = 0.01;          %电流环滤波时间常数
Un = 10;             %转速换给定电压
alpha = 0.00667;     %转速反馈系数
beta = 0.058;        %电流反馈系数
Ud   = 10 * Ks;      %整流电路
%电流调节器参数
Tsigmai = Ts+Toi;
tuai = Tl ;
KI = 0.5/Tsigmai;
Ki = KI*tuai*R/(Ks*beta);
%转速调节器
Tsigman = 0.0105;
h = 5;
tuan = h*Tsigman;
KN = (h+1)/(2*h*h*Tsigman*Tsigman);
Kn = (h+1)*beta*Ce*Tm/(2*h*alpha*R*Tsigman);




