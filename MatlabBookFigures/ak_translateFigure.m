function ak_translateFigure(fig, lang)
% function ak_translateFigure(fig, lang)
% Traduzir automaticamente todos os itens de texto em uma figura do MATLAB (xlabel, ylabel,
% zlabel, title, strings de legend, texto interno e caixas de texto de anotação /
% textarrows) usando o dicionário canônico compartilhado figure_translations.json.
%
% Invocado automaticamente por writeEPS.m sempre que getenv('AK_FIG_LANG') está definida
% para um código de idioma diferente do inglês (ex.: 'pt').
%
% Qualquer frase em inglês não correspondida (excluindo matemática pura/números/símbolos) é
% adicionado ao final (sem duplicatas) a untranslated_figure_strings.txt no mesmo
% pasta para que figuras recém-adicionadas sejam fáceis de manter.

if nargin < 1 || isempty(fig)
    fig = gcf;
end
if nargin < 2 || isempty(lang)
    lang = lower(strtrim(getenv('AK_FIG_LANG')));
end
lang = lower(strtrim(lang));
if strcmp(lang, 'bp') || strcmp(lang, 'pt-br') || strcmp(lang, 'pt_br')
    lang = 'pt';
end
if isempty(lang) || strcmp(lang, 'en')
    return;
end

[exactMap, targetMap, patterns, logPath] = loadTranslationTable(lang);
if isempty(exactMap)
    return;
end

missing = {};

%% 1. Rótulos dos eixos, títulos e texto interno
allAxes = findall(fig, 'Type', 'axes');
for a = 1:length(allAxes)
    ax = allAxes(a);
    axTag = get(ax, 'Tag');
    if strcmpi(axTag, 'legend')
        continue;
    end

    labelHandles = [get(ax, 'XLabel'), get(ax, 'YLabel'), get(ax, 'ZLabel'), get(ax, 'Title')];
    for i = 1:length(labelHandles)
        h = labelHandles(i);
        if ishandle(h)
            [newStr, miss] = translateValue(get(h, 'String'), exactMap, targetMap, patterns);
            set(h, 'String', newStr);
            if ~isempty(miss), missing = [missing, miss]; end %#ok<AGROW>
        end
    end

    % Objetos de texto internos (excluindo rótulos/título já tratados)
    axTexts = findall(ax, 'Type', 'text');
    for i = 1:length(axTexts)
        tx = axTexts(i);
        if any(tx == labelHandles)
            continue;
        end
        [newStr, miss] = translateValue(get(tx, 'String'), exactMap, targetMap, patterns);
        set(tx, 'String', newStr);
        if ~isempty(miss), missing = [missing, miss]; end %#ok<AGROW>
    end
end

%% 2. Legendas (objetos Legend do MATLAB R2014b+)
allLegends = findall(fig, 'Type', 'legend');
for i = 1:length(allLegends)
    lg = allLegends(i);
    if isprop(lg, 'String')
        [newStr, miss] = translateValue(get(lg, 'String'), exactMap, targetMap, patterns);
        set(lg, 'String', newStr);
        if ~isempty(miss), missing = [missing, miss]; end %#ok<AGROW>
    end
end

%% 3. Anotações em nível de figura (textbox, textarrow)
annotTypes = {'textboxshape', 'textarrowshape', 'textbox', 'textarrow'};
for t = 1:length(annotTypes)
    objs = findall(fig, 'Type', annotTypes{t});
    for i = 1:length(objs)
        obj = objs(i);
        if isprop(obj, 'String')
            [newStr, miss] = translateValue(get(obj, 'String'), exactMap, targetMap, patterns);
            set(obj, 'String', newStr);
            if ~isempty(miss), missing = [missing, miss]; end %#ok<AGROW>
        end
    end
end

%% 4. Registrar quaisquer frases candidatas em inglês não traduzidas para facilitar a manutenção
if ~isempty(missing)
    appendUntranslated(logPath, unique(missing));
end
end

function [exactMap, targetMap, patterns, logPath] = loadTranslationTable(lang)
persistent cachedLang cachedExact cachedTarget cachedPatterns cachedMtime cachedLogPath

scriptDir = fileparts(mfilename('fullpath'));
jsonPath = fullfile(scriptDir, 'figure_translations.json');
logPath = fullfile(scriptDir, 'untranslated_figure_strings.txt');

