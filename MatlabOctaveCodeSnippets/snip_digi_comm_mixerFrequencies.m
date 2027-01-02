RFfreq=1400; %Frequência de RF de interesse (portadora)
IFfreq=455; %frequência intermediária, assumido: IFfreq < RFfreq
LOh=RFfreq+IFfreq %frequência de LO com injeção pelo lado alto (high-side)
LOl=RFfreq-IFfreq  %frequência de LO com injeção pelo lado inferior
IMh=RFfreq+2*IFfreq %freq. imagem para o lado alto (ou, IMh=LOh+IFfreq)
IMl=RFfreq-2*IFfreq %imagem para lado baixo (ou, alternativamente, IMl=LOl-IFfreq)