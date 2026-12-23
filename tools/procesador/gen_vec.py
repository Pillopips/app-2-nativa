# Genera un sustituto de <metal_stdlib> en C++ para ejecutar los sombreadores de la app en el procesador, sin Mac.
import os
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'salida')
os.makedirs(OUT + '/inc', exist_ok=True)
SW={2:['xy','yx','xx','yy'],3:['xy','yz','xz','yx','xyz','yzx','zxy','xxx'],4:['xy','yz','zw','xz','yx','xyz','yzw','zxy','yzx','xyzw']}
RG=dict(zip('xyzw','rgba'))
o=['''#pragma once
typedef __SIZE_TYPE__ size_t;
#define memcpy __builtin_memcpy
#define memmove __builtin_memmove
#define kernel
#define constant const
#define device
#define thread
#define threadgroup
typedef unsigned int uint;
namespace metal {
template<class R,int N,int... I> struct Sw { float d[N];
  operator R() const { return R(d[I]...); }
  Sw& operator=(const R& v){ float t[]={v.d[0],v.d[1],v.d[sizeof...(I)>2?2:0],v.d[sizeof...(I)>3?3:0]}; int k=0; ((d[I]=t[k++]),...); return *this; }
  Sw& operator=(const Sw& s){ return *this=R(s); }
  Sw& operator+=(const R& v){ return *this=R(*this)+v; } Sw& operator-=(const R& v){ return *this=R(*this)-v; }
  Sw& operator*=(const R& v){ return *this=R(*this)*v; } Sw& operator/=(const R& v){ return *this=R(*this)/v; }
  Sw& operator*=(float v){ return *this=R(*this)*v; } Sw& operator/=(float v){ return *this=R(*this)/v; }
};
struct bool2{bool x,y;}; struct bool3{bool x,y,z;}; struct bool4{bool x,y,z,w;};
struct float2; struct float3; struct float4;
struct int2 { int x,y; int2(){} explicit int2(int a):x(a),y(a){} int2(int a,int b):x(a),y(b){} explicit inline int2(const float2&); explicit inline int2(const struct uint2&); };
struct uint2 { uint x,y; uint2(){} explicit uint2(uint a):x(a),y(a){} uint2(uint a,uint b):x(a),y(b){} explicit inline uint2(const float2&); explicit uint2(const int2&v):x(v.x),y(v.y){} };
inline int2::int2(const uint2&v):x(v.x),y(v.y){}
''']
for op in ['+','-','*','^','&','|']:
    o.append(f'inline uint2 operator{op}(const uint2&a,const uint2&b){{return uint2(a.x{op}b.x,a.y{op}b.y);}} inline uint2 operator{op}(const uint2&a,uint b){{return uint2(a.x{op}b,a.y{op}b);}} inline uint2& operator{op}=(uint2&a,const uint2&b){{a=a{op}b;return a;}} inline uint2& operator{op}=(uint2&a,uint b){{a=a{op}b;return a;}}')
    if op in '+-*&': o.append(f'inline int2 operator{op}(const int2&a,const int2&b){{return int2(a.x{op}b.x,a.y{op}b.y);}} inline int2 operator{op}(const int2&a,int b){{return int2(a.x{op}b,a.y{op}b);}}')
