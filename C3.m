%% C3 - CHB (3 x 40 V): conduction, switching, efficiency

Ts = 1e-6; R = 1; Vc = 40; ton = 0.5e-6; toff = 1.0e-6;
t1 = 0.16; t2 = 0.20; Ncyc = 2;
theta = [14.6907 35.0427 80.9250];

names = cell(1,27);
for k = 1:12, names{k}    = sprintf('iT%d',k); end
for k = 1:12, names{12+k} = sprintf('iD%d',k); end
for k = 1:3,  names{24+k} = sprintf('Idc%d',k); end

S = struct();
for k = 1:27
    S.(names{k}) = double(evalin('base', names{k}));
end
S.io = double(evalin('base','io'));

io = S.io(:,1);
N  = numel(io);
t  = (0:N-1)'*Ts;
w  = t >= t1;
for k = 1:27
    if size(S.(names{k}),1) ~= N
        error('%s has %d samples (expected %d)', names{k}, size(S.(names{k}),1), N);
    end
end
out = S;   

%% 2) conduction
V0 = [ones(1,12) 0.7*ones(1,12)];
r  = [25e-3*ones(1,12) 20e-3*ones(1,12)];
Pc = zeros(1,24);
for k = 1:24
    v = out.(names{k});
    x = double(v(:,1));
    x = x(w);
    Iavg = mean(x);
    Irms = sqrt(mean(x.^2));
    Pc(k) = V0(k)*Iavg + r(k)*Irms^2;
    fprintf('%s: Iavg=%.2f A  Irms=%.2f A  P=%.2f W\n', names{k}, Iavg, Irms, Pc(k));
end
Pcond = sum(Pc);
for c = 1:3
    idx = (c-1)*4 + (1:4);
    fprintf('Cell %d conduction = %.1f W\n', c, sum(Pc(idx)) + sum(Pc(12+idx)));
end
fprintf('Total conduction loss = %.1f W\n\n', Pcond);

%% 3) 
Esw = 0; nOff = 0; nOn = 0; nTr = 0;
for k = 1:3
    th = theta(k);
    ev = [th 1 1; th+180 0 1; 180-th 1 2; 360-th 0 2];   % [angle, rising, leg]
    for c = 0:Ncyc-1
        for e = 1:4
            te = t1 + (ev(e,1) + 360*c)/360*0.02;
            i0 = io(round(te/Ts));
            if ev(e,3) == 2, i0 = -i0; end
            rising = ev(e,2) == 1;
            if (rising && i0 > 0) || (~rising && i0 < 0)
                typ = 'Hard turn-on '; E = 0.5*Vc*abs(i0)*ton;  nOn  = nOn  + 1;
            else
                typ = 'Hard turn-off'; E = 0.5*Vc*abs(i0)*toff; nOff = nOff + 1;
            end
            Esw = Esw + E; nTr = nTr + 1;
            if ev(e,3) == 1, lg = 'A'; else, lg = 'B'; end
            if rising, ed = 'rise'; else, ed = 'fall'; end
            fprintf('cell %d leg %s t=%.5f s top %s i=%7.2f A %s E=%.3f mJ\n', ...
                k, lg, te, ed, i0, typ, E*1e3);
        end
    end
end
Psw = Esw/(t2-t1);
fprintf('\nPer cycle: %d transitions, %d hard turn-off, %d hard turn-on, %d zero-current turn-on\n', ...
    nTr/Ncyc, nOff/Ncyc, nOn/Ncyc, nOff/Ncyc);
fprintf('Switching loss = %.2f W\n\n', Psw);

%% 4) efficiency
Pout = mean(io(w).^2)*R;
Pin = 0;
for c = 1:3
    v = out.(sprintf('Idc%d',c));
    x = double(v(:,1));
    Pin = Pin + Vc*mean(x(w));
end
eta = Pout/(Pout + Pcond + Psw)*100;
fprintf('Pout=%.1f W  Pcond=%.1f W  Psw=%.2f W  eta=%.2f %%\n', Pout, Pcond, Psw, eta);
fprintf('Check: Pin-Pout = %.1f W  vs  Pcond+Psw = %.1f W\n', Pin-Pout, Pcond+Psw);