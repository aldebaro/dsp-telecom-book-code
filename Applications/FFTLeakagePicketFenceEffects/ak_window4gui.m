function varargout = ak_window4gui(varargin)
% AK_WINDOW4GUI código MATLAB para ak_window4gui.fig
%      AK_WINDOW4GUI, por si só, cria uma nova AK_WINDOW4GUI ou traz para frente a existente
%      singleton*.
%
%      H = AK_WINDOW4GUI returns the handle to a new AK_WINDOW4GUI or the handle to
%      o singleton* existente.
%
%      AK_WINDOW4GUI('CALLBACK',hObject,eventData,handles,...) chama a
%      função chamada CALLBACK em AK_WINDOW4GUI.M com os argumentos de entrada fornecidos.
%
%      AK_WINDOW4GUI('Property','Value',...) cria uma nova AK_WINDOW4GUI ou traz para frente a
%      singleton* existente. Começando pela esquerda, os pares propriedade-valor são
%      aplicado à GUI antes de ak_window4gui_OpeningFcn ser chamada. Um
%      nome de propriedade não reconhecido ou valor inválido faz com que a aplicação da propriedade
%      stop. Todas as entradas são passadas para ak_window4gui_OpeningFcn via varargin.
%
%      *Veja as opções de GUI no menu Tools do GUIDE.  Escolha "GUI allows only one
%      instância a executar (singleton)".
%
% Ver também: GUIDE, GUIDATA, GUIHANDLES

% Edite o texto acima para modificar a resposta de ajuda de ak_window4gui

% Última modificação por GUIDE v2.5 02-Sep-2014 17:02:19

% Início do código de inicialização - NÃO EDITE
gui_Singleton = 1;
gui_State = struct('gui_Name',       mfilename, ...
                   'gui_Singleton',  gui_Singleton, ...
                   'gui_OpeningFcn', @ak_window4gui_OpeningFcn, ...
                   'gui_OutputFcn',  @ak_window4gui_OutputFcn, ...
                   'gui_LayoutFcn',  [] , ...
                   'gui_Callback',   []);
if nargin && ischar(varargin{1})
    gui_State.gui_Callback = str2func(varargin{1});
end

if nargout
    [varargout{1:nargout}] = gui_mainfcn(gui_State, varargin{:});
else
    gui_mainfcn(gui_State, varargin{:});
end
% Fim do código de inicialização - NÃO EDITAR


% --- Executa imediatamente antes de ak_window4gui ficar visível.
function ak_window4gui_OpeningFcn(hObject, eventdata, handles, varargin)
% Esta função não possui argumentos de saída; veja OutputFcn.
% hObject    handle para figure
% eventdata  reservado - a ser definido em uma versão futura do MATLAB
% handles    estrutura com handles e dados do usuário (ver GUIDATA)
% varargin   argumentos de linha de comando para ak_window4gui (veja VARARGIN)

% Escolhe a saída padrão de linha de comando para ak_window4gui
handles.output = hObject;

% Atualiza a estrutura handles
guidata(hObject, handles);

% UIWAIT faz ak_window4gui aguardar a resposta do usuário (veja UIRESUME)
% uiwait(handles.figure1);


% --- As saídas desta função são retornadas à linha de comando.
function varargout = ak_window4gui_OutputFcn(hObject, eventdata, handles) 
% varargout  cell array para retornar argumentos de saída (veja VARARGOUT);
% hObject    handle para figure
% eventdata  reservado - a ser definido em uma versão futura do MATLAB
% handles    estrutura com handles e dados do usuário (ver GUIDATA)

% Obter saída padrão da linha de comando a partir da estrutura handles
varargout{1} = handles.output;



function xlength_Callback(hObject, eventdata, handles)
% hObject    handle para xlength (ver GCBO)
% eventdata  reservado - a ser definido em uma versão futura do MATLAB
% handles    estrutura com handles e dados do usuário (ver GUIDATA)

