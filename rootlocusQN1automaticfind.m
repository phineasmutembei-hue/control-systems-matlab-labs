s = tf('s');
G = 1/((s+1)*(s+3));

%% -------- ORIGINAL SYSTEM --------
K_original = 1;
T_original = feedback(K_original*G,1);
info_original = stepinfo(T_original,'RiseTimeLimits',[0.1 0.9]);
Kp_original = K_original/3;

%% -------- REQUIRED DAMPING RATIO --------
zeta = linspace(0.01,1,10000);
Mp = exp((-zeta*pi)./sqrt(1-zeta.^2))*100;
zeta_req = min(zeta(Mp < 20));

%% -------- SEARCH FOR VALID K --------
K_values = linspace(12,500,10000);

for K = K_values
    T = feedback(K*G,1);
    info = stepinfo(T,'RiseTimeLimits',[0.1 0.9]);
    poles = pole(T);
    zeta_actual = -real(poles(1))/abs(poles(1));
    Kp = K/3;
    
    if info.Overshoot < 20 && ...
       zeta_actual >= zeta_req && ...
       Kp >= 4 && ...
       info.RiseTime < 1
        
        K_final = K;
        Kp_final = Kp;
        break
    end
end

T_final = feedback(K_final*G,1);
info_final = stepinfo(T_final,'RiseTimeLimits',[0.1 0.9]);

%% -------- DISPLAY RESULTS --------
disp('ORIGINAL SYSTEM')
disp(['Kp = ', num2str(Kp_original)])
disp(['Overshoot (%) = ', num2str(info_original.Overshoot)])
disp(['Rise Time (10-90%) = ', num2str(info_original.RiseTime)])

disp(' ')
disp('DESIGNED SYSTEM')
disp(['Kp = ', num2str(Kp_final)])
disp(['Overshoot (%) = ', num2str(info_final.Overshoot)])
disp(['Rise Time (10-90%) = ', num2str(info_final.RiseTime)])

%% -------- ROOT LOCUS --------
figure
rlocus(G)
title('Root Locus')

%% -------- BODE PLOT --------
figure
bode(G)
grid on
title('Bode Plot')