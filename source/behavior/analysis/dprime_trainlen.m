clearvars

allanimals = struct();
allanimals.ani0 = ["TTS079", "TTS080", "TTS081","TTS082", "TTS083", "TTS084","TTS085","TTS087","TTS089","TTS090","TTS093","TTS094"];  %@Yoshimura lab
allanimals.ani1 = ["TTS043","TTS044","TTS052","TTS055"];  %weak @Murayama lab
allanimals.ani2 = ["ETR002", "ETR008","ETR016","ETR023","ETR017","ETR027","ETR025", ...
                   "TAG001","TAG003","TAG007","TAG008","TAG010","TAG014","TAG015","TAG016"]; %electrophysiology weak
%{
allanimals.ani1_ =
["TTS040","TTS041","TTS043","TTS044","TTS046","TTS052","TTS053","TTS055"];
%weak @Murayama lab including low quality
allanimals.ani2_ = ["ETR002", "ETR008","ETR016","ETR023","ETR017","ETR027","ETR025","ETR028","ETR031",...
                   "TAG001","TAG003","TAG007","TAG008","TAG010","TAG014","TAG016"];
                   %electrophysiology weak including low quality
%}

allanimals.ani1_1 = [allanimals.ani0,allanimals.ani1]; %
allanimals.ani1_2 = [allanimals.ani0,allanimals.ani1,allanimals.ani2];
allanimals.ani1_3 = [allanimals.ani1,allanimals.ani2];
allanimals.ani3 = ["TTS042","TTS045","TTS047","TTS048","TTS050","TTS062"];  %strong
allanimals.ani4 = ["ETR010","ETR019","ETR022","ETR032","TAG009"];    %electrophysiology strong
allanimals.ani3_4 = [allanimals.ani3,allanimals.ani4];
allanimals.ani5 = ["SSE002", "SSE004", "ETR034"];   %S1 TTX inhibition
allanimals.ani14 = ["FGC029", "FGC034","FGC035","FGC041","FGC042","FGC043","FGC045","FGC046","FGC048"];   %CaMk2
allanimals.ani15 = ["FGP020", "FGP024","FGP027","FGP029","FGP033","FGP035","FGP037","FGP038","FGP043","FGP045"];   %PV
allanimals.blc0 = ["BLC005", "BLC006", "BLC007","BLC008", "BLC009", "BLC010","BLC011", "BLC012","BLC013","BLC014"];   %blocking control



%
expname = "standard";
aninames = ["ani1_1"]; %for normal condition
%}
%{
expname = "electrophysiology";
aninames = ["ani1", "ani3"]; %for electrophysiology condition
%}

path = "S:\data\useful\";
pathf = "S:\data\useful\_figure\";

%%

load(path + "svdprime.mat")

%%
hists = struct();
dprime = struct();
dTpre = struct();
dTpost = struct();
dApre = struct();
anames = [];
for ani = 1:length(aninames)
    hists.(aninames{ani}) = [];
    dprime.(aninames{ani}) = [];
    dApre.(aninames{ani}) = [];
    dTpre.(aninames{ani}) = [];
    dTpost.(aninames{ani}) = [];
    for a = 1:length(allanimals.(aninames{ani}))
        aname = allanimals.(aninames{ani})(a);
        paths = path + aname  +"\behavior\*\result*.mat";
        val = path2hist(paths);
        if ~isnan(svdp_post.(aname)-svdp_pre.(aname))
            hists.(aninames{ani}) = [hists.(aninames{ani}); val, sum(val(2:4)), sum(val)];
            dprime.(aninames{ani}) = [dprime.(aninames{ani}), svdp_post.(aname)-svdp_pre.(aname)];
            dApre.(aninames{ani}) = [dApre.(aninames{ani}), svdp_Apre.(aname)];
            dTpre.(aninames{ani}) = [dTpre.(aninames{ani}), svdp_pre.(aname)];

            dTpost.(aninames{ani}) = [dTpost.(aninames{ani}), svdp_post.(aname)];
            anames = [anames, aname];
        end
    end
end

%%

cname = {'C1', 'AN1','AN2', 'AN3', 'AN3b', 'AN4b', 'auditory', 'all'};

