s = tf('s');

%% =========================================
%% DESIGN SPECIFICATION
Mp_required = 1.4;   % Desired resonant peak (dB)

%% Frequency vector (VERY IMPORTANT)
w = logspace(-1,5,5000);

%% =========================================
%% ORIGINAL SYSTEM

K_old = 1;
GH_old = K_old/( s*(1 + s/200)*(1 + s/250) );
T_old  = feedback(GH_old,1);

[mag_old,~,~] = bode(T_old,w);
Mp_old = 20*log10(max(squeeze(mag_old)));

%% =========================================
%% AUTOMATIC SEARCH FOR K

K_values = linspace(1,200,2000);   % Search range
error_min = inf;

for i = 1:length(K_values)

    K_test = K_values(i);
    GH_test = K_test/( s*(1 + s/200)*(1 + s/250) );
    T_test  = feedback(GH_test,1);

    [mag_test,~,~] = bode(T_test,w);
    Mp_test = 20*log10(max(squeeze(mag_test)));

    error = abs(Mp_test - Mp_required);

    if error < error_min
        error_min = error;
        K_new = K_test;
        Mp_new = Mp_test;
    end
end

%% =========================================
%% NEW SYSTEM

GH_new = K_new/( s*(1 + s/200)*(1 + s/250) );
T_new  = feedback(GH_new,1);

%% =========================================
%% DISPLAY RESULTS

disp('--------------------------------------------')
disp(['Original K = ', num2str(K_old)])
disp(['Original Mp (dB) = ', num2str(Mp_old)])
disp('--------------------------------------------')
disp(['New K = ', num2str(K_new)])
disp(['New Mp (dB) = ', num2str(Mp_new)])
disp('--------------------------------------------')

%% =========================================
%% NICHOLS CHARTS

figure(1)
nichols(GH_old)
grid on
title('Nichols Chart – Original System')

figure(2)
nichols(GH_new)
grid on
title('Nichols Chart – Designed System')

%% =========================================
%% CLOSED-LOOP BODE DIAGRAMS

figure(3)
bode(T_old)
grid on
title('Closed-Loop Bode – Original')

figure(4)
bode(T_new)
grid on
title('Closed-Loop Bode – Designed')