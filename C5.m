io = double(io(:,1)); t = (0:numel(io)-1)'*1e-6; w = t >= 0.16;
Pout  = mean(io(w).^2)*1;
Pcond = 6*0.010*mean(io(w).^2);
eta   = Pout/(Pout+Pcond)*100
Pin = 40*(mean(Idc1(w))+mean(Idc2(w))+mean(Idc3(w)));
fprintf('Pout=%.1f  Pcond=%.1f  eta=%.2f%%  Pin-Pout=%.1f\n',Pout,Pcond,eta,Pin-Pout);
for c = 1:3
    v = double(evalin('base',sprintf('Idc%d',c))); v = v(:,1);
    fprintf('Idc%d: N=%d  mean=%.2f A  P=%.1f W\n', c, numel(v), mean(v(w)), 40*mean(v(w)));
end