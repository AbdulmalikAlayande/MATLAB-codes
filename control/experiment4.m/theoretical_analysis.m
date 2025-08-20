R = 1000;
C = 1e-6;
num = 18;
den = [R*C 1];
sys = tf(num, den);

figure;
bode(sys);
grid on;
title('Bode Plot of RC Low-Pass Filter');
