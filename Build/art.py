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
"""Procedural pixel art for the F18A. The output is native three-plane tile data."""
from PIL import Image,ImageDraw
import math,struct
from pathlib import Path

pal=[
 '001 112 223 334 456 578 8ab bdd', # deck
 '001 112 323 633 a54 d85 fb6 fdc', # brass
 '001 112 123 245 357 58a 9df eff', # metal
 '001 201 511 922 e42 f82 fd5 ffc', # amber
 '001 012 034 067 09a 0de 8ff eff', # cyan
 '001 102 314 628 a4b e6e fbf fef', # violet
 '001 011 032 064 1a6 4e8 afb eff', # green
 '001 001 112 235 468 7bd bef fff'  # ball
]
def palette(theme):
 p=pal.copy()
 if theme>=5:
  # Deep deck, trim and stone ramps, one set per district.
  p[0],p[2]=[
   ('001 112 123 234 356 689 9bd eff','001 210 431 752 a74 d96 fc8 ffd'),
   ('100 211 322 433 654 986 cb9 fed','100 201 422 732 b43 d64 fa7 fdc'),
   ('001 011 022 133 255 599 8cc dff','001 112 224 346 46a 69d 9cf eff'),
   ('001 102 213 324 546 778 aab fdf','001 210 431 642 975 c96 fcb ffe'),
   ('001 012 123 124 246 568 89b def','001 102 213 436 758 a7c daf fef'),
   ('001 011 121 232 353 586 9b8 dfc','001 112 233 455 687 8ba bdc eff'),
   ('001 111 222 334 455 678 9ac eef','001 012 034 057 089 2bc 8ef eff'),
   ('001 101 212 323 545 967 b9b fef','001 310 520 831 b52 e84 fb6 ffe'),
   ('001 101 213 324 446 779 abc eef','001 012 024 046 079 2bc 8ee eff')][0 if theme==13 else 8 if theme==14 else theme-5]
 if theme==4:
  p[:3]=['001 101 212 323 545 856 b88 fed','001 112 123 245 478 6ab aee eff','001 210 421 742 a63 c85 fb7 fed']
 if theme==3:
  p[:3]=['001 012 023 134 255 487 8cb bfd','001 210 431 653 984 ca6 ed9 ffb','001 021 042 074 298 5ca 9fe eff']
 if theme==2:
  p[:3]=['001 102 213 224 335 547 76a 98c','001 103 215 338 45b 78e aaf eef','001 013 025 057 28a 6cd aff eff']
 return b''.join(struct.pack('>H',int(c,16)) for s in p for c in s.split())
chars,digits=Path(__file__).with_name('glyphs.txt').read_text().splitlines()
font={k:bytes.fromhex(v) for k,v in zip('ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789',(chars+' '+digits).split())}
font.update({' ':bytes(7),'-':bytes([0,0,0,31,0,0,0]),'/':bytes([1,2,2,4,8,8,16]),'.':bytes([0]*5+[6,6]),':':bytes([0,6,6,0,6,6,0]),'>':bytes([0,8,4,2,4,8,0]),'+':bytes([0,4,4,31,4,4,0]),'!':bytes([4,4,4,4,4,0,4])})
def text(s):
 assert len(s)<=32 and set(s)<=font.keys(),s
 return bytes(ord(c)-32 for c in s.ljust(32))
def glyph(ch,charset=font):
 im=Image.new('L',(8,8))
 for j,r in enumerate(charset[ch]):
  for i in range(5):
   if r&(16>>i):im.putpixel((1+i,j),7 if j<5 else 6)
 return im
def block(im,x,y):
 return im.crop((x,y,x+8,y+8))
def planes(images,size):
 out=bytearray(size*3)
 for i,im in enumerate(images):
  for y in range(8):
   for x in range(8):
    c=im.getpixel((x,y))
    for bit in range(3):
     if c&(1<<bit):out[bit*size+i*8+y]|=128>>x
 return out
