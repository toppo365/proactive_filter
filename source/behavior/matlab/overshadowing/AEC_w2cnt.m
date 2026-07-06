clearvars
% prelearning is longer than AEC_w and the same as AEC_w_eOPN3

%% training parameters
svparam = struct();
svparam.waitdelay = [500,4000];  %boundary of unique distribution
svparam.phaselen = [0, 1200, 3000]; %phase 1: wait, phase 2:response, phase 3:reward

svparam.lickdelay = 50; %[ms]
svparam.punishlen = 4000; %[ms]

svparam.stmlen = 150; 
svparam.stmfrq = 12000; %[Hz]
svparam.lightlen = 500; 

svparam.wtlen = 10;

svparam.buzfrq = 2000; %[Hz]
svparam.buzlen = 1;

%% import daqs
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                 
global dq1 lickon ch0  tmr
daqname1 = "Dev1";
lickon = 0;

dq1 = daq("ni");
ch0 = addoutput(dq1, daqname1, "port0/line2:7","Digital"); %water, tone, stg, opt, light
ch = addinput(dq1,daqname1,"port1/line1","Digital");
tmr = timer;
tmr.TimerFcn = @ExceedsV;
tmr.ExecutionMode = 'fixedRate';
tmr.Period = 0.2;


%%

anum = input("Mouse name? ",'s');
formatOut = 'yyyymmdd';
if isempty(anum)
    RecDir="C:/Users/sin90/research/data/"+ datestr(now,formatOut) +"/";
else
    %RecDir="C:/Users/sin90/research/data/mouse_" + anum + "/" + datestr(now,formatOut) + "/";
    RecDir="S:/data/tmp/" + anum + "/behavior/" + datestr(now,formatOut) + "/";
end
%mkdir(RecDir)
disp(RecDir)

dr = dir(RecDir+"\Eplan*eOPN3*.mat");
filenum = 1;
if isempty(dr)
    error('the stim matrix has not been created yet')
elseif length(dr) >= 1
    for i = 1:length(dr)
        disp(string(i) + ": " + dr(i).name)
    end
    if length(dr) == 1
        filennum = 1;
    else
        filenum = input("Which file? ");
    end
    if filenum == -1
        [M,filenum] = max([dr.datenum]);
    end
end
I = filenum;
disp("load: " + dr(I).name)
global stmstring

