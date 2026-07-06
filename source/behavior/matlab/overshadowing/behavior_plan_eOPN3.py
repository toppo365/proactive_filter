import numpy as np
import datetime
import sys, os
import scipy.io
import pickle

##############    0   1   2   3   4   5    6    7    8    9   10   11   12   13   14   15   16   17
#cand = np.array([0, 50, 100,150,200,250, 300, 400, 500, 600, 700, 750, 800, 900,1000,1500,2000,2500])
#cand = np.array([0,320,400,480,600,720,900,1080,1350,1620,2025,2430])
cand = ["FA", "A", "EA", "E", "L"]
intent = 3000
pkup0 = np.array([0,4,1,4,1,4,1])  #1 for auditory only 2 for both 3 for Estim only 4 for light
pkup1 = np.array([0,3,1,3,1,3,1])   
pkup = np.array([0,4,2,4,2,4,2])  
root = "C:/Users/sin90/research/code/stim/one-shot/amplitude2/Oneshot_"

stmstring = "eOPN3"
print(stmstring, "{}[uA]".format(intent))

#file information
dnow = datetime.datetime.now()
anum = sys.argv

if len(sys.argv) == 1:
	anum = ""
	RecDir="C:/Users/sin90/research/data/_Test/{:04}{:02}{:02}/".format(dnow.year,dnow.month,dnow.day)
else:
	anum = sys.argv[1]
	RecDir="S:/data/tmp/{}/behavior/{:04}{:02}{:02}/".format(anum,dnow.year,dnow.month,dnow.day)

os.makedirs(RecDir, exist_ok = True)

filename = "{}Eplan_{:04}{:02}{:02}_{:02}{:02}_{}_{}.stb".format(RecDir,dnow.year,dnow.month,dnow.day,dnow.hour,dnow.minute,stmstring,intent)
matname = "{}Eplan_{:04}{:02}{:02}_{:02}{:02}_{}_{}.mat".format(RecDir,dnow.year,dnow.month,dnow.day,dnow.hour,dnow.minute,stmstring,intent)


"""
#randamize the stimulation
trialnum = 7*5
sessions = int(np.ceil(trialnum / len(pkup0)))

#trialnum0 = 42
#sessions0 = int(np.ceil(trialnum0 / len(pkup0)))
#trialnum1 = 42
#sessions1 = int(np.ceil(trialnum1 / len(pkup1)))
#trialnum = 273
#sessions = int(np.ceil(trialnum / len(pkup)))
#print(sessions)

while True:
	order_ = []
	for s in range(sessions):
		pkup_ = np.random.permutation(np.arange(len(pkup0)-3))
		pkup_ = np.append(pkup_,[-3,-2,-1])
		order_.extend(pkup0[pkup_])
	if "1, 1, 1" in str(order_) or "4, 4, 4" in str(order_):
		continue
	else:
		break

with open("order_AEC2.pkl", mode = "rb") as f:
	order_2 = pickle.load(f)

order = order_ + order_2


print(order)
print(np.sum(np.isin(np.array(order), [1,2])))

with open("order_eOPN3.pkl", mode = "wb") as f:
	pickle.dump(order, f)

"""
with open("order_eOPN3.pkl", mode = "rb") as f:
	order = pickle.load(f)

#print(order)

#exporting the stim information
dd = dict()
dd['stmmatrix'] = order
dd['maxtrial'] = len(order)
dd['stmkind'] = pkup
dd['stmint'] = [cand[p] for p in pkup]
dd['stmstring'] = stmstring
scipy.io.savemat(matname, dd)

"""
lines = ["s1","s2","s3","s4","s5","s6"]

strs = dict()
strs[lines[0]] = "Multi Channel Systems MCS MC_Stimulus\n"
strs[lines[1]] = "Batch Control File\n"
strs[lines[2]] = "Version 1.00\n"

f = open(filename,"w",encoding = "UTF-8")
for i in range(3):
	f.write(strs[lines[i]])

#for j in range(len(order)):
for j in range(10):
	tmp = int(order[j])
	if tmp > 1:
		name = root + str(intent) +".stm\n"
		f.write(name.replace("/","\\"))

f.write("\n\n")

f.close()
"""
