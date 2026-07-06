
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
allanimals.ani14 = ["FGC034","FGC035","FGC041","FGC042","FGC043","FGC045","FGC046","FGC048"];   %CaMk2
allanimals.ani15 = ["FGP020", "FGP024","FGP027","FGP029","FGP033","FGP037","FGP043","FGP045"];   %PV %"FGP038",
allanimals.ani16 = ["FGS013","FGS015","FGS016","FGS017","FGS018","FGS019","FGS020","FGS021","FGS023"]; %SST
allanimals.blc0 = ["BLC005", "BLC006", "BLC007","BLC008", "BLC009", "BLC010","BLC011", "BLC012","BLC013","BLC014"];   %blocking control

%{
expname = "standard";
aninames = ["ani1_1", "ani3_4"]; %for normal condition
xtck = [1,1.7,3,3.7];
str = ["55 dB", "70dB"];
%
expname = "control";
aninames = ["blc0","ani1_1"]; %for normal condition
xtck = [1,1.7,3,3.7];
str = ["Control","Blocking"];
%
expname = "test";
aninames = ["ani0", "ani1"]; %for normal condition
xtck = [1,1.7,3,3.7];
str = ["Y lab", "M lab"];
%
%
expname = "electrophysiology";
aninames = ["ani1_1", "ani2"]; %for electrophysiology condition
xtck = [1,1.7,3,3.7];
str = ["w/o probe", "w/ probe"];
%
expname = "CaMKII";
aninames = ["ani1_1", "ani14"]; %for electrophysiology condition
xtck = [1,1.7,3,3.7];
str = ["w/o probe","CaMK2"];
%
expname = "PV";
aninames = ["ani1_1", "ani15"]; %for electrophysiology condition
xtck = [1,1.7,3,3.7];
str = ["w/o probe","PV"];
%}
expname = "SST";
aninames = ["ani1_1", "ani16"]; %for electrophysiology condition
xtck = [1,1.7,3,3.7];
str = ["w/o probe","SST"];

path = "S:\data\useful\";
path2 = "S:\data\tmp\";
pathf = "S:\data\useful\_figure\";

probe_pre = struct();
probe_post = struct();
dp_pre = struct();
dp_post = struct();
hitrates = struct();
load(path + "svdprime.mat")
cnt = 8;
for ani = 1:length(aninames)
    probe_pre.(aninames{ani}) = [];
    probe_post.(aninames{ani}) = [];
    hitrates.(aninames{ani}) = [];
    dp_pre.(aninames{ani}) = [];
    dp_post.(aninames{ani}) = [];
    dp_postA.(aninames{ani}) = [];
    for a = 1:length(allanimals.(aninames{ani}))
        paths = path +  allanimals.(aninames{ani})(a) +"\behavior\summary\";
        if ~exist(paths +"summary.mat")
            paths = path2 +  allanimals.(aninames{ani})(a) +"\behavior\summary\";
        end
        thresh = 0.7;
        if startsWith(aninames{ani}, "blc")
            thresh = 0.5;
        end
        load(paths + "summary.mat")
        %disp([allanimals.(aninames{ani})(a), mean(resp.cx1), mean(resp.cx1(1:5))])
        pkupdata = 1:1; %sum(startsWith(fieldnames(resp),"d"));
        for d = pkupdata
            tmp = [mean(resp.("cx"+d)(1:cnt)), mean(resp.("fax"+d)),mean(resp.("c"+d)(1:cnt)), mean(resp.("fa"+d))]; %hit S (Test1), FA, S(Test2), FA
            tmp(tmp == 0) = 0.1;
            tmp(tmp == 1) = 0.9;
            tmp2 = [mean(resp.("d"+d)(1:2,2)), mean(resp.("fax"+d)), mean(resp.("d"+d)(end-1:end,2)), mean(resp.("fa"+d))]; %auditory
            tmp2(tmp2 == 0) = 0.1;
            tmp2(tmp2 == 1) = 0.9;       
            tmp3 = [resp.preres(3), resp.preres(1)];
            tmp3(tmp3 == 0) = 0.1;
            tmp3(tmp3 == 1) = 0.9;    
            dpre = norminv(tmp(1)) - norminv(tmp(2));
            dApre = norminv(tmp2(1)) - norminv(tmp2(2));
            dApost = norminv(tmp2(3)) - norminv(tmp2(4));
            dpA4b = norminv(tmp3(1)) - norminv(tmp3(2));
            if mean(resp.("cx"+d)(1:cnt)) <= 0.5 && dpre < 1 && (round(nanmean(resp.d1(1:end,3)),1) >= thresh) 
                probe_pre.(aninames{ani}) = [probe_pre.(aninames{ani}),resp.("cx"+d)(1:cnt)];  
                probe_post.(aninames{ani}) = [probe_post.(aninames{ani}),resp.("c"+d)(1:cnt)]; 
                hitrates.(aninames{ani}) = [hitrates.(aninames{ani}), round(nanmean(resp.d1(1:end,3)),3)];
                dp_pre.(aninames{ani}) = [dp_pre.(aninames{ani}),dpre];
                %disp(dp_pre)
                dpost = norminv(tmp(3)) - norminv(tmp(4));
                dp_post.(aninames{ani}) = [dp_post.(aninames{ani}),dpost];
                dp_postA.(aninames{ani}) = [dp_postA.(aninames{ani}),dApost];
                svdp_pre.(allanimals.(aninames{ani})(a)) = dpre;
                svdp_Apre.(allanimals.(aninames{ani})(a)) = dApre;
                svdp_A4b.(allanimals.(aninames{ani})(a)) = dpA4b;
                svdp_post.(allanimals.(aninames{ani})(a)) = dpost;
                %disp([allanimals.(aninames{ani})(a), mean(resp.cx1), mean(resp.cx1(1:5)), dpost-dpre,nanmean(resp.d1(1:end,3))])
            else
                svdp_pre.(allanimals.(aninames{ani})(a)) = dpre;
                svdp_post.(allanimals.(aninames{ani})(a)) = NaN;
                disp([allanimals.(aninames{ani})(a),mean(resp.("cx"+d)(1:cnt)),dpre, nanmean(resp.d1(7:end,3))])
            end
        end
    end
