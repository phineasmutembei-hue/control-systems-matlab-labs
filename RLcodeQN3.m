zeta = 0.5;
wn = 2;

p = 5 - 2*zeta*wn;
K = 2*zeta*wn*p + wn^2 + 1;
a = (wn^2*p + 5)/K;

s = tf('s');
G = K*(s + a)/((s^2 - 1)*(s + 5));
T = feedback(G,1);

info = stepinfo(T);

K
a
info.Overshoot

step(T)
grid on