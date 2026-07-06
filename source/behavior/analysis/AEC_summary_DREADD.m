
allanimals = struct();
allanimals.ani0 = ["TTS079", "TTS080", "TTS081","TTS082", "TTS083", "TTS084","TTS085","TTS087","TTS089","TTS090","TTS093","TTS094"];  %@Yoshimura lab
allanimals.ani1 = ["TTS043","TTS044","TTS052","TTS055"];  %weak @Murayama lab
allanimals.ani2 = ["ETR002", "ETR008","ETR016","ETR023","ETR017","ETR027","ETR025", ...
                   "TAG001","TAG003","TAG007","TAG008","TAG010","TAG014","TAG015","TAG016"]; %electrophysiology weak
allanimals.ani1_1 = [allanimals.ani0,allanimals.ani1]; %
allanimals.ani1_2 = [allanimals.ani1,allanimals.ani2];
allanimals.ani5 = ["TTD001", "TTD005","TTD006","TTD009","TTD014"];  %ACC DREADD-CNO
allanimals.ani6 = ["TTD011","TTD012","TTD013","TTD019"];  %ACC DREADD-saline
allanimals.ani7 = ["TTS061","TTS064","TTS065","TTS066","TTS067","TTS070","TTS071"];  %null-CNO
allanimals.ani8 = ["TDD003","TDD004","TDD008","TDD010", "TDD011", "TDD014","TDD016", "TDD017"];  %ACC->S1 terminal DREADD-CNO
allanimals.ani9 = ["TDD018","TDD020","TDD021"];  %ACC->S1 terminal DREADD-saline
allanimals.ani1_3 = ["TDC002","TDC003","TDC005","TDC007","TDC009","TDC011","TDC012","TDC013","TDC014"]; %ACC->S1 terminal GFP-CNO
%allanimals.ani10 = ["TPD004","TPD009","TPD010","TPD013","TPD011","TPD014","TPD018","TPD019"];  %ACC->S1 terminal eOPN3-TA only
allanimals.ani10 = ["TPD008","TPD013","TPD011","TPD014","TPD018","TPD020","TPD021"];  %ACC->S1 terminal eOPN3-TA only
allanimals.ani10_1 = ["TPD027","TPD030","TPD031","TPD032","TPD034","TPD035","TPD037","TPD038","TPD039"];  %ACC->S1 terminal eOPN3 without recording
allanimals.ani10_2 = ["TPC001","TPC002","TPC005","TPC006","TPC007","TPC008","TPC009","TPC010","TPC011","TPC013","TPC015"];  %ACC->S1 terminal eOPN3-TA only
allanimals.ani11 = ["TBD001","TBD015","TBD017","TBD018"];  %DREADD bottom up
allanimals.ani12 = ["TBD008","TBD009","TBD010","TBD012","TBD013"]; %eOPN3 bottom up
allanimals.ani13 = ["TMD001","TMD002"];

ylm = [-1,4];
%{
%ACC->S1 whole
expname = "DREADD_ACC";
aninames = ["ani5", "ani6"];
xtck = [1,1.7,3,3.7,5,5.7];
str = ["DREADD(CNO)", "DREADD(Saline)", "CNO"];
%}
%
%ACC->S1 terminal
%{
expname = "DREADD_TD";
aninames = ["ani1_3","ani8"];
xtck = [1,1.7,3,3.7,5,5.7];
str = ["GFP","DREADD"];
clrs = [0,0,0;0.4392,0.6784,0.2784];
ylm = [-1,3];

%
expname = "eOPN3_train_elec";
aninames = ["ani2","ani10"];
xtck = [1,1.7,3,3.7];
str = ["w/probe WT","w/probe eOPN3"];
clrs = [0,0,0;0.4392,0.6784,0.2784];
ylm = [-1.2,3.2];
%}
expname = "eOPN3_train";
aninames = ["ani10_2", "ani10_1"];
xtck = [1,1.7,3,3.7];
str = [ "mCherry","eOPN3"];
clrs = [0,0,0;0.4392,0.6784,0.2784];
%{
expname = "eOPN3_train_TD";
aninames = ["ani10", "ani10_2"];
xtck = [1,1.7,3,3.7];
str = ["eOPN3", "Control"];
expname = "DREADD_BU";
aninames = ["ani11", "ani1_2"];
xtck = [1,1.7,3,3.7];
str = ["DREADD", "weak"];
%
expname = "eOPN3_train_BU";
aninames = ["ani1_1", "ani12"];
xtck = [1,1.7,3,3.7];
str = ["WT","eOPN3"];
%}
%
%aninames = fieldnames(allanimals);

path = "S:\data\useful\";
pathf = "S:\data\useful\_figure\";