def orb(frame):
 im=Image.new('L',(16,16));d=ImageDraw.Draw(im)
 d.ellipse((3,6,15,15),1)
 for y in range(14):
  for x in range(14):
   a,b=x-6.5,y-6.5
   r=math.hypot(a,b)
   if r>6.85:continue
   c=1
   if r<6.3:
    c=2 if b<2 else 1
    if b<-1.6-.065*a*a:c=4 if a<2 else 3
    if r>5.1:c=5 if a+b<0 else 3
    if 3.8<b<5.2 and abs(a)<3:c=4
    if (x-4)**2+(y-3.8)**2<4:c=7
    if (x-6)**2+(y-4)**2<2:c=6
    if (a-3.7*math.cos(frame*math.pi/4))**2+(b-3.6*math.sin(frame*math.pi/4))**2<1.9:c=6
   im.putpixel((x+1,y+1),c)
 return im
def sprite_data(theme=1):
 sprites=[orb(i) for i in range(8)]
 for i in range(8):
  im=Image.new('L',(16,16));d=ImageDraw.Draw(im)
  if i<4:
   r=4-i
   d.line((7-r,7,7+r,7),6);d.line((7,7-r,7,7+r),6);d.point((7,7),7)
  elif i==6:
   for x in (0,15):
    for y in (0,15):
     d.line((x,abs(y-3),x,y,abs(x-3),y),7)
  elif i<6:
   r=i-1;d.ellipse((7-r,7-r,7+r,7+r),outline=6)
  elif theme==14:
   d.ellipse((3,3,12,12),1);d.ellipse((3,3,11,11),3);d.ellipse((4,3,10,9),5)
   d.ellipse((5,4,8,6),6);d.point((6,4),7);d.line((8,10,10,9),4)
  else:d.ellipse((5,5,9,9),5)
  sprites.append(im)
 return planes([block(im,x,y) for im in sprites for x in (0,8) for y in (0,8)],512)

