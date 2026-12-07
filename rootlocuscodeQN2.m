s = tf('s');
G = 1/(s*(s+2)*(s+4));

figure
rlocus(G)
grid on
sgrid(0.5,[])