probe_pre = struct();
probe_post = struct();
dp_pre = struct();
dp_post = struct();
load(path + "svdprime.mat")
cnt = 8;
for ani = 1:length(aninames)
    probe_pre.(aninames{ani}) = [];
    probe_post.(aninames{ani}) = [];
    dp_pre.(aninames{ani}) = [];
    dp_post.(aninames{ani}) = [];
    for a = 1:length(allanimals.(aninames{ani}))
        paths = path +  allanimals.(aninames{ani})(a) +"\behavior\summary\";
        load(paths + "summary.mat")
        %disp([allanimals.(aninames{ani})(a), mean(resp.cx1), mean(resp.cx1(1:5))])
        pkupdata = 1:1; %sum(startsWith(fieldnames(resp),"d"));
        for d = pkupdata
            tmp = [mean(resp.("cx"+d)(1:cnt)), mean(resp.("fax"+d)),mean(resp.("c"+d)(1:cnt)), mean(resp.("fa"+d))];
            tmp(tmp == 0) = 0.1;
            tmp(tmp == 1) = 0.9;
            dpre = norminv(tmp(1)) - norminv(tmp(2));
            if mean(resp.("cx"+d)(1:cnt)) <= 0.5 && dpre < 1 && (round(nanmean(resp.d1(:,3)),1) >= 0.7)
                probe_pre.(aninames{ani}) = [probe_pre.(aninames{ani}),resp.("cx"+d)(1:cnt)];  
                probe_post.(aninames{ani}) = [probe_post.(aninames{ani}),resp.("c"+d)(1:cnt)]; 
                dp_pre.(aninames{ani}) = [dp_pre.(aninames{ani}),dpre];
                %disp(dp_pre)
                dpost = norminv(tmp(3)) - norminv(tmp(4));
                dp_post.(aninames{ani}) = [dp_post.(aninames{ani}),dpost];
                svdp_pre.(allanimals.(aninames{ani})(a)) = dpre;
                svdp_post.(allanimals.(aninames{ani})(a)) = dpost;
                disp([allanimals.(aninames{ani})(a), mean(resp.cx1), mean(resp.cx1(1:5)), dpost-dpre, nanmean(resp.d1(:,3))])
            else
                svdp_pre.(allanimals.(aninames{ani})(a)) = dpre;
                svdp_post.(allanimals.(aninames{ani})(a)) = NaN;
                disp([allanimals.(aninames{ani})(a),mean(resp.("cx"+d)(1:cnt)),dpre, nanmean(resp.d1(:,3))])
            end
        end
    end
end 

save(path + "svdprime.mat","svdp_pre","svdp_post")

%% hit prob.

figure()
ax = subplot(1,1,1);
set(gcf, 'Units', 'Normalized', 'OuterPosition', [0, 0.02, 0.4, 0.5]);

for p = 1:length(aninames)
    tmp =[mean(probe_pre.(aninames{p})); mean(probe_post.(aninames{p}))]';
    boxplot(ax, tmp, "Position",xtck(p*2-1:p*2),"Colors", "k")
    hold on
    for i = 1:size(tmp,1)
        plot(ax, xtck(p*2-1:p*2)+ rand(1,2)*0.2-0.1, tmp(i,:), "-ok", 'MarkerFaceColor', "k")
    end
    text(mean(xtck(p*2-1:p*2)), 0.95, str(p),'FontSize',16,"HorizontalAlignment","center")
end

xticks(xtck)
xticklabels(["test1","test2","test1","test2","test1","test2"])
yticks(0:0.2:1)
ax = gca;
ax.YAxis.FontSize = 18;
ax.XAxis.FontSize = 23;
xlim([0,0.9+length(aninames)*2])
ylim([-0.02,1.02])
ylabel("Hit prob.", "Fontsize",23)
%legend(["weak", "strong"], "Fontsize",15,"Location",'west')

saveas(gcf, pathf + "prepost_"+expname+".png")

%% plot dprime

figure()
ax = subplot(1,1,1);
set(gcf, 'Units', 'Normalized', 'OuterPosition', [0, 0.02, 0.4, 0.5]);

for p = 1:length(aninames)
    tmp =[dp_pre.(aninames{p}); dp_post.(aninames{p})]';
    boxplot(ax, tmp, "Position",xtck(p*2-1:p*2),"Colors", "k")
    hold on
    for i = 1:size(tmp,1)
        plot(ax, xtck(p*2-1:p*2)+ rand(1,2)*0.2-0.1, tmp(i,:), "-ok", 'MarkerFaceColor', clrs(p,:),'MarkerEdgeColor',clrs(p,:))
    end
    text(mean(xtck(p*2-1:p*2)), 2.7, str(p),'FontSize',16,"HorizontalAlignment","center")
