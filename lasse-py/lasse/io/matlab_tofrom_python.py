"""
Código para fazer a interface entre Python e Matlab. Permite ler arrays (é
necessário saber o nome do array):
Matlab para Python: lê arquivos .mat (versão 6) no Python
Python para Matlab: escreve arquivos HDF5 para serem lidos pelo Matlab com nossa função auxiliar
readArrayFromHDF5.m.

Exemplo:
    O array a ser lido pelo Python foi salvo em um arquivo .mat do Matlab com comandos como:
    save -v6 'test.mat' arrayName1 arrayName2 arrayName3
    ou
    save(thisFileName,'myArray','-v6')
"""

import h5py
import numpy as np
import scipy.io as spio


def convert_npz_to_hdf5(npzFileName):
    """
    Converter npz para hdf5. Note que hdf5 não suporta compressão e os arquivos podem ser muito maiores
    que um npz comprimido. Porém, o hdf5 pode ser lido convenientemente pelo MATLAB.
    Veja: http://christopherlovell.co.uk/blog/2016/04/27/h5py-intro.html
    %Para ler o arquivo hdf5 no MATLAB conforme abaixo:
    %https://stackoverflow.com/questions/21624653/python-created-hdf5-dataset-transposed-in-matlab
    %não se esqueça da / como prefixo no segundo argumento abaixo:
    allEpisodeData=h5read(fileName,'/allEpisodeData');
    %é necessário permutar as dimensões do tensor 4-D
    allEpisodeData = permute(allEpisodeData,ndims(allEpisodeData):-1:1);
    :param npzFileName:
    :return:
    """
    npz_cache_file = np.load(npzFileName)
    allKeys = npz_cache_file.keys()
    outputHDF5FilaName = npzFileName.replace(".npz", ".hdf5")
    h5pyFile = h5py.File(outputHDF5FilaName, "w")
    for thisKey in allKeys:
        npArray = npz_cache_file[thisKey]  # obter array com o nome thisKey
        # Correspondência ok com o resultado de test_convert_npz_to_hdf5.m
        # squeeze(obstacles_matrix_array(10,4,196,570,1:15))'
        # que era: 0   1   1   1   1   1   1   1   1   1   0   0   0   0   0
        # print(npArray[9,3,195,569,0:15])
        # gera o mesmo resultado
        h5pyFile[thisKey] = npArray  # armazena em hdf5
    h5pyFile.close()
    print("==> Wrote file ", outputHDF5FilaName, " with keys: ", allKeys)


def read_matrix_from_file(fileName, numRows, numColumns):
    """
    Lê em Python uma matriz real escrita no MATLAB como arquivo binário com doubles (64 bits).
    Lidamos aqui com a transposição da matriz, dado que o MATLAB organiza os números
    ao longo das colunas, enquanto Python, C, etc. percorrem ao longo das linhas.

    Assume-se que o arquivo foi escrito no MATLAB com a função writeFloatMatrixToBinaryFile.m abaixo:

    function writeFloatMatrixToBinaryFile(matrix, fileName)

    fileID = fopen(fileName,'wb');
    if fileID == -1
        error(['Could not open file ' fileName])
    end
    [N,M]=size(matrix);
    fwrite(fileID, N, 'double');
    fwrite(fileID, M, 'double');
    fwrite(fileID, matrix, 'double');
    fclose(fileID);

    :param fileName: nome do arquivo
    :param numRows: número de linhas
    :param numColumns: número de colunas
    :return: matriz de dimensão numRows x numColumns
    """
    matrix = np.fromfile(fileName, dtype=np.double)
    # há um pequeno cabeçalho: os dois primeiros valores são a dimensão da matriz
    if matrix[0] != numRows:  # verificar consistência
        print(matrix[0], " != ", numRows)
        exit(-1)
    if matrix[1] != numColumns:  # verificar consistência
        print(matrix[1], " != ", numColumns)
        exit(-1)
    matrix = matrix[2:]  # pular o cabeçalho (dois primeiros valores)
    # lembre-se de que foi escrito ao longo das colunas no Matlab, portanto será necessário transpor
    # para ajustar à forma como o Python o lê
    matrix = np.reshape(matrix, (numColumns, numRows))  # ler com formato "transposto"
    matrix = matrix.T  # agora efetivamente transpor os elementos
    return matrix


