%% Study 3 analysis (Table 5), using the cleaned per-participant files (ss###.xlsx).
%
% Conditions (3 categories each), identified from each participant's file.
% All conditions had irrelevant picture primes in Phases 1 and 3.
%   1   Phase 2 study, irrelevant pictures       (prompt shows the whole item)
%   2   Phase 2 tests, irrelevant pictures
%   3   Phase 2 tests, harmful pictures          (pictures of the category's own early words)
%   4   Phase 2 tests, irrelevant pictures; its early words were shown as pictures in 5
%   5   Phase 2 tests, harmful pictures of condition 4's early words
%   6A/6B  Phase 2 tests, both preceded by a picture of critical word A;
%          6A = primed critical word A, 6B = unprimed critical word B
% Word roles in the final test: Early = Phase 1 words not practiced,
% Practiced = Phase 2 words, Late = Phase 3 words.
%
% Workspace outputs (suffix _3 = Study 3, so all three studies can be combined):
%   Table5_3            condition means and double differences printed below
%   LE_3                per participant: Late - Early proportion correct, rows 1-6B
%   DD_3                per participant: every double difference in Table 5
%   Revised_DD_prime_3  LE(1) - mean(LE(2), LE(3), LE(4), LE(5), LE(6A), LE(6B))   study - test
%   Revised_DD_sharp_3  LE(2) - mean(LE(3), LE(4), LE(5), LE(6A), LE(6B))          irrelevant - harmful

dataFolder_3 = 'C:\Users\doppa\Documents\Projects\Inhibition_Experiments\InhibitionProject\AnalysisCode+Data\Experiment_data_analysis\Data\Experiment_3_data';

[Table5_3, LE_3, DD_3] = analyzeStudy3(dataFolder_3);
le = LE_3{:,:};                              % columns: 1 2 3 4 5 6A 6B
Revised_DD_prime_3 = le(:,1) - mean(le(:,2:7), 2);
Revised_DD_sharp_3 = le(:,2) - mean(le(:,3:7), 2);
clear le
printTable5(Table5_3);


%% ---------------------------------------------------------------------------
function [T, LE, DD] = analyzeStudy3(folder)
files = dir(fullfile(folder, 'ss*.xlsx'));
R = nan(7, 5, numel(files));                 % row (1-5, 6A, 6B) x [Test1 Test2 Practiced Early Late] x participant

for s = 1:numel(files)
    S  = readCleaned(fullfile(folder, files(s).name));
    P2 = S(S(:,4)  ~= "", 3:8);              % Stimulus, Prompt, Response, Answer, Correct, RT
    P3 = S(S(:,10) ~= "", 9:10);             % Stimulus, Study item
    P4 = S(S(:,11) ~= "", 11:15);            % Prompt, Response, Answer, Correct, RT

    % Identify conditions from the Phase 2 prompts and pictures
    cat2    = catOf(P2(:,2));
    rel     = contains(P2(:,1), "inhib/related/");     % relevant (harmful) picture primes
    relImg  = P2(rel,1);
    relCat  = cat2(rel);                                % category being tested
    imgCat  = catOf(extractAfter(relImg, "related/"));  % category shown in the picture
    imgWord = upper(extractBetween(relImg, "-_", ".png"));
    cross   = imgCat ~= relCat;
    own     = unique(relCat(~cross));
    nPics   = arrayfun(@(c) numel(unique(relImg(~cross & relCat == c))), own);

    groups.study   = unique(cat2(contains(P2(:,2), "- ")));
    groups.harmful = own(nPics > 1);                    % condition 3
    groups.source  = unique(imgCat(cross));             % condition 4
    groups.target  = unique(relCat(cross));             % condition 5
    groups.critA   = own(nPics == 1);                   % condition 6
    condOf  = @(c) conditionOf(c, groups);
    primed  = relCat(~cross & ismember(relCat, groups.critA)) + "|" + imgWord(~cross & ismember(relCat, groups.critA));

    % Phase 2: first and second test of each practiced word (tests only)
    cond2   = condOf(cat2);
    ok2     = isCorrect(P2(:,4), P2(:,3), false);
    [~, i1] = unique(P2(:,4), 'stable');
    first   = false(size(ok2));  first(i1) = true;
    practiced = cat2 + "|" + upper(P2(:,4));

    % Phase 4: final cued-recall test
    cat4  = catOf(P4(:,1));
    key4  = cat4 + "|" + upper(P4(:,3));
    cond4 = condOf(cat4);
    ok4   = isCorrect(P4(:,3), P4(:,2), true);
    late  = ismember(key4, catOf(P3(:,2)) + "|" + upper(strtrim(extractAfter(P3(:,2), "-"))));
    prac  = ismember(key4, practiced);
    early = ~late & ~prac;
    isA   = ismember(key4, primed);

    for c = 1:6
        R(c,:,s) = [mean(ok2(cond2 == c & first)), mean(ok2(cond2 == c & ~first)), ...
                    mean(ok4(cond4 == c & prac)), mean(ok4(cond4 == c & early)), ...
                    mean(ok4(cond4 == c & late))];
    end
    R(1,1:2,s) = NaN;                        % Phase 2 study is not a test
    R(7,:,s) = R(6,:,s);                     % 6B shares 6A's tests and late words
    R(6,4,s) = mean(ok4(cond4 == 6 & early &  isA));
    R(7,4,s) = mean(ok4(cond4 == 6 & early & ~isA));
end

le = squeeze(R(:,5,:) - R(:,4,:))';         % participants x rows
LE = array2table(le, 'VariableNames', {'C1','C2','C3','C4','C5','C6A','C6B'});
d  = @(a, b) le(:,a) - le(:,b);
DD = table(d(1,2), d(1,3), d(1,4), d(1,5), d(1,6), d(1,7), ...
           d(2,3), d(2,4), d(2,5), d(2,6), d(2,7), 'VariableNames', ...
           {'DDp_1_2','DDp_1_3','DDp_1_4','DDp_1_5','DDp_1_6A','DDp_1_6B', ...
            'DDh_2_3','DDh_2_4','DDh_2_5','DDh_2_6A','DDh_2_6B'});

M  = mean(R, 3);
mD = @(name) mean(DD.(name));
DDpcol = [NaN; mD('DDp_1_2'); mD('DDp_1_3'); mD('DDp_1_4'); mD('DDp_1_5'); mD('DDp_1_6A'); mD('DDp_1_6B')];
DDhcol = [NaN; NaN; mD('DDh_2_3'); mD('DDh_2_4'); mD('DDh_2_5'); mD('DDh_2_6A'); mD('DDh_2_6B')];
T = table(M(:,1), M(:,2), M(:,3), M(:,4), M(:,5), mean(le)', DDpcol, DDhcol, ...
          'VariableNames', {'Test1','Test2','Practiced','Early','Late','LateMinusEarly','DDprime','DDsharp'}, ...
          'RowNames', {'1','2','3','4','5','6A','6B'});
end


function c = conditionOf(cats, g)
c = 2 * ones(size(cats));                    % Phase 2 tests, irrelevant pictures
c(ismember(cats, g.study))   = 1;
c(ismember(cats, g.harmful)) = 3;
c(ismember(cats, g.source))  = 4;
c(ismember(cats, g.target))  = 5;
c(ismember(cats, g.critA))   = 6;
end


function S = readCleaned(file)
% All 15 columns as strings, from row 3 (rows 1-2 are headers); empty cells -> "".
opts = spreadsheetImportOptions('NumVariables', 15, 'DataRange', 'A3', ...
                                'VariableTypes', repmat("string", 1, 15));
S = readtable(file, opts);
S = S{:,:};
S(ismissing(S)) = "";
end


function c = catOf(items)
% "CLOTHING- Shirt", "CLOTHING-S" or "CLOTHING-_Shirt.png" -> "CLOTHING"
c = strtrim(extractBefore(items, "-"));
end


function ok = isCorrect(answers, responses, firstWordOnly)
% Same rule as the original analysis: correct if the response equals the answer
% (case-insensitive), or is longer than half the answer and contained in it
% (e.g. "OCKEY" typed after the cue SPORT-H). In the final test only the first
% typed word is scored; leading spaces are ignored. (The original's
% character-match branch could never reach its 90% threshold, so it is omitted.)
a = upper(strtrim(answers));
r = upper(strtrim(responses));
if firstWordOnly
    r = extractBefore(r + " ", " ");
end
ok = arrayfun(@(x, y) x == y || (strlength(y) > strlength(x)/2 && contains(x, y)), a, r);
end


function printTable5(T)
% Boxed table laid out like Table 5 in the manuscript.
labels = ["1. Experimental condition: Phase 2 study; irrelevant pictures used"
          "2. Experimental condition: Phase 2 tests; irrelevant pictures used"
          "3. Experimental condition: Phase 2 tests; harmful pictures used"
          "4. Experimental condition: Phase 2 tests; irrelevant pictures used; early items were harmful primed in (5)"
          "5. Experimental condition: Phase 2 tests; harmful pictures (4), primed in (5)"
          "6A. Experimental condition: Phase 2 tests; harmful priming of critical word A"
          "6B. Experimental condition: Phase 2 tests; harmful priming of critical word A, but not B"];
pairs  = ["", "1-2", "1-3", "1-4", "1-5", "1-6A", "1-6B"      % DD'
          "", "", "2-3", "2-4", "2-5", "2-6A", "2-6B"];       % DD#
header = {"Condition", ["Phase 2";"Test 1"], ["Phase 2";"Test 2"], ["Final Test";"Practiced";"(3,4)"], ...
          ["Final";"Test";"Early";"(1,2)"], ["Final";"Test";"Late";"(5,6)"], ["Late -";"Early"], ...
          ["DD'";"Study";"minus";"Test"], ["DD#";"Irrelevant Primes";"minus";"Harmful Primes"]};
widths = [36 9 9 12 9 9 9 9 19];
rule   = ['+' strjoin(arrayfun(@(w) repmat('-', 1, w), widths, 'UniformOutput', false), '+') '+'];

fprintf('\nTable 5. Results of Study 3\n%s\n', rule);
printCells(header, widths);
fprintf('%s\n', strrep(rule, '-', '='));
body = cell(7, 1);
for r = 1:7
    v = T{r,:};
    cells = [{wrapText(labels(r), widths(1) - 2)}, cell(1, 8)];
    for k = 1:8
        if isnan(v(k)), cells{k+1} = "—"; else, cells{k+1} = string(fmt(v(k))); end
    end
    if r == 6, cells{5} = [cells{5}; "Primed"]; end
    if r == 7
        [cells{[2 3 4 6]}] = deal("""""");    % same as 6A
        cells{5} = [cells{5}; "Not"; "Primed"];
    end
    for k = 1:2                               % comparison labels under the DD values
        if pairs(k, r) ~= "", cells{7+k} = [cells{7+k}; pairs(k, r)]; end
    end
    body{r} = cells;
end
% Where a column holds a negative value, give positive numbers a leading space
for k = 2:numel(widths)
    col = cellfun(@(b) b{k}, body, 'UniformOutput', false);
    if any(cellfun(@(c) any(startsWith(c, "-")), col))
        for r = 1:7
            x = body{r}{k};
            pos = ~startsWith(x, "-") & ~ismember(x, ["—", """"""]) & x ~= "";
            body{r}{k}(pos) = " " + x(pos);
        end
    end
end
% Width of the widest entry in each column, so values line up on the decimal point
block = zeros(1, numel(widths));
for r = 1:7
    block = max(block, [0, cellfun(@(c) max(strlength(c)), body{r}(2:end))]);
end
for r = 1:7
    printCells(body{r}, widths, block);
    fprintf('%s\n', rule);
end
end


function printCells(cells, widths, block)
% One table row; cells hold one or more lines. The first column is left-aligned.
% Other columns are centred; with "block" given, entries are left-aligned within a
% block of that width (so decimals line up) and the block is centred, with the
% placeholders "—" and "" centred over the numbers.
if nargin < 3, block = zeros(size(widths)); end
for i = 1:max(cellfun(@numel, cells))
    out = '|';
    for k = 1:numel(cells)
        if i <= numel(cells{k}), t = char(cells{k}(i)); else, t = ''; end
        w = widths(k);
        if k == 1
            out = [out ' ' t blanks(w - 1 - numel(t))];
        else
            if block(k) > 0 && ~isempty(t)
                if any(strcmp(t, {'—', '""'}))
                    t = [blanks(floor((block(k) - numel(t)) / 2)) t];
                end
                t = [t blanks(block(k) - numel(t))];
            end
            left = floor((w - numel(t)) / 2);
            out = [out blanks(left) t blanks(w - numel(t) - left)];
        end
        out = [out '|'];
    end
    fprintf('%s\n', out);
end
end


function lines = wrapText(s, w)
words = split(s);
lines = strings(0, 1);
cur = "";
for k = 1:numel(words)
    if cur == "", cur = words(k);
    elseif strlength(cur) + 1 + strlength(words(k)) <= w, cur = cur + " " + words(k);
    else, lines(end+1, 1) = cur; cur = words(k);
    end
end
lines(end+1, 1) = cur;
end


function s = fmt(x)
% Two decimals. Values that round to zero (|x| < 0.005) print as 0.00, with no
% minus sign; values from 0.005 to 0.01 keep three decimals (e.g. 0.005).
if abs(x) < 0.005
    s = '0.00';
elseif abs(x) < 0.01
    s = sprintf('%.3f', x);
else
    s = sprintf('%.2f', x);
end
end
