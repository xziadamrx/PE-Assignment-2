clc; clear; close all;

% Equations: F(a) = 0, with a = [a1; a2; a3] in radians
F = @(a) [ cos(a(1))   - cos(a(2))   + cos(a(3))   - 0.647949;
           cos(3*a(1)) - cos(3*a(2)) + cos(3*a(3));
           cos(5*a(1)) - cos(5*a(2)) + cos(5*a(3)) ];

% Jacobian matrix: J(i,j) = dF_i / da_j
J = @(a) [  -sin(a(1)),      sin(a(2)),     -sin(a(3));
          -3*sin(3*a(1)),  3*sin(3*a(2)), -3*sin(3*a(3));
          -5*sin(5*a(1)),  5*sin(5*a(2)), -5*sin(5*a(3)) ];

% Settings
a        = deg2rad([30; 50; 70]);   % initial guess
tol      = 1e-10;
max_iter = 50;
converged = false;

fprintf('Iter     a1 (deg)    a2 (deg)    a3 (deg)    max|F|\n');

for k = 0:max_iter
    Fk  = F(a);
    err = max(abs(Fk));
    fprintf('%3d   %10.5f  %10.5f  %10.5f   %.3e\n', k, rad2deg(a), err);

    if err < tol
        converged = true;
        break;
    end

    delta = -J(a) \ Fk;    % solve J*delta = -F
    a     = a + delta;     % update
end

if converged
    a_deg = rad2deg(a);
    fprintf('\nSolution after %d iterations:\n', k);
    fprintf('a1 = %.4f deg\na2 = %.4f deg\na3 = %.4f deg\n', a_deg);

    if a_deg(1) > 0 && all(diff(a_deg) > 0) && a_deg(3) < 90
        disp('Valid switching angles: 0 < a1 < a2 < a3 < 90');
    else
        disp('Warning: angles do not satisfy 0 < a1 < a2 < a3 < 90. Try another initial guess.');
    end
else
    disp('Did not converge. Try another initial guess.');
end