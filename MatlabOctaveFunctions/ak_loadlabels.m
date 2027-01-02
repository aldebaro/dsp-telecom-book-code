function [marks, labels] = ak_loadlabels(labelsFileName)
% function [marks, labels] = ak_loadlabels(labelsFileName)
%Lê arquivo de texto com transcrições.

fp =fopen(labelsFileName,'r');

index = 1;
labels = '';
while 1
   [endp,cnt]=fscanf(fp,'%d %d',2);	
   if cnt ~=2
      break;
   else
      lab = fscanf(fp,'%s',1);
      marks(index,1) = endp(1);
      marks(index,2) = endp(2);
      labels = char(labels,lab);
      index = index + 1;
   end
end
%linha em branco adicionada, portanto exclua-a
labels(1,:)=[];
fclose(fp);