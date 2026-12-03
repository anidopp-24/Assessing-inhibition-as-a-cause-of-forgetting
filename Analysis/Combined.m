%% Combined analysis across Studies 1-3 (Table 6) and the omnibus sign test.
%
% Uses the per-participant scores left in the workspace by Analysis_Study1.m,
% Analysis_Study2.m and Analysis_Study3.m (each is run here if not already run).
%
% Double differences combined across studies (one value per participant):
%   DD   Control - Test          Revised_DD_1 (Study 1)        + Revised_DD_2 (Study 2)
%   DD'  Study - Test            Revised_DD_prime_2 (Study 2)  + Revised_DD_prime_3 (Study 3)
%   DD*  Control - Study         Revised_DD_star_2 (Study 2)
%   DD#  Irrelevant - Harmful    Revised_DD_sharp_2 (Study 2)  + Revised_DD_sharp_3 (Study 3)
% For each: one-sample t-test against 0; Bayesian posterior odds P(>0)/P(<0) and a
% 99% credible interval, using a uniform prior on [-0.1, 0.1] for the true value.
%
% Omnibus sign test: the proportion of individual DD tests in Tables 3-5 (every
% column of DD_1, DD_2 and DD_3) with a positive mean, against chance (0.5).
%
% Workspace outputs: Table6, SignTest

prior     = [-0.1, 0.1];
credLevel = 0.99;

if ~exist('Revised_DD_1', 'var'),       Analysis_Study1; end
if ~exist('Revised_DD_prime_2', 'var'), Analysis_Study2; end
if ~exist('Revised_DD_prime_3', 'var'), Analysis_Study3; end

scores = {[Revised_DD_1; Revised_DD_2], ...
          [Revised_DD_prime_2; Revised_DD_prime_3], ...
          Revised_DD_star_2, ...
          [Revised_DD_sharp_2; Revised_DD_sharp_3]};
names  = ["DD", "DD'", "DD*", "DD#"];

Table6 = table('Size', [4 8], ...
    'VariableTypes', repmat("double", 1, 8), ...
    'VariableNames', {'N','TotalScore','pValue','tStat','BayesOdds','CI_lower','CI_upper','SE'}, ...
    'RowNames', cellstr(names));
for i = 1:4
    x = scores{i}(~isnan(scores{i}));
    [~, p, ~, st] = ttest(x, 0);
    [odds, lo, hi] = bayesDD(x, prior, credLevel);
    Table6{i,:} = [numel(x), mean(x), p, st.tstat, odds, lo, hi, std(x)/sqrt(numel(x))];
end

% Omnibus sign test over every individual double difference in Tables 3-5
dd = [mean(DD_1{:,:}), mean(DD_2{:,:}), mean(DD_3{:,:})];
SignTest.nTests    = numel(dd);
SignTest.nPositive = sum(dd > 0);
SignTest.pTwoSided = min(1, 2 * binomUpperTail(SignTest.nPositive, SignTest.nTests));
SignTest.tests     = [DD_1.Properties.VariableNames + "_Study1", ...
                      DD_2.Properties.VariableNames + "_Study2", ...
                      DD_3.Properties.VariableNames + "_Study3"];
SignTest.means     = dd;

% Table S4: every individual double difference, in the order of Tables 3-5
%        label     study  source table  column        comparison
spec = {"DD 1",    1, DD_1, "DD_1_2",   "1-2"
        "DD 2",    1, DD_1, "DD_1_4",   "1-4"
        "DD 3",    2, DD_2, "DD_1_2",   "1-2"
        "DD 4",    2, DD_2, "DD_1_5",   "1-5"
        "DD 5",    2, DD_2, "DD_1_6A",  "1-6A"
        "DD 6",    2, DD_2, "DD_1_6B",  "1-6B"
        "DD' 1",   2, DD_2, "DDp_4_2",  "4-2"
        "DD' 2",   2, DD_2, "DDp_3_2",  "3-2"
        "DD' 3",   2, DD_2, "DDp_4_5",  "4-5"
        "DD' 4",   2, DD_2, "DDp_4_6A", "4-6A"
        "DD' 5",   2, DD_2, "DDp_4_6B", "4-6B"
        "DD' 6",   3, DD_3, "DDp_1_2",  "1-2"
        "DD' 7",   3, DD_3, "DDp_1_3",  "1-3"
        "DD' 8",   3, DD_3, "DDp_1_4",  "1-4"
        "DD' 9",   3, DD_3, "DDp_1_5",  "1-5"
        "DD' 10",  3, DD_3, "DDp_1_6A", "1-6A"
        "DD' 11",  3, DD_3, "DDp_1_6B", "1-6B"
        "DD* 1",   2, DD_2, "DDs_1_3",  "1-3"
        "DD* 2",   2, DD_2, "DDs_1_4",  "1-4"
        "DD# 1",   2, DD_2, "DDh_5_6A", "5-6A"
        "DD# 2",   2, DD_2, "DDh_5_6B", "5-6B"
        "DD# 3",   3, DD_3, "DDh_2_3",  "2-3"
        "DD# 4",   3, DD_3, "DDh_2_4",  "2-4"
        "DD# 5",   3, DD_3, "DDh_2_5",  "2-5"
        "DD# 6",   3, DD_3, "DDh_2_6A", "2-6A"
        "DD# 7",   3, DD_3, "DDh_2_6B", "2-6B"};
