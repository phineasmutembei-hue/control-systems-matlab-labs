s = tf('s');

%% Original Plant
K = 12;
G = K/(s*(s+1));

%% Original Kv
Kv_original = dcgain(s*G);

%% Original PM
[GM, PM_original, wcg, wcp] = margin(G);

disp('Original System')
disp(['Kv = ', num2str(Kv_original)])
disp(['Phase Margin = ', num2str(PM_original)])

figure
margin(G)
title('Original Bode Plot')

%% Lead Design

PM_desired = 45;
phi_needed = PM_desired - PM_original + 5;   % safety margin

alpha = (1 - sind(phi_needed))/(1 + sind(phi_needed));

% Magnitude adjustment required
mag_boost = 20*log10(1/sqrt(alpha));

% Get Bode data
[mag, phase, w] = bode(G);
mag_db = 20*log10(squeeze(mag));

% Find new crossover frequency
[~, index] = min(abs(mag_db + mag_boost));
wc_new = w(index);

T = 1/(wc_new*sqrt(alpha));

Gc = (T*s + 1)/(alpha*T*s + 1);

%% Compensated System
G_comp = Gc*G;

Kv_new = dcgain(s*G_comp);
[GM2, PM_new, wcg2, wcp2] = margin(G_comp);

disp('Compensated System')
disp(['Kv = ', num2str(Kv_new)])
disp(['Phase Margin = ', num2str(PM_new)])

figure
margin(G_comp)
title('Compensated Bode Plot')

disp('Lead Compensator:')
Gc