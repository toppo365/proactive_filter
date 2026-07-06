#!/usr/bin/env python
# coding: utf-8

# In[1]:


import os
import numpy as np
import matplotlib.pyplot as plt 
import pickle
from matplotlib.pyplot import cm
import sys
import copy
# In[2]:


f_s = 5000 # サンプリングレート f_s[Hz] (任意)
dt = 1/f_s # サンプリング周期 dt[s]
frq = 100
cycle = 1/frq/dt

numcycle = 10
print(numcycle *1000 / frq, "ms bin")


# In[23]:

#datapath = "S:/data/test/photometory/20241023/FGC011/"
#datapath = "S:/data/tmp/FGC020/photometory/20250206/"
datapath = sys.argv[1]
pathf = datapath + "figure/"
assert os.path.exists(datapath), "error"
os.makedirs(pathf, exist_ok = True)
dr = os.listdir(datapath)
print(dr)
homebase = np.mean(np.load("S:/data/useful/homebase.npy")[:,1]) #0.121


# In[24]:
def medfilt (x, k):
    assert k % 2 == 1, "Median filter length must be odd."
    k2 = int((k - 1) / 2)
    x2 = copy.deepcopy(x)
    for i in range(len(x)):
        st = np.max([i-k2,0])
        med = np.median(x[st:i+k2])
        x2[i] -= med
    return x2 + np.median(x)


def get_data(filename, numcycle, check = True, return_trg = False):
    data = np.load(datapath + filename)
    thresh = 3
    ref1 = data[:,4] > thresh
    ref2 = data[:,3] > thresh    
    ref0 = (ref1 | ref2) 
    ref0 = (ref0[1:-1] + ref0[2:] + ref0[:-2]) == 0
    ref0 = np.concatenate(([False], ref0, [False]))
    #signals = data[:,1] #- homebase
    signals = data[:,1] - np.mean(data[ref0,1])
    print(homebase, np.mean(data[ref0,1]))

    trg1 = np.where(np.diff(np.int8(ref1)) == 1)[0]
    trg2 = np.where(np.diff(np.int8(ref2)) == 1)[0]
    ln = np.min([len(trg1), len(trg2)]) - numcycle

    gcm2 = np.zeros(ln)
    hemo2 = np.zeros(ln)

    for i in range(ln):
        cand1, cand2 = (ref1[trg1[i]:trg1[i+numcycle]]==1), (ref2[trg2[i]:trg2[i+numcycle]]==1)    
        gcm2[i] = np.mean(signals[trg1[i]:trg1[i+numcycle]][cand1])
        hemo2[i] = np.mean(signals[trg2[i]:trg2[i+numcycle]][cand2])
    gcm = medfilt(gcm2, int(30*frq + 1))  #median filter of 30 seconds
    hemo = medfilt(hemo2, int(30*frq + 1)) #median filter of 30 seconds
    if check:
        plt.figure(figsize=(10,5))
        plt.plot(ref1, label = "488")
        plt.plot(ref2, label = "405")
        plt.plot(data[:,1], label = "PMT")
        plt.legend(loc = "center left")
        plt.xlim([1000,3000])
        plt.savefig(pathf + filename.replace(".npy", "_raw.png"))
        plt.close()
        plt.figure(figsize=(10,5))
        plt.plot(gcm2, label = "488")
        plt.plot(hemo2, label = "405")
        plt.plot(gcm, label = "488 filtered")
        plt.plot(hemo, label = "405 filtered")
        plt.legend(loc = "center right")
        plt.savefig(pathf + filename.replace(".npy", "_processed.png"))
        plt.close()
    ngdur = f_s
    if return_trg:
        trgcand = np.where(data[:,5] > 2)[0]
        ratio = (len(trg1)-1)/(trg1[-1] - trg1[0] - 1)
        if len(trgcand) > 0:
            trgarg = np.append([True], np.diff(trgcand) > ngdur)
            trg = trgcand[trgarg]
            ctrg = np.int32(trg*ratio) - int(numcycle/2)
        else:
            ctrg = []
        return gcm, hemo, ctrg, ratio
    else:
        return gcm, hemo

def linear_correction(gcm, hemo):
    A = np.vstack([hemo - np.mean(hemo), np.ones(len(hemo))]).T
    m, c = np.linalg.lstsq(A, gcm)[0]
    gcm_crr = gcm - (hemo-np.mean(hemo))*m
    return gcm_crr

