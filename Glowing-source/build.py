from pathlib import Path
import sys,zipfile
s=Path(__file__).resolve().parent.parent/'shaders'
z=zipfile.ZipFile(Path(__file__).with_name('Glowing-OF.zip'))
j=zipfile.ZipFile(sys.argv[1])
root='assets/minecraft/textures/'
import io,collections
from PIL import Image
def tex(f,k):return Image.open(io.BytesIO(f.read(k))).convert("RGBA")
import struct, re
remap={'entity/trident':'entity/trident/trident','entity/trident_riptide':'entity/trident/trident_riptide','entity/endermite':'entity/endermite/endermite','entity/enchanting_table_book':'entity/enchantment/enchanting_table_book','entity/signs/crimson':'block/crimson_sign','entity/signs/warped':'block/warped_sign','block/creaking_heart_active':'block/creaking_heart_awake','block/creaking_heart_top_active':'block/creaking_heart_top_awake'}
palset=sorted([Path(n).stem for n in j.namelist() if n.startswith(root+'palettes/trim/') and n.endswith('.png')],key=len,reverse=True)
keys={}
allowed={}
unlit=set()
trims=set()
extra=[(1,0),(0,1),(15,0),(0,15),(2,2),(13,14),(4,5),(9,3),(3,7),(6,12),(11,6),(15,15),(13,1),(8,8),(10,14),(1,10)]
def signature(code,x,y):
 for dx,dy in extra:
  v=px[(y//16*16+(y+dy)%16)*w+x//16*16+(x+dx)%16]
  code=((code^v)*16777619)&4294967295
 for u,v in [(4,4),(8,8),(11,11),(3,12)]:
  code=((code^px[(y//16*16+v)*w+x//16*16+u])*16777619)&4294967295
 return code
def rgba(c):return c[0]|c[1]<<8|c[2]<<16 if c[3] else 0
count=0
for fname in z.namelist():
 if not fname.startswith(root) or not fname.endswith('_e.png'):continue
 name=fname[len(root):-6]
 key=remap.get(name,name)
 pal={}
 if key.startswith('trims/'):
  p=next(x for x in palset if key.endswith('_'+x))
  key=key[:-len(p)-1]
  pal=dict(zip(tex(j,root+'palettes/trim_base.png').getdata(),tex(j,root+'palettes/trim/'+p+'.png').getdata()))
 base=root+key+'.png'
 if base not in j.namelist() and base not in z.namelist():print("missing",base);continue
 b=tex(j if base in j.namelist() else z,base)
 e=tex(z,fname)
 w,h=b.size
 if w%16 or h%16:print('size',name,b.size);continue
 count+=1
 px=[rgba(pal.get(c,c)) for c in b.getdata()]
 em=list(e.getdata())
 for y in range(h):
  for x in range(w):
   color=em[(y%e.height)*e.width+x%e.width]
   if not px[y*w+x] or (not color[3] and not key.startswith("entity/")):continue
   code=(x%16+16*(y%16))+1+(256 if key.startswith('block/target_') else 0)
   for dx,dy in [(0,0),(1,3),(7,8),(12,11)]:
    xx=x//16*16+(x+dx)%16
    yy=y//16*16+(y+dy)%16
    code=((code^px[yy*w+xx])*16777619)&4294967295
   code=((code^(code>>16))*2246822519)&4294967295
   if code:
    if not color[3]:
     unlit.add(signature(code,x,y))
     continue
    if key.startswith("trims/"):trims.add(signature(code,x,y))
    keys[code]=bytes(color)
    if key.startswith(("entity/","trims/","item/")):allowed[signature(code,x,y)]=code
conf=collections.Counter()
for n in j.namelist():
 if not n.startswith((root+'block/',root+'item/')) or not n.endswith('.png') or n[:-4]+'_e.png' in z.namelist():continue
 b=tex(j,n)
 if b.width!=16 or b.height%16:continue
 px=[rgba(c) for c in b.getdata()]
 for y in range(b.height):
  for x in range(16):
   if not px[y*16+x]:continue
   code=(x+16*(y%16))+1
   for dx,dy in [(0,0),(1,3),(7,8),(12,11)]:
    xx=(x+dx)%16
    yy=y//16*16+(y+dy)%16
    code=((code^px[yy*16+xx])*16777619)&4294967295
   code=((code^(code>>16))*2246822519)&4294967295
   if code in keys:conf[n[len(root):]]+=1;keys.pop(code)

print('Filtered shared keys:',sum(conf.values()))
print(count,len(keys))
lut=bytearray(2048*1024*4)
tries=0
for k,v in keys.items():
 for i in range(32):
  idx=((k+i*7919)&1048575)*8
  if lut[idx:idx+4]==bytes(4):
   lut[idx:idx+8]=struct.pack('<I',k)+v
   tries=max(tries,i+1)
   break
 else:raise ValueError(k)
print('probes',tries)
# Verify candidates against positive signatures, including trims and items.
guard=bytearray(524288*4)
for sig,code in sorted(allowed.items()):
 if code not in keys or (sig in unlit and sig not in trims):continue
 assert sig
 for i in range(12):
  idx=((sig+i*7919)&524287)*4
  if guard[idx:idx+4]==bytes(4):
   guard[idx:idx+4]=struct.pack('<I',sig)
   break
 else:raise ValueError(sig)
Image.frombytes("RGBA",(2048,1280),bytes(lut+guard)).save(s/'lib/glowing_lut.png')
