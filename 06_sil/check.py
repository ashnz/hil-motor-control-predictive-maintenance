"""Replay MATLAB vectors through compiled native C or compare target records."""
from pathlib import Path
import ctypes as ct, numpy as np, csv, sys, struct
root=Path(__file__).resolve().parent
pil=root.parent/'07_pil'
target='--pil' in sys.argv
names=['combined','slowCombined','overload']
cases=[np.loadtxt(root/(n+'.csv'),delimiter=',') for n in names]
# timer, target, expected rpm/voltage/PWM ignored on added boundary vectors
extra=np.array([[0,c,r,0,0,0,0,0] for c,r in [(65530,0),(2,137),(10,137),(10,0),(1,137),(65530,137),(42,0),(42,4001),(42,3000),(42,0)]])
data=np.vstack(cases+[extra])
if not target:
    dll=ct.CDLL(str(root/'controller.dll'))
    dll.tick.argtypes=[ct.c_uint16,ct.c_float,ct.POINTER(ct.c_float)];dll.tick.restype=None
    def tick(c,r):
        y=(ct.c_float*3)()
        dll.tick(int(c),float(r),y)
        return list(y)
    obs=np.array([tick(c,r) for c,r in data[:,1:3]])
    np.save(root/'host.npy',obs)
    with open(pil/'vectors.inc','w') as f:
        for c,r in data[:,1:3]: f.write('{%d,%d},\n'%(c,r))
    folder=root
else:
    raw=(pil/'records.bin').read_bytes()
    magic,n,clk,version=struct.unpack_from('<4I',raw)
    assert (magic,n,clk,version)==(0x50494c31,len(data),16000000,1)
    rec=np.frombuffer(raw,dtype=[('rpm','<f4'),('V','<f4'),('duty','<u4'),('cycles','<u4')],offset=16,count=n)
    obs=np.column_stack([rec[k] for k in ['rpm','V','duty']])
    cycles=rec['cycles']
    assert cycles.min()>0 and cycles.max()<80000
    print('Cycles min / median / max',cycles.min(),np.median(cycles),cycles.max())
    host=np.load(root/'host.npy')
    print('Max PIL vs SIL',abs(obs-host).max(0))
    assert np.all(abs(obs-host)<=[1e-5,.0001,1])
    folder=pil
assert np.isfinite(obs).all() and np.all((obs[:,1]>=0)&(obs[:,1]<=12))
assert np.all(abs(obs[:,2]-obs[:,1]*350)<=.501)
assert np.all(obs[-10:][[0,3,6,7,9]]==0)
assert obs[-8,0]==16*5.859375 and obs[-5,0]==-16*5.859375
assert obs[-2,1]==0
with open(folder/'summary.csv','w',newline='') as f:
    w=csv.writer(f);w.writerow(['case','ticks','max_rpm_error','max_V_error','max_PWM_ticks_error','max_cycles'])
    for j,(name,case) in enumerate(zip(names,cases)):
        sl=slice(1001*j,1001*(j+1)); y=obs[sl]
        err=abs(y-case[:,[3,4,7]]).max(0)
        print(name,err)
        assert np.all(err<=[1e-5,.0001,1])
        assert np.all(abs(y-case[:,5:8])<=[1e-5,.0001,1])
        w.writerow([name,len(y),*err,cycles[sl].max() if target else ''])
print('PASS',len(data),'ticks including reset, signed rollover, invalid target and delayed restart')
