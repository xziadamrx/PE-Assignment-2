Ts = 1e-6; f = 50;
names = {'iT1','iT2','iT3','iT4','iD1','iD2','iD3','iD4'};
V0 = [1 1 1 1 0.7 0.7 0.7 0.7];
r  = [25 25 25 25 20 20 20 20]*1e-3;
P  = zeros(1,8);
for k = 1:8
    x = eval(names{k}); x = x(:,1);
    N = length(x); t = (0:N-1)'*Ts;
    x = x(t >= 0.16);                
    Iavg = mean(x); Irms = sqrt(mean(x.^2));
    P(k) = V0(k)*Iavg + r(k)*Irms^2;
    fprintf('%s: Iavg=%.2f A  Irms=%.2f A  P=%.2f W\n', names{k}, Iavg, Irms, P(k));
end
fprintf('Total conduction loss = %.1f W\n', sum(P));
