# SPDX-License-Identifier: CPAL-1.0
# The contents of this file are subject to the Common Public Attribution
# License Version 1.0 (the "License"); you may not use this file except in
# compliance with the License. You may obtain a copy of the License at
# https://opensource.org/license/CPAL-1.0. The License is based on the
# Mozilla Public License Version 1.1 but Sections 14 and 15 have been added
# to cover use of software over a computer network and provide for limited
# attribution for the Original Developer. In addition, Exhibit A has been
# modified to be consistent with Exhibit B.
# Software distributed under the License is distributed on an "AS IS" basis,
# WITHOUT WARRANTY OF ANY KIND, either express or implied. See the License
# for the specific language governing rights and limitations under the
# License.
# The Original Code is Kinetic for the TI-99/4A and F18A.
# The Initial Developer of the Original Code is hexbus. All portions of the
# code written by hexbus are Copyright (c) 2026 GitHub.com/hexbus. All Rights
# Reserved.
#
"""Run py build.py to assemble a non-inverted TI cartridge."""
import json,struct,os,subprocess,shutil,sys,textwrap,tempfile
from pathlib import Path
import art
base=Path(__file__).resolve().parent
# Accept an explicit xas99.py, a PATH install or a sibling xdt99 checkout.
xas=os.environ.get('XAS99') or shutil.which('xas99.py')
if xas:
 xas=Path(xas).expanduser().resolve()
else:
 xas=next((d/'xdt99/xas99.py' for d in base.parents if (d/'xdt99/xas99.py').is_file()),None)
if xas is None or not xas.is_file():
 raise SystemExit('Set XAS99 to the full path of xas99.py from xdt99.')
os.chdir(base)
# The released ZIP keeps the editable maps and assembly beside Build.
bundle=not (base/'asm').is_dir()
maps=base.parent/'Maps' if bundle else base
originals=base.parent/'Source' if bundle else base/'asm'
out=base/'Output' if bundle else base.parents[1]/'output/kinetic-150'
out.mkdir(parents=True,exist_ok=True)
source=out/'Source'
source.mkdir(exist_ok=True)
notice=Path('NOTICE.txt').read_text(encoding='ascii').splitlines()
header=''.join('* '+line+'\n' for line in notice)+'*\n'
license_path=(base.parent/'LICENSE.txt') if bundle else base/'LICENSE'
license_text=license_path.read_text(encoding='utf-8')
credit='(c) 2026 GitHub.com/hexbus'
assert 'Attribution Copyright Notice: '+credit+'\n' in license_text
assert 'Display of Attribution Information is required in Larger Works' in license_text
assert credit in Path('art.py').read_text(encoding='utf-8')
shutil.copyfile(license_path,out/'LICENSE.txt')
# Display/Variable 80 requires short ASCII records. Preserve the legal text.
plain=license_text.translate(str.maketrans({'\u201c':'"', '\u201d':'"', '\u2019':"'"}))
records=[r for l in plain.splitlines() for r in (textwrap.wrap(l,78,break_on_hyphens=False) or [' '])]
assert ' '.join(' '.join(records).split())==' '.join(plain.split())
(out/'LICENSE.dv80').write_text('\n'.join(records)+'\n',encoding='ascii')
for file in originals.glob('*.asm'):
 if not file.read_text(encoding='ascii').startswith(header):
  raise ValueError(f'Missing Exhibit A in {file.name}')
 shutil.copyfile(file,source/file.name)

def data_file(stem, raw=None, folder=source):
 """Generate TI DATA statements, at most eight words per source record."""
 standalone=raw is not None
 if not standalone:raw=(out/(stem+'.bin')).read_bytes()
 rows=['* '+stem.title()+' data. Included from the game source on DSK3.']
 if standalone:
  rows=['* '+stem.title()+' cartridge data. Assemble separately.','       AORG >6040']
 for i in range(0,len(raw),16):
  words=struct.iter_unpack('>H',raw[i:i+16])
  rows.append('       DATA '+','.join(f'>{w:04X}' for w, in words))
 if standalone:rows.append('       END')
 (folder/(stem.title()+'.asm')).write_text(header+'\n'.join(rows)+'\n')

