function outImage=ak_dctdemo(imageFile, numCoeffToKeep, blockSize)
%function outImage=ak_dctdemo(imageFile, numCoeffToKeep, blockSize)
%Entradas:
%   imageFile => input file name, e.g., 'c:/myimage.jpg'
%   numCoeffToKeep => number of DCT coefficients to be used
%   blockSize => block size, e.g., use 8 for a block of 8x8 pixels
%Saída: 
%   outImage => reconstructed image
%Exemplo de uso (esta imagem GIF está na pasta MatlabBookFigures):
% outImage=ak_dctdemo('lenna_bw.gif',3,8); imagesc(outImage)

[im,map]=imread(imageFile);
%im=uint8(magic(8))
[M N D]=size(im);
disp([num2str(M) 'x' num2str(N) ' pixels image with ' ...
    num2str(D) ' components']);

numRows = floor(M/blockSize);
numColumns = floor(N/blockSize);

outImage=zeros(size(im)); %pré-aloca espaço em memória

%encontrar os coeficientes que devem ser descartados. Use um
%varredura em zigue-zague
mask=ak_getZigzagMask(numCoeffToKeep, blockSize);
coeffIndicesToDiscard = find(mask==0);

blockNum=0; %número de blocos processados
disp('Processing...');
for d=1:D
    X = double(im(:,:,d)); %extrair cada componente
    for i=0:numRows-1
        for j=0:numColumns-1
           rb = i*blockSize+1; %índice da primeira linha (início)
           re = rb+blockSize-1; %último índice (end)
           cb = j*blockSize+1; %primeiro índice para a coluna
           ce = cb+blockSize-1;
           block=X(rb:re,cb:ce); %extrair bloco
           dctCoeff=octave_dct2(block); %calcular a DCT
           dctCoeff(coeffIndicesToDiscard)=0; %descartar
           %calcular a IDCT
           outImage(rb:re,cb:ce,d)=octave_idct2(dctCoeff);
           blockNum=blockNum+1; %atualizar contador de blocos
        end
    end
end
disp([num2str(blockNum) ' blocks processed']);

%desabilitado abaixo porque não parece necessário
if 0 %converter os pixels da imagem para uma faixa de 0 a 255
    minimum = min(outImage(:));
    maximum= max(outImage(:));
    outImage = 255 * (outImage-minimum)/(maximum-minimum);
end

outImage = uint8(outImage); %converter de double para uint8
errorImage = im-outImage;
PSNR=10*log10(255^2 / mean(errorImage(:).^2));
disp(['PSNR = ' num2str(PSNR) ' dB and ' ...
  'Max abs error = ' num2str(max(abs(errorImage(:))))]);
colormap(map); %use o mapa de cores adequado
image(outImage)
axis off         %Remove marcações e números dos eixos
axis image       %Definir a razão de aspecto para obter pixels quadrados
