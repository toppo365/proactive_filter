#!/usr/bin/env python
# coding: utf-8

# In[1]:


import os, sys
import h5py
import time, copy, pickle
import matplotlib.pyplot as plt
import numpy as np
import scipy, shutil
import scipy.io
import pandas as pd
import pyopenephys
from scipy import stats
import warnings
from operator import itemgetter 
import collections
import scipy.stats
from mpl_toolkits.axes_grid1.inset_locator import inset_axes
from sklearn.decomposition import PCA
from functions import trg_processing as tp

warnings.simplefilter('ignore')


# ## Load Meta-information

# In[2]:


aniname = sys.argv[1]

corefolder0 = "S:/data/useful/{}/recording/".format(aniname)
fdate = os.listdir(corefolder0)
print(fdate)

# In[3]:


#output directory
corefolder_ = corefolder0 + fdate[0] + "/"
behaviorfolder = corefolder_.replace("recording","behavior")
dr = os.listdir(corefolder_)
dr = [corefolder_ + d for d in dr if os.path.isdir(corefolder_ + d)]
print(dr)
corefolder = dr[0]
recording_folder = corefolder
file_folder = corefolder + "/Record Node 114"

svpath = recording_folder + "/Sorting/"
pathf = recording_folder + "/figure/"
if not os.path.exists(pathf):
    os.makedirs(pathf, exist_ok = True)
else:
    print("save path already exists")
spike_output_KS = svpath+'04_spike_output_KS/'

chnum = 128


# ## Import data

# In[4]:


def limit_spikedata(spikedata, limit):
    spikedata2 = {"unit":dict(), "mua":dict()}
    unitnames = list(spikedata["unit"].keys())
    muanames = list(spikedata["mua"].keys())
    for unit in unitnames:
        tmp = np.array(spikedata["unit"][unit]["sp_train"])
        tmp = tmp[(tmp >= limit[0])*(tmp < limit[1])] - limit[0]
        spikedata2["unit"][unit] = dict()
        spikedata2["unit"][unit]["sp_train"] = tmp
    for unit in muanames:
        tmp = np.array(spikedata["mua"][unit]["sp_train"])
        tmp = tmp[(tmp >= limit[0])*(tmp < limit[1])] - limit[0]
        spikedata2["mua"][unit] = dict()
        spikedata2["mua"][unit]["sp_train"] = tmp
    return spikedata2


# In[5]:


separate_file = spike_output_KS + 'separate.mat'
separate = scipy.io.loadmat(separate_file)["separate"][0]

tmp = [d for d in os.listdir(os.path.join(spike_output_KS)) if d.startswith("event")]
if len(tmp) == 1:
    maindex = 0
    fname = tmp[maindex]
elif len(tmp) > 1:
    #maindex = int(input("which file? \n{}".format(tmp)))
    maindex = 0
    fname = tmp[maindex]
else:
    print("event file not found")
    
eventmat = h5py.File(os.path.join(spike_output_KS, fname), 'r') 
gltime = np.array(eventmat.get('time'))
ttl = np.array(eventmat.get('ttl')).T
sound = np.array(eventmat.get('sound'))
opt = np.array(eventmat.get('opt'))
lick = np.array(eventmat.get('lick'))

sample = (len(gltime)-1)/(gltime[-1] - gltime[0])
spikedata = h5py.File(spike_output_KS+"unit_spikes.h5", 'r')
spikedata = limit_spikedata(spikedata, np.cumsum(separate)[maindex:maindex+2])
df = pd.read_csv(spike_output_KS + "unit_features.csv")
tp.spikedata = spikedata
tp.df = df

#unitnames = list(spikedata["unit"].keys())
thresh = np.diff(np.cumsum(separate)[maindex:maindex+2])/sample
unitnames = []
rmvunits = []
for u in sorted(list(spikedata["unit"].keys())):
    if len(spikedata["unit"][u]["sp_train"]) > thresh*0.1:
        unitnames.append(u)
    else:
        rmvunits.append((u,len(spikedata["unit"][u]["sp_train"])/thresh[0]))
print("removed", rmvunits,"{} units".format(len(unitnames)))

muanames = list(spikedata["mua"].keys())
tp.unitnames = unitnames
tp.muanames = muanames

regnames = np.array(tp.get_kinds(unitnames))
excname = dict()
                
position = dict()
for unit in unitnames:
    excname[unit],position[unit] = tp.exc_inh(unit)
for unit in muanames:
    excname[unit],position[unit] = tp.exc_inh(unit)
#print("{} units".format(len(unitnames)), unitnames)
#print("mua ", muanames)
tp.excname = excname

tp.sample = sample
tp.gltime = gltime


# In[6]:


import pickle 
with open(svpath + "save_params.pkl", mode = "rb") as f:
    mastertrg = pickle.load(f)
    svdict = pickle.load(f)
    
