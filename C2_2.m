%% C2 - switching events, switching loss, efficiency (SHE full bridge)
Ts = 1e-6;  Vdc = 120;  R = 1;
ton = 0.5e-6;  toff = 1.0e-6;
Pcond = 122.3;                      
t1 = 0.16;  t2 = 0.20;  Ncyc = 2;

g1 = rd(g1) > 0.5;   g3 = rd(g3) > 0.5;
io = rd(io);         is = rd(is);
N  = min([numel(g1) numel(g3) numel(io) numel(is)]);
g1 = g1(1:N); g3 = g3(1:N); io = io(1:N); is = is(1:N);
t  = (0:N-1)'*Ts;


fprintf('io at 0.165 s = %.1f A (must be positive; if negative, flip the sign of io', io(round(0.165/Ts)+1));


legs = {'A (left)',  g1,  io;
        'B (right)', g3, -io};

Esw_total = 0; nHardOff = 0; nHardOn = 0; nZeroOn = 0; nTrans = 0;
for L = 1:2
    g = legs{L,2};  il = legs{L,3};
    k  = find(diff(g) ~= 0);                 
    te = t(k+1);
    keep = te >= t1-1e-9 & te < t2-1e-9;
    k = k(keep);  te = te(keep);
    fprintf('--- Leg %s : %d transitions in %d cycles ---\n', legs{L,1}, numel(k), Ncyc);
    for n = 1:numel(k)
        rising = g(k(n)+1) == 1;
        i0 = il(k(n));                       
        if (rising && i0 > 0) || (~rising && i0 < 0)
            type = 'Hard turn-on ';  E = 0.5*Vdc*abs(i0)*ton;   nHardOn  = nHardOn  + 1;
        else
            type = 'Hard turn-off';  E = 0.5*Vdc*abs(i0)*toff;  nHardOff = nHardOff + 1;
            nZeroOn = nZeroOn + 1;            % ?????? ?????? diode ????: zero-current turn-on
        end
        Esw_total = Esw_total + E;  nTrans = nTrans + 1;
        fprintf('t=%.5f s  top gate %s  io_leg=%7.2f A  %s  E=%.3f mJ\n', ...
            te(n), ternary(rising,'rise','fall'), i0, type, E*1e3);
    end
end

Psw = Esw_total/(t2-t1);
fprintf('\nPer cycle: %d leg transitions, %d hard turn-off, %d hard turn-on, %d zero-current turn-on\n', ...
    nTrans/Ncyc, nHardOff/Ncyc, nHardOn/Ncyc, nZeroOn/Ncyc);
fprintf('Switching loss = %.2f W\n', Psw);

%% Efficiency
w    = t >= t1;
Pout = mean(io(w).^2)*R;
Pin  = Vdc*mean(is(w));
eta  = Pout/(Pout + Pcond + Psw)*100;
fprintf('Pout=%.1f W  Pcond=%.1f W  Psw=%.1f W  eta=%.2f %%\n', Pout, Pcond, Psw, eta);
fprintf('Check: Pin-Pout = %.1f W   vs   Pcond+Psw = %.1f W\n', Pin-Pout, Pcond+Psw);

function x = rd(v)
    if isa(v,'timeseries'), v = v.Data; end
    x = double(squeeze(v)); x = x(:,1);
end
function s = ternary(c,a,b)
    if c, s = a; else, s = b; end
end