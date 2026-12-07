s = tf('s');

%% Step 1: Plant without gain
G0 = 1/(s*(s+2)*(s+20));

%% Step 2: Adjust gain for PM ≈ 40°
K1 = 300;   
G1 = K1*G0;

[GM1, PM1, wcg1, wcp1] = margin(G1);

disp('After Gain Adjustment')
disp(['K1 = ', num2str(K1)])
disp(['PM = ', num2str(PM1)])

figure
margin(G1)
title('Gain Adjusted System')

%% Step 3: Compute Kv
Kv1 = dcgain(s*G1);
disp(['Kv before lag = ', num2str(Kv1)])

%% Step 4: Compute beta
Kv_required = 25;
beta = Kv_required / Kv1;

%% Step 5: Design Lag Compensator
wc = wcp1;
T = 10/wc;

Gc_lag = (T*s + 1)/(beta*T*s + 1);

%% ⭐ DISPLAY THE LAG COMPENSATOR
disp('Lag Compensator Gc(s) = ')
Gc_lag

%% Step 6: Final System
G_final = Gc_lag*G1;

Kv_final = dcgain(s*G_final);
[GMf, PM_final, wcgf, wcpf] = margin(G_final);

disp('Final Compensated System')
disp(['Kv = ', num2str(Kv_final)])
disp(['PM = ', num2str(PM_final)])

figure
margin(G_final)
title('Final Compensated System')