xall = struct();
yall = struct();
for b = 1:size(hists.(aninames{ani}),2)
    xall.(cname{b}) = [];
    yall.(cname{b}) = [];
    for ani = 1:length(aninames)
        xall.(cname{b}) = [xall.(cname{b}), hists.(aninames{ani})(:,b)'];
        yall.(cname{b}) = [yall.(cname{b}), dprime.(aninames{ani})];
    end
    [crr, p] = corrcoef(xall.(cname{b}), yall.(cname{b}));
    if p(1,2) < 0.1
        disp(""+ cname{b}+ " "+ num2str(crr(1,2)))
    end
end

%%
%auditory conditioning (A1 to A3)
%figure()
[crr, p] = corrcoef(dApre.(aninames{1}), dprime.(aninames{1}));
disp("dApre vs dprime")
disp([crr(1,2),p(1,2)])
[rb,pb] = boot_corr(dApre.(aninames{1}),dprime.(aninames{1}))
%{
scatter(dApre.(aninames{1}), dprime.(aninames{1}), "ko", "filled")
hold on
[mn,mx] = bounds(dApre.(aninames{1}));
x = linspace(mn, mx, 10);
y = crr(1,2) * (x - mean(dApre.(aninames{1}))) + mean(dprime.(aninames{1}));
plot(x,y, "r", "LineWidth",2)
%}

val = plot_bootstrap(dApre.(aninames{1}),dprime.(aninames{1}));
set(gcf, 'Units', 'Normalized', 'OuterPosition', [0, 0.02, 0.3, 0.5]);

%title("RPE", "FontSize",20)
ax = gca;
ax.YAxis.FontSize = 20;
ax.XAxis.FontSize = 20;
xlabel("d' (Test1 A)", "FontSize",23)
ylabel("Δd'", "FontSize",23)
xlim([1.5, 3.2])
ylim([-1,2.2])
%xlim([11.5,20.5])
saveas(gcf, pathf + "dprime_dpTest1A.png")


%%
%auditory conditioning (A1 to A3)
%figure()
[crr, p] = corrcoef(dTpost.(aninames{1}), dprime.(aninames{1}));
disp("dTpre vs dTpost")
disp([crr(1,2),p(1,2)])
[rb,pb] = boot_corr(dTpre.(aninames{1}),dTpost.(aninames{1}))
%{
scatter(dApre.(aninames{1}), dprime.(aninames{1}), "ko", "filled")
hold on
[mn,mx] = bounds(dApre.(aninames{1}));
x = linspace(mn, mx, 10);
y = crr(1,2) * (x - mean(dApre.(aninames{1}))) + mean(dprime.(aninames{1}));
plot(x,y, "r", "LineWidth",2)
%}
val = plot_bootstrap(dTpre.(aninames{1}),dTpost.(aninames{1}));
set(gcf, 'Units', 'Normalized', 'OuterPosition', [0, 0.02, 0.3, 0.5]);
%title("RPE", "FontSize",20)
ax = gca;
ax.YAxis.FontSize = 20;
ax.XAxis.FontSize = 20;
ylabel("d' (Test2 S)", "FontSize",23)
xlabel("d' (Test1 S)", "FontSize",23)
ylim([-1, 3])
xlim([-1,1])
%xlim([11.5,20.5])
saveas(gcf, pathf + "dprime_dpTest1T.png")

%%
%auditory conditioning (A1 to A3)
%figure()
[crr, p] = corrcoef(xall.(cname{7}), yall.(cname{7}));
disp("A1-3 vs dprime")
disp([crr(1,2),p(1,2)])
[rb,pb] = boot_corr(xall.(cname{7}), yall.(cname{7}))
%{
scatter(xall.(cname{7}), yall.(cname{7}), "ko", "filled")
hold on
[mn,mx] = bounds(xall.(cname{7}));
x = linspace(mn, mx, 10);
y = crr(1,2) * (x - mean(xall.(cname{7}))) + mean(yall.(cname{7}));
plot(x,y, "r", "LineWidth",2)
%}
val = plot_bootstrap(xall.(cname{7}), yall.(cname{7}));
set(gcf, 'Units', 'Normalized', 'OuterPosition', [0, 0.02, 0.3, 0.5]);
xlim([3.5,9.5])
xlabel("No. of sessions (t2)")
ylabel("Δd'")
title("t2", "FontSize",20)
ax = gca;
ax.YAxis.FontSize = 20;
ax.XAxis.FontSize = 20;
ylim([-1.5, 2.5])
saveas(gcf, pathf + "dprime_trainlen_A.png")


%%
%prelearning (C1 to A4b)
[crr, p] = corrcoef(xall.(cname{8}), yall.(cname{8}));
disp("C1-A4b vs dprime")
disp([crr(1,2),p(1,2)])
[rb,pb] = boot_corr(xall.(cname{8}), yall.(cname{8}))
%{
scatter(xall.(cname{8}), yall.(cname{8}), "ko", "filled")
hold on
[mn,mx] = bounds(xall.(cname{8}));
x = linspace(mn, mx, 10);
y = crr(1,2) * (x - mean(xall.(cname{8}))) + mean(yall.(cname{8}));
plot(x,y, "r", "LineWidth",2)
%}
val = plot_bootstrap(xall.(cname{8}), yall.(cname{8}));
set(gcf, 'Units', 'Normalized', 'OuterPosition', [0, 0.02, 0.3, 0.5]);
xlabel("No. of sessions")
ylabel("Δd'")
title("Phase1", "FontSize",20)

ax = gca;
ax.YAxis.FontSize = 18;
ax.XAxis.FontSize = 18;
ylim([-1.5, 2.5])
xlim([11.5,20.5])
saveas(gcf, pathf + "dprime_trainlen_pre.png")

%%
function val = path2hist(paths)
    dr = dir(paths);
    kind = [];
    date = [];
    for d = 1:length(dr)
        myFolders = split(dr(d).name + "","_");
        kind = [kind, erase(myFolders(1),"result")];
        date_ = split(myFolders(2), "-");
        date = [date; date_(1)];
    end

    unqdate = unique(date);
    trainsum = [];

    %
    for d = 1:length(unqdate)
        ln = find(date == unqdate(d));
        if ln > 1
            if d > 1
                tmp = [dr.bytes];
                [M, I] = max(tmp(ln));
            else
                I = 1;
            end
            ln = ln(I);
        end
        trainsum = [trainsum, kind(ln)];
    end
    categ = {'C1', 'AN1','AN2', 'AN3', 'AN3b', 'AN4b'};
    trainsum = categorical(trainsum);
    h = histogram(trainsum, categ);
    val = h.Values;
end
function [r_mean, p_value] = boot_corr(x,y)
    % ブートストラップ設定
    nBoot = 5000;
    r_boot = zeros(nBoot,1);
    r_obs = corr(x.', y.', 'type', 'Pearson');
    n = numel(x);
    for i = 1:nBoot
        idx = randi(n, [n, 1]); % サンプリング（リプレースあり）
        xb = x(idx);
        yb = y(idx);
        r_boot(i) = corr(xb.', yb.', 'type', 'Pearson');
    end
    r_mean = mean(r_boot);
    % 正の相関の片側p値（r>0である確率）
    if r_obs > 0
        p_value = mean(r_boot <= 0);
    else
        p_value = mean(r_boot >= 0);
    end
end
function p_all = plot_bootstrap(x, y)
    figure('Position', [10 10 600 400]);
    % パラメータ
    n_boot = 1000;
    ci_percentiles = [2.5 97.5]; % 95%信頼区間
    
    % x評価点
    x_eval = linspace(min(x), max(x), 100)';
    
    % ブートストラップの結果を格納
    y_boot = zeros(length(x_eval), n_boot);
    
    for b = 1:n_boot
        % データをブートストラップ（サンプルし直し）
        idx = randsample(length(x), length(x), true);
        xb = x(idx);
        yb = y(idx);
    
        % 線形回帰
        p = polyfit(xb, yb, 1);  % 一次回帰（y = p(1)*x + p(2)）
        y_pred = polyval(p, x_eval);
    
        y_boot(:, b) = y_pred;
    end
    
    % パーセンタイルで信頼区間を計算
    ci_lower = prctile(y_boot, ci_percentiles(1), 2);
    ci_upper = prctile(y_boot, ci_percentiles(2), 2);
    
    % 元のデータ点を表示
    scatter(x, y, 40, "k", 'filled'); 
    hold on;
    
    % 信頼区間を塗りつぶし
    fill([x_eval; flipud(x_eval)], [ci_lower; flipud(ci_upper)], ...
         [0.8 0.8 1], 'EdgeColor','none', 'FaceAlpha', 0.3);
    
    % 平均回帰直線を表示
    p_all = polyfit(x, y, 1);
    plot(x_eval, polyval(p_all, x_eval), '-', "Color",[0.6,0.6,0.7], 'LineWidth', 2);
end