end

xticks(xtck)
xticklabels(["test1","test2","test1","test2","test1","test2"])
yticks(-2:1:4)
ax = gca;
ax.YAxis.FontSize = 18;
ax.XAxis.FontSize = 23;
xlim([0,0.9+length(aninames)*2])
ylim(ylm)
ylabel("d'", "Fontsize",23)
box off
%legend(["weak", "strong"], "Fontsize",15,"Location",'west')

saveas(gcf, pathf + "dprime_"+expname+".png")



%% scatter plot of d-prime (post - pre)

figure()
ax = subplot(1,1,1);
set(gcf, 'Units', 'Normalized', 'OuterPosition', [0, 0.02, 0.3, 0.5]);

xtck = 1:length(str);
for p = 1:length(aninames)
    tmp = dp_post.(aninames{p}) - dp_pre.(aninames{p});
    boxplot(ax, tmp,"Position", xtck(p),"Colors", "k")
    hold on
    scatter(ones(length(tmp),1)*p + rand(length(tmp),1)*0.1 - 0.05, tmp, "o", "filled",'MarkerEdgeColor',clrs(p,:),...
              'MarkerFaceColor',clrs(p,:))
    disp([aninames{p}, tmp])
    %for i = 1:size(tmp,1)
    %    plot(ax, xtck(p*2-1:p*2)+ rand(1,2)*0.2-0.1, tmp(i,:), "-ok", 'MarkerFaceColor', "k")
    %end
end
xticks(xtck)
xticklabels(str)
yticks(-1:1:4)
box off
ax = gca;
ax.YAxis.FontSize = 20;
ax.XAxis.FontSize = 20;
xlim([0.5,0.5+length(aninames)])
ylim(ylm)
ylabel("Δd'", "Fontsize",23)
%legend(["weak", "strong"], "Fontsize",15,"Location",'west')

cno = dp_post.(aninames{1}) - dp_pre.(aninames{1});
saline = dp_post.(aninames{2}) - dp_pre.(aninames{2});
p = ranksum(cno, saline, "tail", "left");
disp(p)
saveas(gcf, pathf + "dp_scatter_"+expname+".png")

%%
cno = dp_post.(aninames{1}) - dp_pre.(aninames{1});
saline = dp_post.(aninames{2}) - dp_pre.(aninames{2});
disp("one-sided ranksum p =")
disp(ranksum(cno, saline, "tail", "left"))

disp([length(cno),length(saline)])

%% scatter plot of hit prob. (post - pre)

figure()
ax = subplot(1,1,1);
set(gcf, 'Units', 'Normalized', 'OuterPosition', [0, 0.02, 0.3, 0.5]);

xtck = 1:length(str);

for p = 1:length(aninames)
    tmp = mean(probe_post.(aninames{p})) - mean(probe_pre.(aninames{p}));
    scatter(ones(length(tmp),1)*p + rand(length(tmp),1)*0.1 - 0.05, tmp, "o", "filled",...
        'MarkerFaceColor', clrs(p,:),'MarkerFaceColor',clrs(p,:))
    hold on
    %for i = 1:size(tmp,1)
    %    plot(ax, xtck(p*2-1:p*2)+ rand(1,2)*0.2-0.1, tmp(i,:), "-ok", 'MarkerFaceColor', "k")
    %end
end
xticks(xtck)
xticklabels(str)
yticks(-1:0.25:1)
ax = gca;
ax.YAxis.FontSize = 18;
ax.XAxis.FontSize = 15;
xlim([0.5,0.5+length(aninames)])
ylim([-1,1])
ylabel("Hit prob.(post - pre)", "Fontsize",23)
%legend(str, "Fontsize",15,"Location",'west')

saveas(gcf, pathf + "prepost_scatter_"+expname+".png")


%%

figure()
set(gcf, 'Units', 'Normalized', 'OuterPosition', [0, 0.02, 0.3, 0.5]);

for p = 1:2 %length(aninames)
    errorbar(1:cnt, mean(probe_post.(aninames{p}),2),std(probe_post.(aninames{p}),0, 2)/sqrt(size(probe_post.(aninames{p}),2)),...
        "linewidth",2,"Color",clrs(p,:))
    hold on
end
xticks(1:cnt)
yticks(0:0.2:1)
box off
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
    errorbar(1:cnt, mean(probe_pre.(aninames{p}),2),std(probe_pre.(aninames{p}),0, 2)/sqrt(size(probe_pre.(aninames{p}),2)),...
        "linewidth",2,"Color",clrs(p,:))
    hold on
end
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




