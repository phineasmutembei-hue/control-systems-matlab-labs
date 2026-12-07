s = tf('s');

% Original Plant
G = 1/(s*(s+1)*(s+4));

%% ---------------- SPECIFICATIONS ----------------

Mp_spec = 0.12;   % 12 percent

% Compute required damping ratio automatically
zeta_req = -log(Mp_spec)/sqrt(pi^2 + (log(Mp_spec))^2);

disp('Required Damping Ratio = ')
disp(zeta_req)

% Steady state error requirement
ess_spec = 17/70;

Kv_req = 1/ess_spec;

disp('Required Kv = ')
disp(Kv_req)

% Required gain
K_req = 4*Kv_req;

disp('Minimum Required Gain K = ')
disp(K_req)

%% ---------------- ORIGINAL SYSTEM ----------------

K_old = K_req;
T_old = feedback(K_old*G,1);

poles_old = pole(T_old);

complex_old = poles_old(abs(imag(poles_old))>0);
[~,idx_old] = min(abs(real(complex_old)));
dominant_old = complex_old(idx_old);

zeta_old = -real(dominant_old)/abs(dominant_old);
wn_old = abs(dominant_old);

Kv_old = dcgain(s*K_old*G);
ess_old = 1/Kv_old;

info_old = stepinfo(T_old);
Mp_old = info_old.Overshoot/100;

figure
rlocus(G)
title('Original Root Locus')

disp('Old Damping Ratio = ')
disp(zeta_old)

disp('Old Percent Overshoot = ')
disp(Mp_old)

disp('Old Steady State Error = ')
disp(ess_old)

%% ---------------- LAG COMPENSATOR DESIGN ----------------

% Lag factor
beta = Kv_req/Kv_old;

z_lag = 0.5;
p_lag = z_lag/beta;

Gc = (s+z_lag)/(s+p_lag);

disp('Lag Compensator Gc(s) = ')
Gc

%% ---------------- COMPENSATED SYSTEM ----------------

G_new = Gc*G;
K_new = K_req;

T_new = feedback(K_new*G_new,1);

poles_new = pole(T_new);

complex_new = poles_new(abs(imag(poles_new))>0);
[~,idx_new] = min(abs(real(complex_new)));
dominant_new = complex_new(idx_new);

zeta_new = -real(dominant_new)/abs(dominant_new);
wn_new = abs(dominant_new);

Kv_new = dcgain(s*K_new*G_new);
ess_new = 1/Kv_new;

info_new = stepinfo(T_new);
Mp_new = info_new.Overshoot/100;

figure
rlocus(G_new)
title('Compensated Root Locus')

disp('New Damping Ratio = ')
disp(zeta_new)

disp('New Percent Overshoot = ')
disp(Mp_new)

disp('New Steady State Error = ')
disp(ess_new)