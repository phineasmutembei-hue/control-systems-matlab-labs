clear
clc
close all

s = tf('s');

% Original Plant
G = 1/(s*(s+1)*(s+4));

% Specifications
zeta_des = 0.5;
wn_des = 2;

% Desired closed-loop poles
sigma = -zeta_des*wn_des;
wd = wn_des*sqrt(1 - zeta_des^2);
sd = sigma + 1i*wd;

disp('Desired Closed Loop Pole:')
disp(sd)

%% ---------------- ORIGINAL SYSTEM ----------------

% Gain required at desired pole
K_old = 1/abs(evalfr(G,sd));
T_old = feedback(K_old*G,1);

poles_old = pole(T_old);

% Select dominant complex pole
complex_old = poles_old(abs(imag(poles_old)) > 0);
[~,idx_old] = min(abs(real(complex_old)));
dominant_old = complex_old(idx_old);

zeta_old = -real(dominant_old)/abs(dominant_old);
wn_old = abs(dominant_old);

figure
rlocus(G)
hold on
plot(real(sd),imag(sd),'rx','MarkerSize',10,'LineWidth',2)
title('Original Root Locus')

disp('Original Gain K = ')
disp(K_old)

disp('Old Damping Ratio = ')
disp(zeta_old)

disp('Old Natural Frequency = ')
disp(wn_old)

%% ---------------- LEAD COMPENSATOR DESIGN ----------------

% Angle deficiency
angle_G = angle(evalfr(G,sd))*180/pi;

if angle_G > 0
    angle_G = angle_G - 360;
end

angle_def = -180 - angle_G;

% Choose zero location
z = 1;

phi_z = angle(sd + z);
phi_required = angle_def*pi/180;
phi_p = phi_z - phi_required;

p = -real(sd) + imag(sd)/tan(phi_p);

Gc = (s+z)/(s+p);

disp('Lead Compensator Gc(s) = ')
Gc

%% ---------------- COMPENSATED SYSTEM ----------------

G_new = Gc*G;

K_new = 1/abs(evalfr(G_new,sd));
T_new = feedback(K_new*G_new,1);

poles_new = pole(T_new);

complex_new = poles_new(abs(imag(poles_new)) > 0);
[~,idx_new] = min(abs(real(complex_new)));
dominant_new = complex_new(idx_new);

zeta_new = -real(dominant_new)/abs(dominant_new);
wn_new = abs(dominant_new);

figure
rlocus(G_new)
hold on
plot(real(sd),imag(sd),'rx','MarkerSize',10,'LineWidth',2)
title('Compensated Root Locus')

disp('New Gain K = ')
disp(K_new)

disp('New Damping Ratio = ')
disp(zeta_new)

disp('New Natural Frequency = ')
disp(wn_new)