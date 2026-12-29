"""Render three wordless voice messages. Run from repo root with numpy, scipy and ffmpeg."""
import subprocess
import numpy as np
from scipy import signal

rate = 24000
rng = np.random.default_rng(1807)
# Nasal closure, then a soft vowel. Pitches are relative to each speaker.
vowels = [(310, 1060, 2100), (490, 1380, 2410), (390, 1810, 2470),
          (540, 960, 2030), (315, 870, 1800), (440, 1590, 2370)]
voices = [
    ('clinic', 150, 1., [[1,1.12,.97], [1.01,1.1,1,.95,1.02,.92], [.97,1.08,1.01,.92,.81], [.95,.86,.74]]),
    ('mum', 198, 1.12, [[1.03,1.17,1.12,.98], [1.11,1.04,.94], [1.03,1.1,.94,1.08,1.04,.93], [1,.99,.9,.82]]),
    ('dad', 103, .91, [[.94,1.07,1.01,.89], [.96,1.04,.87,.82], [1.04,1.11,.93,1.02,.88,.79]])]

def filtered(x, low, high):
    return signal.sosfilt(signal.butter(2,[low,high],btype='bandpass',fs=rate,output='sos'),x)

for name,base,scale,phrases in voices:
    out = np.zeros(10*rate)
    offset = int(.19*rate)
    for phrase in phrases:
        for i,pitch in enumerate(phrase):
            end = i==len(phrase)-1
            n = int(rate*(rng.uniform(.155,.31)+.115*end))
            u = np.arange(n)/n
            vowel = vowels[rng.integers(len(vowels))]
            opening = np.sin(np.pi*u)**1.4
            f0 = base*(pitch+.074*np.sin(5*u)-.062*u+.014*np.sin(22*u)+.009*np.sin(64*u))
            phase = np.cumsum(2*np.pi*f0/rate)
            voice = np.zeros(n)
            for k in range(1,33):
                freq = k*f0
                gain = .13/(k**1.25)
                for closed,opened,band,amp in zip((245,1100,2150),vowel,(80,120,190),(1,.42,.18)):
                    center = scale*(closed+(opened-closed)*opening)
                    gain += amp*np.exp(-.5*((freq-center)/band)**2)/np.sqrt(k)
                voice += gain*np.sin(k*phase+.3*k)
            env = np.minimum(1,u*7)*np.minimum(1,(1-u)*5)*(.38+.62*opening)
            breath = filtered(rng.normal(size=n),500,3000)
            voice += breath*(.037+.145*np.exp(-((u-.14)/.11)**2))
            out[offset:offset+n] += voice*env*rng.uniform(.68,1.)
            offset += n-int(rate*rng.uniform(.012,.036))
        offset += int(rate*rng.uniform(.23,.45))
    out = filtered(out[:offset],180 if name=='clinic' else 72,1900 if name=='clinic' else 2800)
    out = np.tanh(.94*out/np.percentile(abs(out),99.7))*.83
    subprocess.run(['ffmpeg','-loglevel','error','-y','-f','f32le','-ar',str(rate),'-ac','1','-i','-',
                    '-c:a','libvorbis','-q:a','5',f'assets/audio/intro_{name}.ogg'],input=out.astype('<f4').tobytes(),check=True)
    print(name,len(out)/rate)
