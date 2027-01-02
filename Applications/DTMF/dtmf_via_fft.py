'''
Detecção DTMF baseada em FFT.
Esta é uma ferramenta pedagógica. O algoritmo implementado aqui não é tão eficiente
quanto uma implementação baseada no algoritmo de Goertzel [1,2].

Inspirado no código de Ali Jamali Zavare: https://github.com/alijamaliz/DTMF-detector
Removi a dependência do PyAudio, que pode exigir um compilador C.
E alterei o algoritmo para usar detecção de picos (peak picking).

[1] https://en.wikipedia.org/wiki/Goertzel_algorithm
[2] https://github.com/EliasOenal/multimon-ng/ e https://github.com/EliasOenal/multimon-ng/blob/master/demod_dtmf.c

10 de outubro de 2020 - Aldebaro Klautau - www.lasse.ufpa.br/aldebaro
'''
from scipy.io import wavfile as wav
from scipy.fftpack import fft
from scipy.io import wavfile
#import wave
import numpy as np
import matplotlib.pyplot as plt
from scipy.signal import find_peaks

audio_file_name = 'dial2.wav' #arquivo de entrada no formato WAV
should_plot = False #use True se quiser ver gráficos auxiliares ou False caso contrário
silence_duration = 80e-3 #em segundos, intervalo entre dois tons DTMF. Depende do padrão DTMF
window_duration =  50e-3 # em segundos, janelas de análise. Sugestão: usar como metade da duração DTMF
shift_duration = 10e-3 # em segundos, deslocamento da janela
window_power_threshold = 6 # em dB, abaixo deste limiar em relação ao máximo, a janela é considerada silêncio
frequencies_power_threshold = 10 # em dB, abaixo deste limiar em relação ao máximo, o valor da FFT é considerado zero
spectrum_resolution = 4 #em Hz, resolução do espectro (FFT). Quanto menor este número, maior será o tamanho da FFT
frequency_error_tolerance = 5 #em Hz, tolerância ao erro ao comparar frequências DTMF estimadas com valores nominais

def nextpow2(x):
    return int(np.ceil(np.log2(np.abs(x))))

def extract_block(x, num_block, window_length, window_shift):
    first_sample = num_block * window_shift
    last_sample = first_sample + window_length
    return x[first_sample:last_sample]

def isNumberInArray(array, number, tolerance=5):
    for i in range(number - frequency_error_tolerance, number + frequency_error_tolerance):
        if i in array:
            return True
    return False

DTMF_TABLE = {
    '1': [1209, 697],
    '2': [1336, 697],
    '3': [1477, 697],
    'A': [1633, 697],

    '4': [1209, 770],
    '5': [1336, 770],
    '6': [1477, 770],
    'B': [1633, 770],

    '7': [1209, 852],
    '8': [1336, 852],
    '9': [1477, 852],
    'C': [1633, 852],

    '*': [1209, 941],
    '0': [1336, 941],
    '#': [1477, 941],
    'D': [1633, 941],
} 

# lendo áudio
Fs, signal = wav.read(audio_file_name) #altere para o nome do seu arquivo
Ts = 1.0/Fs #intervalo de amostragem = 1 / (frequência de amostragem)

window_length = round(window_duration / Ts)
window_shift = round(shift_duration / Ts)
silence_length = round(silence_duration / Ts)

print('Some information about file: ', audio_file_name)
print('Sampling frequency = ', Fs, 'Hz')
print('Sampling interval = ', Ts, 's')
print('Window length = ', window_length, 'samples')
print('Window shift = ', window_shift, 'samples')
print('Silence length = ', silence_length, 'samples')
print('')


#escolha uma estratégia para determinar a resolução em frequência (FFT)
if False:
    num_fft = 2 ** nextpow2(window_length) #use FFT com tamanho potência de 2 para maior velocidade
    spectrum_resolution = Fs / num_fft #em Hz
else:
    num_fft = np.ceil(Fs/spectrum_resolution)
    num_fft = 2 ** nextpow2(num_fft) #use FFT com tamanho potência de 2 para maior velocidade
    spectrum_resolution = Fs / num_fft #em Hz

signal_length = len(signal)
#número de janelas a analisar
num_windows = int( (signal_length - window_length) / (window_shift)) + 1
 
#detectar a potência em dB de cada janela de análise. O objetivo é detectar silêncio entre tons DTMF
window_power = np.zeros((num_windows,), float)
for i in range(num_windows):
    signal_window = extract_block(signal, i, window_length, window_shift) #obter uma janela para análise
    energy = np.linalg.norm(signal_window) ** 2 #a norma ao quadrado é a energia 
    average_power = energy / window_length #potência média é a energia normalizada
    if average_power > 0: #evitar log de zero
        window_power[i] = 10.0 * np.log10(average_power) #converter de Watts para dB

if should_plot:
    #plotar o sinal e a potência por janela
    plt.subplot(311)
    plt.plot(signal)
    plt.ylabel('Signal amplitude')
    plt.subplot(312)
    plt.plot(window_power)
    plt.ylabel('Power per window')


max_power = np.max(window_power) #obter a potência máxima sobre todas as janelas
min_power = max_power - window_power_threshold #potência mínima necessária em dB

