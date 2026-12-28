"""Native generated C in closed loop with an exact ZOH motor plant."""
from pathlib import Path
import ctypes as ct
import numpy as np
from scipy.linalg import expm
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
root=Path(__file__).resolve().parent
dll=ct.CDLL(str(root/'controller.dll'))
dll.tick.argtypes=[ct.c_uint16,ct.c_float,ct.POINTER(ct.c_float)]
dll.tick.restype=None
R,L,J,B,K=3.87096774193548,.001339,.000016875,.0000249225298409055,.0294664008924423
# States: current, angular rate, shaft turns, held voltage, signed torque
A=np.zeros((5,5))
A[0]=[-R/L,-K/L,0,1/L,0]
A[1]=[K/J,-B/J,0,0,1/J]
A[2,1]=1/(2*np.pi)
M=expm(.005*A)
def run(label,quantize):
    x=np.zeros(5); result=[]
    for k in range(1001):
        r=0 if k<20 else {'combined':3000,'slowCombined':137,'overload':4000 if k<400 else 2000}[label]
        y=(ct.c_float*3)()
        dll.tick(int(np.floor(x[2]*1024))%65536,r,y)
        x[3]=y[2]/350 if quantize else y[1]
        x[4]=-.008 if label=='combined' and 400<=k<700 else 0
        result.append([k*.005,r,x[1]*30/np.pi,x[0],*y,x[3]])
        x=M@x
    return np.array(result)
fig,axes=plt.subplots(2,2,figsize=(12,7),layout='constrained')
summary=[]
for label,ax,lim in zip(['combined','slowCombined','overload'],axes.flat,[(1.8,3.9),(4,4.2),(1.8,2.6)]):
    ideal=run(label,False); y=run(label,True)
    t,r,n,i,est,cmd,duty,v=y.T
    assert np.all((duty>=0)&(duty<=4200)) and abs(n[800:].mean()-r[-1])<1
    assert np.max(abs(v-cmd))<=.5/350+1e-6
    if label=='combined':
        assert abs(n[400:700].min()-2877.57)<5 and abs(n[680:700].mean()-3000)<1
        ax.axvspan(2,3.5,color='#eaf0f5')
    np.savetxt(root/(label+'_loop.csv'),y,delimiter=',',header='s,target_rpm,shaft_rpm,sampled_A,encoder_rpm,command_V,compare,average_V',comments='')
    summary.append([label,n[800:].mean(),n[400:700].min(),max(abs(n-ideal[:,2])),max(abs(v-cmd))])
    ax.plot(t,r,'--',color='#9f3e18',label='Target')
    ax.plot(t,n,color='#00796b',label='PWM average')
    ax.set(title={'combined':'Opposing load, 2–3.5 s','slowCombined':'Low-speed shaft ripple','overload':'Recovery from saturation'}[label],xlim=lim,xlabel='Time (s)',ylabel='Shaft speed (rpm)')
    ax.legend(fontsize=8)
ax=axes.flat[-1]
ax.plot(t,100*duty/4200,color='#175784')
ax.set(title='Duty during saturation test',xlabel='Time (s)',ylabel='Duty (%)',xlim=(0,3))
for ax in axes.flat: ax.grid(alpha=.2)
fig.suptitle('Generated C in closed loop   /   200 Hz controller, averaged PWM',fontsize=16)
fig.savefig(root/'closed_loop.png',dpi=125)
import csv
with open(root/'closed_loop_summary.csv','w',newline='') as f:
    w=csv.writer(f);w.writerow(['case','final_mean_rpm','minimum_2_to_3p5_s','max_shaft_difference_rpm','max_rounding_V']);w.writerows(summary)
print(summary)
