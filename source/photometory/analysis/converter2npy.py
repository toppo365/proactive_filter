import numpy as np # numpyをインポート
import matplotlib.pyplot as plt # matplotlibをインポート
import os


#datapath = "S:/data/test/photometory/20241111/FGR005/"

#aninames = ["FGC020","FGC021","FGC022","FGC023","FGC024","FGC025"]
#aninames = ["FGC026","FGC028","FGC029","FGC030","FGC031"]
#aninames = ["FGP012","FGP013","FGP014","FGP015","FGP016","FGP019","FGP020"]
#aninames = ["FGC032","FGC033","FGC034","FGC035","FGC036","FGC037","FGC038"]
#aninames = ["FGP021","FGP022","FGP023","FGP024"]

#aninames = ["FGC040","FGC041","FGC042","FGC043","FGC044","FGC045","FGC046","FGC047","FGC048","FGC049","FGC050"]
#aninames.extend(["FGP026","FGP027","FGP028","FGP029","FGP030","FGP032","FGP033","FGP034"])
#aninames.extend(["FGP035","FGP036","FGP037","FGP038","FGP040"])
#aninames.extend(["FGP041","FGP042","FGP043","FGP044","FGP045","FGP046","FGP047"])

aninames = ["FGS013","FGS015","FGS016","FGS017","FGS018","FGS019","FGS020","FGS021","FGS023"]

#aninames = ["FGS013"]
datapath_ = "S:/data/tmp/{}/photometory/20260205/"
#datapath_ = "S:/data/useful/{}/photometory/20251223/"


for ani in aninames:
    datapath = datapath_.format(ani)
    print(datapath)
    if not os.path.exists(datapath):
        continue
    dr = os.listdir(datapath)
    dr = [d for d in dr if not d.endswith(".npy") and not d.endswith(".doric") and not d.endswith(".mp4") and d != "figure"]
    print(dr)

    for d in dr:
        path = datapath + d
        if os.path.exists(path + ".npy"):
            continue
        try:
            with open(path, encoding='utf-8') as f:
                test= f.readlines()
            data = []

            for l in range(len(test)):
                tmp = [float(x) for x in test[l].split(",")]
                data.append(tmp)
            data = np.array(data)

            np.save(path + ".npy", data)
            print(path)
        except:
            print("error", d)