def trgaverage(data, trg, rng = [-0.2,1], return_raw = False):
    sample = []
    raw = []
    f0s = []
    for t in trg:
        f0 = np.mean(data[int(t - frq*1):t])
        f0s.append(f0)
        df_ = np.zeros(int(rng[1]*frq) - int(rng[0]*frq))*np.nan
        df = data[int(t + rng[0]*frq):int(t +rng[1]*frq)]
        df_[:len(df_)] = df #compensate for the short df 
        raw.append(df_)
        sample.append((df_ - f0)/(np.abs(f0)+1e-4)) #calcurate df/f

    if return_raw:
        return np.array(sample), np.array(raw), np.mean(f0)
    else:
        return np.array(sample)

# In[25]:


gcm, hemo = get_data('base.npy', numcycle, check = True)
bgcm = np.median(gcm)
bhemo = np.median(hemo)

# In[26]:


#filename = 'opt_x15_02{}'
filename = 'opt_all{}'
stmdicton = bool(sys.argv[2])
gcm, hemo, ctrg, ratio = get_data(filename.format(".npy"), numcycle, check = True, return_trg = True)

if stmdicton:
    stmdict = [3, 1, 0, 4, 2, 5, 1, 5, 3, 0, 4, 2, 0, 2, 1, 3, 5, 4, 0, 3, 5, 4, 1, 2, \
               5, 4, 0, 1, 3, 2, 4, 3, 0, 5, 1, 2, 1, 4, 2, 0, 3, 5, 3, 2, 0, 4, 5, 1, \
               0, 5, 1, 2, 3, 4, 3, 1, 5, 4, 0, 2, 5, 4, 3, 2, 1, 0, 3, 1, 2, 5, 4, 0, \
               0, 1, 5, 3, 4, 2, 4, 1, 0, 5, 2, 3, 1, 0, 5, 4, 2, 3]
else:
    stmdict = np.mod(np.arange(90), 6)
assert len(ctrg) == len(stmdict), "the length of ctrg is wrong"

stmdict = np.array(stmdict)
stmkind = len(np.unique(stmdict))


# In[27]:

rng = [-2, 5]
color = cm.Reds(np.linspace(0, 1, stmkind))
dur = [2**(j+2) for j in range(stmkind)]
saveresp = dict()
saveresp["dur"] = dur
saveresp["rng"] = rng
saveresp["f0"] = 0
saveresp["base"] = [bgcm, bhemo]
saveresp["median"] = [np.median(gcm), np.median(hemo)]

print("bgcm:{:.3}  bhemo:{:.3}  gcm:{:.3}  hemo:{:.3}  f:{:.3}".format(bgcm,bhemo, np.median(gcm), np.median(hemo), (np.median(gcm)-bgcm)/bgcm))

tmp = dict()
plt.figure(figsize = (7,4))
for j in range(stmkind):
    sample3, raw, f0 = trgaverage(linear_correction(gcm, hemo) - bgcm, ctrg[stmdict == j], rng = rng, return_raw = True)
    saveresp[j] = sample3
    saveresp["f0"] += f0/stmkind
    tmp[j] = sample3
    plt.plot(np.nanmean(sample3, axis = 0), c=color[j], label = "{}ms".format(dur[j]*5))
plt.xticks(np.arange(0, rng[1] - rng[0] + 0.1, 0.5)*frq, np.round(np.arange(rng[0], rng[1]+0.1, 0.5),1), fontsize = 13)
plt.yticks(fontsize = 13)
plt.ylabel("dF/F", fontsize = 20)
plt.xlabel("time [s]", fontsize = 20)
plt.xlim([frq*1,frq*5])
yulim = np.max([np.max(np.nanmean(tmp[i], axis = 0)) for i in range(stmkind)])
yllim = np.min([np.min(np.nanmean(tmp[i], axis = 0)) for i in range(stmkind)])
plt.plot(np.ones(2)*int(-rng[0]*frq), [yllim*1.1,yulim*1.1], "k")
plt.ylim([yllim*1.05,yulim*1.05])
#plt.legend(bbox_to_anchor = (1.06,0.55), fontsize = 10)
plt.savefig(pathf + filename.format("_gcmmean_correct.png"), bbox_inches = "tight")
plt.close()
# In[28]:


