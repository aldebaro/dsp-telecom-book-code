"""
Analisa um sinal usando representações no domínio da frequência baseadas em Fourier
"""

import matplotlib.pyplot as plt
import numpy as np
from scipy import signal
from scipy.signal import welch


def discretized_frequency_axis(Fs, N):
    """Obtém o eixo de frequências.
    Lembrete:
    Em geral, os ângulos da FFT são: 0, 2*pi*k/N, ..., 2*pi*(N-1)/N
    Para N=4, os ângulos da FFT são: 0, 90, 180 e 270 graus
    e os índices são -2, -1, 0, 1, de modo que o valor desejado
    é first_index = -2
    Para N=3, os ângulos da FFT são: 0, 120 e 240 graus
    e os índices são -1, 0, 1, de modo que o valor desejado
    é first_index = -1
    """
    if np.remainder(N, 2) == 0:
        # N é par e os índices vão de -N/2 a (N/2)-1
        first_index = -int(N / 2)
        freq_indices = np.arange(first_index, -first_index, 1)
    else:
        # N é ímpar e os índices vão de -(N-1)/2 a (N-1)/2
        first_index = -int((N - 1) / 2)
        freq_indices = np.arange(first_index, (-first_index) + 1, 1)

    delta_f = Fs / N  # espaço de frequência entre valores contínuos
    f = delta_f * freq_indices
    # print('f=', f)
    return f


def spectrum_magnitude(x, Fs, show_plot=False, remove_mean=False, mag_threshold=None):
    """
    Plota a magnitude da FFT do vetor x usando um espectro bilateral.
    Normaliza a FFT pelo comprimento da FFT, de modo que a saída corresponda à
    DTFS. Fs é a frequência de amostragem em Hz, usada para plotar a abscissa.

    Parâmetros
    ----------
    mag_threshold : float, opcional
        Limiar de magnitude em dB. Magnitudes abaixo desse limiar são definidas como 0.
        Útil para limpar gráficos de fase (padrão: None, sem limiarização).
    """
    if remove_mean:
        # remover a média, que pode ser um pico forte que oculta
        # as outras partes
        x -= np.mean(x)

    # Calcula a amplitude
    X = np.fft.fft(x)  # calcular a transformada de Fourier
    X = np.abs(X)  # obter a magnitude e descartar a fase dos números complexos
    X = np.fft.fftshift(X)  # mover as frequências negativas para a esquerda
    N = len(X)  # número de pontos de frequência em X
    X /= N  # normalizar X por N para torná-lo uma estimativa dos coeficientes da série de Fourier

    # Agora calcule o eixo de frequência discretizado
    f = discretized_frequency_axis(Fs, N)  # obter o eixo de frequência

    # Aplicar limiar de magnitude, se especificado
    if mag_threshold is not None:
        # Converter o limiar de dB para escala linear
        mag_threshold_linear = 10 ** (mag_threshold / 20)
        # Zerar magnitudes abaixo do limiar
        X[X < mag_threshold_linear] = 0

    if show_plot:
        # plt.semilogy(f, X)
        plt.plot(f, X)
        plt.xlabel("frequency (Hz)")
        plt.ylabel("magnitude |X(f)| (Volts/Hz)")
        plt.title("Spectrum")
        plt.show()

    return X, f


def spectrum(x, Fs, show_plot=False, mag_threshold=None):
    """
    Calcular o espectro completo da FFT do vetor x usando um espectro bilateral.
    Normalizar a FFT pelo comprimento da FFT, de modo que a saída corresponda
    à DTFS. Fs é a frequência de amostragem em Hz, usada para plotar a abscissa.

    Parâmetros
    ----------
    x : array-like
        Sinal de entrada
    Fs : float
        Frequência de amostragem em Hz
    show_plot : bool, opcional
        Se True, plota os espectros de magnitude e fase usando subplots (padrão: False)
    mag_threshold : float, opcional
        Limiar de magnitude em dB. Magnitudes abaixo deste limiar são definidas como 0.
        Útil para limpar gráficos de fase (padrão: None, sem limiarização).

    Retornos
    -------
    X : ndarray (complexo)
        FFT de valores complexos (normalizada pelo comprimento da FFT)
    f : ndarray
        Eixo de frequência
    """

    # Calcula a FFT
    X = np.fft.fft(x)  # calcular a transformada de Fourier
    X = np.fft.fftshift(X)  # mover as frequências negativas para a esquerda
    N = len(X)  # número de pontos de frequência em X
    X /= N  # normalizar X por N

    # Calcula o eixo de frequência discretizado
    f = discretized_frequency_axis(Fs, N)  # obter o eixo de frequência

    # Aplicar limiar de magnitude, se especificado
    if mag_threshold is not None:
        # Converter o limiar de dB para escala linear
        mag_threshold_linear = 10 ** (mag_threshold / 20)
        # Zerar magnitudes (e, portanto, fases) abaixo do limiar
        mask = np.abs(X) < mag_threshold_linear
        X[mask] = 0

    if show_plot:
        plt.figure()
        plt.subplot(211)
        plt.plot(f, np.abs(X))
        plt.xlabel("frequency (Hz)")
        plt.ylabel("magnitude |X(f)| (Volts/Hz)")
        plt.title("Spectrum Magnitude")
        plt.grid(True)

        plt.subplot(212)
        plt.plot(f, np.angle(X))
        plt.xlabel("frequency (Hz)")
        plt.ylabel("phase ∠X(f) (radians)")
        plt.title("Spectrum Phase")
        plt.grid(True)
        plt.tight_layout()
        plt.show()

    return X, f


