Ts = 1e-6;                         % ??? sample time ??? To Workspace
N  = length(Idc1);
t  = (0:N-1)' * Ts;

idx = t >= 0.16;

Idc1m = mean(Idc1(idx));
Idc2m = mean(Idc2(idx));
Idc3m = mean(Idc3(idx));

P1 = 40*Idc1m; P2 = 40*Idc2m; P3 = 40*Idc3m;


fprintf('Idc1=%.2f A  P1=%.1f W\n', Idc1m, P1);
fprintf('Idc2=%.2f A  P2=%.1f W\n', Idc2m, P2);
fprintf('Idc3=%.2f A  P3=%.1f W\n', Idc3m, P3);
fprintf('Ptot=%.1f W\n', Ptot);
Ptot = P1 + P2 + P3
Pload = mean(io(idx).^2)*1

fprintf('Ziad Amr 9230403');