function ak_translateFigure(fig, lang)
% function ak_translateFigure(fig, lang)
% Automatically translate all text items in a MATLAB figure (xlabel, ylabel,
% zlabel, title, legend strings, interior text, and annotation textboxes /
% textarrows) using the shared canonical dictionary figure_translations.json.
%
% Invoked automatically by writeEPS.m whenever getenv('AK_FIG_LANG') is set
% to a non-English language code (e.g. 'pt').
%
% Any unmatched English phrase (excluding pure math/numbers/symbols) is
% appended (deduplicated) to untranslated_figure_strings.txt in the same
% folder so newly added figures are effortless to maintain.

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

%% 1. Axes labels, titles, and interior text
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

    % Interior text objects (excluding labels/title already handled)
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

%% 2. Legends (MATLAB R2014b+ Legend objects)
allLegends = findall(fig, 'Type', 'legend');
for i = 1:length(allLegends)
    lg = allLegends(i);
    if isprop(lg, 'String')
        [newStr, miss] = translateValue(get(lg, 'String'), exactMap, targetMap, patterns);
        set(lg, 'String', newStr);
        if ~isempty(miss), missing = [missing, miss]; end %#ok<AGROW>
    end
end

%% 3. Figure-level annotations (textbox, textarrow)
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

%% 4. Record any untranslated candidate English phrases for easy maintenance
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
            % Register translated value (and its individual lines) so re-runs
            % on the same figure do not log already-translated target text.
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
        % Multi-row char array -> cellstr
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
    % MATLAB string array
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

% First try joining multi-line cell (e.g. {'Negative','overload','region'})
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

% Otherwise translate each cell element individually (e.g. legend entries)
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

% 1. Exact lookup
if isKey(exactMap, sNorm)
    outStr = exactMap(sNorm);
    return;
elseif isKey(exactMap, sTrim)
    outStr = exactMap(sTrim);
    return;
end

% 2. Already translated into target language?
if isKey(targetMap, sNorm) || isKey(targetMap, sTrim)
    return;
end

% 3. Regex pattern lookup
for k = 1:length(patterns)
    if ~isempty(regexp(sTrim, patterns(k).en, 'once'))
        outStr = regexprep(sTrim, patterns(k).en, patterns(k).tr);
        return;
    end
end

% 4. Check if string looks like natural-language prose (not pure math/symbol/units)
if looksLikeUntranslatedEnglish(sTrim)
    missStr = sTrim;
end
end

function tf = looksLikeUntranslatedEnglish(s)
% If string already has accented Latin-1 chars, it is already localized
if any(double(s) > 127)
    tf = false;
    return;
end
% Strip TeX commands like \Omega, \pi, \times, \bf, \leftarrow
clean = regexprep(s, '\\[A-Za-z]+', ' ');
% Strip short variable/unit tokens and math syntax
clean = regexprep(clean, '[0-9_\^\{\}\(\)\[\]\|\.,;:=+\-\*/<>~%$]+', ' ');
words = regexp(clean, '[A-Za-z]{3,}', 'match');
if isempty(words)
    tf = false;
    return;
end
% Ignore purely technical acronyms / proper names / math operators / units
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