% Dicas: get(hObject,'String') retorna o conteúdo de xlength como texto
%        str2double(get(hObject,'String')) retorna o conteúdo de xlength como double


% --- Executa durante a criação do objeto, após definir todas as propriedades.
function xlength_CreateFcn(hObject, eventdata, handles)
% hObject    handle para xlength (ver GCBO)
% eventdata  reservado - a ser definido em uma versão futura do MATLAB
% handles    vazio - handles não criados até que todas as CreateFcns sejam chamadas

% Dica: controles de edição geralmente têm fundo branco no Windows.
%       Ver ISPC e COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end



function xamp_Callback(hObject, eventdata, handles)
% hObject    handle para xamp (ver GCBO)
% eventdata  reservado - a ser definido em uma versão futura do MATLAB
% handles    estrutura com handles e dados do usuário (ver GUIDATA)

% Dicas: get(hObject,'String') retorna o conteúdo de xamp como texto
%        str2double(get(hObject,'String')) retorna o conteúdo de xamp como double


% --- Executa durante a criação do objeto, após definir todas as propriedades.
function xamp_CreateFcn(hObject, eventdata, handles)
% hObject    handle para xamp (ver GCBO)
% eventdata  reservado - a ser definido em uma versão futura do MATLAB
% handles    vazio - handles não criados até que todas as CreateFcns sejam chamadas

% Dica: controles de edição geralmente têm fundo branco no Windows.
%       Ver ISPC e COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end


% --- Executa ao pressionar o botão em pushbutton1.
function pushbutton1_Callback(hObject, eventdata, handles)
% hObject    handle para pushbutton1 (ver GCBO)
% eventdata  reservado - a ser definido em uma versão futura do MATLAB
% handles    estrutura com handles e dados do usuário (ver GUIDATA)

xamp = get(handles.xamp, 'String');
eval(['A = [' xamp '];']);

xlength = get(handles.xlength, 'String');
eval(['N = [' xlength '];']);

ssinc1 = get(handles.xsinc1, 'Value');
ssinc2 = get(handles.xsinc2, 'Value');
stone1 = get(handles.xtone1, 'Value');
stone2 = get(handles.xtone2, 'Value');
sreference = get(handles.xreference, 'Value');
sdtft = get(handles.xdtft, 'Value');
sfft = get(handles.xfft, 'Value');
speed = get(handles.slider2, 'Value');

axes(handles.axes1)
cla reset
deltaW=2*pi/N; %Resolução da FFT em rad
fftFrequencyGrid=-pi:deltaW:pi-deltaW; %Frequências da FFT em rad
Nlarge=N*10; %use uma grade de frequências com um múltiplo de N
w=-pi:2*speed*pi/Nlarge:pi; %grade de frequência: resolução melhor que a grade da FFT
%% Criar uma sinc apenas para plotagem, de -8*pi a 8*pi
wsinc=-8*pi:2*pi/Nlarge:8*pi-(2*pi/Nlarge); %frequência para gráficos de sinc
if 0 %a janela é centralizada, com valores não nulos de n=-M a M
    M=4; %o número total de amostras não nulas é 2*M+1
    mySinc = (A/2)*sin(((2*M+1)/2)*wsinc)./sin(wsinc/2);
else %a janela não é centralizada, com valores não nulos de n=0 a N-1
    mySinc = (A/2)*sin((N/2)*wsinc)./sin(wsinc/2) .* ...
        exp(-j*((N-1)/2)*wsinc); %precisa adicionar componente de fase linear
end
if 0 %habilite caso queira ver a sinc que será usada
    subplot(211); plot(wsinc/pi,abs(mySinc)), axis tight,
    title('Mag and phase of sinc');
    subplot(212); plot(wsinc/pi,angle(mySinc)), axis tight, pause
end

