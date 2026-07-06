import numpy as np
from scipy import stats
import warnings
from operator import itemgetter
import collections
import pandas as pd
import copy

rang = 1500 #[ms]
onset = 300
unitnames = []
muanames = []
excname = dict()
spikedata = []
df = []
gltime = []
sample = 30000

def calc_plotdata(Xtrg, chunknum, onset = onset, rang = rang, binsec = 100, muflag = False):
    rise2 = np.array(Xtrg)
    sepaplan = np.cumsum(chunknum)
    print(sepaplan, rang)
    amplitude2 = np.array([np.argmax(sepaplan - i > 0) for i in range(len(rise2))], dtype = float)
    amplitude2[sepaplan[-1]:] = np.nan
    hist = dict()
    hist[0] = create_hist(0, amplitude2, rise2, unitnames, mname = muanames, bin1 = rang/1000, bin2 = onset/1000)
    pyrnames2_, inhnames2_, mustds = single_tagged(unitnames, amplitude2, rise2, amps = np.unique(amplitude2[~np.isnan(amplitude2)]), binsec = binsec, criteria = 0.05, minimum = 0.3)
    pyrval2 = [(np.sum([x for x,y in h]), nm) for nm, h in pyrnames2_.items()]
    pyrnames2 = [s[1] for s in sorted(pyrval2, reverse=True)]
    inhval2 = [(np.sum([x for x,y in h]), nm) for nm, h in inhnames2_.items()]
    inhnames2 = [s[1] for s in sorted(inhval2, reverse=True)]
    plotnames2 = copy.deepcopy(pyrnames2)
    plotnames2.extend(inhnames2)
    plotvalue2 = pyrnames2_
    plotvalue2.update(inhnames2_)
    regnames2 = np.array(get_kinds(plotnames2))
    if muflag:
        return hist, amplitude2, plotnames2, plotvalue2, regnames2, mustds
    else:
        return hist, amplitude2, plotnames2, plotvalue2, regnames2


def create_hist(n,amplitude1, rise1, uname, mname = [], bin1 = rang/1000, bin2 = onset/1000):
    print(bin1, bin2)
    cand = np.unique(amplitude1[~np.isnan(amplitude1)])
    hist_ = dict()
    uname_ = copy.deepcopy(uname)
    uname_.extend(mname)
    for unit in uname_:
        try:
            try:
                sptrain = gltime[np.array(spikedata["unit"][unit]["sp_train"])]
            except:
                sptrain = gltime[np.array(spikedata["mua"][unit]["sp_train"])]
        except:
            print(unit, "data not found")
        hist_1 = dict()
        for i in range(len(cand)):
            pkup = gltime[rise1[np.where(amplitude1 == cand[i])[0]]]
            hist_1[i] = []
            hist_1["chunk"+str(i)] = len(pkup)
            for p in range(len(pkup)):
                sptrain_ = sptrain[(sptrain >= pkup[p] - bin2)*(sptrain < pkup[p] -bin2 + bin1)]
                sptrain_ -= pkup[p]
                hist_1[i].extend(sptrain_)
        hist_[unit] = hist_1
    return hist_

def single_tagged(uname, amplitude1, rise1, rmv= [], amps = [1,2], binsec = 100, binshift = 100, checkrange = [-300,1200], criteria = 0.05, minimum = 0.3):
    tagged = dict()
    bindata = bined_data(spikedata, rise1, uname, msec = binsec)
    mustds = dict()
    for amp in amps:
        for i in range(len(uname)):
            if len(bindata[uname[i]]) < 100:
                print("bindata length is not enough")
            sigma, mu = np.std(bindata[uname[i]])*1000/binsec, np.mean(bindata[uname[i]])*1000/binsec
            mustds[uname[i]] = (mu, sigma)
            sgn = tagging(amp, uname[i], amplitude1, rise1, bindata[uname[i]], binrange=binsec, checkrange=checkrange, criteria=criteria, minimum=minimum)
            if sgn[0] != 0:
                tagged.setdefault(uname[i],[]).append((amp, sgn[1:]))
    pry, inh = get_tagnames(tagged, rmv)
    return pry, inh, mustds


