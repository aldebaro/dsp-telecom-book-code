function [B,A]=dt_getChannelTransferFunction()
%
% Gerado pelo MATLAB(R) 7.6 e pelo Signal Processing Toolbox 6.9.
%
% Gerado em: 24-Aug-2010 12:26:42
%

% Formato dos coeficientes: Decimal

% Filtro IIR em Tempo Discreto (real)
% -------------------------------
% Estrutura do Filtro : Forma Direta II
% Comprimento do Numerador : 13
% Comprimento do denominador  : 13
% Estável             : Sim
% Fase linear         : Não

%Numerador:
B = [
    0.007120601713134337
    -0.0019222898834068854
    -0.025844549568524489
    0.0054572348136679933
    0.050806725273748889
    -0.0087782209645750498
    -0.063641939335278411
    0.0092490994846975896
    0.054301646307775862
    -0.0057386014785145989
    -0.029362003070503354
    0.0023980182814972214
    0.0093308294662545564
    ];

%Denominador:
A = [
    1
    -0.0000000000000049404924595819466
    2.7445577051566001
    -0.0000000000000087152507433074788
    4.4951584808973575
    -0.0000000000000040523140398818214
    4.6492043751470664
    -0.00000000000000055511151231257827
    3.2299784258838828
    0.000000000000001915134717478395
    1.4088842648092788
    0.0000000000000013183898417423734
    0.31451868286474216
    ];

%use vetores coluna para compatibilidade com zplane
B=transpose(B); 
A=transpose(A);

end