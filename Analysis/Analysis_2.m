%% Study 2 analysis (Table 4), using the cleaned per-participant files (ss###.xlsx).
%
% Conditions (3 categories each), identified from each participant's file:
%   1  Control: no Phase 2, no pictures
%   2  Phase 2 tests, no pictures
%   3  Phase 2 study, no pictures
%   4  Phase 2 study, irrelevant pictures
%   5  Phase 2 tests, irrelevant pictures
%   6A/6B  Phase 2 tests with a harmful (relevant) picture of critical word A;
%          6A = primed critical word A, 6B = unprimed critical word B
% Word roles in the final test: Early = Phase 1 words not practiced (all four in
% condition 1), Practiced = Phase 2 words, Late = Phase 3 words.
%
% Workspace outputs (suffix _2 = Study 2, so all three studies can be combined):
%   Table4_2            condition means and double differences printed below
%   LE_2                per participant: Late - Early proportion correct, rows 1-6B
%   DD_2                per participant: every double difference in Table 4,
%                       including DD' 3-2 (study vs test, no pictures)
%   Revised_DD_2        LE(1) - mean(LE(5), LE(2), LE(6B), LE(6A))   control - test
%   Revised_DD_prime_2  LE(4) - mean(LE(5), LE(2), LE(6B), LE(6A))   study - test
%   Revised_DD_star_2   LE(1) - mean(LE(4), LE(3))                   control - study
%   Revised_DD_sharp_2  LE(5) - mean(LE(6B), LE(6A))                 irrelevant - harmful

dataFolder_2 = 'C:\Users\doppa\Documents\Projects\Inhibition_Experiments\InhibitionProject\AnalysisCode+Data\Experiment_data_analysis\Data\Experiment_2_data';

[Table4_2, LE_2, DD_2] = analyzeStudy2(dataFolder_2);
le = LE_2{:,:};                              % columns: 1 2 3 4 5 6A 6B
Revised_DD_2       = le(:,1) - mean(le(:,[5 2 7 6]), 2);
Revised_DD_prime_2 = le(:,4) - mean(le(:,[5 2 7 6]), 2);
Revised_DD_star_2  = le(:,1) - mean(le(:,[4 3]), 2);
Revised_DD_sharp_2 = le(:,5) - mean(le(:,[7 6]), 2);
clear le
printTable4(Table4_2);


%% ---------------------------------------------------------------------------
function [T, LE, DD] = analyzeStudy2(folder)
files = dir(fullfile(folder, 'ss*.xlsx'));
R = nan(7, 5, numel(files));                 % row (1-5, 6A, 6B) x [Test1 Test2 Practiced Early Late] x participant

for s = 1:numel(files)
    S  = readCleaned(fullfile(folder, files(s).name));
    P1 = S(S(:,2)  ~= "", 1:2);              % Stimulus, Study item
    P2 = S(S(:,4)  ~= "", 3:8);              % Stimulus, Prompt, Response, Answer, Correct, RT
    P3 = S(S(:,10) ~= "", 9:10);             % Stimulus, Study item
    P4 = S(S(:,11) ~= "", 11:15);            % Prompt, Response, Answer, Correct, RT

    cat2     = catOf(P2(:,2));
    harmful  = contains(P2(:,1), "inhib/related/");
    picCats  = unique(catOf(P1(P1(:,1) ~= "none", 2)));
    inPhase2 = unique(cat2);
    studied  = unique(cat2(contains(P2(:,2), "- ")));   % study prompts show the whole item
    harmCats = unique(cat2(harmful));
    condOf   = @(c) conditionOf(c, inPhase2, harmCats, studied, picCats);

    % Phase 2: first and second test of each practiced word (tests only)
    cond2   = condOf(cat2);
    ok2     = isCorrect(P2(:,4), P2(:,3), false);
    [~, i1] = unique(P2(:,4), 'stable');
    first   = false(size(ok2));  first(i1) = true;
    practiced = cat2 + "|" + upper(P2(:,4));
    primed    = cat2(harmful) + "|" + upper(extractBetween(P2(harmful,1), "-_", ".png"));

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
    R([3 4],1:2,s) = NaN;                    % Phase 2 study is not a test
    R(7,:,s) = R(6,:,s);                     % 6B shares 6A's tests and late words
    R(6,4,s) = mean(ok4(cond4 == 6 & early &  isA));
    R(7,4,s) = mean(ok4(cond4 == 6 & early & ~isA));
end

le = squeeze(R(:,5,:) - R(:,4,:))';         % participants x rows
LE = array2table(le, 'VariableNames', {'C1','C2','C3','C4','C5','C6A','C6B'});
d  = @(a, b) le(:,a) - le(:,b);
DD = table(d(1,2), d(1,5), d(1,6), d(1,7), d(4,2), d(4,5), d(4,6), d(4,7), d(3,2), ...
           d(1,3), d(1,4), d(5,6), d(5,7), 'VariableNames', ...
           {'DD_1_2','DD_1_5','DD_1_6A','DD_1_6B','DDp_4_2','DDp_4_5','DDp_4_6A','DDp_4_6B','DDp_3_2', ...
            'DDs_1_3','DDs_1_4','DDh_5_6A','DDh_5_6B'});

M  = mean(R, 3);
mD = @(name) mean(DD.(name));
DDcol  = [NaN; mD('DD_1_2'); NaN; NaN; mD('DD_1_5'); mD('DD_1_6A'); mD('DD_1_6B')];
DDpcol = [NaN; mD('DDp_4_2'); NaN; NaN; mD('DDp_4_5'); mD('DDp_4_6A'); mD('DDp_4_6B')];
DDscol = [NaN; NaN; mD('DDs_1_3'); mD('DDs_1_4'); NaN; NaN; NaN];
DDhcol = [NaN(5,1); mD('DDh_5_6A'); mD('DDh_5_6B')];
DDp32  = [NaN; mD('DDp_3_2'); NaN(5,1)];    % second DD' entry in row 2 (study vs test, no pictures)
T = table(M(:,1), M(:,2), M(:,3), M(:,4), M(:,5), mean(le)', DDcol, DDpcol, DDscol, DDhcol, DDp32, ...
          'VariableNames', {'Test1','Test2','Practiced','Early','Late','LateMinusEarly', ...
                            'DD','DDprime','DDstar','DDsharp','DDprime_3_2'}, ...
          'RowNames', {'1','2','3','4','5','6A','6B'});
end


function c = conditionOf(cats, inPhase2, harmCats, studied, picCats)
st = ismember(cats, studied);
pic = ismember(cats, picCats);
c = 2 * ones(size(cats));                    % Phase 2 tests, no pictures
c( st & ~pic) = 3;                           % Phase 2 study, no pictures
c( st &  pic) = 4;                           % Phase 2 study, irrelevant pictures
c(~st &  pic) = 5;                           % Phase 2 tests, irrelevant pictures
c(ismember(cats, harmCats)) = 6;             % harmful priming
c(~ismember(cats, inPhase2)) = 1;            % control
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
% "CLOTHING- Shirt" or "CLOTHING-S" -> "CLOTHING"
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


function printTable4(T)
% Boxed table laid out like Table 4 in the manuscript.
labels = ["1 Control: No tests in Phase 2; no pictures used"
          "2 Experimental: Phase 2 tests; no pictures used"
          "3 Experimental: Phase 2 study; no pictures used"
          "4 Experimental: Phase 2 study; irrelevant pictures used"
          "5 Experimental: Phase 2 tests; irrelevant pictures used"
          "6A Experimental: Phase 2 tests; harmful priming of critical word A"
          "6B Experimental: Phase 2 tests; harmful priming of critical word A, but not B"];
pairs  = ["", "1-2", "", "", "1-5", "1-6A", "1-6B"        % DD
          "", "4-2", "", "", "4-5", "4-6A", "4-6B"        % DD'
          "", "", "1-3", "1-4", "", "", ""                % DD*
          "", "", "", "", "", "5-6A", "5-6B"];            % DD#
header = {"Condition", ["Phase 2";"Test 1"], ["Phase 2";"Test 2"], ["Final Test";"Practiced";"(3,4)"], ...
          ["Final";"Test";"Early";"(1,2)"], ["Final";"Test";"Late";"(5,6)"], ["Late -";"Early"], ...
          ["DD";"Control";"minus";"Test"], ["DD'";"Study";"minus";"Test"], ["DD*";"Control";"minus";"Study"], ...
          ["DD#";"Irrelevant Primes";"minus";"Harmful Primes"]};
widths = [24 9 9 12 9 9 9 9 9 9 19];
rule   = ['+' strjoin(arrayfun(@(w) repmat('-', 1, w), widths, 'UniformOutput', false), '+') '+'];

fprintf('\nTable 4. Results of Study 2\n%s\n', rule);
printCells(header, widths);
fprintf('%s\n', strrep(rule, '-', '='));
body = cell(7, 1);
for r = 1:7
    v = T{r,:};
    cells = [{wrapText(labels(r), widths(1) - 2)}, cell(1, 10)];
    for k = 1:10
        if isnan(v(k)), cells{k+1} = "—"; else, cells{k+1} = string(fmt(v(k))); end
    end
    if r == 6, cells{5} = [cells{5}; "Primed"]; end
    if r == 7
        [cells{[2 3 4 6]}] = deal("""""");    % same as 6A
        cells{5} = [cells{5}; "Not"; "Primed"];
    end
    for k = 1:4                               % comparison labels under the DD values
        if pairs(k, r) ~= "", cells{7+k} = [cells{7+k}; pairs(k, r)]; end
    end
    if r == 2                                 % row 2 also lists DD' 3-2
        cells{9} = [cells{9}; string(fmt(v(11))); "3-2"];
    end
    body{r} = cells;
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