end 

save(path + "svdprime.mat","svdp_pre","svdp_post","svdp_Apre","svdp_A4b")

%%

figure()
ax = subplot(1,1,1);
set(gcf, 'Units', 'Normalized', 'OuterPosition', [0, 0.02, 0.4, 0.5]);

for p = 1:length(aninames)
    tmp =[mean(probe_pre.(aninames{p})); mean(probe_post.(aninames{p}))]';
    boxplot(ax, tmp, "Colors", "k","Position",xtck(p*2-1:p*2),'Symbol','')
    hold on
    for i = 1:size(tmp,1)
        plot(ax, xtck(p*2-1:p*2)+ rand(1,2)*0.2-0.1, tmp(i,:), "-ok", 'MarkerFaceColor', "k")
    end
    %text(mean(xtck(p*2-1:p*2)), 0.95, str(p),'FontSize',20,"HorizontalAlignment","center")
end
box off
xticks(xtck)
xticklabels(["Test1","Test2","Test1","Test2","Test1","Test2"])
yticks(0:0.2:1)
ax = gca;
ax.YAxis.FontSize = 18;
ax.XAxis.FontSize = 23;
xlim([0,4.9])
ylim([-0.02,1.02])
ylabel("Lick prob.", "Fontsize",23)
%legend(["weak", "strong"], "Fontsize",15,"Location",'west')

saveas(gcf, pathf + "prepost_"+expname+".png")

disp("hit prob.")
p1 = ranksum(mean(probe_pre.(aninames{1})), mean(probe_pre.(aninames{2})), "tail", "right");
p2 = ranksum(mean(probe_post.(aninames{1})), mean(probe_post.(aninames{2})), "tail", "right");
disp([p1,p2])

%%
if startsWith(aninames{1}, "blc")
    figure()
    ax = subplot(1,1,1);
    set(gcf, 'Units', 'Normalized', 'OuterPosition', [0, 0.02, 0.3, 0.5]);
    p = 1;
    tmp =[dp_post.(aninames{p}); dp_postA.(aninames{p})]';
    boxplot(ax, tmp, "Colors", "k","Position",xtck(p*2-1:p*2),'Symbol','')
    hold on
    for i = 1:size(tmp,1)
        plot(ax, xtck(p*2-1:p*2)+ rand(1,2)*0.2-0.1, tmp(i,:), "-ok", 'MarkerFaceColor', "k")
    end
    %text(mean(xtck(p*2-1:p*2)), 0.95, str(p),'FontSize',20,"HorizontalAlignment","center")
    box off
    xticks(xtck(1:2))
    xticklabels(["Test2 S","Test2 A"])
    yticks(-2:1:4)
    ax = gca;
    ax.YAxis.FontSize = 18;
    ax.XAxis.FontSize = 23;
    xlim([0.5,2.2])
    ylim([-0.5,3])
    ylabel("d'", "Fontsize",23)
    %legend(["weak", "strong"], "Fontsize",15,"Location",'west')
    
    saveas(gcf, pathf + "cntpostSA_"+expname+".png")
    disp("control S vs A")
    p1 = signrank(tmp(:,1), tmp(:,2), "tail", "right");
    disp(p1)