s4 = zeros(size(spec, 1), 4);
for i = 1:size(spec, 1)
    x = spec{i,3}.(spec{i,4});
    [~, p, ~, st] = ttest(x, 0);
    s4(i,:) = [mean(x), std(x), st.tstat, p];
end
TableS4 = table(string(spec(:,1)), [spec{:,2}]', string(spec(:,5)), s4(:,1), s4(:,2), s4(:,3), s4(:,4), ...
    'VariableNames', {'Measure','Study','Comparison','Mean','SD','t','p'});

clear prior credLevel scores names i x p st odds lo hi dd spec s4
printTable6(Table6);
fprintf(['\nOmnibus sign test: %d of %d double-difference tests are positive, ' ...
         'two-sided p = %.2g\n'], SignTest.nPositive, SignTest.nTests, SignTest.pTwoSided);
printTableS4(TableS4);


%% ---------------------------------------------------------------------------
function [odds, lo, hi] = bayesDD(x, prior, credLevel)
% Posterior for the true mean under a uniform prior on [prior(1), prior(2)],
% with a normal likelihood for the observed mean (SE = std/sqrt(n)).
theta = linspace(prior(1), prior(2), 100000);
post  = normpdf(mean(x), theta, std(x) / sqrt(numel(x)));
post  = post / trapz(theta, post);
odds  = trapz(theta(theta > 0), post(theta > 0)) / trapz(theta(theta < 0), post(theta < 0));
cdf   = cumtrapz(theta, post);
cdf   = cdf / cdf(end);
[cdfU, iu] = unique(cdf);
alpha = 1 - credLevel;
lo = interp1(cdfU, theta(iu), alpha/2);
hi = interp1(cdfU, theta(iu), 1 - alpha/2);
end


function p = binomUpperTail(k, n)
% P(X >= k) for X ~ Binomial(n, 0.5)
p = sum(arrayfun(@(j) nchoosek(n, j), k:n)) / 2^n;
end


function printTable6(T)
header = {["Double";"Difference"], "Observations", ["Total";"Score"], "P-value", "T-statistic", ...
          ["Bayes";"Odds"], ["99%";"Bayes Confidence";"Interval"]};
widths = [12 14 9 9 13 9 20];
rule   = ['+' strjoin(arrayfun(@(w) repmat('-', 1, w), widths, 'UniformOutput', false), '+') '+'];
fprintf('\nTable 6. Summary of Findings\n%s\n', rule);
printCells(header, widths);
fprintf('%s\n', strrep(rule, '-', '='));
for r = 1:height(T)
    v = T{r,:};
    cells = {string(T.Properties.RowNames{r}), string(v(1)), sprintf('%.2f', v(2)), ...
             sprintf('%.2f', v(3)), sprintf('%.2f', v(4)), sprintf('%.2f', v(5)), ...
             sprintf('[%.2f, %.2f]', v(6), v(7))};
    printCells(cells, widths);
    fprintf('%s\n', rule);
end
end


function printTableS4(T)
header = {["SI";"Measure"], "Study", "Comparison", "Mean", "SD", "t", "p"};
widths = [14 8 12 9 9 9 9];
rule   = ['+' strjoin(arrayfun(@(w) repmat('-', 1, w), widths, 'UniformOutput', false), '+') '+'];
fprintf('\nTable S4. Statistical significance of each DD, DD'', DD*, and DD# measure\n%s\n', rule);
printCells(header, widths);
fprintf('%s\n', strrep(rule, '-', '='));
for r = 1:height(T)
    m = T.Mean(r);
    if abs(m) < 0.005, ms = '0.00'; elseif abs(m) < 0.01, ms = sprintf('%.3f', m); else, ms = sprintf('%.2f', m); end
    cells = {T.Measure(r), "Exp " + T.Study(r), T.Comparison(r), ms, ...
             sprintf('%.2f', T.SD(r)), sprintf('%.2f', T.t(r)), sprintf('%.2f', T.p(r))};
    printCells(cells, widths);
end
fprintf('%s\n', rule);
end


function printCells(cells, widths)
% One table row; every column centred; cells may hold several lines.
cells = cellfun(@string, cells, 'UniformOutput', false);
for i = 1:max(cellfun(@numel, cells))
    out = '|';
    for k = 1:numel(cells)
        if i <= numel(cells{k}), t = char(cells{k}(i)); else, t = ''; end
        left = floor((widths(k) - numel(t)) / 2);
        out = [out blanks(left) t blanks(widths(k) - numel(t) - left) '|'];
    end
    fprintf('%s\n', out);
end
end
