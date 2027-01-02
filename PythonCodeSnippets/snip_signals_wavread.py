import numpy as np
import wave

# Especifique um file_name WAV
file_name = "myvoice.wav"

# Agora abrimos o arquivo WAV
with open(file_name, "rb") as audio_file:  # abre para leitura em binário
    frames = audio_file.read()

x = np.frombuffer(frames, dtype=np.int16)  # ler todas as amostras como 16 bits com sinal
x = x[22:]  # eliminar o cabeçalho de 44 bytes

# Obter amostras brutas
with wave.open(file_name, "r") as wf:
    x2 = np.frombuffer(wf.readframes(wf.getnframes()), dtype=np.int16)
    Fs = wf.getframerate()
    sample_width = wf.getsampwidth()  # Retorna a largura da amostra em bytes.
    wmode = (
        wf.getnchannels()
    )  # Retorna o número de canais de áudio (1 para mono, 2 para estéreo).

# Obter o número de bits por amostra
b = sample_width * 8  # Conversão para bits: 1 byte = 8 bits

x2 = x2.astype(np.double)  # converter inteiro para double para facilitar a manipulação
result = np.array_equal(x, x2)
print(result)  # o resultado é True, indicando que os vetores são idênticos
