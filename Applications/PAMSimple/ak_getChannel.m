switch channelNumber
    case 0 %canal ideal, h[n] = impulso
        B_channel = 1;
        A_channel = 1;
    case 1 %Canal IIR Butterworth
        %Para testar novos canais, pode-se projetar um Butterworth:
        %  Rp=3; %passband ripple
        %  Rs=10; %minimum stopband attenuation
        %encontrar a ordem N e a frequência de corte Wn
        %Exemplo, assuma uma banda de transição arbitrária de 500 Hz:
        %  [N, Wn] = buttord([Fc1 Fc2]/(Fs/2), ...
        %     [Fc1-500 Fc2+500]/(Fs/2), Rp, Rs);
        %(buttord fornece resultados distintos no Matlab versus Octave)
        N=2; Wn=[0.3 0.38]; %atribuir ordem e frequências de corte
        [B_channel,A_channel] = butter(N,Wn);
    case 2 %Canal IIR elíptico
        Rp=2; %ondulação IIR na banda passante
        Rs=40; %atenuação mínima na banda de rejeição
        N=4; %ordem do filtro predefinida
        [B_channel,A_channel]=ellip(N,Rp,Rs,...
            [Fc1 Fc2]/(Fs/2));
    case 3 %Canal FIR
        Mc = 14; %dispersão do canal
        if mod(Mc,2)==1 %Mc é um número ímpar?
            h=log([2:floor(Mc/2)+2])/log(floor(Mc/2)+2); 
            h=[h  fliplr(h)];
        else %Mc é um número par
            h=log([2:Mc/2+1])/log(Mc/2+1);
            h=[h 1 fliplr(h)];
        end
        B_channel = h.*cos(wc*(0:length(h)-1)); %modular
        A_channel = 1; %é um FIR, o denominador de H(z) é 1
end
