clc;
clear;
close all;

s = tf('s');

% Original plant
G = 84/(s*(s+2)*(s+6));

% ---- STEP 1: Choose desired crossover frequency ----
wc_des = 3;     

% ---- STEP 2: Evaluate magnitude and phase at wc_des ----
[mag, phase] = bode(G, wc_des);
mag = mag(:);
phase = phase(:);

phase_current = phase;  

% ---- STEP 3: Compute required phase boost ----
PM_des = 45;      
phi_required = PM_des - (180 + phase_current) + 5;  

phi_rad = deg2rad(phi_required);

% ---- STEP 4: Compute alpha ----
alpha = (1 - sin(phi_rad)) / (1 + sin(phi_rad));

% ---- STEP 5: Compute T ----
T = 1 / (wc_des * sqrt(alpha));

% ---- STEP 6: Lead compensator (without gain) ----
Gc_lead = (1 + T*s)/(1 + alpha*T*s);

% ---- STEP 7: Compute required gain K ----
[mag_new, ~] = bode(Gc_lead*G, wc_des);
mag_new = mag_new(:);

K = 1/mag_new;

% ---- STEP 8: Final compensator ----
Gc = K * Gc_lead;

% Compensated open-loop system
L_new = Gc * G;

% ---- DISPLAY MARGINS (THIS WAS WORKING BEFORE) ----
[GM_old, PM_old] = margin(G);
[GM_new, PM_new] = margin(L_new);

disp('Original Gain Margin:')
GM_old
disp('Original Phase Margin:')
PM_old

disp('Compensated Gain Margin:')
GM_new
disp('Compensated Phase Margin:')
PM_new

% ---- NYQUIST PLOT: UNCOMPENSATED ----
figure;
nyquist(G)
grid on
title('Nyquist Plot - Uncompensated')
hold on
plot(-1,0,'rx','MarkerSize',12,'LineWidth',2)

% ---- NYQUIST PLOT: COMPENSATED ----
figure;
nyquist(L_new)
grid on
title('Nyquist Plot - Compensated')
hold on
plot(-1,0,'rx','MarkerSize',12,'LineWidth',2)