%% Mostrar o resultado para um cosseno com frequência wc
for k=1:length(w)  %laço sobre todas as frequências na grade escolhida
    cla, hold on; %limpar a figura e manter os gráficos
    axes(handles.axes1)
    wc=w(k); %escolhe a frequência do cosseno
    %mostrar as duas funções sinc após a convolução com os 2 impulsos do cosseno
    %Usa um truque e apenas desloca a abscissa
    if ssinc1 == 1 
        plot((wsinc-wc)/pi,abs(mySinc),'b','DisplayName', 'Sinc 1'); %sinc à direita - sinc 1
    end
    if ssinc2 == 1
        plot((wsinc+wc)/pi,abs(mySinc),'y','DisplayName', 'Sinc 2'); %sinc à esquerda - sinc 2
    end
    if wc==-pi || wc==pi || wc==0 %nestes casos a FFT mostra apenas um tom
        if stone1 == 1
            stem(wc/pi,A*N,'b','DisplayName', 'Tone 1'); %um tom com amplitude A*N - tom 1 
        end
        if stone2 == 1
            stem(wc/pi,A*N,'y','DisplayName', 'Tone 2'); %repetir apenas para manter a legenda correta - tom 2
        end
        if sreference == 1
        plot([-1,1],[1 1]*A*N,'--k','DisplayName', 'Reference'); % - referência
        end
    else %há os tons de frequência positiva e negativa
        if stone1 == 1 
            stem(-wc/pi,A*N/2,'b','DisplayName', 'Tone 1');%amplitudes=A*N/2 - tone 1
        end
        if stone2 == 1
            stem(wc/pi,A*N/2,'y','DisplayName', 'Tone 2');%amplitudes=A*N/2 - tone 2
        end
        if sreference == 1
        plot([-1,1],[1 1]*A*N/2,'--k','DisplayName', 'Reference'); % - referência
        end
    end
    %Agora, plote o somatório das duas sincs (obtenha seu efeito combinado)
    w2=-pi:2*pi/512:pi; %queremos apenas no intervalo de -pi a pi rad
    wr=w2-wc; wl=w2+wc; %frequências à esquerda e à direita
    sumSincs = (A/2)*sin((N/2)*wr)./sin(wr/2).*exp(-j*((N-1)/2)*wr) + ...
        (A/2)*sin((N/2)*wl)./sin(wl/2).*exp(-j*((N-1)/2)*wl); %somatório
    if sdtft == 1
        plot(w2/pi,abs(sumSincs),'g-','DisplayName', 'DTFT') %plotar apenas a magnitude - DTFT
    end 
    x=A*cos(wc*(0:N-1)); %gerar o cosseno
    if sfft == 1
        stem(fftFrequencyGrid/pi,fftshift(abs(fft(x))),'rx','DisplayName', 'FFT'); %mostrar resultado da FFT - FFT
    end
    title(['Cosine frequency \Omega_c = ' num2str(wc) ' rad.' ...
        ' FFT is sampling the DTFT (sum of sincs)']);
    axis([-1 1 A*N*[-0 1]]) %recortar o gráfico
    xlabel('Normalized frequency \Omega / \pi');
    ylabel('FFT  X[k] and DTFT   {X(e^{j\Omega})} magnitudes');    
    legend show
    drawnow
end

% --- Executa ao pressionar o botão em xsinc1.
function xsinc1_Callback(hObject, eventdata, handles)
% hObject    handle para xsinc1 (ver GCBO)
% eventdata  reservado - a ser definido em uma versão futura do MATLAB
% handles    estrutura com handles e dados do usuário (ver GUIDATA)

% Dica: get(hObject,'Value') retorna o estado de alternância de xsinc1


% --- Executa ao pressionar o botão em xsinc2.
function xsinc2_Callback(hObject, eventdata, handles)
% hObject    handle para xsinc2 (ver GCBO)
% eventdata  reservado - a ser definido em uma versão futura do MATLAB
% handles    estrutura com handles e dados do usuário (ver GUIDATA)

