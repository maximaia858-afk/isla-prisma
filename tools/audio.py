"""Síntesis original. Crea muestras PCM mono de 22,05 kHz sin material externo."""
from array import array
from math import exp,sin,tau
from pathlib import Path
import sys,wave
OUT=Path(__file__).resolve().parents[1]/'build'/'Audio'
OUT.mkdir(exist_ok=True,parents=True)
SR=22050
def escribir(nombre,dur,notas):
    n=round(dur*SR)
    mezcla=[0.0]*n
    for when,hz,length,volume,pitch in notas:
        start=round(when*SR)
        for j in range(round(length*SR)):
            t=j/SR
            phase=tau*hz*t*(1+pitch*t)
            env=min(1,t/.009)*(1-t/length)**2
            mezcla[(start+j)%n]+=volume*env*(sin(phase)+.16*sin(phase*2.003)+.07*sin(phase*3.004))
    pcm=array('h',(round(max(-.98,min(v,.98))*32767) for v in mezcla))
    if sys.byteorder=='big':pcm.byteswap()
    with wave.open(str(OUT/(nombre+'.wav')),'wb') as w:
        w.setparams((1,2,SR,n,'NONE','none'))
        w.writeframes(pcm.tobytes())
for i,base in enumerate((220,247,196,174,110,164,294,146,207,330,123)):
    escala=(1,1.125,1.25,1.5,1.875,2) if i not in (4,5,7,10) else (1,1.125,1.2,1.5,1.8,2)
    pulso=(.4,.34,.48,.39,.315,.55,.465,.39,.325,.38,.48)[i]
    notas=[]
    for j in range(32):
        t=j*pulso
        if j%8==0:
            bajo=base*(1,1.5,1.125,1)[j//8]
            notas.extend([(t,bajo/2,7.85*pulso,.21,0),(t,bajo,6*pulso,.075,0)])
        if (j+i)%5 in (0,1,3):
            h=base*escala[(j*3+i+j//3)%6]*2
            notas.append((t,h,pulso*2.85,.105,0))
        if j%8==6:notas.append((t,base*3,pulso*3,.05,0))
    escribir(f'Isla{i}',pulso*32,notas)
for n,seq in dict(Recoger=[659,988],Entrega=[523,659,784,1046,1318],Perder=[196,130],Latido=[69,62],
                  Arena=[144],Piedra=[236],Madera=[180],Hielo=[440]).items():
    d=.45 if len(seq)>1 else .1
    escribir(n,len(seq)*.11+d,[(j*.11,hz,d,.32,-.15 if len(seq)==1 else .001) for j,hz in enumerate(seq)])
print('Pistas WAV',len(list(OUT.glob('*.wav'))))