stmnum = 4
sample = trgaverage(gcm - bgcm, ctrg[stmdict == stmnum], rng = rng)
sample2 = trgaverage(hemo - bhemo, ctrg[stmdict == stmnum], rng = rng)
sample3 = trgaverage(linear_correction(gcm, hemo) - bgcm, ctrg[stmdict == stmnum], rng = rng)


# In[29]:

plt.figure(figsize = (6,4))
plt.plot(np.ones(2)*int(-rng[0]*frq), [np.min(sample3)*1.05,np.max(sample3)*1.05], "k")
for i in range(sample3.shape[0]):
    plt.plot(sample3[i,:], "k", alpha = 0.2)
plt.plot(np.nanmean(sample3, axis = 0), "r")
plt.xticks(np.arange(0, rng[1] - rng[0] + 0.1, 0.5)*frq, np.round(np.arange(rng[0], rng[1]+0.1, 0.5),1))
plt.ylabel("dF/F", fontsize = 20)
plt.xlabel("time [s]", fontsize = 20)
#plt.ylim([-10,10])
plt.xlim([frq*1,frq*5])
plt.savefig(pathf + filename.format("_gcm_correct.png"), bbox_inches = "tight")
plt.close()

# In[30]:

plt.figure(figsize = (6,4))
plt.plot(np.ones(2)*int(-rng[0]*frq), [np.min(sample)*1.05,np.max(sample)*1.05], "k")
for i in range(sample.shape[0]):
    plt.plot(sample[i,:], "k", alpha = 0.2)
plt.plot(np.nanmean(sample, axis = 0), "r")
plt.xticks(np.arange(0, rng[1] - rng[0] + 0.1, 0.5)*frq, np.round(np.arange(rng[0], rng[1]+0.1, 0.5),1))
plt.ylabel("dF/F", fontsize = 20)
plt.xlabel("time [s]", fontsize = 20)
plt.xlim([frq*1,frq*5])
plt.savefig(pathf + filename.format("_gcm.png"), bbox_inches = "tight")
plt.close()

# In[31]:

plt.figure(figsize = (6,4))
plt.plot(np.ones(2)*int(-rng[0]*frq), [np.min(sample2)*1.05,np.max(sample2)*1.05], "k")
for i in range(sample2.shape[0]):
    plt.plot(sample2[i,:], "k", alpha = 0.2)
plt.plot(np.nanmean(sample2, axis = 0), "r")
plt.xticks(np.arange(0, rng[1] - rng[0] + 0.1, 0.5)*frq, np.round(np.arange(rng[0], rng[1]+0.1, 0.5),1))
plt.ylabel("dF/F", fontsize = 20)
plt.xlabel("time [s]", fontsize = 20)
plt.xlim([frq*1,frq*5])
plt.savefig(pathf + filename.format("_hemo.png"), bbox_inches = "tight")
plt.close()

# In[32]:


bounds_params = [[-1, -1, 0],[1, 1, 0.1]]
bounds_params0 = [[0, -1, 0],[1, 1, 0.1]]
initial_param = [0.1,0,0.0]
def rectified0(x, a=1, b=0, t=0.0):
    tmp = np.zeros_like(x)
    tmp[x >= 0] = a
    y = b + tmp*(x-0)
    return y



from scipy.optimize import curve_fit

#with open(datapath + filename.format("_gcmmean_correct.pkl"), mode = "rb") as f:
#    saveresp = pickle.load(f)
    
rng = saveresp["rng"]
duration = np.array(dur)/200 #[s]
buf0 = 0.05  #[s]
baseon = -0.2 #[s] before stim


# In[35]:


tmp = []
cond = 3
for c in range(cond, len(dur)):
    tmp.extend(saveresp[c])
tmp = np.array(tmp)
xmax = int((np.abs(rng[0]) + buf0 + duration[cond])*frq)
xmax2 = int((buf0 + 1.5)*frq)
xmin = int((np.abs(rng[0]) + baseon)*frq)
x_list = np.arange(xmin, xmax+1+rng[1]*frq)/frq + rng[0]
y = np.mean(tmp,0)[xmin:]
popt, pcov = curve_fit(rectified0, x_list[:xmax-xmin+1], y[:xmax-xmin+1], p0=initial_param, bounds=bounds_params0)
x_list2 = np.arange(xmin, xmax+1,0.1)/frq + rng[0]

