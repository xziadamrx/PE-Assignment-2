Ts = 1e-6;  f = 50;
N  = length(Idc1);
t  = (0:N-1)' * Ts;

Idc = [Idc1(:) Idc2(:) Idc3(:)];
t0  = [0.14 0.16 0.18];              

res = zeros(3,3);                       
for c = 1:3
    idx = t >= t0(c) & t < t0(c)+0.02;
    for k = 1:3
        res(k,c) = mean(Idc(idx,k));
    end
end

avgI = mean(res,2);                   
P    = 40*avgI;

disp('Idc per cycle (rows = cells, cols = cycles):'); disp(res)
fprintf('Average Idc: %.2f  %.2f  %.2f A\n', avgI);
fprintf('Power:       %.1f  %.1f  %.1f W\n', P);
fprintf('Total power: %.1f W\n', sum(P));