cp /home/claude/app-2-nativa/carrete/app/Motor/*.?pp /home/claude/app-2-nativa/carrete/app/Motor/motor.h /home/claude/g/; cd /home/claude/g; python3 - <<'P'
s=open('motor.cpp').read(); i=s.index('int carrete_revela('); s=s[:i]+'static float FORMATO = 36000.f; extern "C" void pon_formato(float f) { FORMATO = f; }\n'+s[i:]; s=s.replace('um = 36000.f / std::max(w, h); I3 l = lee','um = FORMATO / std::max(w, h); I3 l = lee'); assert 'um = FORMATO' in s; open('motor.cpp','w').write(s)
P
g++ -O3 -march=native -ffast-math -std=c++17 -DPRUEBAS -shared -fPIC -o /tmp/libg.so motor.cpp -lpthread