o.append('inline uint2 operator>>(const uint2&a,uint b){return uint2(a.x>>b,a.y>>b);} inline uint2 operator<<(const uint2&a,uint b){return uint2(a.x<<b,a.y<<b);}')
for n in (2,3,4):
    c='xyzw'[:n]; T=f'float{n}'
    s=[f'struct {T} {{ union {{ float d[{n}]; struct {{ float {",".join(c)}; }}; struct {{ float {",".join(RG[k] for k in c)}; }};']
    for w in SW[n]:
        if any(k not in c for k in w): continue
        ix=','.join(str('xyzw'.index(k)) for k in w); R=f'float{len(w)}'
        s.append(f'Sw<{R},{n},{ix}> {w}; '+(f'Sw<{R},{n},{ix}> {"".join(RG[k] for k in w)};' if True else ''))
    s.append('};')
    s.append(f'{T}(){{}} {T}(const {T}&v){{memcpy(d,v.d,sizeof d);}} {T}& operator=(const {T}&v){{memmove(d,v.d,sizeof d);return *this;}} explicit {T}(float a){{for(float&q:d)q=a;}}')
    s.append(f'{T}('+','.join(f'float {k}_' for k in c)+'){'+''.join(f'd[{i}]={k}_;' for i,k in enumerate(c))+'}')
    if n==2: s.append('explicit float2(const int2&v){d[0]=float(v.x);d[1]=float(v.y);} explicit float2(const uint2&v){d[0]=float(v.x);d[1]=float(v.y);}')
    s.append(f'float& operator[](int i){{return d[i];}} const float& operator[](int i) const {{return d[i];}} ')
    if n==3: s.append('inline float3(const float2&,float); inline float3(float,const float2&);')
    if n==4: s.append('inline float4(const float3&,float); inline float4(float,const float3&); inline float4(const float2&,const float2&); inline float4(const float2&,float,float); inline float4(float,float,const float2&);')
    s.append('};'); o.append(' '.join(s))
o.append('''inline float3::float3(const float2&a,float b){d[0]=a.d[0];d[1]=a.d[1];d[2]=b;} inline float3::float3(float a,const float2&b){d[0]=a;d[1]=b.d[0];d[2]=b.d[1];}
inline float4::float4(const float3&a,float b){d[0]=a.d[0];d[1]=a.d[1];d[2]=a.d[2];d[3]=b;} inline float4::float4(float a,const float3&b){d[0]=a;d[1]=b.d[0];d[2]=b.d[1];d[3]=b.d[2];}
inline float4::float4(const float2&a,const float2&b){d[0]=a.d[0];d[1]=a.d[1];d[2]=b.d[0];d[3]=b.d[1];} inline float4::float4(const float2&a,float b,float c){d[0]=a.d[0];d[1]=a.d[1];d[2]=b;d[3]=c;} inline float4::float4(float a,float b,const float2&c){d[0]=a;d[1]=b;d[2]=c.d[0];d[3]=c.d[1];}
inline int2::int2(const float2&v):x(int(v.d[0])),y(int(v.d[1])){} inline uint2::uint2(const float2&v):x(uint(v.d[0])),y(uint(v.d[1])){}''')
for n in (2,3,4):
    T=f'float{n}'; f=lambda e: f'return {T}('+','.join(e.replace('#',str(i)) for i in range(n))+');'
    for op in '+-*/':
        o.append(f'inline {T} operator{op}(const {T}&a,const {T}&b){{{f(f"a.d[#]{op}b.d[#]")}}} inline {T} operator{op}(const {T}&a,float b){{{f(f"a.d[#]{op}b")}}} inline {T} operator{op}(float a,const {T}&b){{{f(f"a{op}b.d[#]")}}} inline {T}& operator{op}=({T}&a,const {T}&b){{a=a{op}b;return a;}} inline {T}& operator{op}=({T}&a,float b){{a=a{op}b;return a;}}')
    o.append(f'inline {T} operator-(const {T}&a){{{f("-a.d[#]")}}}')
    for op in ('<','<=','>','>=','==','!='):
        g=lambda e: f'return bool{n}{{'+','.join(e.replace('#',str(i)) for i in range(n))+'};'
        o.append(f'inline bool{n} operator{op}(const {T}&a,const {T}&b){{{g(f"a.d[#]{op}b.d[#]")}}} inline bool{n} operator{op}(const {T}&a,float b){{{g(f"a.d[#]{op}b")}}}')
