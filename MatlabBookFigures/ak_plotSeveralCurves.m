function ak_plotSeveralCurves(abscissa, matrix)
% function ak_plotSeveralCurves(abscissa, matrix)
%plotar várias curvas

%AK: Eu achei que havia um bug com plot. Não há necessidade desta rotina.

[m,n]=size(matrix);
if length(abscissa)~=m
    error('length(abscissa)~=m')
end

map=jet(n);
clf
hold on
for ii=1:n
    plot(abscissa,matrix(:,ii),'Color',map(ii,:));
    pause
end
hold off