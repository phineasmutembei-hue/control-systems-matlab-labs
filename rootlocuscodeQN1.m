s = tf('s');

K = 15;

G = K/((s+1)*(s+3));

figure
rlocus(1/((s+1)*(s+3)))
grid on
zeta = 0.456;
sgrid(zeta,[])

T = feedback(G,1);

Kp = dcgain(G);

info = stepinfo(T,'RiseTimeLimits',[0.1 0.9]);
rise_time = info.RiseTime;
overshoot = info.Overshoot;

disp(['Selected Gain K = ', num2str(K)])
disp(['Position Error Constant Kp = ', num2str(Kp)])
disp(['10%-90% Rise Time = ', num2str(rise_time), ' seconds'])
disp(['Percent Overshoot = ', num2str(overshoot), ' %'])

if Kp >= 4
    disp('Kp condition satisfied')
else
    disp('Kp condition NOT satisfied')
end

if rise_time < 1
    disp('Rise time condition satisfied')
else
    disp('Rise time condition NOT satisfied')
end

if overshoot < 20
    disp('Overshoot condition satisfied (< 20%)')
else
    disp('Overshoot condition NOT satisfied')
end

figure
step(T)
grid on