load(dr(I).folder + "\" +dr(I).name)
svparam.maxtrial = maxtrial;
svparam.stmkind = stmkind;
svparam.stmint = stmint;
svparam.stmmatrix = stmmatrix;
svparam.loadfile = dr(I).name;

%%
global stmlen wtlen buzlen lickdelay punishlen licknum buzfrq rwdnum pninum stmnum stmfrq

disp(stmstring)

stmnum = length(stmkind);
maxtrial = svparam.maxtrial;

waitdelay = svparam.waitdelay;  
phaselen = svparam.phaselen;
phaselen(1) = randi(diff(waitdelay),1)+waitdelay(1);
lickdelay = svparam.lickdelay;
punishlen = svparam.punishlen;

stmlen = svparam.stmlen;

wtlen = svparam.wtlen;
stmfrq = svparam.stmfrq;
buzfrq = svparam.buzfrq;
buzlen = svparam.buzlen;

svdata = zeros(maxtrial,5);
licknum = 0;
rwdnum = 0;
pninum = 0;

%% Training stop botton
global quitflag buzflag;
quitflag = 0;
buzflag = 0;
qbtn = quitbutton2;

%% plot relevant variables
plotlen = 10;
presol = 100;
pupdate = 20;
px = 1:plotlen*presol;
pnow = [1,1];
py = [0.5,5.5];
dtrial = ones(size(px))*5;
dstm = ones(size(px))*4;
dreward = ones(size(px))*3;
dfalse = ones(size(px))*2;
dlick = ones(size(px))*1;
fig = figure();
set(gcf, 'Units', 'Normalized', 'OuterPosition', [0, 0.6, 0.5, 0.4]);
plot(px,dtrial,"k",px,dstm,px,dreward,px,dfalse,px,dlick,pnow,py,"r")

yticks(1:5)
yticklabels(["Lick","False","Reward","Stm","Trial"])
xticks(0:presol*2:length(px))
xticklabels(0:2:plotlen)
xlabel("time [s]")
ax = gca;
ax.YAxis.FontSize = 15;
ax.XAxis.FontSize = 15;
ylim(py)
linkdata on

%%
StartTime = fix(clock);
disp("Experiment start "+datestr(StartTime))
generalTime = tic;
phasetime = tic;
plotime = tic;
phase = 1;
t = 0;
trial = 1;
outcome = -2;
resdelay = 0;
stm = 0;  % stm on (1) or fake (-1)
stm_ = 0;
nostmflag = 0;
flag = 1;
pt_ = 1;
start(tmr);

while true
    if quitflag > 0
        finish(generalTime, StartTime, trial, svdata, svparam, qbtn,  RecDir, quitflag);
        break;
    elseif quitflag == -1
        while quitflag == -1
            pause(1)
        end
    end
    
    pt0 = mod(round(toc(plotime)*presol),length(px))+1;
    data = lickon;
    lickon = 0;
    switch(phase)
        case 1
            phasetime = phase1(data,phasetime);
        case 2
            [outcome,resdelay] = phase2(data, phasetime, stm, stmmatrix(trial), resdelay);
        case 3
            [phasetime,nostmflag] = phase3(phasetime, nostmflag, data);
    end
    t = (tic - phasetime)/10000;
    if t >= phaselen(phase) || outcome ~= -2
        phase = mod(phase,3) + 1;
        switch(phase)
            case 1 
                if licknum > 0
                    pninum = pninum + 1;
                end
                if rem(trial, stmnum) == 0
                    prog_disp(svdata,trial/stmnum, stmnum)
                end
                trial = trial + 1;
                if trial > maxtrial 
                    finish(generalTime, StartTime, trial, svdata, svparam, qbtn, RecDir, 2);
                    break
                end
                licknum = 0;
                phaselen(1) = randi(diff(waitdelay),1)+waitdelay(1);
                flag = 1;
            case 2
                stm = stimulation(stmmatrix(trial), trial);
                svdata(trial,1) = toc(generalTime);
                svdata(trial,[2,5]) = [stmmatrix(trial),licknum];
                stm_ = stm/2 - 0.4 + double(stmmatrix(trial))/double(max(stmkind));
            case 3
                if outcome == -2 && stm == 1
                    outcome = 0;
                    %nostmflag = 1;
                elseif stmmatrix(trial) < 3 && outcome >= 2
                    reward()
                elseif stm == -1
                    nostmflag = 1;
                end
                svdata(trial,[3,4]) = [outcome, resdelay];
                stm = 0;
                resdelay = 0;
        end
        phasetime = tic;
    end
    if pt0 >= pt_ || pt_ - pt0 > 500 || outcome ~= -2
        pt_ = min([pt0 + pupdate, length(px)]);
        pt = pt0 - pt0 * (pt0 < pupdate) + 1;
        dtrial(pt:pt_) = 5 - flag*5;
        dstm(pt:pt_) = stm_*0.8 + 4;
        if outcome == 2
            dreward(pt:pt_) = 3.8;
            dfalse(pt:pt_) = 2;
        elseif abs(outcome) <= 1
            dreward(pt:pt_) = 3;
            dfalse(pt:pt_) = 2.8;
        else
            dreward(pt:pt_) = 3;
            dfalse(pt:pt_) = 2;
        end
        outcome = -2;
        pnow = [pt,pt];
        dlick(pt:pt_) = data*0.8 + 1;
        refreshdata
        drawnow
        flag = 0;
        stm_ = 0;
        pt_ = pt0 + 6;
    end
    pause(0.08)
end
%%
%finish(generalTime, StartTime, trial, svdata, svparam, qbtn, RecDir, 2);
%%


function [phasest] = phase1(data, phasest_)
    global punishlen licknum
    phasest = phasest_;
    if data
        punish()
        licknum = licknum + 1;
        phasest = tic + punishlen*10000;
        return
    end
end

function [outcome, resdelay] = phase2(lick, phasest, stm, stmkind, resdelay)
    global lickdelay licknum
    outcome = -2;
    resdelay = 0;
    switch(stm)
        case -1  %no stim
            if lick
                outcome = -1;
                licknum = licknum + 1;
                punish()
            end
        case 1  %correct stim
            resdelay = toc(phasest);
            if lick
                outcome = 2;
                if resdelay < lickdelay/1000
                    outcome = -2;
                    %punish()
                end
            elseif stmkind == 2 && resdelay > 0.4
                outcome = 3;
            end
        case 2  %false stim
            if lick
                outcome = -1;
                punish()
            end
    end     
end

function [phasetime, nostmflag] = phase3(phasetime, nostmflag, lick)
    if nostmflag == 1
        phasetime = phasetime - 3000*10000;
        nostmflag = 0;
    %else
    %    if lick
    %        phasetime = tic;
    %    end
    end
end

function [] = prog_disp(svdata, session, cand)
    global rwdnum pninum
    order = svdata((session-1)*cand+1:session*cand,2);
    outcomes = svdata((session-1)*cand+1:session*cand,3);
    [x,I] = sort(order);
    disp([session,rwdnum, pninum, outcomes(I)'])
end

function ExceedsV(~, ~)
    global dq1 lickon
    count = read(dq1, "OutputFormat", "Matrix");
    if count > 0
        lickon = 1;
    end
end

function stm = stimulation(choice, trial)  %lick or not
    global dq1 
    if choice == 0 %FA
        stm = -1;
        write(dq1,[1,0,0,0,0,0])
        pause(0.1);
        write(dq1,[0,0,0,0,0,0])
    elseif choice == 1 %sound only
        stm = 1;
        if trial < 95
            write(dq1,[1,0,1,0,0,1])
        else
            write(dq1,[1,0,1,0,0,0])
        end
        pause(0.1);
        write(dq1,[0,0,0,0,0,0])
    elseif choice == 2 %TA
        stm = 1;
        write(dq1,[1,0,1,1,0,0])
        pause(0.1);
        write(dq1,[0,0,0,0,0,0])
    elseif choice == 3 %T only
        stm = -1;
        write(dq1,[1,0,0,1,0,0])
        pause(0.1);
        write(dq1,[0,0,0,0,0,0])
    elseif choice == 4 %light
        stm = -1;
        write(dq1,[1,0,0,0,0,1])
        pause(0.1);
        write(dq1,[0,0,0,0,0,0])
    end
end

function [] = reward()  %water
    global dq1 rwdnum wtlen
    rwdnum = rwdnum + 1;
    write(dq1,[0,1,0,0,0,0]) %trg, water, tone, stg, opt, light
    pause(wtlen/1000);
    write(dq1,[0,0,0,0,0,0])
end

function [] = punish()  %buzzer
    global buzflag
    if buzflag == 1
        pause(0.2);
    end
end

function [] = finish(generalTime, StartTime, trial, svdata, svparam, qbtn, RecDir, flag)
    global stmnum tmr
    stop(tmr)
    EndTime = fix(clock);
    disp("Experiment end "+datestr(EndTime))
    toc(generalTime)
    close all
    delete(qbtn)
    svdata(trial:end,:) = [];
    span = stmnum*3;
    if flag == 2
        datastr = RecDir+"resultAECw2cnt_"+datestr(StartTime,"yyyymmdd-hhMM");
        save(datastr+".mat","svdata","svparam")
        index = 1:span:(size(svdata,1)+1);
        condall = sort(unique(svdata(:,2)));
        ys = NaN(length(index)-1, length(condall));
        ys1 = NaN(length(index)-1, length(condall));

        for k = 1:length(index)-1
            svd = svdata(index(k):index(k+1)-1,2:3);
            for cond = unique(svd(:,1))'
                eks = (svd(:,1) == cond);
                ys(k,condall==cond) = mean(abs(svd(eks,2)) == 2);
                ys1(k,condall==cond) = mean(abs(svd(eks,2)+0.5) < 1);
            end
        end
        figure()
        set(gcf, 'Units', 'Normalized', 'OuterPosition', [0, 0.04, 0.5, 0.4]);
        plot(ys1(:,1), ".-", "markersize",30, "linewidth",2)
        hold on
        for i = 2:length(condall)
            if i < 4
                plot(ys(:,i), ".-", "markersize",30, "linewidth",2)
            else
                plot(ys1(:,i), ".-", "markersize",30, "linewidth",2)
            end
        end
        pos3 = find(svdata(:, 2) == 3);
        scatter([1,length(ys)-1], svdata([pos3(1),pos3(length(pos3)/2+1)],3) ~= -2, 100, "r","fill")
        if length(condall) == 4
            legend(["FA", "A", "E&A", "E","E(1st)"], "Fontsize",15,"Location",'northeastoutside')
        elseif length(condall) == 5
            legend(["FA", "A", "E&A", "E","L", "E(1st)"], "Fontsize",15,"Location",'northeastoutside')
        end
        xticks(0:5:size(ys(:,i),1))
        xticklabels((0:5:size(ys(:,i),1))*span)
        ax = gca;
        ax.YAxis.FontSize = 18;
        ax.XAxis.FontSize = 18;
        xlabel("Trial index", "Fontsize",23)
        ylabel("Hit prob.", "Fontsize",23)
        saveas(gca, datastr+".png")
    end
end