with open(svpath + "save_shift.pkl", mode = "rb") as f:
    sigshift = pickle.load(f)
    shiftnames = pickle.load(f)
    intensenames = pickle.load(f)
    
chunknumh = svdict["chunknumh"]
chunknumm = svdict["chunknumm"]
bindchunk = svdict["bindchunk"]
bindtrg = svdict["bindtrg"]
chunknum_re = svdict["chunknum_re"]
TAtrg_re = svdict["TAtrg_re"] 
chunknumVh = svdict["chunknumVh"]
chunknumVm = svdict["chunknumVm"]
ILtrg = svdict["ILtrg"]
spont = svdict["spont"]

TAtrgh = TAtrg_re[:np.sum(chunknumh)]
TAtrgm = TAtrg_re[np.sum(chunknumh):]

if len(bindchunk) == 10:
    TAtrg = bindtrg[np.sum(bindchunk[:2]):np.sum(bindchunk[:-2])]
    chunknum = bindchunk[2:-2]
elif len(bindchunk) == 11:
    TAtrg = bindtrg[np.sum(bindchunk[:3]):np.sum(bindchunk[:-2])]
    chunknum = bindchunk[3:-2]

Ttrg = np.int64(mastertrg[mastertrg[:,0] == 3,2])
Atrg = np.int64(mastertrg[mastertrg[:,0] == 1,2])
    
print(Atrg.shape, bindchunk)

# In[7]:


def make_trialhist(trg, unames, msec = 10, overlap = 5, zscore = False, trange = 1000, trange_before = 60):
    bin1 = (trange)
    bin2 =  (trange_before)
    binrang = msec
    binshift =  overlap
    basenum = int(np.ceil((bin1-binrang+binshift)/binshift))
    dataset = dict()
    trg = gltime[trg]
    for unit in unames:
        try:
            try:
                sptrain = gltime[np.array(spikedata["unit"][unit]["sp_train"])]*1000
            except:
                sptrain = gltime[np.array(spikedata["mua"][unit]["sp_train"])]*1000
        except:
            print(unit,"not found")
        alltrials = []
        for i in range(len(trg)):
            sptrain_ = sptrain[(sptrain >= trg[i]*1000 - bin2)*(sptrain < trg[i]*1000 -bin2 + bin1)]
            sptrain_ -= trg[i]*1000 - bin2
            tmp = np.zeros(basenum)
            for sp in sptrain_:
                mn = np.max([np.ceil((sp-binrang)/binshift),0])
                mx = np.min([np.ceil(sp/binshift),basenum])
                tmp[int(mn):int(mx)] = 1
            alltrials.append(tmp)
        if zscore:
            alltrials = np.array(alltrials)
            alltrials = alltrials/np.nanmax(alltrials)
        else:
            m = np.max(np.array(alltrials))
            if m > 1:
                print(unit, m, np.min(np.diff(sptrain.ravel())), flush = True)
            if np.sum(alltrials) == 0:
                print("all 0", unit, len(sptrain_), flush = True)
        dataset[unit] = alltrials
    return dataset




#paralell 
TAhist_z = make_trialhist(TAtrg, unitnames, zscore = False, msec = 1, overlap = 1, trange = 1500, trange_before = 300)
TAhisth_z = make_trialhist(TAtrgh, unitnames, zscore = False, msec = 1, overlap = 1, trange = 1500, trange_before = 300)

TAhist_z = np.array([TAhist_z[k] for k in unitnames]).transpose(1,0,2)
TAhisth_z = np.array([TAhisth_z[k] for k in unitnames]).transpose(1,0,2)


Thist_z = make_trialhist(Ttrg, unitnames, zscore = False, msec = 1, overlap = 1, trange = 1500, trange_before = 300)
Ahist_z = make_trialhist(Atrg, unitnames, zscore = False, msec = 1, overlap = 1, trange = 1500, trange_before = 300)

Thist_z = np.array([Thist_z[k] for k in unitnames]).transpose(1,0,2)
Ahist_z = np.array([Ahist_z[k] for k in unitnames]).transpose(1,0,2)


print(Ahist_z.shape)
epidata = dict()
epidata["bindchunk"] = bindchunk
epidata["chunknum"] = chunknum
epidata["chunknumh"] = chunknumh
epidata["region"] = np.array(tp.get_kinds(unitnames))
epidata["unitnames"] = unitnames
scipy.io.savemat(svpath + "epidata.mat", epidata)


import scipy.io
scipy.io.savemat(svpath + "TAhist_z_1ms.mat", {"data":TAhist_z})
scipy.io.savemat(svpath + "TAhisth_z_1ms.mat", {"data":TAhisth_z})
scipy.io.savemat(svpath + "Thist_z_1ms.mat", {"data":Thist_z})
scipy.io.savemat(svpath + "Ahist_z_1ms.mat", {"data":Ahist_z})

#thisfile = "task_Granger.ipynb"
#shutil.copyfile(thisfile, recording_folder + "/" + thisfile)


# In[ ]:




