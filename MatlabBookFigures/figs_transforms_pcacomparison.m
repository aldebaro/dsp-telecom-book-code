close all
clear all
%gerar N vetores gaussianos bidimensionais
C=[1 0.9   %matriz de covariância
    0.9 4];
mu=[1 3];  %média
N=500;     %número de exemplos
randn('state',3); %definir semente para permitir replicar o resultado
x=octave_mvnrnd(mu,C,N); %cada linha é um vetor gaussiano 2-d

s1 = ak_plotStyle(1);
s2 = ak_plotStyle(2);
s3 = ak_plotStyle(3);

%plotar dados
plot(x(:,1),x(:,2),'x','Color',[0.55 0.55 0.55],'MarkerSize',5,'Tag','AK_STYLED')
axis([-4 10 -4 10])
xlabel('x_1'); ylabel('x_2')
set(gca,'DataAspectRatio',[1 1 1]) %magnitudes relativas ao longo de cada eixo

%encontrar a base de Gram-Schmidt
[Ah_gs,A_gs]=ak_gram_schmidt(x); %os vetores são organizados em colunas
h=ak_drawvector(A_gs(1,1),A_gs(2,1));
set(h,'Color',s3.color,'LineStyle','--','LineWidth',2.0,'Tag','AK_STYLED');
h=ak_drawvector(A_gs(1,2),A_gs(2,2));
set(h,'Color',s3.color,'LineStyle','--','LineWidth',2.0,'Tag','AK_STYLED');
text(A_gs(1,1),A_gs(1,2),'Gram-Schmidt (dashed)','FontSize',12,'FontWeight',...
    'bold','Color',s3.color)

%encontrar a base PCA: colunas de A
[Ah,A,V] = ak_pcamtx(x);
h=ak_drawvector(A(1,1),A(2,1));
set(h,'Color',s1.color,'LineStyle','-','LineWidth',2.2,'Tag','AK_STYLED');
h=ak_drawvector(A(1,2),A(2,2));
set(h,'Color',s1.color,'LineStyle','-','LineWidth',2.2,'Tag','AK_STYLED');

text(-3,1,'PCA (solid)','FontSize',12,'FontWeight',...
    'bold','Color',s1.color)

writeEPS('compare_pca_gramschmidt','font12Only');

%agora projetar os dados usando PCA
clf
%precisa multiplicar N vetores pela matriz PCA Ah, mas quer evitar um laço
%nota: se x e y são vetores coluna, então y = Ah x. Alternativamente, pode-se
%poderia usar vetores linha: y^T = (Ah x)^T = x^T Ah^T
if 1 %subtrai a média
    means_replicated = repmat(mu,N,1); %para subtrair a média
    %y=transpose(transpose(Ah)*transpose(x-means_replicated));
    y=Ah*transpose(x-means_replicated);
else
    y=Ah*transpose(x);
    %y=transpose(transpose(Ah)*transpose(x));
end
plot(x(:,1),x(:,2),'x','Color',s2.color,'MarkerSize',6,'Tag','AK_STYLED') %obs: vetores linha
hold on
plot(y(1,:),y(2,:),'o','Color',s1.color,'MarkerFaceColor','w','MarkerSize',5,'Tag','AK_STYLED') %obs: vetores coluna
grid on;
xlabel('x_1 for original data and y_1 for PCA'); 
ylabel('x_2 for original data and y_2 for PCA'); 
legend('original data','PCA transformed')
writeEPS('pca_projecteddata','font12Only');

%agora projetar os dados usando Gram-Schmidt
clf
%precisa multiplicar N vetores pela matriz de Gram-Schmidt A_gs, mas quer evitar
%um laço
%nota: se x e y são vetores coluna, então y = Ah x. Alternativamente, pode-se
%poderia usar vetores linha: y^T = (Ah x)^T = x^T Ah^T

%y=transpose(transpose(A_gs)*transpose(x));
y=Ah_gs*transpose(x);
plot(x(:,1),x(:,2),'x','Color',s2.color,'MarkerSize',6,'Tag','AK_STYLED') %obs: vetores linha
hold on
plot(y(1,:),y(2,:),'o','Color',s1.color,'MarkerFaceColor','w','MarkerSize',5,'Tag','AK_STYLED') %obs: vetores coluna
grid on;
xlabel('x_1 for original data and y_1 for Gram-Schmidt'); 
ylabel('x_2 for original data and y_2 for Gram-Schmidt'); 
legend('original data','Gram-Schmidt transformed')
writeEPS('gram-schmidt_projecteddata','font12Only');