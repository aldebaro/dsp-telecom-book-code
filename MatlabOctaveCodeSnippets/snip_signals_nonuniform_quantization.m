x=-5 %definir entrada
if x < -0.5
    if x < -2.5
        x_quantized = -4 %saída se x em ]-Inf, -2.5[
    else
        x_quantized = -1 %saída se x em [-2.5, -0.5[
    end
else
    if x < 1.5
        x_quantized = 0 %saída se x em [-0.5, 1.5[
    else
        x_quantized = 3 %saída se x em [1.5, Inf[
    end
end
