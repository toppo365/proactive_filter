
%path = "S:\data\useful\TTS043\behavior\";
%path = "S:\data\useful\TTS044\behavior\";
%path = "S:\data\useful\BLC005\behavior\";
path = "S:\data\useful\BLC009\behavior\";
%path = "S:\data\tmp\FGS023\behavior\";
target = "eOPN3";

drs = dir(path + "*\result" + target + "*mat");

target = "AEC";

drs = [drs; dir(path + "*\result" + target + "*mat")];

for d = 1:length(drs)
    disp([d + ": " + drs(d).name])
end

fld = split(drs(1).folder, "\");
fld2 = datetime(fld{end},'InputFormat','yyyyMMdd') - days(1);
prepath = path + datestr(fld2, "yyyymmdd");

predrs = dir(prepath + "\*AN4b*mat");

if length(predrs) == 0
    error("data of previous day is missing");
elseif length(predrs) > 1
    tmp = [predrs.bytes];
    [M,I] = max(tmp);
    predrs = predrs(I);
else
    disp(predrs.name)
end

pathf = path + "summary\";
[ ~, ~ ] = mkdir(pathf);

%% training performance on previous day
resp = struct();
load(predrs(1).folder + "\" + predrs(1).name)

pkupframe = 35:min([350, length(svdata)]);
prevdata = svdata(pkupframe,2:4);
condall = sort(unique(prevdata(:,1)));
preres = zeros(1, length(condall));
react = zeros(1, length(condall));

for cond = condall'  %0: catch, 1:V, 2:A
    eks = (prevdata(:,1) == cond);
    preres(1,condall==cond) = nanmean(ismember(prevdata(eks,2), [-1,2]));  %No-go FA
    react(1,condall==cond) = nanmean(prevdata(prevdata(eks,2)==2,3));  %reaction time
end

disp(preres)
resp.preres = preres;
%%

pkupdata = 1:min([length(drs),2]);
%pkupdata = [1,2];
overall = zeros(length(pkupdata),5);

splt = 7;

%test1 = 8:49;
%test2 = 323:364;
%index = [8,29,round(linspace(50,323,13)),344,365];
for d = 1:length(pkupdata)
    d2 = pkupdata(d);
    load(drs(d2).folder + "\" + drs(d2).name)
    temp = [];
    for i = 1:length(svdata)/splt
        temp = [temp, sum(svdata(splt*(i-1)+1:splt*i,2) == 3) > 0];
    end
    temp = find(temp);
    test1 = (1:42) + (temp(1)-1)*splt;
    test2 = (1:42) + (temp(end-5)-1)*splt;
    index = [test1(1),test1(1)+21,round(linspace(test1(end)+1,test2(1),13)),test2(1)+21,test2(end)+1];
    stmnum = length(unique(svdata(:,2)));
    trial = size(svdata,1);
    condall = sort(unique(svdata(:,2)));
    ys = zeros(length(index)-1, length(condall));
    ys1 = zeros(length(index)-1, length(condall));
    ys2 = zeros(length(index)-1, length(condall));
    react = zeros(length(index)-1, length(condall));
    for k = 1:length(index)-1
        svd = svdata(index(k):index(k+1)-1,2:4);
        for cond = condall'  %0: catch, 1:A 2:A&T 3:T 4:V
            eks = (svd(:,1) == cond);
            ys(k,condall==cond) = mean(abs(svd(eks,2)) == 2);  %hit and FA
            ys1(k,condall==cond) = mean(abs(svd(eks,2)+0.5) < 1);  %miss and CR 
            ys2(k,condall==cond) = mean(ismember(svd(eks,2), [-1,2]));  %No-go FA
            react(k,condall==cond) = mean(svd(svd(eks,2)==2,3));  %reaction time
        end
    end
    %plot summary figure
    resp.("d"+ d) = ys;  %(18 time points, 5 conditions)
    resp.("d"+ d)(:,1) = ys1(:,1); %Convert FA to CR
    resp.("d"+ d)(:,4) = ys2(:,4); %Convert No-go CR to FA
    if length(condall) == 5
        resp.("d"+ d)(:,5) = ys1(:,5);
    end
    pos3 = find(svdata(test1, 2) == 3) + test1(1) - 1; %pick up T stim. trial
    pos0 = find(svdata(test1, 2) == 0) + test1(1) - 1; %pick up catch trial
    resp.("cx"+d) = ismember(svdata(pos3,3), [-1,2]);
    resp.("fax"+d) = ismember(svdata(pos0,3), [-1]);
    pos3 = find(svdata(test2, 2) == 3) + test2(1) - 1; %pick up T stim. trial
    pos0 = find(svdata(test2, 2) == 0) + test2(1) - 1; %pick up catch trial
    resp.("c"+d) = ismember(svdata(pos3,3), [-1,2]);
    resp.("fa"+d) = ismember(svdata(pos0,3), [-1]);
    resp.("r"+d) = react;
    overall(d,1:size(ys,2)) = nanmean(ys,1);
    overall(d,[1,4]) = nanmean(ys1(:,[1,4]));
end

%%
clr = colororder;
clr(1,:) = [0.2,0.2,0.2];
%clr(2,:) = [0.3,0.5686,0.2]; %auditory
clr(2,:) = [198,74,148]/255; %auditory
clr(3,:) = [0.9,0.375,0];   %TA
clr(4,:) = [1,0.8,0.2];   %T
%clr(5,:) = [0.4,0.1,0.4]; %visual
clr(5,:) = [77,19,77]/255; %visual
clr(6,:) = [0.6,0.6,0.6]; 
figure()
set(gcf, 'Units', 'Normalized', 'OuterPosition', [0, 0.02, 0.5, 0.1+length(pkupdata)*0.25]);
for d = 1:length(pkupdata)
    subplot(length(pkupdata), 1, d)
    hs = [];
    for i = [2,4,3,5,1]
        if i == 1
            h = plot(1:2, resp.("d"+d)(1:2,i), ".-", "markersize",30, "linewidth",2,'Color',clr(i,:));
            hold on
            h = plot(3:14,resp.("d"+d)(3:end-2,i), ".-", "markersize",30, "linewidth",2,'Color',clr(i,:));
            h = plot(15:16,resp.("d"+d)(end-1:end,i), ".-", "markersize",30, "linewidth",2,'Color',clr(i,:));
        else
            h = plot(resp.("d"+d)(:,i), ".-", "markersize",30, "linewidth",2,'Color',clr(i,:));
            hold on
            if contains(predrs.name, "cnt") && i == 2
                h2 = plot(resp.("d"+d)(1:3,i), ".-", "markersize",30, "linewidth",2,'Color',clr(6,:));
                h = [h2,h];
            end
        end
        hs = [hs,h];
    end
    g = get(gca);
    %h = scatter([1,length(resp.("d"+d))-1], [resp.("cx"+d)(1),resp.("c"+d)(1)],150, "r","fill");
    %hs = [hs,h];
    if d == 1
        plot(-0.5, preres(1), "o", "markersize", 7, "linewidth",3, 'Color', clr(1,:))
        plot(-0.5, preres(2), "o", "markersize", 7, "linewidth",3, 'Color', clr(5,:))
        if contains(predrs.name, "cnt")
            plot(-0.5, preres(3), "o", "markersize", 7, "linewidth",3, 'Color', clr(6,:))
        else
            plot(-0.5, preres(3), "o", "markersize", 7, "linewidth",3, 'Color', clr(2,:))
        end
    end
    plot([0,0], [-1,2], "k--")
    if size(resp.("d"+d),2) == 4
        legend(hs, ["A", "S","SA","FA"], "Fontsize",15,"Location",'northeastoutside')
    elseif length(hs) == 5 
        legend(hs, ["A", "S","SA","V","FA"], "Fontsize",15,"Location",'northeastoutside')
    elseif length(hs) == 6 
        legend(hs, ["A'","A", "S","SA","V","FA"], "Fontsize",15,"Location",'northeastoutside')
    end

    %xticks(3:5:size(resp.("d"+d)(:,i),1))
    %xticklabels(50:5*span:(size(resp.("d"+d)(:,i),1)+1)*span)
    xticks((0:70:350)*16/358)
    xticklabels((0:70:350))
    ax = gca;
    ax.YAxis.FontSize = 18;
    ax.XAxis.FontSize = 18;
    %title("Day " + d, "Fontsize",23)
    ylabel("Hit prob.", "Fontsize",23)
    xlim([-1,17])
    ylim([0,1.02])
end
xlabel("Trial no.", "Fontsize",23)

saveas(gcf, pathf + "summary.png")
save(pathf + "summary.mat", "resp")

%%

figure()
set(gcf, 'Units', 'Normalized', 'OuterPosition', [0, 0.02, 0.35, 0.4]);
for d = 1:length(pkupdata)
    plot((1:5) + randn(1,5)*0.08, resp.("c"+d)(1:5), ".-", "markersize",30, "linewidth",2)
    hold on
end
xticks(1:5)
xlim([0.7,5.3])
yticks([0,1])
yticklabels(["miss","hit"])
ax = gca;
ax.YAxis.FontSize = 18;
ax.XAxis.FontSize = 18;
ylim([-0.02,1.02])
xlabel("Probe index", "Fontsize",23)
legend("Day" +(1:length(pkupdata)), "Fontsize",15,"Location",'northeastoutside')
saveas(gcf, pathf + "probe.png")
