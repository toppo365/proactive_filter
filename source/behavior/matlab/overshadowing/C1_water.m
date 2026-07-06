clearvars

%% training parameters
svparam = struct();
svparam.waitdelay = [0,1];  %boundary of unique distribution
svparam.phaselen = [500, 10000, 1000]; %phase 1: wait, phase 2:response, phase 3:reward

svparam.maxtrial = 1000;

svparam.wtlen = 10;


%% import daqs

global dq1 lickon ch0  tmr
daqname1 = "Dev1";
lickon = 0;

dq1 = daq("ni");
ch0 = addoutput(dq1, daqname1, "port0/line2:7","Digital"); %trg, water, tone, stg, opt, light
ch = addinput(dq1,daqname1,"port1/line1","Digital");
tmr = timer;
tmr.TimerFcn = @ExceedsV;
tmr.ExecutionMode = 'fixedRate';
tmr.Period = 0.2;

%%

%ctr0 for port3, ctr1 for CCW-, ctr2 for port1, ctr3 for port5
%ch0 = addoutput(dq1, daqname1, "ctr2", "PulseGeneration");  %false alarm
%ch1 = addoutput(dq1, daqname1, "ctr0", "PulseGeneration");  %sound stim for training
%ch2 = addoutput(dq1, daqname1, "ctr1", "PulseGeneration");  %watar reward

%%

anum = input("Mouse name?",'s');
formatOut = 'yyyymmdd';
if isempty(anum)
    RecDir="C:/Users/sin90/research/data/"+ datestr(now,formatOut) +"/";
else
    %RecDir="C:/Users/sin90/research/data/" + anum + "/behavior/" + datestr(now,formatOut) + "/";
    RecDir="S:/data/tmp/" + anum + "/behavior/" + datestr(now,formatOut) + "/";
end
mkdir(RecDir)
disp(RecDir)

global wtlen licknum rwdnum

maxtrial = svparam.maxtrial;

waitdelay = svparam.waitdelay;  
phaselen = svparam.phaselen;
phaselen(1) = randi(diff(waitdelay),1)+waitdelay(1);

rwdnum = 0;
wtlen = svparam.wtlen;

svdata = zeros(maxtrial,5);
licknum = 0;

%% prepare stmmatrix

stmnum = 10;

%% Training stop botton
global quitflag;
quitflag = 0;
qbtn = quitbutton;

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
disp("Experiment start"+datestr(StartTime))
generalTime=tic;
phasetime = tic;
plotime = tic;
phase = 1;
nolickflag = 0;
t = 0;
trial = 1;
outcome = -2;
stm = 0;  % stm on (1) or fake (-1)
stm_ = 0;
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
            phasetime = phase1(data, phasetime);
        case 2
            [outcome,resdelay] = phase2(data, phasetime, stm);
        case 3
            [phasetime, nolickflag] = phase3(phasetime, nolickflag);
    end
    t = toc(phasetime)*1000;
    if t >= phaselen(phase) || outcome ~= -2
        phase = mod(phase,3) + 1;
        switch(phase)
            case 1 
                if rem(trial, stmnum) == 0
                    prog_disp(rwdnum, licknum, generalTime)
                end
                trial = trial + 1;
                if trial > maxtrial 
                    finish(generalTime, StartTime, trial-1, svdata, svparam, qbtn, RecDir, 2);
                    stop(tmr)
                    break
                end
                phaselen(1) = randi(diff(waitdelay),1)+waitdelay(1);
                svdata(trial,1) = toc(generalTime);
                flag = 1;
                nolickflag = 0;
            case 2
                stm = 1;
                svdata(trial,[2,5]) = [stm,licknum];
                stm_ = stm;
            case 3
                if outcome == -2 && stm == 1
                    outcome = 0;
                    nolickflag = 1;
                end
                svdata(trial,[3,4]) = [outcome, resdelay];
                stm = 0;
        end
        phasetime = tic;
    end
    if pt0 >= pt_ || pt_ - pt0 > 500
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
        pnow = [pt,pt];
        dlick(pt:pt_) = data*0.8 + 1;
        refreshdata
        drawnow
        outcome = -2;
        flag = 0;
        stm_ = 0;
        pt_ = pt0 + 6;
    end
end
%%
%finish(generalTime, StartTime, trial, svdata, svparam, qbtn,  RecDir, quitflag);
%%
function [phasest] = phase1(data, phasest_)
    phasest = phasest_;
    if data
        phasest = tic;
        return
    end
end

function [outcome, resdelay] = phase2(lick, phasest, stm)
    global licknum 
    outcome = -2;
    resdelay = 0;
    switch(stm)
        case 1  %correct stim
            if lick
                licknum = licknum + 1;
                resdelay = toc(phasest);
                outcome = 2;
                reward();
            end
        case 2  %false stim
            if lick
                outcome = -1;
                %punish()
            end
    end     
end

function [phasetime, nolickflag] = phase3(phasetime, nolickflag)
    if nolickflag == 1
        phasetime = phasetime - 3000*10000;
        nolickflag = 0;
    end
end


function [] = prog_disp(rwdnum, licknum, generalTime)
    tm = toc(generalTime);
    %time [min], mean reward rate, the number of reward
    disp([round(tm)/60, tm/licknum, licknum, rwdnum])
end

function ExceedsV(~, ~)
    global dq1 lickon
    count = read(dq1, "OutputFormat", "Matrix");
    if count > 0
        lickon = 1;
    end
end

function [] = reward()  %water
    global dq1 rwdnum wtlen
    rwdnum = rwdnum + 1;
    %start(dq1, "Duration", milliseconds(100));
    write(dq1,[0,1,0,0,0,0]) 
    pause(wtlen/1000);
    write(dq1,[0,0,0,0,0,0])
end

function [] = finish(generalTime, StartTime, trial, svdata, svparam, qbtn, RecDir, flag)
    global tmr
    stop(tmr);
    EndTime = fix(clock);
    disp("Experiment end "+datestr(EndTime))
    toc(generalTime)
    close all
    delete(qbtn)
    if flag == 2
        datastr = RecDir+"resultC1_"+datestr(StartTime,"yyyymmdd-hhMM")+".mat";
        save(datastr,"svdata","svparam")
    end
end