if ~exist(jsonPath, 'file')
    warning('ak_translateFigure:MissingDict', 'Dictionary not found: %s', jsonPath);
    exactMap = [];
    targetMap = [];
    patterns = [];
    return;
end

info = dir(jsonPath);
mtime = info.datenum;
if ~isempty(cachedLang) && strcmp(cachedLang, lang) && ~isempty(cachedMtime) && cachedMtime == mtime
    exactMap = cachedExact;
    targetMap = cachedTarget;
    patterns = cachedPatterns;
    logPath = cachedLogPath;
    return;
end

fid = fopen(jsonPath, 'r', 'n', 'UTF-8');
if fid < 0
    error('Could not open translation dictionary: %s', jsonPath);
end
rawText = fread(fid, '*char')';
fclose(fid);

data = jsondecode(rawText);
exactMap = containers.Map('KeyType', 'char', 'ValueType', 'char');
targetMap = containers.Map('KeyType', 'char', 'ValueType', 'logical');
if isfield(data, 'exact') && ~isempty(data.exact)
    entries = data.exact;
    for k = 1:length(entries)
        e = entries(k);
        if isfield(e, 'en') && isfield(e, lang)
            enStr = strrep(e.en, sprintf('\r\n'), sprintf('\n'));
            trStr = strrep(e.(lang), sprintf('\r\n'), sprintf('\n'));
            exactMap(enStr) = trStr;
            enTrim = strtrim(enStr);
            if ~isKey(exactMap, enTrim)
                exactMap(enTrim) = trStr;
            end
            % Registra o valor traduzido (e suas linhas individuais) para que reexecuções
            % na mesma figura não registram texto-alvo já traduzido.
            targetMap(trStr) = true;
            targetMap(strtrim(trStr)) = true;
            trLines = strsplit(trStr, sprintf('\n'));
            for j = 1:length(trLines)
                tl = strtrim(trLines{j});
                if ~isempty(tl)
                    targetMap(tl) = true;
                end
            end
        end
    end
end

patterns = struct('en', {}, 'tr', {});
if isfield(data, 'patterns') && ~isempty(data.patterns)
    pList = data.patterns;
    for k = 1:length(pList)
        p = pList(k);
        if isfield(p, 'en') && isfield(p, lang)
            patterns(end+1).en = p.en; %#ok<AGROW>
            patterns(end).tr = p.(lang);
        end
    end
end

cachedLang = lang;
cachedExact = exactMap;
cachedTarget = targetMap;
cachedPatterns = patterns;
cachedMtime = mtime;
cachedLogPath = logPath;
end

function [outVal, missing] = translateValue(val, exactMap, targetMap, patterns)
missing = {};
outVal = val;
if isempty(val)
    return;
end

if ischar(val)
    if size(val, 1) > 1
        % Array de caracteres multilinha -> cellstr
        lines = cellstr(val);
        [newLines, missing] = translateCell(lines, exactMap, targetMap, patterns);
        outVal = newLines;
    else
        [outVal, miss] = translateOneString(val, exactMap, targetMap, patterns);
        if ~isempty(miss), missing = {miss}; end
    end
elseif iscell(val)
    [outVal, missing] = translateCell(val, exactMap, targetMap, patterns);
elseif isstring(val)
    % Array de strings do MATLAB
    outVal = val;
    for k = 1:numel(val)
        [tr, miss] = translateOneString(char(val(k)), exactMap, targetMap, patterns);
        outVal(k) = string(tr);
        if ~isempty(miss), missing{end+1} = miss; end %#ok<AGROW>
    end
end
end

function [outCell, missing] = translateCell(inCell, exactMap, targetMap, patterns)
missing = {};
outCell = inCell;
if isempty(inCell)
    return;
end

