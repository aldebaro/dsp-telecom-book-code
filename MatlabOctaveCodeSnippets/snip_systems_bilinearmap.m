%% Plotar a relação de frequência bilinear
Fs=0.5; %frequência de amostragem. Use um valor conveniente.
W=linspace(0,3*pi/4,100); %frequências digitais em rad
w=2*Fs*tan(W/2); %frequências analógicas (distorcidas) em rad/s
plot(W,w), xlabel('\Omega (rad)'), ylabel('\omega (rad/s)')
%% Mesmas larguras de banda em w (rad/s) levam a bandas decrescentes em W (rad)
deltaw=0.4; w=[0.2+(1:6)*deltaw]; %frequências em w (rad/s)
disp(['b1,b2,b3=' num2str(deltaw) ' rad/s (all have same value)'])
W=2*atan(w/(2*Fs)); %encontrar as frequências correspondentes em W (rad)
disp(['B1,B2,B3=' num2str(W(2)-W(1)) ', ' num2str(W(4)-W(3)) ', ' ...
    num2str(W(6)-W(5)) ' rad, respectively']);