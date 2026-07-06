import subprocess 


animals1 = ["ETR002","ETR020","ETR023","ETR027","ETR025","ETR028","ETR031",\
            "TAG001","TAG003","TAG007","TAG008","TAG010","TAG014","TAG016"] 
            #"ETR008","ETR016","ETR017"
animals2 = ["ETR010","ETR019","ETR022","ETR032","TAG009"]
animals3 = animals1 + animals2
animals4 = ["TPD008","TPD010","TPD011","TPD013","TPD014","TPD018","TPD020","TPD021"]
            #"TPD010","TPD019"
animals5 = animals1 + animals4
animals6 = animals1 + animals4 + animals2


for ani in animals6:
    #mastercmd = "python task_drift.py {}".format(ani)
    #mastercmd = "python task_drift2.py {}".format(ani)
    #mastercmd = "python task_TCA.py {}".format(ani)
    mastercmd = "python task_GPFA.py {}".format(ani)
    #mastercmd = "python task_dppredict.py {}".format(ani)
    #mastercmd = "python task_Granger.py {}".format(ani)
    #mastercmd = "python task_noisecorr.py {}".format(ani)
    #mastercmd = "python task_noisecorr_1bin.py {}".format(ani)
    #mastercmd = "python Tstm_eOPN3.py {}".format(ani)
    #mastercmd = "python task_population_pre.py {}".format(ani)
    #mastercmd = "python task_dlag.py {}".format(ani)
    subprocess.call(mastercmd.split())

"""
for ani in ["ETR020"]:
    print(ani)
    cmd = "python task_noisecorr_1bin.py {}".format(ani)
    subprocess.call(cmd.split())

    cmd = "python task_drift.py {}".format(ani)
    subprocess.call(cmd.split())
    cmd = "python task_TCA.py {}".format(ani)
    subprocess.call(cmd.split())uname[i]
    cmd = "python task_Granger.py {}".format(ani)
    subprocess.call(cmd.split())
    cmd = "python task_noisecorr.py {}".format(ani)
    subprocess.call(cmd.split())

    cmd = "python Tstm_eOPN3.py {}".format(ani)
    subprocess.call(cmd.split())

    """

