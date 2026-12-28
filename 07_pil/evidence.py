"""Produce a public summary without disclosing board identifiers or flash."""
from pathlib import Path
import numpy as np
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
p=Path(__file__).resolve().parent
raw=(p/'records.bin').read_bytes()
assert raw==(p/'repeat.bin').read_bytes()
d=np.frombuffer(raw,dtype=[('rpm','<f4'),('V','<f4'),('pwm','<u4'),('cycles','<u4')],offset=16)
host=np.load(p.parent/'06_sil'/'host.npy')
assert np.array_equal(host,np.column_stack([d[k] for k in ['rpm','V','pwm']]))
cycles,n=np.unique(d['cycles'],return_counts=True)
np.savetxt(p/'timing.csv',np.c_[cycles,n,cycles/16],delimiter=',',header='cycles,occurrences,nominal_us',comments='',fmt=['%d','%d','%.4f'])
fig,axs=plt.subplots(2,2,figsize=(12,7),layout='constrained')
for j,label in enumerate(['combined','slowCombined','overload']):
    a=np.loadtxt(p.parent/'06_sil'/(label+'.csv'),delimiter=',')
    rec=d[1001*j:1001*(j+1)]
    ax=axs.flat[j]
    ax.plot(a[:,0],a[:,4],lw=3,color='#136699',label='Stage 4')
    ax.plot(a[:,0],rec['V'],ls='--',color='#f07829',label='F446RE')
    ax.set(title=['3000 rpm with load','137 rpm','4000 to 2000 rpm'][j],xlabel='Trace time (s)',ylabel='Voltage command (V)')
    ax.legend()
ax=axs.flat[-1]
ax.plot(d['cycles']/16,'.',ms=2,color='#007970')
ax.set(title='Processor timing at nominal 16 MHz',xlabel='Replay tick',ylabel='Measured interval (µs)',ylim=(0,25))
for ax in axs.flat:ax.grid(alpha=.2)
fig.suptitle('STM32F446RE   /   Recorded-input replay, no motor output',fontsize=16)
fig.savefig(p/'processor.png',dpi=120)
