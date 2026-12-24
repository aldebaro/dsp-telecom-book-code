N=10000; %total number of samples
x=rand(1,N); %create some very long vector
L=50; %number of samples per frame (or block)
M=floor(N/L); %number of blocks, floor may discard last block samples
powerPerBlock=zeros(M,1); %pre-allocate space
for k=0:M-1 %following the book convention
    beginIndex = k*L+1; %index of the k-th block start
    endIndex = beginIndex+L-1; %k-th block end index
    xk=x(beginIndex:endIndex); %the samples of k-th block
    powerPerBlock(k+1)=mean(abs(xk).^2); %estimate power of block xk
end
clf; subplot(211); plot(x); subplot(212); plot(powerPerBlock) %plot
