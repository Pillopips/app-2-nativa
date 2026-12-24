# Dibuja el icono: un cartucho de 35 mm con la película asomando, sobre el naranja del negativo.
import cairocffi as c,sys,math
S=1024; s=c.ImageSurface(c.FORMAT_RGB24,S,S); x=c.Context(s); h=lambda v:((v>>16&255)/255,(v>>8&255)/255,(v&255)/255)
g=c.LinearGradient(0,0,0,S); g.add_color_stop_rgb(0,*h(0xC8562A)); g.add_color_stop_rgb(1,*h(0x9C3A15)); x.set_source(g); x.paint()
def rr(a,b,w,k,r):
    x.new_sub_path(); x.arc(a+w-r,b+r,r,-math.pi/2,0); x.arc(a+w-r,b+k-r,r,0,math.pi/2); x.arc(a+r,b+k-r,r,math.pi/2,math.pi); x.arc(a+r,b+r,r,math.pi,1.5*math.pi); x.close_path()
# película, hasta el borde
x.set_fill_rule(c.FILL_RULE_EVEN_ODD); x.rectangle(520,262,504,500)
for i in range(5):
    for y in (288,690): rr(600+i*92,y,46,44,9)
x.set_source_rgb(*h(0x2A140A)); x.fill(); x.set_fill_rule(c.FILL_RULE_WINDING)
rr(640,370,340,284,6); g=c.LinearGradient(0,370,0,654); g.add_color_stop_rgb(0,*h(0xE58A55)); g.add_color_stop_rgb(1,*h(0xC9683A)); x.set_source(g); x.fill()
# cartucho
rr(290,120,130,784,16); x.set_source_rgb(*h(0x151515)); x.fill()
x.rectangle(170,230,370,564); x.set_source_rgb(*h(0xF1EFEA)); x.fill(); x.rectangle(170,230,88,564); x.set_source_rgb(*h(0x141414)); x.fill()
g=c.LinearGradient(170,0,540,0)
for t,a in ((0,(0,0,0,.35)),(.22,(1,1,1,.30)),(.45,(0,0,0,0)),(1,(0,0,0,.42))): g.add_color_stop_rgba(t,*a)
x.rectangle(170,230,370,564); x.set_source(g); x.fill()
for y in (178,790):
    rr(150,y,410,60,14); g=c.LinearGradient(150,0,560,0); g.add_color_stop_rgb(0,*h(0x3A3A3A)); g.add_color_stop_rgb(.3,*h(0xB4B4B0)); g.add_color_stop_rgb(1,*h(0x222222)); x.set_source(g); x.fill()
s.write_to_png(sys.argv[1])