#use array binário para distinguir DTMF (elemento = 1) ou silêncio (elemento = 0)
#ao encontrar sequências consecutivas de uns, escolha um único representante: o
#com potência máxima. Por exemplo, transforme:
#0 1 1 1 0 0 0
#em:
#0 0 0 1 0 0 0    <= um único 1 representa a sequência de três 1s acima
#assumindo que a quarta janela tem mais potência que a segunda e a terceira.
window_represents_DTMF = np.zeros((num_windows,), int) #inicializar
interval_best_index = -1 #inicializar, melhor índice para a "sequência" atual de uns
interval_max_power = -np.inf #inicializar
for window_index in range(num_windows):
    if window_power[window_index] < min_power: 
        #é um "silêncio", reiniciar:
        interval_best_index = -1 
        interval_max_power = -np.inf
    else: #é uma janela com potência suficiente para ser um potencial DTMF 
        if window_power[window_index] > interval_max_power:
            #a potência atual é maior que a melhor até o momento
            if interval_best_index != -1:
                window_represents_DTMF[interval_best_index] = 0 #apagar a decisão anterior
            #atualizar quem é o "melhor":
            interval_max_power = window_power[window_index]
            interval_best_index = window_index
            window_represents_DTMF[interval_best_index] = 1


#filtrar segmentos de silêncio muito curtos, como 0 0 1 0 0, para torná-lo
#em 0 0 0 0 0 com base em silence_duration em segundos, especificado pelo usuário,
#que já foi convertido para silence_length em amostras
last_found_DTMF = -100000 #inicializar com número negativo
#cada elemento de window_represents_DTMF representa uma janela, não
#uma amostra. Portanto, precisamos definir quantas janelas correspondem à duração do silêncio:
silence_interval_in_windows = int(silence_length / window_shift)
if silence_interval_in_windows < 1:
    silence_interval_in_windows = 1 #deve ser pelo menos 1
for window_index in range(num_windows):
    if window_represents_DTMF[window_index] == 1:
        #verificar a que distância o índice 1 atual está do índice 1 anterior
        difference_in_indices = window_index - last_found_DTMF 
        if difference_in_indices  <= silence_interval_in_windows:
            window_represents_DTMF[window_index] = 0 #inverte o 1 atual, para indicar silêncio agora
        else:
            last_found_DTMF = window_index #atualizar para a próxima iteração

if should_plot:
    #plotar o sinal e a potência por janela
    plt.subplot(313)
    plt.plot(window_represents_DTMF)
    plt.ylabel('DTMF candidates')
    plt.show()


#Nesta etapa, temos uma única janela representando cada tom DTMF.
#Ou seja, se um tom de duração de 200 ms foi mapeado para 4 janelas de 50 ms cada,
#escolhemos uma dentre essas quatro janelas para representar o tom.
#
#O próximo estágio é reconhecer as frequências usando seleção de picos do
#espectro calculado para cada janela
for window_index in range(num_windows):
    if window_represents_DTMF[window_index] == 0:
        continue #pular as janelas que não representam um tom DTMF

    #obter uma única janela do sinal para analisar
    signal_window = extract_block(signal, window_index, window_length, window_shift)

    #Calcular a transformada de Fourier deste quadro do sinal
    fourier_transform = np.fft.fft(signal_window, num_fft)
    spectrum_magnitude = np.abs(fourier_transform) / num_fft #normalizar pelo comprimento da FFT
    spectrum_magnitude_dB = 20 * np.log10(spectrum_magnitude) #converter para dB
    spectrum_magnitude_dB = spectrum_magnitude_dB[0:int(num_fft / 2)] #descartar frequências "negativas"

    #Descartar (zerar) todas as magnitudes acima do limiar especificado
    max_frequency_amplitude = np.max(spectrum_magnitude_dB)
    zeroed_indices = spectrum_magnitude_dB < max_frequency_amplitude - frequencies_power_threshold
    spectrum_magnitude_dB[zeroed_indices] = 0

    #encontrar os dois picos mais fortes
    peaks, _ = find_peaks(spectrum_magnitude_dB, height=0)  #apenas frequências positivas
    sortead_peak_index = np.argsort(spectrum_magnitude_dB[peaks])
    first_frequency_index = peaks[sortead_peak_index[-1]] #sort funcionou em ordem crescente, obtém o último
    second_frequency_index = peaks[sortead_peak_index[-2]]

    #garantir que first_frequency < second_frequency (isto não é realmente necessário)
    if first_frequency_index > second_frequency_index:
        temp = first_frequency_index
        first_frequency_index = second_frequency_index
        second_frequency_index = temp

    #converter de índice para frequência em Hertz
    first_frequency = first_frequency_index * spectrum_resolution
    second_frequency = second_frequency_index * spectrum_resolution

    if should_plot:
        plt.subplot(311)
        plt.plot(signal_window)
        plt.subplot(312)
        #gerar eixo de frequência para gráficos
        f_axis = np.arange(0,len(spectrum_magnitude_dB))*spectrum_resolution 
        plt.plot(f_axis, spectrum_magnitude_dB)
        #indicar a localização dos 2 picos
        plt.plot(first_frequency, spectrum_magnitude_dB[first_frequency_index], "x")
        plt.plot(second_frequency, spectrum_magnitude_dB[second_frequency_index], "x")
        plt.show()

    #agrupa as duas frequências em uma lista
    detectedFrequencies = list()
    detectedFrequencies.append(int(round(second_frequency)))
    detectedFrequencies.append(int(round(first_frequency)))
    print('Detected frequencies:', detectedFrequencies)

    #verificar se as 2 frequências detectadas compõem um tom DTMF e imprimi-lo se o teste for positivo
    for char, frequency_pair in DTMF_TABLE.items():        
        if (isNumberInArray(detectedFrequencies, frequency_pair[0],tolerance=frequency_error_tolerance) and
            isNumberInArray(detectedFrequencies, frequency_pair[1],tolerance=frequency_error_tolerance)):
            print ('Decoded as ', char, '(nominal frequencies: ', frequency_pair,')')
            print('')
            break
            
