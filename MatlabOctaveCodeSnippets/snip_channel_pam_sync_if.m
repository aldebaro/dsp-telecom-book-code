BWpam = 0.2; %largura de banda do sinal em MHz (200 kHz)
fc = 900; %frequência da portadora em MHz (900 MHz)
fmax = 40/1e6*fc; %deslocamento absoluto máximo de frequência em MHz (40 ppm)
fIFmin = fmax + BWpam %frequência intermediária mínima
fIFmax = 0.5*(fc - BWpam) - fmax %frequência intermediária máxima