UN={'abs':'fabsf','fabs':'fabsf','floor':'floorf','ceil':'ceilf','round':'roundf','sqrt':'sqrtf','exp':'expf','exp2':'exp2f','log':'logf','log2':'log2f','sin':'sinf','cos':'cosf','tan':'tanf','tanh':'tanhf','atan':'atanf','asin':'asinf','acos':'acosf'}
for k,v in UN.items(): o.append(f'inline float {k}(float x){{return __builtin_{v}(x);}}')
o.append('inline int abs(int x){return x<0?-x:x;} inline float fract(float x){return x-__builtin_floorf(x);} inline float rsqrt(float x){return 1.0f/__builtin_sqrtf(x);} inline float sign(float x){return x>0?1.0f:(x<0?-1.0f:0.0f);} inline float radians(float x){return x*0.017453292519943295f;} inline float saturate(float x){return x<0?0:(x>1?1:x);}')
o.append('inline float pow(float a,float b){return __builtin_powf(a,b);} inline float fmod(float a,float b){return __builtin_fmodf(a,b);} inline float atan2(float a,float b){return __builtin_atan2f(a,b);} inline float min(float a,float b){return a<b?a:b;} inline float max(float a,float b){return a>b?a:b;} inline int min(int a,int b){return a<b?a:b;} inline int max(int a,int b){return a>b?a:b;} inline uint min(uint a,uint b){return a<b?a:b;} inline uint max(uint a,uint b){return a>b?a:b;} inline float step(float e,float x){return x<e?0.0f:1.0f;}')
o.append('inline float clamp(float x,float a,float b){return min(max(x,a),b);} inline int clamp(int x,int a,int b){return min(max(x,a),b);} inline float mix(float a,float b,float t){return a+(b-a)*t;} inline float smoothstep(float a,float b,float x){float t=clamp((x-a)/(b-a),0.0f,1.0f);return t*t*(3.0f-2.0f*t);} inline float select(float a,float b,bool c){return c?b:a;}')
o.append('inline int2 clamp(const int2&x,const int2&a,const int2&b){return int2(clamp(x.x,a.x,b.x),clamp(x.y,a.y,b.y));} inline int2 min(const int2&a,const int2&b){return int2(min(a.x,b.x),min(a.y,b.y));} inline int2 max(const int2&a,const int2&b){return int2(max(a.x,b.x),max(a.y,b.y));}')
for n in (2,3,4):
    T=f'float{n}'; f=lambda e: f'return {T}('+','.join(e.replace('#',str(i)) for i in range(n))+');'; c='xyzw'
    for k in list(UN)+['fract','rsqrt','sign','radians','saturate']: o.append(f'inline {T} {k}(const {T}&a){{{f(f"{k}(a.d[#])")}}}')
    for k in ('pow','fmod','min','max','atan2'): o.append(f'inline {T} {k}(const {T}&a,const {T}&b){{{f(f"{k}(a.d[#],b.d[#])")}}}')
    for k in ('min','max'): o.append(f'inline {T} {k}(const {T}&a,float b){{{f(f"{k}(a.d[#],b)")}}} inline {T} {k}(float a,const {T}&b){{{f(f"{k}(a,b.d[#])")}}}')
    o.append(f'inline {T} step(const {T}&a,const {T}&b){{{f("step(a.d[#],b.d[#])")}}} inline {T} step(float a,const {T}&b){{{f("step(a,b.d[#])")}}}')
    o.append(f'inline {T} clamp(const {T}&x,const {T}&a,const {T}&b){{{f("clamp(x.d[#],a.d[#],b.d[#])")}}} inline {T} clamp(const {T}&x,float a,float b){{{f("clamp(x.d[#],a,b)")}}}')
    o.append(f'inline {T} mix(const {T}&a,const {T}&b,const {T}&t){{{f("mix(a.d[#],b.d[#],t.d[#])")}}} inline {T} mix(const {T}&a,const {T}&b,float t){{{f("mix(a.d[#],b.d[#],t)")}}}')
    o.append(f'inline {T} smoothstep(const {T}&a,const {T}&b,const {T}&t){{{f("smoothstep(a.d[#],b.d[#],t.d[#])")}}} inline {T} smoothstep(float a,float b,const {T}&t){{{f("smoothstep(a,b,t.d[#])")}}}')
    sel=','.join(f'(c.{c[i]}?b.d[{i}]:a.d[{i}])' for i in range(n)); o.append(f'inline {T} select(const {T}&a,const {T}&b,const bool{n}&c){{return {T}({sel});}} inline bool any(const bool{n}&c){{return '+'||'.join('c.'+c[i] for i in range(n))+f';}} inline bool all(const bool{n}&c){{return '+'&&'.join('c.'+c[i] for i in range(n))+';}')
    o.append(f'inline float dot(const {T}&a,const {T}&b){{return '+'+'.join(f'a.d[{i}]*b.d[{i}]' for i in range(n))+f';}} inline float length(const {T}&a){{return __builtin_sqrtf(dot(a,a));}} inline float distance(const {T}&a,const {T}&b){{return length(a-b);}} inline {T} normalize(const {T}&a){{return a/length(a);}}')