def tagging(amp, uname, amplitude1, rise1, bindata, binrange = 100, binshift = 100, checkrange = [-300,1200], criteria = 0.05, minimum = 0.3):
    sptrain = gltime[np.array(spikedata["unit"][uname]["sp_train"])]
    time = gltime[rise1[np.where(amplitude1 == amp)[0]]]
    basenum = int(np.ceil((np.diff(checkrange)-binrange+binshift)/binshift))
    crtst = checkrange[0]/1000
    crten = checkrange[1]/1000
    datasp = []
    for p in range(len(time)):
        tmp = np.zeros(basenum)
        sptrain_ = sptrain[(sptrain >= time[p] + crtst)*(sptrain < time[p] + crten)]
        sptrain_ -= (time[p] + crtst)
        sptrain_ = np.array(sptrain_)*1000
        for sp in sptrain_:
            mn = np.max([np.ceil((sp-binrange)/binshift),0])
            mx = np.min([np.ceil(sp/binshift),basenum])
            tmp[int(mn):int(mx)] += 1
        datasp.append(tmp)
    datasp = np.array(datasp)
    bindata_ = np.sort(bindata)
    sigma, mu = np.std(bindata), np.mean(bindata)
    thresha = bindata_[int(len(bindata_)*(1-criteria))]
    threshb = bindata_[int(len(bindata_)*(criteria))]
    sigres = (datasp > thresha) + (datasp < threshb) 
    sigresnum = np.sum(np.sum(sigres > 0, 1) > 0)
    sigdur = np.sum(sigres > 0) / sigresnum * binshift
    sigdistrb = np.sum(sigres > 0, 0)
    """
    ratio1 = np.mean((datasp > thresha),0)
    ratio2 = np.mean((datasp < threshb),0)
    ratio = np.maximum(ratio1, ratio2)
    if np.max(ratio) >= minimum:
        arg = np.argmax(ratio)
        percent = np.argmin(np.abs(bindata_ - np.mean(datasp[:,arg])))
        args = np.where(ratio >= minimum)[0]
        return 1, percent/len(bindata_), checkrange[0]+arg*binshift, checkrange[0]+args*binshift  #significance, 1-pvalue, sig max, sig range
    else:
        arg = np.argmax(ratio)
        percent = np.argmin(np.abs(bindata_ - np.mean(datasp[:,arg])))
        return 0, percent/len(bindata_), checkrange[0] + arg*binrange
    """
    return 1, sigresnum, sigdur, sigdistrb
    
def bined_data(spikedata, rise1, uname = "all", msec = 100):
    smpl = msec / 1000
    smpltime = copy.deepcopy(gltime)
    #ngdur = 1 #[s]
    #for r in rise1:
    #    smpltime[r-int(sample*ngdur/2):r+int(sample*ngdur/2)] = np.nan
    bindata = dict()
    if uname == "all":
        uname = unitnames + muanames
    for unit in uname:
        tmp = np.zeros(int(np.ceil(gltime[-1]/smpl)))
        try:
            try:
                sptrain = gltime[np.array(spikedata["unit"][unit]["sp_train"])]
                sptrain2 = smpltime[np.array(spikedata["unit"][unit]["sp_train"])]
            except:
                sptrain = gltime[np.array(spikedata["mua"][unit]["sp_train"])]
                sptrain2 = smpltime[np.array(spikedata["mua"][unit]["sp_train"])]
        except:
            print("unit name {} is not found".format(unit))
        for sp, sp2 in zip(sptrain, sptrain2):
            tmp[int(sp/smpl)] += 1 if ~np.isnan(sp2) else np.nan
        #print(np.sum(np.isnan(tmp)))
        bindata[unit] = tmp[~np.isnan(tmp)]
    return bindata

def exc_inh(unitnm):
    unitnm = unitnm.replace("unit","")
    if int(unitnm) in np.array(df[df.columns.values[0]]):
        val = df["peak_to_valley"][df[df.columns.values[0]] == int(unitnm)]*1000
        posx = float(df["X"][df[df.columns.values[0]] == int(unitnm)])
        posy = float(df["Y"][df[df.columns.values[0]] == int(unitnm)])
        return float(val) > 0.5, (posx,posy)
    else:
        return np.nan, ()

def get_region(unitnm):
    unitnm = unitnm.replace("unit","")
    if int(unitnm) in np.array(df[df.columns.values[0]]):
        posx = float(df["X"][df[df.columns.values[0]] == int(unitnm)])
        posy = float(df["Y"][df[df.columns.values[0]] == int(unitnm)])
        tmp = list(df["region"][df[df.columns.values[0]] == int(unitnm)])[0]
        return tmp, (posx,posy)
    else:
        return np.nan, ()

def get_kinds(unitname,to_str = False):
    tmp = [(get_region(str(unit))[0] == "S1",exc_inh(str(unit))[0]) for unit in unitname]
    regnum = [t[0]*2 + t[1] for t in tmp]
    if to_str:
        return [str(r).replace("0", "ACC inh").replace("1", "ACC exc").replace("2", "S1 inh").replace("3", "S1 exc") for r in regnum]
    else:
        return [t[0]*2 + t[1] for t in tmp]  #3 for S1 pyr, 2 for S1 inh, 1 for ACC pyr, 0 for ACC inh

def get_tagnames(tagged, rmv = [], disp = False):
    pyrnames = dict()
    inhnames = dict()
    for i in range(len(unitnames)):
        if unitnames[i] in tagged and not unitnames[i] in rmv:
            if disp:
                print(i,unitnames[i],excname[unitnames[i]], tagged[unitnames[i]])
            if excname[unitnames[i]]:
                pyrnames[unitnames[i]] = tagged[unitnames[i]]
            else:
                inhnames[unitnames[i]] = tagged[unitnames[i]]
    return pyrnames, inhnames



