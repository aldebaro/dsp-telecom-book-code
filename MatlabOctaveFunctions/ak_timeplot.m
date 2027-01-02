function ak_timeplot(x,y,varargin)
% function ak_timeplot(x,y,varargin)
%Plota a série temporal y na abscissa x

linewidth = 2;

plot(x,y,'LineStyle','-', 'LineWidth',linewidth, ...
    varargin{:});

xlabel('Time (s)');
ylabel('Amplitude');