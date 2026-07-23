#!/usr/bin/env python3
"""Independent numerical audit of selected v25 source equations.

This is intentionally separate from MATLAB. It does not validate the transient
solver; it checks geometry, planar modal, Boley, prestress, hub/SADA, and simple
circular eclipse equations using NumPy/SciPy.
"""
from pathlib import Path
import math
import numpy as np
import pandas as pd
from scipy.linalg import eigh, block_diag

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "results_v25"
OUT.mkdir(exist_ok=True)

p = dict(L=5.91,D=0.02184,t=0.000235,ne=10,E=193e9,rho=7010.0,
         cp=502.0,k=16.61,Mtip=5.0,Jtip=200.0,Ihub=130.0,ksada=50.0)
Di=p['D']-2*p['t']; A=math.pi/4*(p['D']**2-Di**2); Iy=math.pi/64*(p['D']**4-Di**4)
Le=p['L']/p['ne']; nd=2*(p['ne']+1)
Kf=np.zeros((nd,nd)); Mf=np.zeros((nd,nd))
Ke=p['E']*Iy/Le**3*np.array([[12,6*Le,-12,6*Le],[6*Le,4*Le**2,-6*Le,2*Le**2],[-12,-6*Le,12,-6*Le],[6*Le,2*Le**2,-6*Le,4*Le**2]])
me=p['rho']*A*Le
Me=me/420*np.array([[156,22*Le,54,-13*Le],[22*Le,4*Le**2,13*Le,-3*Le**2],[54,13*Le,156,-22*Le],[-13*Le,-3*Le**2,-22*Le,4*Le**2]])
for e in range(p['ne']):
    ix=np.arange(2*e,2*e+4); Kf[np.ix_(ix,ix)]+=Ke; Mf[np.ix_(ix,ix)]+=Me
Mf[-2,-2]+=p['Mtip']; Mf[-1,-1]+=p['Jtip']
K=Kf[2:,2:]; M=Mf[2:,2:]
lam,V=eigh(K,M); pos=lam>1e-12; lam=lam[pos]; V=V[:,pos]
f=np.sqrt(lam)/(2*math.pi)
for i in range(V.shape[1]): V[:,i]/=math.sqrt(V[:,i]@M@V[:,i])

tau=p['rho']*p['cp']*(p['D']/2)**2/p['k']; omega=2*math.pi*f[0]
B=omega*tau; DAF=1+1/math.sqrt(1+B**2)
Pcr=math.pi**2*p['E']*Iy/(4*p['L']**2); beam_mass=p['rho']*A*p['L']; g=9.81
Nroot=(p['Mtip']+beam_mass)*g
G0=np.array([[36,3*Le,-36,3*Le],[3*Le,4*Le**2,-3*Le,-Le**2],[-36,-3*Le,36,-3*Le],[3*Le,-Le**2,-3*Le,4*Le**2]])
Kgf=np.zeros_like(Kf)
for e in range(p['ne']):
    xmid=(e+0.5)*Le; N=(p['Mtip']+p['rho']*A*(p['L']-xmid))*g
    ix=np.arange(2*e,2*e+4); Kgf[np.ix_(ix,ix)]+=N/(30*Le)*G0
Kgt=K+Kgf[2:,2:]
ft=math.sqrt(eigh(Kgt,M,eigvals_only=True)[0])/(2*math.pi)
Kgc=K-Kgf[2:,2:]; comp_stable=np.all(eigh(Kgc,eigvals_only=True)>0)

# Hub/SADA model: fix root translation, retain root rotation and hub rotation.
Kb=Kf[1:,1:]; Mb=Mf[1:,1:]; nh=Kb.shape[0]
Mhb=block_diag(np.array([[p['Ihub']]]),Mb); Khb=np.zeros((nh+1,nh+1));Khb[1:,1:]=Kb
Khb[0,0]+=p['ksada'];Khb[1,1]+=p['ksada'];Khb[0,1]-=p['ksada'];Khb[1,0]-=p['ksada']
lh,Vh=eigh(Khb,Mhb); elastic=np.where(lh>max(1e-10,1e-9*np.max(lh)))[0]
ref=np.r_[0.0,V[:,0]];ref/=math.sqrt(ref@Mb@ref)
mac=[]
for j in elastic:
    qb=Vh[1:,j].copy();qb/=math.sqrt(qb@Mb@qb);mac.append(abs(ref@Mb@qb)**2)
target=elastic[int(np.argmax(mac))];vh=Vh[:,target];vh/=math.sqrt(vh@Mhb@vh)
hub_f=math.sqrt(lh[target])/(2*math.pi);hub_ke=100*p['Ihub']*vh[0]**2;beam_ke=100*vh[1:]@Mb@vh[1:]

base = {
    'A_m2':A,'Iy_m4':Iy,'beam_mass_kg':beam_mass,'f1_Hz':f[0],'f2_Hz':f[1],
    'tau_cond_s':tau,'B_classical':B,'DAF_classical':DAF,'Pcr_N':Pcr,
    'Nroot_gravity_N':Nroot,'Nroot_over_Pcr':Nroot/Pcr,'vertical_tension_f_Hz':ft,
    'Cf_orbit_over_ground':f[0]/ft,'compression_stable':bool(comp_stable),
    'hub_f_Hz':hub_f,'hub_ratio':hub_f/f[0],'hub_MAC':max(mac),
    'hub_KE_pct':hub_ke,'beam_KE_pct':beam_ke,
}
pd.DataFrame([base]).to_csv(OUT/'static_baseline_audit.csv',index=False)

Re=6378.137;mu=398600.4418;asun=0.00465047
def eclipse(h):
    r=Re+h;n=math.sqrt(mu/r**3);T=2*math.pi/n;theta=math.asin(Re/r)
    return T,2*max(theta-asun,0)/n,2*asun/n
rows=[]
for name,h in [('LEO geometric',508),('SSO geometric',600),('MEO geometric',20200),('GEO standard geometric',35786)]:
    T,u,pen=eclipse(h);rows.append(dict(case=name,altitude_km=h,period_s=T,umbra_s=u,single_penumbra_s=pen))
pd.DataFrame(rows).to_csv(OUT/'circular_eclipse_audit.csv',index=False)

lines=['# v25 Independent Static Numerical Audit','',
       'This audit was recomputed independently from the MATLAB source equations. It is **not a MATLAB runtime test**.','']
for k,v in base.items(): lines.append(f'- **{k}**: {v}')
lines += ['', '## Circular Earth-orbit beta=0 screening','',pd.DataFrame(rows).to_markdown(index=False)]
(OUT/'STATIC_NUMERICAL_AUDIT.md').write_text('\n'.join(lines),encoding='utf-8')
print(OUT/'STATIC_NUMERICAL_AUDIT.md')