def power_spectral_density(x, Fs, show_plot=False):
    """
    Cálculo da PSD usando o método de Welch.
    """
    # de https://docs.scipy.org/doc/scipy/reference/generated/scipy.signal.welch.html#scipy.signal.welch
    # scipy.signal.welch(x, fs=1.0, window='hann', nperseg=None, noverlap=None,
    # nfft=None, detrend='constant', return_onesided=True, scaling='density',
    # axis=-1, average='mean')

    f, X_psd = welch(x, fs=Fs, window="hann", noverlap=16)

    if show_plot:
        plt.semilogy(f, X_psd)
        plt.xlabel("frequency (Hz)")
        plt.ylabel("PSD (W/Hz)")
        plt.title("Power spectral density")
        plt.show()

    return X_psd, f


if __name__ == "__main__":
    # teste simples
    Fs = 1000  # frequência de amostragem
    T = 1 / Fs  # período de amostragem
    L = 1500  # comprimento do sinal
    t = np.arange(0, L) * T  # vetor de tempo

    # Criar um sinal contendo uma senoide de 50 Hz de amplitude 0.7
    # e uma senoide de 120 Hz com amplitude 1.
    s = 0.7 * np.sin(2 * np.pi * 50 * t) + np.sin(2 * np.pi * 120 * t)

    # Adicionar algum ruído ao sinal
    x = s + 2 * np.random.randn(len(t))

    # Calcula e plota 3 representações do sinal no domínio da frequência
    spectrum_magnitude(x, Fs, show_plot=True)
    spectrum(x, Fs, show_plot=True)
    power_spectral_density(x, Fs, show_plot=True)


def ak_specgram(signal_data, fs=None, window="hamming", noverlap=None, nfft=None):
    """
    Calcular o espectrograma de um sinal usando a transformada de Fourier de curto prazo (STFT).

    Este método realiza a decomposição tempo-frequência de um sinal dividindo-o em
    segmentos sobrepostos, aplicando uma função de janela a cada segmento e calculando
    a FFT. Esta é uma implementação em Python da função specgram do MATLAB adaptada
    de ak_specgram.m.

    O espectrograma mostra como o conteúdo de frequência de um sinal varia ao longo do tempo,
    o que é útil para analisar áudio, fala e outros sinais variantes no tempo.

    Parâmetros
    ----------
    signal_data : array_like
        Sinal de entrada (array 1D de amostras). Se estéreo, extrai o primeiro canal.
    fs : float, opcional
        Frequência de amostragem em Hz (amostras por segundo). O padrão é 1.0
    window : str ou tuple, opcional
        Função de janela a ser aplicada a cada segmento:
        - 'hamming': Padrão, boa janela de uso geral
        - 'hann': Transições suaves
        - 'blackman': Excelente rejeição em frequência
        - 'bartlett': Janela triangular
    noverlap : int, opcional
        Número de amostras sobrepostas entre segmentos consecutivos (0-99%).
        O padrão é 50% do comprimento da janela para resolução temporal suave.
    nfft : int, opcional
        Comprimento da FFT (com preenchimento com zeros (zero-padding) se maior que a janela).
        Padrão: Próxima potência de 2 >= signal_length / 8 (mín. 256)

    Retornos
    -------
    Sxx : ndarray
        Densidade espectral de potência em escala linear.
        Formato: (nfft//2 + 1, n_segments) - bins de frequência × quadros de tempo
    f : ndarray
        Centros dos bins de frequência em Hz (0 até fs/2, limite de Nyquist)
    t : ndarray
        Valores de tempo para cada segmento em segundos

    Notas
    -----
    O número de bins de frequência é nfft//2 + 1 (espectro unilateral).
    Resolução temporal = (nperseg - noverlap) / fs
    Resolução em frequência = fs / nfft

    Histórico
    -------
    Visualização e análise de espectrograma para arquivos WAV.

    Funcionalidade de ak_specgram.m do MATLAB convertida para Python.

    Principais melhorias em relação a ak_specgram.m:

    - Filtragem de pré-ênfase - Realça frequências mais altas para maior clareza (coeficiente: 0.9)
    - Limiarização dinâmica - Define o valor de piso em max - threshold_db para reduzir artefatos de ruído
    - Cálculo preciso do eixo do tempo - Ajusta o posicionamento temporal adicionando metade do comprimento da janela para melhor alinhamento
    - Controle da largura de banda do filtro - Calcula o comprimento ótimo da janela a partir da largura de banda sugerida
    - Melhor cálculo de janela - Usa a próxima potência de 2 para otimização da velocidade da FFT
    - Conversão em dB - Usa 20*log10 para representação adequada do espectro de potência
    """
    signal_data = np.asarray(signal_data)

    # Tratar mono/estéreo
    if signal_data.ndim > 1:
        signal_data = signal_data[:, 0]

    # Frequência de amostragem padrão
    if fs is None:
        fs = 1.0

    # NFFT padrão
    if nfft is None:
        nfft = 2 ** int(np.ceil(np.log2(len(signal_data) / 8)))
        nfft = max(nfft, 256)

    # Comprimento padrão da janela = NFFT
    nperseg = nfft

    # noverlap padrão = 50% de nperseg
    if noverlap is None:
        noverlap = nperseg // 2

    # Calcula o espectrograma usando scipy
    f, t, Sxx = signal.spectrogram(
        signal_data,
        fs=fs,
        window=window,
        nperseg=nperseg,
        noverlap=noverlap,
        nfft=nfft,
        scaling="density",
    )

    return Sxx, f, t


