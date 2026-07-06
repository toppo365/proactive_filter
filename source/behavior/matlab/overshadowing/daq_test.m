% DAQ (AO)
daqname1 = "Dev1";

dq1 = daq("ni");
ch0 = addoutput(dq1, daqname1, "port0/line2:7","Digital"); %trg, water, tone, stg, opt, light
ch = addinput(dq1,daqname1,"port1/line1","Digital");
wtlen = 10;

%% water
for i = 1:1 %30
    write(dq1,[0,1,0,0,0,0])
    pause(10/1000);
    write(dq1,[0,0,0,0,0,0])

    x = read(dq1, "OutputFormat", "Matrix");
    if x ~= 0
        break
    end
    pause(0.1)
end
pause(0.5)

%% high sound

write(dq1,[0,0,1,0,0,0])
pause(100/1000);
write(dq1,[0,0,0,0,0,0])

pause(0.3)

%% low sound

write(dq1,[0,0,1,0,0,1])
pause(100/1000);
write(dq1,[0,0,0,0,0,0])

pause(0.3)

%% light
write(dq1,[0,0,0,0,0,1])
pause(100/1000);
write(dq1,[0,0,0,0,0,0])

pause(0.3)

%% opt
write(dq1,[1,0,0,0,1,0])
pause(100/1000);
write(dq1,[0,0,0,0,0,0])

pause(0.3)

%% stim.
write(dq1,[1,0,1,0,1,0])
pause(100/1000);
write(dq1,[0,0,0,0,0,0])

pause(0.3)

%%
disp("read lick sensor")
disp(read(dq1, "OutputFormat", "Matrix"))

