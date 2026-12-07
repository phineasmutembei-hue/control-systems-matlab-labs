%% Newton-Raphson Load Flow - 3 Bus System
clear; clc;

% Bus data: [Bus Type P Q V Angle]
% Type: 1 = Slack, 2 = PV, 3 = PQ
nbus = 3;
slack = 1; pv = 2; pq = 3;

% Bus specifications
busType = [1 2 3];          % Bus 1 = Slack, Bus 2 = PV, Bus 3 = PQ
V = [1.05 1.02 1.0];        % Initial voltage magnitudes (p.u.)
theta = [0 0 0];            % Initial angles (rad)
Pspec = [0 0.5 -0.6];       % Specified real power (p.u.) (negative = load)
Qspec = [0 0 -0.3];         % Specified reactive power (p.u.)

% Line data: [from to R X]
lineData = [1 2 0.02 0.06;
            1 3 0.08 0.24;
            2 3 0.06 0.18];

% Build Ybus
Ybus = zeros(nbus);
for k = 1:size(lineData,1)
    i = lineData(k,1); j = lineData(k,2);
    z = lineData(k,3) + 1i*lineData(k,4);
    y = 1/z;
    Ybus(i,i) = Ybus(i,i) + y;
    Ybus(j,j) = Ybus(j,j) + y;
    Ybus(i,j) = Ybus(i,j) - y;
    Ybus(j,i) = Ybus(j,i) - y;
end
G = real(Ybus); B = imag(Ybus);

tol = 1e-6;
maxIter = 20;
iter = 0;
mismatch = 1;

% Identify unknowns: angles for PV+PQ buses, magnitudes for PQ buses only
angleBuses = find(busType ~= slack);      % buses needing theta update
magBuses   = find(busType == pq);         % buses needing V update

while mismatch > tol && iter < maxIter
    iter = iter + 1;

    % Compute P and Q at each bus
    Pcalc = zeros(1,nbus);
    Qcalc = zeros(1,nbus);
    for i = 1:nbus
        for j = 1:nbus
            Pcalc(i) = Pcalc(i) + V(i)*V(j)*(G(i,j)*cos(theta(i)-theta(j)) + B(i,j)*sin(theta(i)-theta(j)));
            Qcalc(i) = Qcalc(i) + V(i)*V(j)*(G(i,j)*sin(theta(i)-theta(j)) - B(i,j)*cos(theta(i)-theta(j)));
        end
    end

    % Mismatches
    dP = Pspec(angleBuses) - Pcalc(angleBuses);
    dQ = Qspec(magBuses) - Qcalc(magBuses);
    mismatchVec = [dP'; dQ'];
    mismatch = max(abs(mismatchVec));

    % --- Jacobian (numerical, simple version for teaching clarity) ---
    n1 = length(angleBuses); n2 = length(magBuses);
    J = zeros(n1+n2, n1+n2);
    h = 1e-6;

    stateVec = [theta(angleBuses), V(magBuses)];
    f0 = computeMismatch(theta, V, angleBuses, magBuses, G, B, Pspec, Qspec, nbus);

    for k = 1:length(stateVec)
        stateVecP = stateVec;
        stateVecP(k) = stateVecP(k) + h;
        thetaP = theta; VP = V;
        thetaP(angleBuses) = stateVecP(1:n1);
        VP(magBuses) = stateVecP(n1+1:end);
        f1 = computeMismatch(thetaP, VP, angleBuses, magBuses, G, B, Pspec, Qspec, nbus);
        J(:,k) = (f1 - f0)/h;
    end

    % Solve for correction
    dx = J \ (-mismatchVec);

    % Update states
    theta(angleBuses) = theta(angleBuses) + dx(1:n1)';
    V(magBuses) = V(magBuses) + dx(n1+1:end)';

    fprintf('Iteration %d: max mismatch = %.6f\n', iter, mismatch);
end

fprintf('\nConverged in %d iterations\n', iter);
disp('Bus Voltages (p.u.):'); disp(V);
disp('Bus Angles (deg):'); disp(rad2deg(theta));

%% ---- Helper function ----
function f = computeMismatch(theta, V, angleBuses, magBuses, G, B, Pspec, Qspec, nbus)
    Pcalc = zeros(1,nbus); Qcalc = zeros(1,nbus);
    for i = 1:nbus
        for j = 1:nbus
            Pcalc(i) = Pcalc(i) + V(i)*V(j)*(G(i,j)*cos(theta(i)-theta(j)) + B(i,j)*sin(theta(i)-theta(j)));
            Qcalc(i) = Qcalc(i) + V(i)*V(j)*(G(i,j)*sin(theta(i)-theta(j)) - B(i,j)*cos(theta(i)-theta(j)));
        end
    end
    dP = Pspec(angleBuses) - Pcalc(angleBuses);
    dQ = Qspec(magBuses) - Qcalc(magBuses);
    f = [dP'; dQ'];
end