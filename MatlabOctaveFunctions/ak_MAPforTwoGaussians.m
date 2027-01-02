function [optimalThresholds, BayesError]=...
    ak_MAPforTwoGaussians(mean1, standardDeviation1, ...
    prior1, mean2, standardDeviation2, prior2)
%function [optimalThresholds, BayesError]=...
%    ak_MAPforTwoGaussians(mean1, standardDeviation1, ...
%    prior1, mean2, standardDeviation2, prior2)
%Assumindo duas gaussianas e o critério MAP, encontre o 
%limiares para as regiões de decisão ótimas e o Bayes
%erro (isto é, a probabilidade mínima de erro). É
%assume-se que mean1 <= mean2. Além disso, quando há um único
%limiar, um valor menor que
%o limiar decide pelo primeiro símbolo (Gaussiana 1),
%caso contrário, é a Gaussiana 2.

if (mean1 > mean2)
    error('mean1 must be less or equal mean2');
end

ohaveSameVariance = 0;
if (standardDeviation1 == standardDeviation2)
    ohaveSameVariance = 1;
end

[dsmallestPrior, minPrior] = min([prior1 prior2]);
%Primeiro caso: degenerado, mesma média e variância
if (ohaveSameVariance && mean1 == mean2)
    %assumimos que uma classe, aquela com maior
    %a priori seria escolhida arbitrariamente todas as vezes
    BayesError = dsmallestPrior;
    if (minPrior == 1) 
        optimalThresholds = -Inf; %sempre a 2ª Gaussiana
    else
        optimalThresholds = Inf; %sempre a 1ª Gaussiana
    end
    return;
end

%Segundo caso
if ohaveSameVariance && prior1 == 0.5 %priori uniforme
    optimalThresholds=(mean1+mean2) / 2.0;
    prob = octave_normcdf(optimalThresholds, mean1, ...
        standardDeviation1);
    pe = 1 - prob;
    %note que o resultado acima é equivalente a:
    %error1 = 0.5 * (1 - prob)
    %prob = octave_normcdf(x1,u2,s2)
    %error2 = 0.5 * prob
    %pe = error1+error2
    BayesError = pe;
    return;
end

%variáveis auxiliares:
v1 = standardDeviation1 * standardDeviation1; %variância 1
v2 = standardDeviation2 * standardDeviation2; %variância 2
b = 2*(v1*mean2-v2*mean1);
c = v2*(mean1 * mean1) - v1 * (mean2 * mean2) ...
    - 2 * v1 * v2 * log(standardDeviation2 * prior1 / ...
    (standardDeviation1 * prior2));

%3º caso: mesma variância, mas probabilidades a priori diferentes
if ohaveSameVariance %mas priori não uniforme
    optimalThresholds = -c/b;
    prob = octave_normcdf(optimalThresholds, mean1, ...
        standardDeviation1);
    error1 = prior1 * (1 - prob);
    prob = octave_normcdf(optimalThresholds, mean2, ...
        standardDeviation2);
    error2 = prior2 * prob;
    BayesError = error1+error2;
    return;
end

if (prior1 ~= prior2)
    %Caso geral: as gaussianas têm variâncias diferentes e
    %probabilidades a priori diferentes. É necessário calcular o erro de Bayes
    %levando em conta que há dois limiares.
    error('General case not implemented yet!');
end

%4º caso: as gaussianas têm variâncias diferentes, mas uniforme
%probabilidades a priori. Resolver equação de segundo grau
a = v2 - v1; %variável auxiliar
delta = sqrt(b*b-4.0*a*c);
if a>0 %a é positivo, logo x2 é maior que x1    
    x1=(-b-delta)/(2.0*a);
    x2=(-b+delta)/(2.0*a);
else
    x1=(-b+delta)/(2.0*a);
    x2=(-b-delta)/(2.0*a);    
end

prob1 = octave_normcdf(x1, mean1, standardDeviation1);
prob2 = octave_normcdf(x2, mean1, standardDeviation1);

%double prob = normcdf([x1 x2],u1,s1);
%Assume a mesma probabilidade a priori: 0.5
error1 = 0.5 * (1.0 - (prob2-prob1));

prob1 = octave_normcdf(x1, mean2, standardDeviation2);
prob2 = octave_normcdf(x2, mean2, standardDeviation2);
%prob = normcdf([x1 x2],u2,s2);
error2 = 0.5 * (prob2-prob1);
pe = error1 + error2;

optimalThresholds = [x1 x2];
BayesError = pe;