def read_matlab_array_from_mat(fileName, arrayName):
    """
    Lê um array salvo no MATLAB com algo como:
    save -v6 'test.mat' arrayName1 arrayName2 arrayName3
    ou
    save(thisFileName,'myArray','-v6')
    Observe que isso dá suporte a arrays multidimensionais de valores complexos.
    :param fileName: nome do arquivo (test.mat neste exemplo)
    :param arrayName: nome do array de interesse
    :return: array NumPy
    """
    arrays = spio.loadmat(fileName)
    x = arrays[arrayName]
    # return np.transpose(x) #o scipy já transpõe. Não há necessidade de:
    # https://stackoverflow.com/questions/21624653/python-created-hdf5-dataset-transposed-in-matlab
    return x


def read_several_matlab_arrays_from_mat(fileName, arrayNames):
    """
    Lê um array salvo no MATLAB com algo como:
    save -v6 'test.mat' arrayName1 arrayName2 arrayName3
    ou
    save(thisFileName,'myArray','-v6')
    Observe que isso dá suporte a arrays multidimensionais de valores complexos.
    :param fileName: nome do arquivo (test.mat neste exemplo)
    :param arrayNames: lista ou tupla com os nomes dos arrays de interesse
    :return: lista com arrays NumPy
    """
    arrays = spio.loadmat(fileName)
    x = list()
    for i in range(len(arrayNames)):
        x.append(arrays[arrayNames[i]])
        # return np.transpose(x) #o scipy já transpõe. Não há necessidade de:
        # https://stackoverflow.com/questions/21624653/python-created-hdf5-dataset-transposed-in-matlab
    return x


def test_convert_npz_to_hdf5():
    fileName = "D:/gits/lasse/software/5gm-pcd-nn/3dobstacles/aug11norotation/obstacles_e_1.npz"
    print("Reading dataset...", fileName)
    convert_npz_to_hdf5(fileName)


def test_read_matlab_array_from_mat():

    if False:
        # algum exemplo de array 3D de valores complexos chamado H_all em um arquivo mat:
        fileName = "D:/ak/Works/2018-massive-mimo/GampMatlab/trunk/code/examples/ProbitSE/test3.mat"
        arrayName = "H_all"
        x = read_matlab_array_from_mat(fileName, arrayName)
        print(x[50, 60, 70])
    else:
        if True:
            # este array é complexo e tem formato (140, 7, 4, 2, 18, 50)
            fileName = "D:/gits/lasse/software/mimo-matlab/clusteredChannels/802_16_outdoor/mainFolder/allChannelsEpisode1.mat"
            arrayName = "allHs"
            x = read_matlab_array_from_mat(fileName, arrayName)
            print(x.shape)
            print(
                x[50, 6, 3, 1, 3, 40]
            )  # e comparar com allHs(50+1,6+1,3+1,1+1,3+1,40+1) no Matlab
        else:
            # outro exemplo salvo com
            # save(fileName,'ak_receivedSignal_y', 'ak_transmittedSignal_x', 'ak_channel', 'ak_noise','-v6');
            fileName = "gamp_simulation.mat"
            arrayName = "ak_receivedSignal_y"
            x = read_matlab_array_from_mat(fileName, arrayName)
            # MATLAB: ak_receivedSignal_y(10,5,20)
            print(x[9, 4, 19])


def test_read_matlab_array_from_mat2():
    fileName = "D:/gits/lasse/software/2019-aldebaro-ita-fwrl/outputs/channels_f3_b12tauc190taup30e_10.mat"
    arrayName = "H"
    H = read_matlab_array_from_mat(fileName, arrayName)
    print(H.shape)
    print(H[1, 2, 3, 1])


if __name__ == "__main__":
    # test_read_matlab_array_from_mat()
    # test_convert_npz_to_hdf5()
    test_read_matlab_array_from_mat2()
