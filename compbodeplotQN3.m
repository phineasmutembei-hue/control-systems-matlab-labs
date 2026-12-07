s = tf('s');

K = 2000;
G = K/(s*(s+4)*(s+20));

% Required Kv = 25

% LAG (to maintain high low-frequency gain)
z_lag = 1;
p_lag = 0.04;     % z/p = 25

Gc_lag = (s+z_lag)/(s+p_lag);

% LEAD (to increase phase margin)
z_lead = 5;
p_lead = 40;

Gc_lead = (s+z_lead)/(s+p_lead);

Gc = Gc_lag * Gc_lead;

G_new = Gc * G;

figure;
margin(G);
title('Original System');

figure;
margin(G_new);
title('Compensated System');

[GM, PM, Wcg, Wcp] = margin(G_new);

Kv = dcgain(s*G_new);
ess = 1/Kv;

disp(' ');
disp(['Phase Margin = ', num2str(PM)]);
disp(['Steady state error = ', num2str(ess)]);
disp(['Kv = ', num2str(Kv)]);
disp(' ');
disp('Lead Compensator Gc_lead = ');
Gc_lead
disp('Lag Compensator Gc_lag = ');
Gc_lag
disp('Total Compensator Gc = ');
Gc