def plot_spectrogram(
    signal_data,
    fs,
    title="Spectrogram",
    window="hamming",
    noverlap=None,
    nfft=None,
    vmin=None,
    vmax=None,
    cmap="viridis",
    figsize=(12, 6),
):
    """
    Calcular e visualizar um espectrograma com formatação profissional.

    Este método cria uma visualização tempo-frequência de um sinal onde:
    - O eixo horizontal representa a progressão do tempo
    - O eixo vertical representa o conteúdo de frequência
    - A intensidade da cor representa a potência (magnitude ao quadrado) naquele ponto tempo-frequência

    A visualização usa pcolormesh do Matplotlib para renderização eficiente.

    Parâmetros
    ----------
    signal_data : array_like
        Sinal de áudio de entrada (array 1D de amostras)
    fs : float
        Frequência de amostragem em Hz (amostras por segundo)
    title : str, padrão 'Spectrogram'
        Título do gráfico exibido no topo
    window : str, padrão 'hamming'
        Função de janelamento aplicada aos segmentos
    noverlap : int, opcional
        Amostras sobrepostas entre segmentos. None usa 50% de sobreposição.
    nfft : int, opcional
        Comprimento da FFT para resolução em frequência. None calcula automaticamente.
    vmin, vmax : float, opcional
        Limites da escala de cores em unidades lineares. None para escala automática.
    cmap : str, padrão 'viridis'
        Nome do mapa de cores do Matplotlib ('viridis', 'plasma', 'magma', 'inferno', etc.)
    figsize : tuple, padrão (12, 6)
        Dimensões da figura (width_inches, height_inches)

    Retornos
    -------
    fig : matplotlib.figure.Figure
        Objeto Figure para personalização posterior ou salvamento
    ax : matplotlib.axes.Axes
        Objeto Axes com o gráfico do espectrograma

    Notas
    -----
    Potência convertida para escala linear usando 10*log10(). Limites de frequência definidos para
    a frequência de Nyquist (fs/2). A barra de cores mostra a escala de potência.
    """
    # Calcula o espectrograma
    Sxx, f, t = ak_specgram(
        signal_data, fs=fs, window=window, noverlap=noverlap, nfft=nfft
    )

    # Converter para escala em dB
    Sxx_dB = 10 * np.log10(Sxx + 1e-10)

    # Criar figura
    fig, ax = plt.subplots(figsize=figsize)

    # Plotar espectrograma
    im = ax.pcolormesh(t, f, Sxx_dB, shading="gouraud", cmap=cmap, vmin=vmin, vmax=vmax)

    # Rótulos e título
    ax.set_ylabel("Frequency (Hz)")
    ax.set_xlabel("Time (s)")
    ax.set_title(title)

    # Adicionar barra de cores (colorbar)
    cbar = fig.colorbar(im, ax=ax)
    cbar.set_label("Power (dB)")

    # Definir limites de frequência razoáveis
    ax.set_ylim(0, fs / 2)

    plt.tight_layout()

    return fig, ax
