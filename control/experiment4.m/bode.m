% Transfer Function 2                   % Transfer Function 1           
num1 = 15;                            num2 = [4 8];
den1 = [1 7 20];                        den2 = [1 3 5];
sys1 = tf(num1, den1);                  sys2 = tf(num2, den2);

% Bode plots individually
figure;
bode(sys1)
grid on
title('Bode Plot for G1(s) = 15 / (s^2 + 7s + 20)')
figure;
bode(sys2)
grid on
title('Bode Plot for G2(s) = 4(s+2) / (s^2 + 3s + 5)')
% Bode plots together for comparison
figure;
bode(sys1, 'b', sys2, 'r--')
grid on
legend('G1(s)', 'G2(s)')
title('Comparison of Bode Plots for Two Transfer Functions')