o.append('''inline float3 cross(const float3&a,const float3&b){return float3(a.y*b.z-a.z*b.y,a.z*b.x-a.x*b.z,a.x*b.y-a.y*b.x);}
namespace precise { using metal::tanh; using metal::pow; using metal::exp; using metal::log; using metal::sin; using metal::cos; using metal::sqrt; }
template<class T,class S> inline T as_type(S v){ T r; memcpy(&r,&v,4); return r; }
enum class access { sample, read, write, read_write };
enum class coord { normalized, pixel }; enum class address { clamp_to_edge, repeat, mirrored_repeat, clamp_to_zero };
enum class filter { nearest, linear }; enum class min_filter { nearest, linear }; enum class mag_filter { nearest, linear }; enum class mip_filter { none, nearest, linear };
struct sampler { coord co=coord::pixel; address ad=address::clamp_to_edge; bool lmin=false,lmag=false; mip_filter mp=mip_filter::none;
  constexpr void set(coord v){co=v;} constexpr void set(address v){ad=v;} constexpr void set(filter v){lmin=lmag=(v==filter::linear);} constexpr void set(min_filter v){lmin=(v==min_filter::linear);} constexpr void set(mag_filter v){lmag=(v==mag_filter::linear);} constexpr void set(mip_filter v){mp=v;}
  template<class... A> constexpr sampler(A... a){ (set(a),...); } };
struct level { float l; explicit level(float v):l(v){} };
struct Img { float* d; int w,h,c,n; Img* mips; };        // mips: n niveles seguidos (el 0 es este)
inline float4 px(const Img& m,int x,int y){ const float* p=m.d+(size_t(y)*m.w+x)*m.c; return float4(p[0],m.c>1?p[1]:0.0f,m.c>2?p[2]:0.0f,m.c>3?p[3]:1.0f); }
inline int wrapi(int i,int n,address a){ if(a==address::repeat){ i%=n; return i<0?i+n:i; } return i<0?0:(i>=n?n-1:i); }
inline float4 one(const Img& m,const sampler&s,float2 uv,bool lin){ float x=uv.x,y=uv.y; if(s.co==coord::normalized){ x*=m.w; y*=m.h; } if(!(x==x))x=0; if(!(y==y))y=0;
  if(!lin) return px(m,wrapi(int(__builtin_floorf(x)),m.w,s.ad),wrapi(int(__builtin_floorf(y)),m.h,s.ad));
  x-=0.5f;y-=0.5f; float fx=__builtin_floorf(x),fy=__builtin_floorf(y); int x0=int(fx),y0=int(fy); fx=x-fx;fy=y-fy; int a=wrapi(x0,m.w,s.ad),b=wrapi(x0+1,m.w,s.ad),c=wrapi(y0,m.h,s.ad),e=wrapi(y0+1,m.h,s.ad);
  return (px(m,a,c)*(1-fx)+px(m,b,c)*fx)*(1-fy)+(px(m,a,e)*(1-fx)+px(m,b,e)*fx)*fy; }
template<class T,access A=access::sample> struct texture2d { Img* m; texture2d(Img* p):m(p){}
  uint get_width() const { return uint(m->w); } uint get_height() const { return uint(m->h); } uint get_num_mip_levels() const { return uint(m->n); }
  float4 read(uint2 p) const { static_assert(A==access::read||A==access::sample||A==access::read_write,"read"); return px(*m,min(int(p.x),m->w-1),min(int(p.y),m->h-1)); }
  float4 sample(const sampler&s,float2 uv) const { static_assert(A==access::sample,"sample"); return one(*m,s,uv,s.lmag); }
  float4 sample(const sampler&s,float2 uv,level l) const { static_assert(A==access::sample,"sample"); float q=clamp(l.l,0.0f,float(m->n-1)); const Img* M=m->mips?m->mips:m; bool lin=q>0?s.lmin:s.lmag;
    if(s.mp==mip_filter::none) return one(*m,s,uv,lin); if(s.mp==mip_filter::nearest) return one(M[int(q+0.5f)],s,uv,lin);
    int a=int(q); float f=q-a; if(f<=0) return one(M[a],s,uv,lin); return one(M[a],s,uv,lin)*(1-f)+one(M[min(a+1,m->n-1)],s,uv,lin)*f; }
  void write(const float4&v,uint2 p) const { static_assert(A==access::write||A==access::read_write,"write"); if(int(p.x)<m->w&&int(p.y)<m->h){ float* q=m->d+(size_t(p.y)*m->w+p.x)*m->c; for(int i=0;i<m->c;i++) q[i]=v.d[i]; } }
};
// capas: para las pruebas basta con la primera imagen repetida
template<class T,access A=access::sample> struct texture2d_array { Img* m; texture2d_array(Img* p):m(p){}
  uint get_width() const { return uint(m->w); } uint get_height() const { return uint(m->h); } uint get_array_size() const { return 1; }
  float4 sample(const sampler&s,float2 uv,uint) const { return one(*m,s,uv,true); } float4 sample(const sampler&s,float2 uv,uint,level) const { return one(*m,s,uv,true); }
  float4 read(uint2 p,uint) const { return px(*m,min(int(p.x),m->w-1),min(int(p.y),m->h-1)); }
  void write(const float4&v,uint2 p,uint) const { if(int(p.x)<m->w&&int(p.y)<m->h){ float* q=m->d+(size_t(p.y)*m->w+p.x)*m->c; for(int i=0;i<m->c;i++) q[i]=v.d[i]; } }
};
// tabla de color N×N×N guardada como una imagen de N × (N·N)
template<class T,access A=access::sample> struct texture3d { Img* m; texture3d(Img* p):m(p){}
  uint get_width() const { return uint(m->w); } uint get_height() const { return uint(m->w); } uint get_depth() const { return uint(m->h/m->w); }
  float4 sample(const sampler&,float3 q) const { int N=m->w; if(m->h<N*N) return float4(q,1.0f); float f[3]; int a[3],b[3]; for(int i=0;i<3;i++){ float x=clamp(q.d[i]*N-0.5f,0.0f,float(N-1)); a[i]=int(x); b[i]=min(a[i]+1,N-1); f[i]=x-a[i]; }
    float4 o(0.0f); for(int k=0;k<8;k++){ int x=k&1?b[0]:a[0],y=k&2?b[1]:a[1],z=k&4?b[2]:a[2]; float w=(k&1?f[0]:1-f[0])*(k&2?f[1]:1-f[1])*(k&4?f[2]:1-f[2]); o+=px(*m,x,z*N+y)*w; } return o; }
  float4 sample(const sampler&s,float3 q,level) const { return sample(s,q); }
};
}''')
open(OUT + '/inc/metal_stdlib', 'w').write('\n'.join(o)+'\n')
