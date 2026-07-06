import subprocess 
import os

#path = "S:/data/tmp/FGC024/photometory/20250207/"
#cmd = "python opt_processing.py {}".format(path + "/")
#subprocess.call(cmd.split())

#animalsC = ["FGC020","FGC021","FGC022","FGC023","FGC024","FGC025"] 
#animalsC = ["FGC024","FGC026","FGC028","FGC029","FGC030","FGC031","FGC032","FGC033","FGC034","FGC035","FGC036","FGC037","FGC038"]
#animalsC.extend(["FGP012","FGP013","FGP014","FGP015","FGP016","FGP019","FGP020"])

#animalsC = ["FGC032","FGC033","FGC034","FGC035","FGC036","FGC037","FGC038"]
#animalsC = ["FGC040","FGC041","FGC042","FGC043","FGC044","FGC045","FGC046","FGC047","FGC048","FGC049","FGC050"]
#animalsC.extend(["FGP026","FGP027","FGP028","FGP029","FGP030","FGP032","FGP033","FGP034"])
#animalsC.extend(["FGP035","FGP036","FGP037","FGP038","FGP040"])
#animalsC.extend(["FGP041","FGP042","FGP043","FGP044","FGP045","FGP046","FGP047"])
#animalsC = ["FGP041","FGP042","FGP043","FGP044","FGP045","FGP046","FGP047"]
#animalsC = ["FGC041","FGC047","FGC049","FGC044"]
#animalsC = ["FGS006","FGS007","FGS008","FGS009","FGS010","FGS011","FGS012"]
animalsC = ["FGS013","FGS015","FGS016","FGS017","FGS018","FGS019","FGS020","FGS021","FGS023"]

datapath_ = "S:/data/useful/{}/photometory/20251223/"

datapath_ = "S:/data/tmp/{}/photometory/20260219/"

for ani in animalsC:
    path = datapath_.format(ani)
    if os.path.exists(path + "/opt_all.npy"):
        stmshf = path != "S:/data/tmp/FGC020/photometory/20250114" #: no shuffle
        print(path, stmshf)
        cmd = "python opt_processing.py {} {}".format(path + "/", stmshf)
        subprocess.call(cmd.split())
        print("\n\n")
    else:
        print(path, "opt_all does not exist.")

"""

animals = {"FGC024":0,"FGC029":1,"FGC030":0,"FGC031":0, \
           "FGC033":0,"FGC034":1,"FGC035":1,"FGC037":0,\
           "FGC040":0,"FGC041":1,"FGC042":1,"FGC043":1,"FGC044":0,"FGC045":1,"FGC046":1,"FGC047":0}
animalsC = list(animals.keys())            

animalsC = ["FGP020"]
root1 = "S:/data/useful/"
root2 = "S:/data/tmp/"
#run all dates
for ani in animalsC:
    dirname = root1 + ani + "/photometory"
    if not os.path.exists(dirname):
        dirname = root2 + ani + "/photometory"
    dates = os.listdir(dirname)
    for date in dates:
        path = dirname + "/" + date
        if os.path.exists(path + "/opt_all.npy"):
            stmshf = path != "S:/data/tmp/FGC020/photometory/20250114" #: no shuffle
            print(path, stmshf)
            cmd = "python opt_processing.py {} {}".format(path + "/", stmshf)
            subprocess.call(cmd.split())
            print("\n\n")

"""