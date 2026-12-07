% Define Laplace variable
s = tf('s');

% Define Plant
% G(s) = 32 / [ s^2 (1+s)(1+s/10) ]
G = 32 / (s^2 * (1 + s) * (1 + s/10));

% Display ORIGINAL margins
figure;
margin(G);
grid on;
title('Original System');

[GM0, PM0] = margin(G);

fprintf('\nOriginal System:\n');
fprintf('Original Gain Margin  = %.2f dB\n', 20*log10(GM0));
fprintf('Original Phase Margin = %.2f deg\n\n', PM0);

% Choose desired crossover frequency
wc = 0.5;     % chosen safe low frequency

[mag_wc, phase_wc] = bode(G, wc);
mag_wc = squeeze(mag_wc);
phase_wc = squeeze(phase_wc);

% Compute required phase boost
PM_required = 40;
safety = 8;

current_PM = 180 + phase_wc;
phi_needed = PM_required - current_PM + safety;

phi_rad = deg2rad(phi_needed);
alpha = (1 - sin(phi_rad)) / (1 + sin(phi_rad));

% Lead compensator parameters
T = 1 / (wc * sqrt(alpha));
Gc = (1 + s*T) / (1 + s*alpha*T);

% Adjust gain so crossover occurs at wc
L_temp = Gc * G;

[mag_temp,~,~] = bode(L_temp, wc);
mag_temp = squeeze(mag_temp);

K = 1 / mag_temp;
L = K * L_temp;

% Display FINAL margins
figure;
margin(L);
grid on;
title('Single Lead Compensated System');

[GM, PM] = margin(L);

fprintf('Compensated System:\n');
fprintf('Final Gain Margin  = %.2f dB\n',20*log10(GM));
fprintf('Final Phase Margin = %.2f deg\n\n',PM);

% Closed-loop response
Tclosed = feedback(L,1);

figure;
step(Tclosed);
grid on;
title('Closed Loop Step Response');