end

%% plot dprime

figure()
ax = subplot(1,1,1);
set(gcf, 'Units', 'Normalized', 'OuterPosition', [0, 0.02, 0.4, 0.5]);

for p = 1:length(aninames)
    tmp =[dp_pre.(aninames{p}); dp_post.(aninames{p})]';
    boxplot(ax, tmp, "Colors", "k", "Position",xtck(p*2-1:p*2),'Symbol','')
    hold on
    for i = 1:size(tmp,1)
        plot(ax, xtck(p*2-1:p*2)+ rand(1,2)*0.2-0.1, tmp(i,:), "-ok", 'MarkerFaceColor', "k")
    end
    text(mean(xtck(p*2-1:p*2)), 3, str(p),'FontSize',20,"HorizontalAlignment","center")
end
box off
xticks(xtck)
xticklabels(["Test1","Test2","Test1","Test2","Test1","Test2"])
yticks(-2:1:4)
ax = gca;
ax.YAxis.FontSize = 20;
ax.XAxis.FontSize = 20;
xlim([0,4.9])
ylim([-1.2,3.2])
ylabel("d'", "Fontsize",26)
%legend(["weak", "strong"], "Fontsize",15,"Location",'west')

saveas(gcf, pathf + "dprime_"+expname+".png")


%% scatter plot of hit prob. (post - pre) 

figure()
ax = subplot(1,1,1);
set(gcf, 'Units', 'Normalized', 'OuterPosition', [0, 0.02, 0.3, 0.5]);

xtck = [1,2,3];

for p = 1:length(aninames)
    tmp = mean(probe_post.(aninames{p})) - mean(probe_pre.(aninames{p}));
    scatter(ones(length(tmp),1)*p + rand(length(tmp),1)*0.1 - 0.05, tmp, "o", "filled")
    hold on
    %for i = 1:size(tmp,1)
    %    plot(ax, xtck(p*2-1:p*2)+ rand(1,2)*0.2-0.1, tmp(i,:), "-ok", 'MarkerFaceColor', "k")
    %end
end
xticks(xtck)
xticklabels(str)
yticks(-1:0.5:1)
ax = gca;
ax.YAxis.FontSize = 20;
ax.XAxis.FontSize = 20;
xlim([0.5,2.5])
ylim([-1,3])
ylabel("Hit prob.(post - pre)", "Fontsize",23)
%legend(str, "Fontsize",15,"Location",'west')

saveas(gcf, pathf + "prepost_scatter_"+expname+".png")

%% scatter plot of d-prime (post - pre)

figure()
ax = subplot(1,1,1);
set(gcf, 'Units', 'Normalized', 'OuterPosition', [0, 0.02, 0.3, 0.5]);

xtck = [1,2,3];
if expname == "standard"
    plot([0,3],[0,0], "k--")
    hold on
end
for p = 1:length(aninames)
    tmp = dp_post.(aninames{p}) - dp_pre.(aninames{p});
    boxplot(ax, tmp,"Colors", "k", "Position", xtck(p),'Symbol','')
    hold on
    scatter(ones(length(tmp),1)*p + rand(length(tmp),1)*0.15 - 0.075, tmp, "ko", "filled")
    %for i = 1:size(tmp,1)
    %    plot(ax, xtck(p*2-1:p*2)+ rand(1,2)*0.2-0.1, tmp(i,:), "-ok", 'MarkerFaceColor', "k")
    %end
end
xticks(xtck)
xticklabels(str)
yticks(-1:1:3)
box off
ax = gca;
ax.YAxis.FontSize = 18;
ax.XAxis.FontSize = 23;
xlim([0.5,2.5])
ylim([-1.2,3.2])
ylabel("Δd'", "Fontsize",24)
%legend(str, "Fontsize",15,"Location",'west')