% Primeiro tente unir células multilinhas (ex.: {'Negative','overload','region'})
if numel(inCell) >= 2 && all(cellfun(@ischar, inCell))
    joined = strjoin(inCell(:)', sprintf('\n'));
    if isKey(exactMap, joined)
        trJoined = exactMap(joined);
        outCell = strsplit(trJoined, sprintf('\n'), 'CollapseDelimiters', false);
        if size(inCell, 1) > 1
            outCell = outCell(:);
        end
        return;
    elseif isKey(targetMap, joined) || isKey(targetMap, strtrim(joined))
        return;
    end
end

% Caso contrário, traduzir cada elemento da célula individualmente (ex.: entradas da legenda)
for k = 1:numel(inCell)
    if ischar(inCell{k})
        [outCell{k}, miss] = translateOneString(inCell{k}, exactMap, targetMap, patterns);
        if ~isempty(miss), missing{end+1} = miss; end %#ok<AGROW>
    end
end
end

function [outStr, missStr] = translateOneString(s, exactMap, targetMap, patterns)
missStr = '';
outStr = s;
if isempty(s)
    return;
end

sNorm = strrep(s, sprintf('\r\n'), sprintf('\n'));
sTrim = strtrim(sNorm);
if isempty(sTrim)
    return;
end

% 1. Busca exata
if isKey(exactMap, sNorm)
    outStr = exactMap(sNorm);
    return;
elseif isKey(exactMap, sTrim)
    outStr = exactMap(sTrim);
    return;
end

% 2. Já traduzido para o idioma de destino?
if isKey(targetMap, sNorm) || isKey(targetMap, sTrim)
    return;
end

% 3. Busca por padrão regex
for k = 1:length(patterns)
    if ~isempty(regexp(sTrim, patterns(k).en, 'once'))
        outStr = regexprep(sTrim, patterns(k).en, patterns(k).tr);
        return;
    end
end

% 4. Verificar se a string parece prosa em linguagem natural (não matemática/símbolos/unidades puros)
if looksLikeUntranslatedEnglish(sTrim)
    missStr = sTrim;
end
end

function tf = looksLikeUntranslatedEnglish(s)
% Se a string já tiver caracteres Latin-1 acentuados, ela já está localizada
if any(double(s) > 127)
    tf = false;
    return;
end
% Remover comandos TeX como \Omega, \pi, \times, \bf, \leftarrow
clean = regexprep(s, '\\[A-Za-z]+', ' ');
% Remover tokens curtos de variáveis/unidades e sintaxe matemática
clean = regexprep(clean, '[0-9_\^\{\}\(\)\[\]\|\.,;:=+\-\*/<>~%$]+', ' ');
words = regexp(clean, '[A-Za-z]{3,}', 'match');
if isempty(words)
    tf = false;
    return;
end
% Ignorar siglas puramente técnicas / nomes próprios / operadores matemáticos / unidades
ignoreWords = {'dB','dBW','dBm','Hz','kHz','MHz','GHz','rad','rads','sec','ms','mV','dHz', ...
    'FFT','DFT','DTFT','DTFS','PSD','PSDs','ESD','SNR','SQNR','ENBW','LTI','AWGN','WSS','WSC','SSS', ...
    'FIR','IIR','AR','MA','LPC','PCA','DCT','Haar','QAM','FSK','PAM','ASK','OFDM','GSM','LCCDE', ...
    'Hann','Hamming','Kaiser','Welch','Butterworth','Chebyshev','Bessel','Gram','Schmidt','Matlab', ...
    'Octave','Python','log','sin','cos','tan','exp','real','imag','Real','Imag','Re','Im','Mag','Ph', ...
    'Sms','Rxx','pinv','xcorr','myFilter','filter','linear','even','odd'};
for k = 1:length(words)
    if ~any(strcmp(words{k}, ignoreWords))
        tf = true;
        return;
    end
end
tf = false;
end

function appendUntranslated(logPath, newItems)
existing = {};
if exist(logPath, 'file')
    fid = fopen(logPath, 'r', 'n', 'UTF-8');
    if fid >= 0
        txt = fread(fid, '*char')';
        fclose(fid);
        existing = strsplit(strrep(txt, sprintf('\r\n'), sprintf('\n')), sprintf('\n'));
        existing = existing(~cellfun(@isempty, existing));
    end
end
toAdd = setdiff(newItems, existing);
if isempty(toAdd)
    return;
end
fid = fopen(logPath, 'a', 'n', 'UTF-8');
if fid >= 0
    for k = 1:length(toAdd)
        fprintf(fid, '%s\n', toAdd{k});
    end
    fclose(fid);
end
end