def assemble(stem):
 # Strict TI syntax, R symbols, no F18A-specific assembler extension.
 # TI filenames are case insensitive. Use uppercase aliases for COPY
 # so the same sources also assemble on case-sensitive filesystems.
 with tempfile.TemporaryDirectory(dir=out) as work:
  for file in source.glob('*.asm'):
   shutil.copyfile(file,Path(work)/file.name.upper())
  subprocess.run([sys.executable,xas,'-s','-R','-b',stem.upper()+'.ASM',
                  '-L',out/(stem+'.lst'),'-o',out/(stem+'.bin')],
                 cwd=work,check=True)
 return (out/(stem+'.bin')).read_bytes()
def room(r,i):
 pages=[r[key] for key in ('map','next','last') if key in r]
 if 'last' in r:
  assert len(pages)==3 and 5<=r['tiles']<=12 and len(r['hint'])<=26
  assert pages[0][5][14]==pages[1][5][14]=='P'
  assert pages[1][5][1]==pages[2][5][1]=='Q'
 for rows in pages:
  assert len(rows)==11 and all(len(line)==16 for line in rows)
  assert all(c in '#%=|' for j,c in enumerate(''.join(rows)) if j//16 in (0,10) or j%16 in (0,15))
 s=''.join(''.join(rows) for rows in pages)
 ids={'.':0,'@':0,'~':3,'O':4,'-':5,'i':6,'#':16,'%':17,'=':18,'|':19,'G':20,'B':21,'X':23,'a':24,'b':25,'c':26,'/':33,'M':34,'E':35,'T':36,'*':38,'>':11,'<':2,':':14,'P':15,'Q':15,'A':39,'S':40,'W':4,'K':45,'&':0,'Y':46,'Z':47,'H':4,'+':14}
 # The same cracked art serves both timed ice (:) and single-use floor (x).
 # Only timed ice supplies a list of addresses to repair.
 spot={None:0,'square':1,'cross':2}[r.get('spotlight')]
 if spot:
  assert r.get('fog') and 'x' in s and not set(':&+z')&set(s)
  ids['x']=14
 else:assert 'x' not in s
 if r['tiles']==14:
  ids.update({'!':88,'U':93,'o':94,'g':96})
  assert set(s)<=set('.@~GabcX#%=|!Uogx')
  assert s.count('g')==s.count('o')<=4 and ('G' in s)==('o' in s)
  assert len(pages)==1 and len(r['name'])<=11 and s.count('!')<=112
 elif r['tiles']==13:
  ids.update(zip('>v<^-LDOqptunHI1234r',range(68,88)))
  assert set(s)<=set('.@~GabcX#%=|>v<^-LDOptnr')
  assert len(r['name'])<=10 and s.count('p')==s.count('t')<=1
  assert s.count('-')+s.count('L')==s.count('n')<=6
  assert ('G' in s)==bool(s.count('O')+s.count('t'))
  assert s.count('D')>=s.count('O')
 elif r['tiles']>=5:
  ids.update(zip('$Lhr!>v<^UVuwsjlodFz',range(48,68)))
  assert len(r.get('hud',r['name']))<=13 and not set('WOA*BET&')&set(s)
  assert ('G' in s)==('o' in s or 'd' in s)
  assert s.count('$')<=9
  if 'J' in s:
   # Four lights behind a wall. They share the lit switch art, so the
   # marble must never be able to touch one and toggle a neighbor.
   assert 'G' not in s and r['tiles']==5
   for j,c in enumerate(s):
    if c=='J':assert all(s[j+k] in '#%=|J' for k in (-16,-1,1,16))
   ids['J']=65
 assert s.count('@')==1 and s.index('@')<176
 for c in ('XG' if r['tiles']==13 else 'XGEOTB*AS&H'):assert s.count(c)<=1
 assert s.count('P')==s.count('Q')
 if len(pages)>1:assert s.count('P')==len(pages)-1
 else:assert s.count('P')<=1
 for c,d in ['AS','ET','BO']:
  if r['tiles']!=13:assert s.count(c)==s.count(d)
 if len(pages)>1:assert s.index('P')<176<=s.index('Q') and not set('~XAG:MWB*')&set(s)
 assert len(set('OHW')&set(s))<=1
 if r['tiles']<=4 and set('K&YZH+')&set(s):
  assert r['tiles']==4 and not set('W:BO*PAE')&set(s)
 if set('YZH+')&set(s):assert '&' in s
 if set('+H')&set(s):assert 'G' in s and not ('+' in s and 'H' in s)
 if 'A' in s:assert '*' not in s
 if '*' in s and 'G' in s and not ('B' in s or 'E' in s):ids['*']=41
 for c in 'abc':assert s.count(c) in (0,2)
 need=sum(s.count(c)//2 for c in 'abc')
 assert need and (('G' not in s) or any(c in s for c in 'EBA*H+odtO'))
 def ptr(c):return 0x3800+2*s.index(c) if c in s else 0
 def pos(c):
  if c not in s:return (0,0)
  y,x=divmod(s.index(c)%176,16)
  return ((x*16+8)*128,(y*16+8)*128)
 data=bytearray()
 for j,c in enumerate(s):
  n=ids[c]
  if c=='.':
   shade=int(s[j-1] in '#%=|')+2*int(s[j-16] in '#%=|')
   n=7+shade if shade else (1 if j%7==0 and r['tiles']<11 else 0)
  data+=struct.pack('>H',n)
 secondary=data[352:]
 data=data[:352]
 data+=art.text(f'{i:3}  '+r.get('hud',r['name']).ljust(17)+'PAIRS 0/'+str(need))
 data+=art.text(' MAGNET REVERSED   MATCH CORES' if ids['*']==41 else ' MATCH CORES WITH THE SAME MARK')
 data+=struct.pack('>8H',*pos('@'),need,ptr('G'),ptr('X'),ptr('E'),*pos('A' if 'A' in s else '*'))
 # Tile 44 is the blue door in the early art and a lamp in later sets.
 # Use a spiral for those sets. Keep the original two-screen flag in room 2.
 page_mode=3 if len(pages)==3 else (1 if r['tiles']<=4 else 2) if len(pages)==2 else 0
 data+=struct.pack('>8H',*pos('P'),*pos('Q'),ptr('A'),page_mode,s.count(':'),2 if '&' in s else int('W' in s))
 hint=' '+r['hint']
 if len(pages)==3:hint=hint.ljust(28)+'1/3'
 data+=art.text(hint)
 bridges=[0x3800+j*2 for j,c in enumerate(s) if c==':']
 assert len(bridges)<=16
 if '&' in s:
  data+=struct.pack('>16H',*pos('&'),*pos('&'),s.count('+'),ptr('H'),*([0]*10))
 else:data+=struct.pack('>16H',*(bridges+[0]*(16-len(bridges))))
 if r['tiles']==13:
  data[480:484]=struct.pack('>HH',ptr('p'),s.count('t')+s.count('O'))
 if r.get('fog'):
  assert len(bridges)<15 and '&' not in s
  # >1F50 starts the three-page light map. Leave room for 24 panel pointers.
  if r['tiles']==14:assert s.count('!')<=24 and ('g' not in s or spot)
  data[-4:]=struct.pack('>H',spot)+b'LT'
 assert len(data)==512
 return data+secondary
rooms=json.loads((maps/'rooms.json').read_text())+json.loads((maps/'bonus.json').read_text())+json.loads((maps/'rift.json').read_text())+json.loads((maps/'arcturus.json').read_text())+json.loads((maps/'noelle.json').read_text())+json.loads((maps/'riker.json').read_text())
# The signal lock uses the ordinary direction tiles on the active board.
[signal_level]=[i for i,r in enumerate(rooms) if r.get('signal')]
assert rooms[signal_level]['tiles']==12
messages=['INCOMING SIGNAL','REPEAT IT   FIRE TO REPLAY','SIGNAL ACCEPTED',rooms[signal_level]['name']]
(out/'radio.bin').write_bytes(b''.join(art.text(s.center(32)) for s in messages))
# A separate PSG coda after the regular success cue. PLAY reads one
# packet per vblank. Stagger the three voices, then let the chord ring.
def coda():
 notes=[(330,494,165),(392,494,196),(494,587,196),(659,494,220),
        (587,440,147),(494,392,165),(440,330,220),(392,294,196),
        (494,370,185),(587,440,147),(740,494,196),(784,587,196)]
 song=bytearray()
 for i,chord in enumerate(notes):
  duration=64 if i==len(notes)-1 else 14 if i<8 else 18
  for t in range(duration):
   data=[]
   for ch,hz in enumerate(chord):
    latch=0x80+32*ch
    if t==2*ch:
     period=round(3579545/(32*hz))
     data.extend([latch+(period&15),period>>4,latch+16+3+ch*2])
    elif t==duration-1:data.append(latch+31)
    elif t in (7,11,17,25,34,44,54):
     data.append(latch+16+min(14,5+ch*2+t//6))
   song.extend([len(data),*data])
 song.append(255)
 if len(song)%2:song.append(0)
 return song
(out/'coda.bin').write_bytes(coda())
(out/'debug.bin').write_bytes(art.text('GPU 0000  X 0000  Y 0000  H 0000'))
(out/'ready.bin').write_bytes(art.text(' EXIT ONLINE    ROLL TO GREEN >'))
(out/'clear.bin').write_bytes(art.text('       CHAMBER COMPLETE !'))
subprocess.run(['node','sound.cjs',str(out/'sound.bin')],check=True)
(out/'anim.bin').write_bytes(art.animation())
for name in ['debug','ready','clear','sound','radio','coda']:data_file(name)
gpu=assemble('gpu')
# During startup board RAM temporarily holds animation frames. The GPU
# moves them to GRAM before the host writes the upper code and room.
low_size=0x3800-0x2400
high_offset=0x3e20-0x2400
if any(gpu[low_size:high_offset]) or not high_offset<len(gpu)<=0x4000-0x2400:
 raise ValueError('GPU code overlaps the room data or extends past VRAM')
startup=gpu[:low_size]+(out/'anim.bin').read_bytes()
high=gpu[high_offset:]
assert len(startup)<=0x4000-0x2400
# Fit 15 room records in each 8K bank after the common startup stub.
def words(name,values):
 return ''.join((name if i==0 else '      ')+' data '+','.join('>'+format(x,'04x') for x in values[i:i+8])+'\n' for i in range(0,len(values),8))
assert len(rooms)==150 and all(r['tiles'] in range(1,15) for r in rooms)
records=[room(r,i+1) for i,r in enumerate(rooms)]
packed=[bytearray()]
banks=[];offsets=[]
for number,data in enumerate(records,1):
 # Each challenge set starts in its own editable bank.
 if number in (121,131,141) or len(packed[-1])+len(data)>8128:packed.append(bytearray())
 # Banks 24 and 25 are tile sets. Continue the room records at 26.
 bank=15+len(packed)
 if bank>=24:bank+=2
 banks.append(0x6000+2*bank)
 offsets.append(0x6040+len(packed[-1]))
 packed[-1]+=data
assert len(packed)==12
theme_banks=[None,1,2,*range(6,16),24,25]
directory=words('levels',[0x6000+2*theme_banks[r['tiles']] for r in rooms])
directory+=words('banks',banks)+words('offset',offsets)+words('pages',[len(d)-512 for d in records])
(source/'Levels.asm').write_text(header+(f'highsz equ {len(high)}\ngpusiz equ {len(startup)}\nnrooms equ {len(rooms)}\nsiglvl equ {signal_level}\nfinart equ >{0x6040+1536+32*len(rooms):04x}\n'+directory).upper())
(out/'warn.bin').write_bytes(art.text('         F18A REQUIRED'))
# The stock VDP uses one bit per pixel. Merge all three F18A planes
# so the darker bottom rows of the shaded letters survive the conversion.
theme1=art.tiles(1)
stock_font=bytes(a|b|c for a,b,c in zip(theme1[:512],theme1[2048:2560],theme1[4096:4608]))
(out/'font.bin').write_bytes(stock_font)
for name in ['warn','font']:data_file(name)
host=assemble('host')
assert len(host)<=8192
print('Host / shared GPU low / high bytes',len(host),len(gpu[:low_size].rstrip(bytes(1))),len(high))
splash,menus=art.intro(rooms)
# Banks 28 and 29 go on the source disk to keep Assets3 under 360K.
# Bank 3 is built from the GPU object and the animation data on DSK3.
data_file('anim',(out/'anim.bin').read_bytes())
volumes=[out/('Assets'+str(i)) for i in range(1,4)]
for volume in volumes:volume.mkdir(exist_ok=True)
banks=[host.ljust(8192,b'\0')]
for chunk in [theme1,art.tiles(2),startup+high,splash,menus,*map(art.tiles,range(3,13))]+packed[:8]+[art.tiles(13),art.tiles(14)]+packed[8:]:
 assert len(chunk)<=8128
 bank=len(banks)
 if bank!=3:
  disk=min(2,(bank-1-int(bank>3))//8)
  data_file(f'Bank{bank:02}',chunk,source if bank>=28 else volumes[disk])
 banks.append(host[:64]+bytes(chunk).ljust(8128,b'\0'))
while len(banks)&(len(banks)-1):banks.append(banks[0])
rom=b''.join(banks)
if len(rom)>=512*1024:raise ValueError('Compact Kinetic must remain strictly under 512 KiB')
(out/'KINETIC8.bin').write_bytes(rom)
print('Built',len(banks),'banks')

