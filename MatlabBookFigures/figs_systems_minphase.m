%% Book figure [minphase_example]: Frequency responses of $H_{non}(z)$ and its minimum-phase
%  counterpart $H_{min}(z)$.
snip_systems_minphase
axis tight
xlabel('Normalized Frequency (\times \pi rad/sample)');
subplot(211), ylabel('Magnitude'), grid
myaxis = axis; myaxis(2)=1; axis(myaxis);
subplot(212), ylabel('Phase (rad)'), grid
myaxis = axis; myaxis(2)=1; axis(myaxis);
writeEPS('minphase_example')

%group delay
%% Book figure [minphase_groupdelay]: Group delay for the non-minimum and minimum phase systems of
%  Fig. minphase_example.
clf
[D,w]=grpdelay(B,A); %group delay for original H(z)
[Dmin,w]=grpdelay(Bmin,A); w=w/pi; %for minimum phase H(z)
%w = w/pi;
h = plot(w,D,w,Dmin);
ak_styleCurves(h);
axis tight
xlabel('Normalized Frequency (\times \pi rad/sample)');
myaxis = axis; myaxis(2)=1; axis(myaxis);
ylabel('Group delay (samples)')
legend('non-min','min-phase'), grid
writeEPS('minphase_groupdelay')