% Dica: get(hObject,'Value') retorna o estado de alternância de xsinc2

% --- Executa ao pressionar o botão em xtone1.
function xtone1_Callback(hObject, eventdata, handles)
% hObject    handle para xtone1 (ver GCBO)
% eventdata  reservado - a ser definido em uma versão futura do MATLAB
% handles    estrutura com handles e dados do usuário (ver GUIDATA)

% Dica: get(hObject,'Value') retorna o estado de alternância de xtone1

% --- Executa ao pressionar o botão em xtone2.
function xtone2_Callback(hObject, eventdata, handles)
% hObject    handle para xtone2 (ver GCBO)
% eventdata  reservado - a ser definido em uma versão futura do MATLAB
% handles    estrutura com handles e dados do usuário (ver GUIDATA)

% Dica: get(hObject,'Value') retorna o estado de alternância de xtone2

% --- Executa ao pressionar o botão em xreference.
function xreference_Callback(hObject, eventdata, handles)
% hObject    handle para xreference (ver GCBO)
% eventdata  reservado - a ser definido em uma versão futura do MATLAB
% handles    estrutura com handles e dados do usuário (ver GUIDATA)

% Dica: get(hObject,'Value') retorna o estado de alternância de xreference

% --- Executa ao pressionar o botão em xdtft.
function xdtft_Callback(hObject, eventdata, handles)
% hObject    handle para xdtft (ver GCBO)
% eventdata  reservado - a ser definido em uma versão futura do MATLAB
% handles    estrutura com handles e dados do usuário (ver GUIDATA)

% Dica: get(hObject,'Value') retorna o estado de alternância de xdtft

% --- Executa ao pressionar o botão em xfft.
function xfft_Callback(hObject, eventdata, handles)
% hObject    handle para xfft (ver GCBO)
% eventdata  reservado - a ser definido em uma versão futura do MATLAB
% handles    estrutura com handles e dados do usuário (ver GUIDATA)

% Dica: get(hObject,'Value') retorna o estado de alternância de xfft


% --- Executa ao pressionar o botão em pushbutton2.
function pushbutton2_Callback(hObject, eventdata, handles)
% hObject    handle para pushbutton2 (ver GCBO)
% eventdata  reservado - a ser definido em uma versão futura do MATLAB
% handles    estrutura com handles e dados do usuário (ver GUIDATA)
close(akwindow4gui);

% --- Executa ao mover o controle deslizante.
function slider2_Callback(hObject, eventdata, handles)
% hObject    handle para slider2 (ver GCBO)
% eventdata  reservado - a ser definido em uma versão futura do MATLAB
% handles    estrutura com handles e dados do usuário (ver GUIDATA)

% Dicas: get(hObject,'Value') retorna a posição do controle deslizante
%        get(hObject,'Min') and get(hObject,'Max') to determine range of slider
stepval=get(handles.slider2,'Value');
set(handles.speedtext,'String',stepval);   

% --- Executa durante a criação do objeto, após definir todas as propriedades.
function slider2_CreateFcn(hObject, eventdata, handles)
% hObject    handle para slider2 (ver GCBO)
% eventdata  reservado - a ser definido em uma versão futura do MATLAB
% handles    vazio - handles não criados até que todas as CreateFcns sejam chamadas

% Dica: controles deslizantes geralmente têm fundo cinza-claro.
if isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor',[.9 .9 .9]);
end

% --- Executa ao pressionar o botão em pausebutton.
function pausebutton_Callback(hObject, eventdata, handles)
% hObject    handle para pausebutton (ver GCBO)
% eventdata  reservado - a ser definido em uma versão futura do MATLAB
% handles    estrutura com handles e dados do usuário (ver GUIDATA)

% Dica: get(hObject,'Value') retorna o estado de alternância de pausebutton
