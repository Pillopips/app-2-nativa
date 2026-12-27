from trazador import *
PM=(1.492,57.5)
def fuji(s1,s2,st,s3,s4,A2,A4,k2=0.,k4=0.,sd=(2.82,1.45,1.7,1.26)):
    X=lambda K,v:dict(K=K,A4=v[0],A6=v[1],A8=v[2],A10=v[3])
    return [(s1[0],s1[1],PM,None,None),(s2[0],s2[1],None,None,X(k2,A2)),('STO',st,None,None,None),(s3[0],s3[1],PM,None,None),(s4[0],s4[1],None,None,X(k4,A4))]
F1=fuji((3.499,1.5),(3.377,.55),.44,(-71.981,.81),(-12.613,0),(-1.5680e-3,6.0603e-3,-3.3361e-3,6.9803e-4),(-1.2405e-3,-2.2039e-4,3.9334e-5,-1.1036e-5),-.0086,-3.3972)
F2=fuji((4.469,2.25),(3.957,.53),.59,(-17.302,.90),(-6.921,0),(1.6258e-3,1.5972e-3,-7.4037e-4,1.9322e-4),(-1.0236e-3,-8.1246e-4,2.1425e-4,-2.9384e-5))
F3=fuji((4.421,2.21),(3.895,.54),.54,(-16.651,.90),(-6.766,0),(1.4744e-3,1.9603e-3,-9.1130e-4,2.3085e-4),(-9.6301e-4,-1.0311e-3,2.9353e-4,-4.1019e-5))
PK=(1.492,57.)
K4=[(5.045,1.76,PK,None,dict(K=-.4858,A4=-.22692e-3,A6=.58355e-4,A8=-.98693e-5,A10=.22458e-6)),(4.886,.80,None,None,None),(-42.743,1.08,PK,None,None),(-12.139,.10,None,None,dict(K=-.5308e-3,A4=-.10686e-2,A6=.15852e-3,A8=-.4121e-4,A10=-.66365e-6)),('STO',0,None,None,None)]
K1=[(5.195,1.5,PK,None,dict(K=-.07133,A4=-.88187e-4,A6=.30656e-4,A8=-.24086e-5,A10=.57619e-7)),(6.756,1.2,None,None,None),(-63.412,1.7,PK,None,None),(-34.397,.1,None,None,None),('STO',0,None,None,None)]
K3=[(4.785,1.2,PK,None,dict(K=-.58342,A4=.29454e-3,A6=.76304e-4,A8=.74335e-5,A10=.24943e-6)),(5.492,1.1,None,None,None),(-42.166,1.5,PK,None,None),(-19.132,.1,None,None,None),('STO',0,None,None,None)]
def c35(): return lee('c35')                            # US 3,615,126 ej. I, con dos erratas de la patente corregidas (ver recetas.json)
if __name__=='__main__':
    for n,S,N,f in (('Fuji ej.1',F1,8,23.58),('Fuji ej.2',F2,8,23.58),('Fuji ej.3',F3,8,23.58),('Konica ej.4',K4,9.7,29.48),('Konica ej.1',K1,9.7,29.28),('Konica ej.3',K3,9.2,30.35)): L=Lente(n,S,N); print('%-14s focal %.2f (patente %.2f)  foco detrás %.2f  radio diafragma %.2f'%(n,L.f,f,L.bfd,L.rs0))
    for n,f,N,fp in (('mju II','mju2',2.89,33.91),('XA2','xa2',3.5,35),('L35AF','l35af',2.8,35),('C35','c35',2.824,38),('GR1','gr1',2.86,28.1)): L=Lente(n,lee(f),N); print('%-14s focal %.2f (patente %.2f)'%(n,L.f,fp))
