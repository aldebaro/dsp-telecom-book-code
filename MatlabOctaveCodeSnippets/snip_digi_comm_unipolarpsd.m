function [psdNoImpulse,f1,psdImpulseParcel,f2] = ...
    snip_digi_comm_unipolarpsd(Rsym,A,B,M,maxFreq)
%function [psdNoImpulse,f1,psdImpulseParcel,f2] = ...
%    snip_digi_comm_unipolarpsd(Rsym,A,B,M,maxFreq)
%Expressão teórica para código de linha RZ unipolar
%Rsym é a taxa de baud, número de símbolos (bits neste caso) por segundo
%A => amplitude of the shaping pulse
%B => binary constellation has symbols with values 0 and B
%M => Tsym/M is the support of the shaping pulse
Tsym=1/Rsym; %período de símbolo
constantFactor=A^2*B^2/(4*M^2); %parcela da expressão teórica
f1=linspace(-maxFreq,maxFreq,4096); %uma grade de frequência de boa resolução 
psdNoImpulse=constantFactor*Tsym*sinc(f1*Tsym/M).^2;
%gerar as áreas dos impulsos e suas frequências (vetor f2)
maxMultiple=ceil(maxFreq/Rsym); %múltiplo máximo de Rsym de interesse
f2=[]; %crescerá dentro do laço
for i=1:maxMultiple
    if i/M ~= round(i/M) %se o impulso não coincidir com o nulo da sinc
        f2 = [f2 i]; %adicionar este múltiplo específico de Rsym
    end
end
f2 = Rsym*[-fliplr(f2) 0 f2]; %adicionar frequências negativas e DC, escalonar
psdImpulseParcel=constantFactor*sinc(f2*Tsym/M).^2; %áreas dos impulsos

curve = constantFactor*Tsym*sinc(f2*Tsym/M).^2;
ak_impulseplotOnCurve(f2,curve,psdImpulseParcel,'EdgeColor','b','FaceColor','b')

if nargout ~= 0 %plotar ambas as parcelas em escala linear
    plot(f1,psdNoImpulse), hold on
    temp = constantFactor*Tsym*sinc(f2*Tsym/M).^2;
    for i=1:length(psdImpulseParcel)
        %arrowline([1 2],[3 4])
        %arrowline([f2(i) f2(i)],[temp(i) psdImpulseParcel(i)])
        arrow([f2(i) temp(i)],[f2(i) temp(i)+psdImpulseParcel(i)],...
            'EdgeColor','b','FaceColor','b')
        %text(f2(i),temp(i),'\uparrow','fontsize',20,'color','blue')
        %text(f2(i),temp(i),'^','fontsize',20,'color','blue')
    end
    myaxis = axis;
    clf
    plot(f1,psdNoImpulse), hold on
    axis(myaxis);
    temp = constantFactor*Tsym*sinc(f2*Tsym/M).^2;
    for i=1:length(psdImpulseParcel)
        %arrowline([1 2],[3 4])
        %arrowline([f2(i) f2(i)],[temp(i) psdImpulseParcel(i)])
        arrow([f2(i) temp(i)],[f2(i) temp(i)+psdImpulseParcel(i)],...
            'EdgeColor','b','FaceColor','b')
        %text(f2(i),temp(i),'\uparrow','fontsize',20,'color','blue')
        %text(f2(i),temp(i),'^','fontsize',20,'color','blue')
    end
    
    %ak_impulseplot(psdImpulseParcel,f2,[]) %assume abscissa em seg.
    %axis([-800.0000  800.0000   -0.0020    0.0160]);
    xlabel('frequency (Hz)'), ylabel('PSD (dBW / Hz)')
end
