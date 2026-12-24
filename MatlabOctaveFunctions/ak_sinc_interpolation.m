function [xt, t, x_parcels] = ak_sinc_interpolation(xn, Ts, origin_n0, textra)
%function [xt, t, x_parcels] = ak_sinc_interpolation(xn, Ts, origin_n0, textra)
%Illustrate ideal sinc interpolation of discrete-time samples xn with
%sampling interval Ts, starting at sample index origin_n0 and extending
%by textra seconds around origin_n0*Ts.
if nargin < 2
    Ts = 1;
end
if nargin < 3
    origin_n0 = 0; %assume x[n] starts at 0
end
if nargin < 4
    textra = 5*Ts;
end
nextra = ceil(textra/Ts);

num_discrete_samples = length(xn);

nstart = origin_n0-nextra;
nend = origin_n0+nextra;

%% Adopt a faster sampling rate for increased resolution
L=2000; %oversampling factor
%use m=n*L instead of n to relate m and n
mstart = nstart*L;
mend = nend*L;
total_samples = mend - mstart + 1;

x_parcels = zeros(num_discrete_samples, total_samples);
xt = zeros(1, total_samples);
T=Ts/L; %small sampling interval for increased resolution
t = (mstart:mend)*T;
n = origin_n0:(origin_n0+num_discrete_samples-1);

for nn=1:num_discrete_samples
    this_n = n(nn);
    %We are always delaying signals by n*Ts
    my_sinc=xn(nn)*sinc((t-this_n*Ts)/Ts); %sinc centered at this_n*Ts
    x_parcels(nn,:)=my_sinc;
    xt = xt + my_sinc;
end

if nargout < 1
    plot(t,xt,'LineWidth',1.5);
    C=get(gca,'colororder');
    newcolors = [0.83 0.14 0.14
             1.00 0.54 0.00
             0.47 0.25 0.80];
    C=[C(1,:)
        newcolors
        C(2:end,:)];
    set(gca,'colororder',C);
    [num_colors, ~] = size(C);
    hold on
    for i=1:num_discrete_samples
        j=rem(i,num_colors-1)+2; %skip the color already used
        plot(t,x_parcels(i,:),'--','Color',C(j,:));
        stem(n*Ts,xn,'Color',C(j,:));
        plot(n(i)*Ts,xn(i),'x','MarkerSize',20,'Color',C(j,:),'LineWidth',2.5);
    end
    y_zeros = t(1):Ts:t(end);
    stem(y_zeros,zeros(1,length(y_zeros)),'o','Color','k');
    xlabel('t (s)');
    ylabel('x(t)')
    hold off
end