plt.figure(figsize = (6,4))
plt.scatter(x_list[:xmax2], y[:xmax2], s = 10)
plt.plot(x_list2, rectified0(x_list2, *popt), "k")
tmin_ = np.argmax(np.clip(x_list - popt[2], 0, None) > 0)
tmax_ = np.argmin(np.abs(x_list - 0.32)) #0.32s  #np.argmax(y[tmin_:xmax2]) + tmin_
tmax = x_list[tmax_]
plt.scatter(tmax, y[tmax_], c="r",s = 100)
plt.scatter(popt[2], popt[1], c="m", s=50)
t0 = popt[2]  #mean lag calculated from all trials

print("a: {:.3}  t0:{:.3}".format(popt[0], t0))
plt.savefig(pathf + filename.format("_overallmean.png"), bbox_inches = "tight")
plt.close()

# In[36]:


initial_param = np.array([0.1,0,t0])

def rectified(x, a=1, b=0, t=t0):
    tmp = np.zeros_like(x)
    tmp[x > t0] = a
    y = b + tmp*(x-t0)
    return y

svparams = dict()
for cond in range(len(dur)):
    fig, ax = plt.subplots(3, 5, figsize=(10,5), sharey ="all", tight_layout=True)
    params = []
    for trial in range(saveresp[cond].shape[0]):
        xmax1 = int((np.abs(rng[0]) + t0 + duration[cond])*frq)
        xmax2 = int((np.abs(rng[0]) + buf0 + tmax)*frq)
        xmax = np.min([xmax1, xmax2])
        xmin = int((np.abs(rng[0]) + baseon)*frq)
        x_list = np.arange(xmin, xmax+1)/frq + rng[0]
        y = saveresp[cond][trial,xmin:xmax+1] 
        ax[int(trial/5), trial%5].scatter(x_list, y, s = 1)
        try:
            popt, pcov = curve_fit(rectified, x_list, y, p0=initial_param, bounds=bounds_params)   
            ax[int(trial/5), trial%5].plot(x_list, rectified(x_list, *popt), "k")
        except:
            popt = initial_param*np.nan
        params.append(popt)
    plt.suptitle("{} ms".format(dur[cond]*5), fontsize = 25)
    svparams[cond] = np.array(params)
    plt.savefig(pathf + "fitting_bytrial_{}ms.png".format(dur[cond]*5))
    plt.close()
    svparams[cond] = np.array(params)
    
    
# In[37]:


tthresh = 0
data = [svparams[c][:,0][~np.isnan(svparams[c][:,0])] for c in range(len(dur))]

avex, weights = [],[]
for d in data:
    avex.extend(list(d))
    weights.extend(list(np.ones_like(d)/np.var(d)))
weights = np.array(weights)/np.sum(weights)
ave = np.average(avex, weights=weights)
#logl = []
#for d in data:
#    var = np.var(d)
#    l = (-len(d)*np.log(2*np.pi*var) - np.sum((np.array(d) - ave)**2)/var)/2
#    logl.append(l)

plt.figure(figsize = (7,5))
plt.boxplot(data, whis= 1.5, positions = range(len(dur)))
plt.plot(np.arange(-0.5,len(dur)+0.5), np.zeros(len(dur)+1), "--", color = "#555555")
for c in range(len(dur)):
    plt.scatter(np.random.rand(len(data[c]))/5-0.1+c, data[c],s=10, c="g")
plt.plot(np.arange(-0.5,len(dur)+0.5), np.zeros(len(dur)+1)+ave, "--", color = "#11ffff")
plt.ylim([-1.1,1.1])
plt.xticks(range(len(dur)), np.array(dur)*5, fontsize = 15)
plt.yticks(fontsize = 15)
plt.xlabel("opt duration [ms]", fontsize = 20)
plt.ylabel("slope", fontsize = 20)
plt.savefig(pathf + filename.format("_slope.png"), bbox_inches = "tight")
plt.close()

saveresp["slope"] = svparams


with open(datapath + filename.format("_gcmmean_correct.pkl"), mode = "wb") as f:
    pickle.dump(saveresp, f)