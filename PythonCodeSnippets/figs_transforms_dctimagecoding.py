from pathlib import Path
import numpy as np
import matplotlib.pyplot as plt
from PIL import Image
from scipy.fft import dctn, idctn


def dctmtx(N):
    """Retorna a matriz DCT-II unitária N x N."""
    A = np.zeros((N, N), dtype=float)
    A[0, :] = np.sqrt(1.0 / N)
    n = np.arange(N)
    for k in range(1, N):
        A[k, :] = np.sqrt(2.0 / N) * np.cos(np.pi * (2 * n + 1) * k / (2.0 * N))
    return A


repo_root = Path(__file__).resolve().parent.parent
full_path = repo_root / "MatlabBookFigures" / "lenna_bw.gif"
if not full_path.exists():
    full_path = Path("MatlabBookFigures/lenna_bw.gif")

# Carrega 256 x 256 pixels em preto e branco (índices brutos de paleta) de Lenna
lena_image = np.array(Image.open(full_path))
x1, x2, y1, y2 = 127, 135, 159, 167  # Bloco 8x8 próximo ao olho dela (indexado em 0)
x = lena_image[x1:x2, y1:y2].astype(float)  # obter a região e converter para float

# Desenhar um retângulo para indicar o bloco
lena_marked = lena_image.copy()
lena_marked[x1, y1:y2] = 1
lena_marked[x2 - 1, y1:y2] = 1
lena_marked[x1:x2, y1] = 1
lena_marked[x1:x2, y2 - 1] = 1

plt.figure()
plt.imshow(lena_marked, cmap="gray")
plt.annotate(
    "",
    xy=(y1, x1),
    xytext=(y1 - 25, x1 - 45),
    arrowprops=dict(arrowstyle="->", color="red", linewidth=1.5),
)
plt.axis("equal")

# Alguns cálculos para praticar:
X = dctn(x, type=2, norm="ortho")  # DCT 2-D direta
x2_rec = idctn(X, type=2, norm="ortho")  # DCT 2-D inversa para verificar
numeric_error = np.max(np.abs(x - x2_rec))
print("numericError =", numeric_error)

Ah = dctmtx(8)  # calcular de uma forma alternativa
X2 = Ah @ x @ Ah.T
numeric_error2 = np.max(np.abs(X - X2))
print("numericError2 =", numeric_error2)
plt.show()
