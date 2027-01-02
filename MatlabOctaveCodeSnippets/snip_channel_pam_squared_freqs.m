BWpam = 0.2; %largura de banda do sinal em MHz (200 kHz)
fc = 900; %frequência da portadora em MHz (900 MHz)
fdelta = 0.027; %desvio de frequência em MHz (27 kHz)
squaredBW = 2*BWpam; %BW se expande por 2 após elevar ao quadrado
%frequência central positiva (freqs. negativas não mostradas) de cada termo:
f_DC=0+[-squaredBW, squaredBW] %Largura de banda do termo de frequência DC
f_2wc=2*fc+[-squaredBW, squaredBW] %termo com o dobro da frequência da portadora
f_2wcwoffset = 2*(fc+fdelta)+[-squaredBW, squaredBW] %3º termo
f_4wcwoffset = 4*fc+fdelta+[-squaredBW, squaredBW] %4º termo
f_2woffset = 2*fdelta+[-squaredBW, squaredBW] %termo de interesse