def tile(n,theme,phase=0):
 im=Image.new('L',(16,16),3);d=ImageDraw.Draw(im)
 def box(a,b,c,e,f): d.rectangle((a,b,c,e),f)
 def line(p,c):d.line(p,c)
 def rim(x,y,w,h,hi,mid,lo):
  box(x,y,x+w-1,y+h-1,lo);box(x,y,x+w-2,y+h-2,hi);box(x+1,y+1,x+w-2,y+h-2,mid)
 def bolt(x,y):
  box(x,y,x+1,y+1,1);d.point((x,y),6)
 def disk(r,c):d.ellipse((7-r,7-r,8+r,8+r),c)
 def deck():
  rim(0,0,16,16,4,3,2)
  line((0,0,0,15),3);d.point((1,1),5)
  for x,y in [(4,12),(9,7),(10,6),(3,3),(12,1)]:d.point((x,y),4 if theme==1 else 2)
 deck();p=0
 if n in (8,10):box(0,0,2,14,2);box(0,0,0,14,1)
 if n in (9,10):box(0,0,14,2,2);box(0,0,14,0,1)
 if n==1:
  for x,y in [(2,2),(12,12)]:bolt(x,y)
  line((2,13,13,2),2);line((4,13,13,4),4)
 if n==2:
  for y in range(3,14,3):rim(2,y,12,3,2,1,4)
 if n==3:
  p=[3,5,4,4][(theme-1)%4]
  rim(0,0,16,16,2,0,4);line((1,1,14,1),1);line((1,1,1,14),1)
  for i in range(6):
   x=2+(i*7)%12;y=2+(i*5+phase*3)%12
   d.point((x,y),[3,5,2,4,2,1][i])
  line((3,13,12,13),2)
 if n==11 or (n==2 and theme==3):
  p=4;rim(0,0,16,16,3,1,2)
  for x in [2,8]:
   for dx in (0,1):line((x+dx,3,x+4+dx,7,x+dx,12),5+dx)
  if n==2:im=im.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
 if n==14:
  p=2;rim(0,0,16,16,7,5,3)
  line((1,0,7,4,4,7,9,9,8,15),2);line((4,7,11,6,14,1),3)
  line((1,1,6,4,3,7),7);line((9,10,12,13,15,13),7)
 if n==15:
  p=5;box(0,0,15,15,1);disk(7,3);disk(6,5);disk(5,1)
  for i in range(2):
   for j in range(24):
    a=j*0.126+i*math.pi
    d.point((round(7.5+(2+j*.15)*math.cos(a)),round(7.5+(2+j*.15)*math.sin(a))),6 if j>10 else 4)
  disk(1,0)
 if n in (4,22):
  p=6;rim(0,0,16,16,5,1,2);disk(6,3);disk(5,1);disk(4,6 if n==22 else 3);disk(3,2)
  if n==4:box(6,6,9,9,6)
  else:line((4,8,7,11,12,5),7)
 if n==5:
  p=1
  for y in [2,11]:rim(0,y,16,3,6,3,1)
  for x in [2,7]:line((x,5,x+3,7,x,10),6)
 if n==6:
  p=2;rim(0,0,16,16,6,5,4);line((0,11,11,0),6);line((6,13,13,6),6);line((7,9,9,7),7)
 if n in (7,23):
  p=6 if n==7 else 3;rim(0,0,16,16,5,1,2);disk(6,5);disk(5,1);disk(4,3);disk(3,1)
  if n==7:line((5,7,10,7,8,5,10,7,8,9),7);line((5,8,9,8),7)
  else:d.arc((5,4,10,10),180,360,7);box(5,7,10,10,6);box(7,8,8,9,2)
 if n in (12,13):
  p=3;box(0,0,15,15,1);box(0,4,15,11,2);box(0,6,15,9,4);box(0,7,15,8,7)
  box(phase*4,6,phase*4+2,9,6);box(0,7,15,8,7)
  if n==13:im=im.transpose(Image.Transpose.TRANSPOSE)
 if n in (16,17,18,19):
  p=2 if n<18 else 1
  box(0,0,15,15,0);rim(0,0,15,15,5,3,1);rim(1,1,13,12,6,4,2)
  line((2,2,12,2),5);line((2,3,2,10),5);line((0,0,7,0),7)
  if n==16:
   for i in range(3):
    line((3+i,10,10,3+i),5 if i==0 else 4)
   if theme==2:
    d.polygon([(2,10),(10,2),(11,6),(8,10)],3)
    line((3,10,10,3),6);line((5,10,11,4),5)
   else:
    line((3,9,10,9),3);line((3,10,10,10),5)
    for x in (3,10):bolt(x,3)
  if n==17:
   disk(6,5);disk(5,1)
   for i in range(4):
    angle=(phase+i*4)*math.pi/8
    x,y=[round(7.5+4.5*v) for v in (math.cos(angle),math.sin(angle))]
    line((7,7,x,y),4);line((8,8,x,y),5)
   disk(1,2);disk(0,7)
  if n==18:
   for i,x in enumerate((2,6,10)):
    rim(x,2,3,10,2,1,5)
    y=3+((phase-i)%4)*2
    box(x+1,y,x+1,y+1,6)
  if n==19:
   box(0,2,15,12,1)
   for y,c in enumerate([3,6,7,5,4,4,3,2]):line((0,3+y,15,3+y),c)
   for x in (0,12):rim(x,2,4,11,6,3,1)
 if n==20:
  p=3;box(0,0,15,15,1)
  for x in range(-16,17,6):d.line((x,0,x+15,15),5,3)
  for y in [0,12]:rim(0,y,16,4,6,3,1)
 if n==21:
  p=1;box(0,0,15,15,0);rim(0,0,15,15,7,5,2);rim(2,2,11,11,2,3,6)
  for a in [0,1]:
   line((2,2+a,12,12+a),6-a);line((2,12-a,12,2-a),6-a)
  for x in [1,12]:
   for y in [1,12]:bolt(x,y)
 if 24<=n<=32:
  p=1 if n<27 else [3,4,5][(n-27)%3]
  box(0,0,15,15,0);rim(0,0,15,15,6,4,1);rim(1,1,13,13,5,3,2)
  disk(6,1);disk(5,4 if n<30 else 6);disk(4,2);disk(3,1)
  if n<27:
   line((5,6,6,5,9,5,10,6,10,7,8,8),7);d.point((8,10),7);d.point((7,10),6)
  elif (n-27)%3==0:d.polygon([(7,4),(11,7),(8,11),(4,8)],6);box(7,6,8,8,7)
  elif (n-27)%3==1:disk(3,6);disk(1,1)
  else:d.polygon([(7,4),(11,10),(4,10)],7)
  if n>=30:
   for x,y in [(1,1),(12,1),(1,12),(12,12)]:box(x,y,x+1,y+1,7)
 if n in (33,34):
  p=4;rim(0,0,16,16,5,2,1);disk(6,3);disk(5,1)
  for i,c in enumerate([4,7,7,5]):line((1,12+i,12,1+i),c)
  if n==34:im=im.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
 if n in (35,36,37):
  p=6 if n==37 else 3;rim(0,0,16,16,6,3,1);rim(2,2,12,12,1,2,4)
  if n==35:
   box(6,5,15,10,4);box(6,7,15,8,7)
   for x in [2,5]:box(x,3,x+1,12,6)
  else:
   disk(5,6);disk(4,1);disk(2,7 if n==37 else 4);disk(1,7)
 if n==43:
  p=6;rim(0,0,16,16,4,1,3)
  for i in range(3):
   line((1+i,3+3*i,5+i,4+3*i,7,7+i),7)
   line((14-i,3+3*i,10-i,4+3*i,8,7+i),7)
  box(7,6,8,11,5)
 if n==44:
  p=4;rim(0,0,16,16,6,1,4);rim(2,1,12,15,5,2,3)
  box(4,4,11,15,0);line((5,8,10,8,8,6,10,8,8,10),7)
 if n==39:
  p=1;rim(0,0,16,16,6,2,1);disk(6,1);disk(5,5);disk(4,3);disk(2,7);disk(1,2)
 if n==40:
  p=6;rim(0,0,16,16,5,2,1)
  for x in [2,9]:
   d.ellipse((x,9,x+4,13),outline=6)
  for x in [3,12]:line((x,2,15-x,10),7)
 if n in (41,42):
  p=5 if n==41 else 6;rim(0,0,16,16,4,2,1);disk(6,6);disk(5,1)
  box(4,7,11,8,7)
  if n==41:box(7,4,8,11,7)
 if n==38:
  p=5;rim(0,0,16,16,5,1,2);disk(6,4);disk(5,1);disk(3,5);disk(2,2);disk(0,7)
 if theme>=4:
  if n==22:
   p=2
   for y in (0,4,8,12):
    rim(0,y,16,4,6,4,1);box(1,y+1,1,y+1,2);box(14,y+1,14,y+1,2)
  if n==45:
   p=2;rim(0,0,16,16,7,4,1);rim(2,2,12,12,2,3,5)
   for x in (4,8,12):line((x,3,x,12),2)
   for offset,c in ((1,1),(0,6),(-1,5)):
    line((3,12+offset,12,3+offset),c)
   for x in (1,13):
    for y in (1,13):bolt(x,y)
  if n in (46,47):
   p=3 if n==46 else 4
   rim(0,0,16,16,6,1,3);rim(2,2,12,12,3,2,4)
   for x in (4,8):
    line((x,4,x+3,7,x+3,8,x,11),7)
    line((x-1,4,x+2,7,x+2,8,x-1,11),5)
   if n==46:im=im.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
  if n in (14,43,44):
   p={14:1,43:3,44:4}[n]
   rim(0,0,16,16,4,2 if n==14 else 5,1)
   if n==14:disk(4,1);disk(3,4);disk(2,7)
   else:
    line((2,10,10,2),6);line((4,13,13,4),6);disk(2,3);disk(1,7)
 if theme>=5:
  d=ImageDraw.Draw(im)
  if n in (0,1,8,9,10):
   if theme in (5,8,12):
    for x,y in ((2,2),(13,13),(2,13),(13,2)):d.point((x,y),5)
   if theme in (6,10):
    for y in (4,10):line((0,y,14,y),2)
    for x,y in ((4,0),(10,5),(6,11)):line((x,y,x,y+3),2)
   if theme in (7,9,11):
    line((1,4,4,1),4);line((10,14,14,10),2)
  if n==1 and theme>=11:
   p=4;box(0,0,15,15,0);disk(6,2);disk(4,3)
   d.polygon([(7,0),(9,5),(15,7),(9,9),(7,15),(5,9),(0,7),(5,5)],6)
   disk(2,7)
  if n==4:
   p=3;box(0,0,15,15,0);disk(6,1);disk(5,5);disk(4,7);disk(3,4)
   line((7,5,7,10,8,10,8,5),7);line((4,3,6,2),7)
  if n==5:
   p=3;rim(0,0,16,16,6,3,1);rim(2,2,12,12,4,1,2)
   d.arc((5,3,10,10),180,360,7);box(4,7,11,12,6);box(7,8,8,10,2)
  if n==21:
   p=4;box(0,0,15,15,0);d.line((12,3,3,12),4,3);line((12,3,3,12),6)
   d.polygon([(2,4),(5,1),(12,8),(9,11)],6);line((2,4,5,1,12,8),7);line((3,5,9,11),3)
  if n==33:
   p=2;rim(0,0,16,16,6,4,1);line((1,5,14,5),2);line((1,10,14,10),2)
   line((9,0,6,5,9,8,5,14),0);line((7,7,3,8,1,10),1);line((10,0,7,5),7)
  if n==34:
   p=3;rim(0,0,16,16,5,2,1);disk(5,0);d.arc((4,5,11,12),165,270,6)
   line((9,4,11,2,13,3),6);line((12,0,12,5),7);line((10,2,14,2),7)
  if n in (11,35,2,36):
   p=4;rim(0,0,16,16,4,1,2);box(2,6,9,9,5)
   d.polygon([(8,2),(13,7),(13,8),(8,13)],6);line((8,3,12,7),7)
   im=im.rotate(-90*[11,35,2,36].index(n))
  if n in (37,38,39,40):
   p=1;box(0,0,15,15,0);rim(0,4,16,8,7,4,1);line((0,6,15,6),6)
   if n in (37,38):disk(7,2);disk(6,6);disk(4,1);disk(2,5);line((6,7,9,7),7)
   else:
    for x in (3,11):bolt(x,7)
   if n in (38,40):im=im.rotate(90)
  if n in (41,47):
   p=5 if n==41 else 4;rim(0,0,16,16,6,3,1);disk(6,1);disk(4,4)
   if n==41:line((5,6,7,4,10,7,8,7,6,10,5,10),7);box(6,9,9,11,7)
   else:line((3,6,11,6,9,4),7);line((12,9,4,9,6,11),7)
  if n in (42,43):
   p=5;box(0,0,15,15,1)
   for x in (0,12):rim(x,0,4,16,6,3,2)
   if n==42:
    for y in (2,7,12):rim(2,y,12,3,6,4,2)
   else:
    for y in (3,7,11):box(7,y,8,y,4)
  if n in (44,46):
   p=6;rim(0,0,16,16,5,2,1);disk(6,1);disk(5,4);disk(4,7 if n==46 else 2)
   if n==44:disk(1,4)
 if theme==13:
  d=ImageDraw.Draw(im)
  if n in (11,35,2,36):
   p=2;rim(0,0,16,16,5,3,1)
   for x in range(2,14,2):box(x,2,x+1,13,7-x//3)
   d.polygon([(3,6),(8,6),(8,3),(13,7),(13,8),(8,12),(8,9),(3,9)],1)
   im=im.rotate(-90*[11,35,2,36].index(n))
  if n in (21,33,34):
   p=7 if n==21 else 6
   rim(0,0,16,16,3,1,2)
   if n==21:
    disk(7,1);disk(6,3);d.ellipse((2,1,12,11),4);d.ellipse((3,2,10,8),5)
    line((4,5,5,4,7,3),7);line((8,12,10,11,12,8),2)
   else:
    disk(6,5);disk(5,1);disk(4,3 if n==33 else 6)
    if n==33:disk(3,1)
    else:line((5,7,7,9,11,5),1)
  if n in (37,38,39):
   p={37:4,38:3,39:6}[n];rim(0,0,16,16,6,3,1);disk(5,1);disk(4,4)
   if n==37:d.polygon([(6,4),(11,7),(11,8),(6,11)],7);box(12,6,15,9,6)
   if n==38:box(6,6,9,9,7)
   if n==39:line((5,7,7,9,11,5),7)
  if n==40:
   p=4;rim(0,0,16,16,3,1,2);disk(5,4);disk(4,1)
   line((5,7,10,7),5);line((7,5,7,10),5)
  if n in (4,5,41,42,43,44,45,46):
   loose=n in (4,5)
   p=3 if loose else 4
   rim(0,0,16,16,4 if loose else 2,1,0)
   links={4:'lr',5:'ld',41:'lr',42:'ud',43:'ld',44:'lu',45:'ru',46:'rd'}[n]
   for side in links:
    for w,c in [(4,2),(3,5),(2,6),(1,7)]:
     end=6 if loose else 9
     dx,dy={'l':(-1,0),'r':(1,0),'u':(0,-1),'d':(0,1)}[side]
     x1,y1=7+dx*end,7+dy*end
     box(min(7,x1)-w+1,min(7,y1)-w+1,max(8,x1)+w-1,max(8,y1)+w-1,c)
   disk(3,5);disk(2,6);disk(1,7)
  if n==47:
   p=2;rim(0,0,16,16,6,4,1);line((9,0,6,5,10,7,5,15),0);line((8,7,3,9,0,8),1)
 if theme==14:
  d=ImageDraw.Draw(im)
  if n in (0,8,9,10):
   line((2,12,2,14,4,14),4);line((12,1,14,1,14,3),2)
  if n in (37,38,39,40):
   p=4 if n<39 else 3
   rim(0,0,16,16,6,3,1);rim(1,1,14,14,4,3,2)
   d.polygon([(1,9),(9,1),(13,1),(1,13)],4)
   line((3,3,5,3,8,6,7,8),1);line((4,4,5,4,7,6),6)
   if n>=38:
    line((7,8,10,10,8,13,10,15),0);line((7,8,4,8,0,11),1)
   if n>=39:
    line((8,8,11,6,11,4,15,2),0);line((8,7,8,4,6,0),0)
   if n==40:
    d.polygon([(3,7),(9,5),(12,8),(8,12),(6,9)],0);line((4,12,1,15),1)
  if n==41:
   p=5;box(0,0,15,15,1);disk(7,4);disk(6,7);disk(5,2);disk(4,5);disk(2,7)
   for x,y in [(1,7),(7,1),(13,7),(7,13)]:box(x,y,x+1,y+1,7)
  if n in (42,43):
   p=6;rim(0,0,16,16,3,2,1);disk(6,6);disk(5,3);disk(4,0)
   d.arc((2,2,13,13),200,315,7)
   if n==43:
    disk(3,4);d.ellipse((5,4,9,8),5);d.line((6,5,8,5),7)
 return im,p

def tiles(theme):
 images=[glyph(chr(32+i) if chr(32+i) in font else ' ') for i in range(64)]
 attrs=[4]*64
 if theme>=5:
  for n,col,rows in [(4,3,[60,126,219,219,219,126,60]),(6,4,[56,124,62,23,43,96,192])]:
   for y,row in enumerate(rows):
    for x in range(8):
     if row&(128>>x):images[n].putpixel((x,y),7)
   attrs[n]=2*col
 if theme==13:
  for n,rows in [(9,[0,0,0,255,255,0,0]),(10,[0,0,0,248,248,24,24,24])]:
   for y,row in enumerate(rows):
    for x in range(8):
     if row&(128>>x):images[n].putpixel((x,y),7)
   attrs[n]=6
 for n in range(48):
  im,p=tile(n,theme)
  images.extend(block(im,x,y) for y in (0,8) for x in (0,8))
  attrs.extend([2*p]*4)
 return planes(images,2048)+sprite_data(theme)+bytes(attrs)+palette(theme)

def intro(rooms):
 # Title-only shapes keep the playfield's 64 character slots unchanged.
 title_font=font | {
  '(': [2,4,8,8,8,4,2], ')': [8,4,2,2,2,4,8],
  'c': [0,0,14,17,16,17,14], 'i': [4,0,12,4,4,4,14],
  't': [0,8,30,8,8,9,6], 'u': [0,0,17,17,17,19,13],
  'b': [16,16,22,25,17,17,30], 'o': [0,0,14,17,17,17,14],
  'm': [0,0,26,21,21,21,17], 'h': [16,16,22,25,17,17,17],
  'e': [0,0,14,17,31,16,14], 'x': [0,0,17,10,4,10,17],
  's': [0,0,15,16,14,1,30],
 }
 patterns=[];attrs=[];cache={}
 def put(im,p):
  key=(im.tobytes(),p)
  if key not in cache:
   cache[key]=len(patterns);patterns.append(im);attrs.append(p*2)
  return cache[key]
 def make(end,final=False):
  im=Image.new('L',(256,192));d=ImageDraw.Draw(im)
  cols=[2]*24
  # Emblem and concentric bearing races
  for r,c in [(26,2),(23,4),(22,3),(19,7),(18,0)]:
   d.ellipse((127-r,32-r,128+r,33+r),outline=c)
  for i in range(-3,4):
   for s in (-1,1):
    x=128+s*(31+abs(i)*4);y=32+i*4
    d.line((x,y,x+s*(32-abs(i)*9),y),6-abs(i))
  for y in range(-16,17):
   for x in range(-16,17):
    r=math.hypot(x,y)
    if r>16:continue
    v=1 if y>0 else 2
    if y< -2-x*x/29:v=4
    if r>13.7:v=3 if x+y>0 else 6
    if y>7 and r<13:v=3
    if (x+6)**2+(y+7)**2<14:v=7
    if (x-8)**2+(y-7)**2<6:v=5
    d.point((128+x,32+y),v)
  for row in range(8,14):cols[row]=1
  for off in (4,0):
   for k,ch in enumerate('KINETIC'):
    for j,r in enumerate(font[ch]):
     for i in range(5):
      if r&(16>>i):
       for dy in range(5):
        yy=5*j+dy
        x=20+k*30+i*5+(35-yy)//4
        c=2 if off else [7,7,7,7,6,6,6,6,6,6,5,5,5,5,5,4,3,4,5,5,5,5,6,6,6,6,6,6,7,7,7,7,7,7,7][yy]
        d.line((x,66+yy+off,x+4,66+yy+off),c)
  for y in (124,180 if end else 171):
   d.line((32,y,223,y),3);d.line((96,y,159,y),6)
  a=[]
  for row in range(24):
   for col in range(32):a.append(put(block(im,8*col,8*row),cols[row] if im.crop((col*8,row*8,col*8+8,row*8+8)).getbbox() else 0))
  def caption(row,s,p=2):
   start=row*32+(32-len(s))//2
   for k,ch in enumerate(s):
    tileim=glyph(ch,title_font)
    if p==6:tileim=tileim.point(lambda x:5 if x else 0)
    a[start+k]=put(tileim,p if ch!=' ' else 0)
  if final:
   # The final constellation shares the pulsing menu palette.
   # Only place stars on blank tiles outside the emblem and captions.
   stars=[]
   for light,size in [(2,0),(4,0),(6,0),(7,1),(7,2)]:
    star=Image.new('L',(8,8))
    for k in range(-size,size+1):
     star.putpixel((3+k,3),light-2*abs(k))
     star.putpixel((3,3+k),light-2*abs(k))
    stars.append(put(star,6))
   for y in range(24):
    for x in range(32):
     if y>12 and 3<x<28:continue
     h=(x*461+y*563+x*y*37+y*y*71)%137
     if h<30 and not patterns[a[32*y+x]].getbbox():
      a[32*y+x]=stars[0 if h<12 else 1 if h<20 else 2 if h<26 else 3 if h<29 else 4]
   caption(14,'RIKER   /   150',6)
   caption(16,'ALL GOOD THINGS...',6)
   caption(18,'PAST   PRESENT   FUTURE',6)
   caption(20,'FIRE TO PLAY AGAIN',6)
   return a
  caption(14,'F 1 8 A    /    T I - 9 9')
  caption(16,'RUN COMPLETE' if end else 'S/D 1  E/X 10  F SET  FIRE')
  caption(18,'FIRE TO PLAY AGAIN' if end else '',6)
  caption(20,'KINETIC   /   F18A' if end else 'ESDX MOVE  R RESET  M MENU')
  if not end:caption(22,'(c) 2026 GitHub.com/hexbus',1)
  return a
 a=make(False)+make(True)
 for i,r in enumerate(rooms,1):
  for ch in (('RIKER ' if i>140 else 'NOELLE ' if i>130 else 'ARCTURUS ' if i>120 else 'RIFT ' if i>110 else 'BONUS ' if i>100 else '')+f"{i:02}  {r['name']}").center(32):
   a.append(put(glyph(ch).point(lambda x:5 if x else 0),6 if ch!=' ' else 0))
 a.extend(make(True,True))
 print('Title patterns',len(patterns))
 assert len(patterns)<=256
 return planes(patterns,2048)+sprite_data()+bytes(attrs).ljust(256,b'\0')+palette(1),bytes(a)

# These sixteen-pixel animations replace native tile planes in place.
def animation():
 data=bytearray()
 for phase in range(4):
  for n in (17,18,3,12,13):
   im,_=tile(n,1,phase)
   data+=planes([block(im,x,y) for y in (0,8) for x in (0,8)],32)
 return data
