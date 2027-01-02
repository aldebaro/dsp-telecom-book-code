"""
Gera vários processos aleatórios diferentes para serem analisados posteriormente.

@TODO usar https://github.com/crflynn/stochastic - processos estocásticos (aleatórios)

@author: Aldebaro Klautau
"""

from random import expovariate, normalvariate, random, randrange, uniform
from statistics import mean

import numpy as np


def calculate_mean_of_given_random_variable(all_realizations, time_instant):
    """
    Calcular a média de uma variável aleatória extraída de um processo aleatório
    :param all_realizations: matriz do processo aleatório
    :param time_instant: tempo correspondente à variável aleatória desejada
    :return: média da variável aleatória especificada
    """
    return mean(all_realizations[:, time_instant])


def get_realization_process_number_1(num_samples=100):
    """
    Gera uma realização do seu processo aleatório (personalizado)
    :param num_samples: número de amostras nesta realização
    :return: a forma de onda (vetor) correspondente à realização
    """
    x_shape = (num_samples,)  # definir um formato
    x = np.zeros(x_shape)  # inicializar
    previous_sample = -1
    for i in range(num_samples):  # laço para gerar todas as amostras
        this_sample = (
            previous_sample
            + randrange(10)
            + 5 * random()
            - uniform(2.5, 10.0)
            + expovariate(1 / 4)
        )
        x[i] = this_sample
        previous_sample = this_sample
    return x


def get_realization_process_number_2(num_samples=100):
    """
    Gera uma realização do seu processo aleatório (personalizado)
    :param num_samples: número de amostras nesta realização
    :return: a forma de onda (vetor) correspondente à realização
    """
    x_shape = (num_samples,)  # definir um formato
    x = np.zeros(x_shape)  # inicializar
    chosen_variance = 12  # variância para ambas as distribuições
    uniform_support = np.sqrt(12 * chosen_variance)  # variance = support^2 / 12
    for i in range(num_samples):  # laço para gerar todas as amostras
        coin = randrange(2)
        if coin == 0:
            this_sample = normalvariate(mu=0, sigma=np.sqrt(chosen_variance))
        elif coin == 1:
            this_sample = uniform(-uniform_support / 2.0, uniform_support / 2.0)
        else:
            raise Exception("Logic error!", coin)
        x[i] = this_sample
    return x


def generate_process_realizations(
    index_of_generation_method,
    num_realizations=100,
    num_samples_per_realization=100,
):
    """
    Gera realizações de um dado processo.
    :param method_to_generate_realization: método que será chamado para obter uma realização
    :param num_realizations: número de realizações do processo estocástico
    :param num_samples_per_realization: número de amostras em cada realização
    :param output_file_name: nome do arquivo que será gravado
    :return todas as realizações do processo aleatório como um array NumPy de dimensão
            num_realizations x  num_samples_per_realization
    """

    if index_of_generation_method == 1:
        method_to_generate_realization = get_realization_process_number_1
    elif index_of_generation_method == 2:
        method_to_generate_realization = get_realization_process_number_2
    else:
        raise Exception("Methods are restricted to number 1 or 2!")

    # inicializar com zeros
    all_realizations = np.zeros((num_realizations, num_samples_per_realization))
    for m in range(num_realizations):  # gerar todas as realizações
        all_realizations[m] = method_to_generate_realization(
            num_samples=num_samples_per_realization
        )
    return all_realizations


def plot_histogram_of_given_random_variable(all_realizations, time_instant):
    pass  # VOCÊ PRECISA IMPLEMENTAR ESTE MÉTODO


def estimate_auto_correlation(all_realizations, time_instant1, time_instant2):
    pass  # VOCÊ PRECISA IMPLEMENTAR ESTE MÉTODO