saveas(gcf, pathf + "dp_scatter_"+expname+".png")


%%
weak = dp_post.(aninames{1}) - dp_pre.(aninames{1});
strong = dp_post.(aninames{2}) - dp_pre.(aninames{2});
p1 = ranksum(weak, strong, "tail", "right");
p2 = ranksum(weak, strong, "tail", "left");
p3 = ranksum(weak, strong);
disp(min([p1,p2]))
p4= signrank(strong);
p5 = signrank(weak);
disp("wilcoxon vs 0")
disp([p4,p5])
disp("n = ")
disp([length(weak),length(strong)])
if startsWith(aninames{1}, "blc")
    disp(median(weak)*[1/2,1] + [median(strong)/2, 0]) %0.9143  1.2816
end

%%

figure()
set(gcf, 'Units', 'Normalized', 'OuterPosition', [0, 0.02, 0.3, 0.5]);

for p = 1:2 %length(aninames)
    errorbar(1:cnt, mean(probe_post.(aninames{p}),2),std(probe_post.(aninames{p}),0, 2)/sqrt(size(probe_post.(aninames{p}),2)),...
        "linewidth",2)
    hold on
end
box off
xticks(1:cnt)
yticks(0:0.2:1)
ax = gca;
ax.YAxis.FontSize = 18;
ax.XAxis.FontSize = 18;
xlim([0.8, cnt + 0.2])
ylim([-0.02,1.02])
xlabel("Probe index", "Fontsize",23)
ylabel("Hit prob.", "Fontsize",23)
legend(str, "Fontsize",15,"Location",'northwest')
saveas(gcf, pathf + "licktest_"+expname+".png")


%%

figure()
set(gcf, 'Units', 'Normalized', 'OuterPosition', [0, 0.02, 0.3, 0.5]);

for p = 1:2 %length(aninames)
    tmp = probe_pre.(aninames{p});
    errorbar(1:cnt, mean(tmp(1:cnt,:),2),std(tmp(1:cnt,:),0, 2)/sqrt(size(tmp,2)),...
        "linewidth",2)
    hold on
end
box off
xticks(1:cnt)
yticks(0:0.2:1)
ax = gca;
ax.YAxis.FontSize = 18;
ax.XAxis.FontSize = 18;
xlim([0.8, cnt + 0.2])
ylim([-0.02,1.02])
xlabel("Probe index", "Fontsize",23)
ylabel("Hit prob.", "Fontsize",23)
legend(str, "Fontsize",15,"Location",'northwest')
saveas(gcf, pathf + "licktest_pre_"+expname+".png")


%%

if startsWith(aninames{1}, "blc")
    [crr, p] = corrcoef(strong,hitrates.ani1_1);
    disp([crr(1,2),p(1,2)])
    [rb,pb] = boot_corr(strong,hitrates.ani1_1)
    val = plot_bootstrap(strong,hitrates.ani1_1);
    set(gcf, 'Units', 'Normalized', 'OuterPosition', [0, 0.02, 0.3, 0.5]);
    ylabel("Hit rate", "FontSize",20)
    xlabel("Δd'", "FontSize",20)
    title("SA (Phase2)", "FontSize",22)
    xticks([-1,0,1,2])
    yticks([0,0.5,1])
    ax = gca;
    ax.YAxis.FontSize = 20;
    ax.XAxis.FontSize = 20;
    ylim([0, 1])
    xlim([-1,2.2])
    saveas(gcf, pathf + "hitrate_blocking.png")

    [crr, p] = corrcoef(weak,hitrates.blc0);
    disp([crr(1,2),p(1,2)])
    [rb,pb] = boot_corr(weak,hitrates.blc0)
    val = plot_bootstrap(weak,hitrates.blc0);
    set(gcf, 'Units', 'Normalized', 'OuterPosition', [0, 0.02, 0.3, 0.5]);
    ylabel("Hit rate", "FontSize",20)
    xlabel("Δd'", "FontSize",20)
    title("SA (Phase2)", "FontSize",22)
    xticks([0,1,2,3])
    yticks([0,0.5,1])
    ax = gca;
    ax.YAxis.FontSize = 20;
    ax.XAxis.FontSize = 20;
    ylim([0, 1])
    xlim([0,3])
    saveas(gcf, pathf + "hitrate_control.png")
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
    n_boot = 5000;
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
