%% A2 losses (full bridge) - run after the model finishes
mode = 'Hart';             
Ts = 1e-6; Vdc = 120; R = 1;
ton = 0.5e-6; toff = 1.0e-6;
t1 = 0.16; t2 = 0.20; Ncyc = 2;

rd = @(n) double(evalin('base', n)); 
io = rd('io');  io = io(:,1);
is = rd('is');  is = is(:,1);
N  = numel(io);
t  = (0:N-1)'*Ts;
w  = t >= t1;

%% 1) conduction
names = {'iT1','iT2','iT3','iT4','iD1','iD2','iD3','iD4'};
V0 = [1 1 1 1 0.7 0.7 0.7 0.7];
r  = [25 25 25 25 20 20 20 20]*1e-3;
Pc = zeros(1,8);
for k = 1:8
    x = rd(names{k}); x = x(:,1); x = x(w);
    Iavg = mean(x); Irms = sqrt(mean(x.^2));
    Pc(k) = V0(k)*Iavg + r(k)*Irms^2;
    fprintf('%s: Iavg=%.2f A  Irms=%.2f A  P=%.2f W\n', names{k}, Iavg, Irms, Pc(k));
end
Pcond = sum(Pc);
fprintf('Total conduction loss = %.1f W\n\n', Pcond);

%% 2) switching: 
g1 = rd('g1'); g1 = g1(:,1) > 0.5;
g3 = rd('g3'); g3 = g3(:,1) > 0.5;
legs = {'A', g1,  io;
        'B', g3, -io};     

Esw = 0; nOff = 0; nOn = 0; nTr = 0;
for L = 1:2
    g = legs{L,2}; il = legs{L,3};
    k = find(diff(g) ~= 0);
    te = t(k+1);
    keep = te >= t1-1e-9 & te < t2-1e-9;
    k = k(keep); te = te(keep);
    for n = 1:numel(k)
        rising = g(k(n)+1) == 1;
        i0 = il(k(n));
        if (rising && i0 > 0) || (~rising && i0 < 0)
            E = 0.5*Vdc*abs(i0)*ton;  nOn  = nOn  + 1;
        else
            E = 0.5*Vdc*abs(i0)*toff; nOff = nOff + 1;
        end
        Esw = Esw + E; nTr = nTr + 1;
    end
end
Psw = Esw/(t2-t1);
fprintf('%s: per cycle %d transitions, %d hard turn-off, %d hard turn-on, %d zero-current turn-on\n', ...
    mode, nTr/Ncyc, nOff/Ncyc, nOn/Ncyc, nOff/Ncyc);
fprintf('Switching loss = %.2f W\n\n', Psw);

%% 3) efficiency
Pout = mean(io(w).^2)*R;
Pin  = Vdc*mean(is(w));
eta  = Pout/(Pout + Pcond + Psw)*100;
fprintf('Pout=%.1f W  Pcond=%.1f W  Psw=%.2f W  Losses=%.1f W  eta=%.2f %%\n', ...
    Pout, Pcond, Psw, Pcond+Psw, eta);
fprintf('Check: Pin-Pout = %.1f W  vs  Pcond+Psw = %.1f W\n', Pin-Pout, Pcond+Psw);