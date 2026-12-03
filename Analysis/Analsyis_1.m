%% Study 1 analysis (Table 3), using the cleaned per-participant files (ss###.xlsx).
%
% Conditions (4 categories each), identified from each participant's file:
%   1 Control: no Phase 2 tests, no picture primes
%   2 Experimental: Phase 2 tests, no picture primes
%   3 Experimental: no Phase 2 tests, irrelevant picture primes
%   4 Experimental: Phase 2 tests, irrelevant picture primes
% Word roles in the final test: Early = Phase 1 words not practiced (all four in
% conditions 1 and 3), Practiced = Phase 2 test words, Late = Phase 3 words.
%
% Workspace outputs (suffix _1 = Study 1, so all three studies can be combined):
%   Table3_1      condition means printed below
%   LE_1          per participant: Late - Early proportion correct, conditions 1-4
%   DD_1          per participant: DD 1-2 and DD 1-4
%   Revised_DD_1  per participant: LE(1) - mean(LE(2), LE(4))

dataFolder_1 = 'C:\Users\doppa\Documents\Projects\Inhibition_Experiments\InhibitionProject\AnalysisCode+Data\Experiment_data_analysis\Data\Experiment_1_data';

[Table3_1, LE_1, DD_1, Revised_DD_1] = analyzeStudy1(dataFolder_1);
printTable3(Table3_1);


%% ---------------------------------------------------------------------------
function [T, LE, DD, revisedDD] = analyzeStudy1(folder)
files = dir(fullfile(folder, 'ss*.xlsx'));
R = nan(4, 5, numel(files));                 % condition x [Test1 Test2 Practiced Early Late] x participant

for s = 1:numel(files)
    S  = readCleaned(fullfile(folder, files(s).name));
    P1 = S(S(:,2)  ~= "", 1:2);              % Stimulus, Study item
    P2 = S(S(:,4)  ~= "", 3:8);              % Stimulus, Prompt, Response, Answer, Correct, RT
    P3 = S(S(:,10) ~= "", 9:10);             % Stimulus, Study item
    P4 = S(S(:,11) ~= "", 11:15);            % Prompt, Response, Answer, Correct, RT

    picCats    = unique(catOf(P1(P1(:,1) ~= "none", 2)));
    testedCats = unique(catOf(P2(:,2)));
    condOf     = @(cat) 1 + ismember(cat, testedCats) + 2*ismember(cat, picCats);

    % Phase 2: first and second test of each practiced word
    cond2   = condOf(catOf(P2(:,2)));
    ok2     = isCorrect(P2(:,4), P2(:,3), false);
    [~, i1] = unique(P2(:,4), 'stable');
    first   = false(size(ok2));  first(i1) = true;
    practiced = catOf(P2(:,2)) + "|" + upper(P2(:,4));

    % Phase 4: final cued-recall test
    cat4  = catOf(P4(:,1));
    key4  = cat4 + "|" + upper(P4(:,3));
    cond4 = condOf(cat4);
    ok4   = isCorrect(P4(:,3), P4(:,2), true);
    late  = ismember(key4, catOf(P3(:,2)) + "|" + upper(strtrim(extractAfter(P3(:,2), "-"))));
    prac  = ismember(key4, practiced);
    early = ~late & ~prac;

    for c = 1:4
        R(c,:,s) = [mean(ok2(cond2 == c & first)), mean(ok2(cond2 == c & ~first)), ...
                    mean(ok4(cond4 == c & prac)), mean(ok4(cond4 == c & early)), ...
                    mean(ok4(cond4 == c & late))];
    end
end

le        = squeeze(R(:,5,:) - R(:,4,:))';  % participants x conditions
LE        = array2table(le, 'VariableNames', {'Cond1','Cond2','Cond3','Cond4'});
DD        = table(le(:,1) - le(:,2), le(:,1) - le(:,4), 'VariableNames', {'DD_1_2','DD_1_4'});
revisedDD = le(:,1) - mean(le(:,[2 4]), 2);

M = mean(R, 3);                              % NaN where a phase does not apply
T = table(M(:,1), M(:,2), M(:,3), M(:,4), M(:,5), M(:,5) - M(:,4), ...
          [NaN; mean(DD.DD_1_2); NaN; mean(DD.DD_1_4)], ...
          'VariableNames', {'Test1','Test2','Practiced','Early','Late','LateMinusEarly','DD'});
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
% (e.g. "Airplan" for Airplane). In the final test only the first typed word is
% scored; leading spaces are ignored. (The original's character-match branch
% could never reach its 90% threshold, so it is omitted.)
a = upper(strtrim(answers));
r = upper(strtrim(responses));
if firstWordOnly
    r = extractBefore(r + " ", " ");
end
ok = arrayfun(@(x, y) x == y || (strlength(y) > strlength(x)/2 && contains(x, y)), a, r);
end


function printTable3(T)
labels = ["1 Control: No Phase 2 tests; no picture primes"
          "2 Experimental: Phase 2 tests; no picture primes"
          "3 Experimental: No Phase 2 tests; irrelevant picture primes"
          "4 Experimental: Phase 2 tests; irrelevant picture primes"];
ddLabel = ["", "1-2", "", "1-4"];
header = ["",          "Phase 2", "Phase 2", "Final Test", "Final Test", "Final Test", "Late -", "DD"
          "Condition", "Test 1",  "Test 2",  "Practiced",  "Early",      "Late",       "Early",  "Control-Test"
          "",          "",        "",        "(3,4)",      "(1,2)",      "(5,6)",      "",       ""];
row = @(cells) sprintf('%-62s%s\n', cells(1), sprintf('%-12s', cells(2:end)));

fprintf('\nTable 3. Results of Study 1\n');
for h = 1:size(header, 1), fprintf('%s', row(header(h,:))); end
fprintf('%s\n', repmat('-', 1, 62 + 12*7));
for c = 1:4
    v = T{c,:};
    cells = compose("%.2f", v);
    cells(isnan(v)) = "—";
    if ~isnan(v(7)), cells(7) = cells(7) + " " + ddLabel(c); end
    fprintf('%s', row([labels(c), cells]));
end
end
