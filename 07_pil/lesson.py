from pathlib import Path
import numpy as np
import json,base64
p=Path(__file__).resolve().parent
s=p.parent/'06_sil'
q=p.parent/'05_stm32_integration'
rec=np.fromfile(p/'records.bin',dtype=[('rpm','<f4'),('V','<f4'),('duty','<u4'),('cycles','<u4')],offset=16)
data=[]
for j,label in enumerate(['combined','slowCombined','overload']):
    a=np.loadtxt(s/(label+'.csv'),delimiter=',')
    r=rec[1001*j:1001*(j+1)]
    data.append(np.column_stack([a[:,:5],r['rpm'],r['V'],r['duty'],r['cycles']]).tolist())
h="""<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Phase 2 • From PI to processor</title>
<style>body{max-width:980px;margin:auto;background:#eef4f6;color:#12344a;font:17px/1.55 system-ui;padding:2vw}header,section{background:white;padding:3vw;border-radius:16px;margin:18px 0}header{background:#12344a;color:white}small{font-weight:bold;color:#00786c;letter-spacing:.1em}img,input,svg{width:100%}input{accent-color:#00786c}button{background:#006c63;color:white;border:0;border-radius:7px;padding:10px;margin:3px;cursor:pointer;font:inherit}.row{display:flex;gap:10px;flex-wrap:wrap}.row div{background:#eaf4f5;padding:14px;flex:1 1 180px}b{color:#00665c}summary{cursor:pointer;padding:12px}h1,h2{line-height:1.15}</style>
<header>PHASE 02　 /　 NUCLEO-F446RE<h1>From a speed equation to a chip</h1>MATLAB → generated C → Windows → Cortex-M4F</header>
<section><small>05　 INPUTS AND OUTPUTS</small><h2>What goes into one tick?</h2><img src="IMAGE0" alt="Controller port map">
<div class="row"><div>TIM4 · PB6/PB7<br><b>16-bit count</b><br>Read every 5 ms</div><div>TIM6 · 200 Hz<br><b>PI update</b><br>10 ms speed window</div><div>TIM1 · PA8<br><b>0–4200 compare</b><br>20 kHz design</div></div>
<p>These pins belong to the disarmed design. The board test uses stored inputs and records numerical outputs only.</p>
<label>Try a voltage request <input id="volt" type="range" min="0" max="12" step=".01" value="6"></label><p id="pwm"></p><svg viewBox="0 0 800 85" id="wave"></svg>
<details><summary>Why 4200?</summary>84 MHz timer clock ÷ 20 kHz = 4200 timer counts per PWM period. Compare = round(4200 × voltage / 12). At 6 V, 2100 counts are high and 2100 low. The waveform is illustrative.</details></section>
<section><small>06　 SOFTWARE IN THE LOOP</small><h2>Does the generated C control the motor model?</h2>
<div class="row"><div>Generated C → compare</div><div>Average volts → motor</div><div>Shaft turns → timer → C</div></div><img src="IMAGE1" alt="Native C controlling the simulated motor"><p>Compare the 137 rpm ripple with the 3000 rpm load dip. Every 5 ms the host feeds the simulated motor's new counter back into the compiled C function.</p></section>
<section><small>07　 PROCESSOR IN THE LOOP</small><h2>Inspect a real STM32 result</h2>
<button onclick="pick(0,410)">Load</button><button onclick="pick(1,825)">Low speed</button><button onclick="pick(2,400)">Saturation</button><input id="tick" aria-label="Replay tick" type="range" min="0" max="1000">
<div id="read" class="row"></div>
<p>Move the slider across 2 seconds. The tick time is simulated. The cycle count comes from the processor.</p>
<img src="IMAGE2" alt="PIL voltages and timing"><p>The recorded controller outputs overlap. The chip finished each call in at most 341 observed cycles. The board ran at nominal 16 MHz, independently of the 84 MHz timer plan.</p>
<details><summary>Does this prove the real motor will hold speed?</summary>No. PIL checked the code on a real processor with recorded inputs. Hardware-in-the-loop must close the feedback path between the board and a running simulated plant. Physical motor validation comes later.</details></section>
<script>const data=DATASET;let mode=0;const el=id=>document.getElementById(id);
function pick(m,k){mode=m;el('tick').value=k;show()}
function show(){let k=+el('tick').value,[t,c,r,n,u,y,v,d,b]=data[mode][k];el('read').innerHTML=['Tick '+k+' · '+t.toFixed(3)+' s','Counter '+c,'Target '+r+' rpm','Measured '+y.toFixed(2)+' rpm','Stage 4 '+u.toFixed(6)+' V','PIL '+v.toFixed(6)+' V','Compare '+d+' / 4200','Time '+b+' cycles · '+(b/16).toFixed(2)+' µs','Error '+(1e6*Math.abs(u-v)).toFixed(3)+' µV'].map(a=>'<div>'+a+'</div>').join('')}
el('tick').oninput=show;pick(0,410);
el('volt').oninput=()=>{let v=+el('volt').value,d=Math.round(v*350);el('pwm').textContent=v.toFixed(2)+' V → '+d+' counts → '+(d/42).toFixed(2)+'% duty';let path='M0 70';for(let i=0;i<4;i++)path+='V12h'+d/21+'V70H'+(i+1)*200;el('wave').innerHTML='<path stroke="#00786c" stroke-width="3" fill="none" d="'+path+'"/>'};el('volt').oninput()</script></html>"""
for k,path in enumerate([q/'interface.png',s/'closed_loop.png',p/'processor.png']):
    h=h.replace('IMAGE'+str(k),'data:image/png;base64,'+base64.b64encode(path.read_bytes()).decode())
(q/'Phase_2_lab.html').write_text(h.replace('DATASET',json.dumps(data,separators=(',',':'))),encoding='utf8')
