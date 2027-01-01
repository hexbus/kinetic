// SPDX-License-Identifier: CPAL-1.0
// The contents of this file are subject to the Common Public Attribution
// License Version 1.0 (the "License"); you may not use this file except in
// compliance with the License. You may obtain a copy of the License at
// https://opensource.org/license/CPAL-1.0. The License is based on the
// Mozilla Public License Version 1.1 but Sections 14 and 15 have been added
// to cover use of software over a computer network and provide for limited
// attribution for the Original Developer. In addition, Exhibit A has been
// modified to be consistent with Exhibit B.
// Software distributed under the License is distributed on an "AS IS" basis,
// WITHOUT WARRANTY OF ANY KIND, either express or implied. See the License
// for the specific language governing rights and limitations under the
// License.
// The Original Code is Kinetic for the TI-99/4A and F18A.
// The Initial Developer of the Original Code is hexbus. All portions of the
// code written by hexbus are Copyright (c) 2026 GitHub.com/hexbus. All Rights
// Reserved.
//
const scenes=[], clock=3579545;
let scene;
function cue(label,duration){
  scene={label:(scenes.length+1)+'   '+label,steps:Array.from({length:duration},()=>({main:[],attack:[]}))};
  scenes.push(scene);
}
function env(t,ch,hz,vol,part='main'){
  vol.forEach((v,i)=>{
    let f=Array.isArray(hz)?hz[Math.min(i,hz.length-1)]:hz;
    if(v<15)scene.steps[t+i][part][ch]=[f,v];
  });
}
function attack(t,...notes){notes.forEach((n,c)=>{if(n)env(t,c,n[0],[n[1]],'attack')})}
// Each contact starts with a sub-frame click. The shell tone dips
// and rebounds as the deeper impact fades. Volumes are PSG attenuation.
function tap(t){
  attack(t,[1270,5],[2560,8],[3960,9],[4,6]);
  env(t,0,[746,576,543,566,584,590,586,583],[7,6,7,8,9,10,11,12,13,14]);
  env(t,1,[1770,1378,1330,1352],[8,9,12,14]);
  env(t,2,[333,265,248,251],[8,9,11,13,14]);
}
function thunk(t){
  attack(t,[645,2],[1565,4],[3470,7],[5,2]);
  env(t,0,[340,213,166,149,153,159,162],[4,3,4,5,7,9,11,13,14]);
  env(t,1,[728,516,442,459,481,490,486,484],[6,6,7,7,8,9,9,10,11,12,13,13,14,14]);
  env(t,2,[1896,1258,1194,1206],[7,10,12,14]);
  env(t,3,6,[6,8,10,13,14]);
}
// A pair of close pitches gives the metal rim a beating, bell-like tail.
function rim(t){
  attack(t,[941,4],[2398,6],[4015,8],[4,4]);
  env(t,0,[882,744,725,737,740],[6,6,7,8,8,9,10,10,11,11,12,12,13,13,14,14]);
  env(t,1,[2024,1724,1688,1700],[7,8,10,11,12,13,14]);
  env(t,2,[400,316,288,282],[6,8,10,12]);
  env(t+4,2,751,[11,10,10,11,11,12,12,13,13,14,14]);
}
function piston(t){
  attack(t,[182,4],[360,6],[530,6],[6,6]);
  let base=[120,114,110,111,115,119,124,131,140,149,156,162,166,169,170,170,170,169,168,168];
  env(t,0,base,[6,5,4,4,3,3,3,3,2,2,2,1,1,1,1,2,4,8,11,14]);
  env(t,1,base.map(x=>x*2.02),[6,6,7,6,7,6,7,7,7,8,9,9,10,10,11,11,13]);
  env(t,2,[238,405,537,489,525,543,567,553],[8,7,9,10,10,10,11,12,13,14]);
  env(t,3,6,[7,8,9,10,11,13]);
}
function prism(t,root=261){
  // A widening, staggered chord with a little upward pitch drift.
  for(const [c,offset,ratio] of [[0,0,1],[1,7,1.25],[2,14,1.5]]){
    let n=45-4*c, f=root*ratio;
    let pitches=Array.from({length:n},(_,i)=>f*(1+.012*Math.sin(i*.36+c)+.011*i/n-.099*Math.exp(-i/2.7)));
    env(t+offset,c,pitches,Array.from({length:n},(_,i)=>Math.min(14,4+Math.round(10*(i/n)**1.12)+(i===0?6:i===1?3:i===2?1:0))));
  }
  env(t,3,6,[11,13]);
}
function jewel(t,f=1490){
  attack(t,[f*1.01,6],[f*2,7],[f*.5,9],[5,10]);
  env(t,0,[f*.976,f,f,f*1.01,f,f*.997],[7,6,7,7,10,8,9,10,10,11,12,12,13,13,14,14]);
  env(t,1,f*1.017,[9,9,10,11,12,12,13,14]);
  env(t,2,[f*2,f*1.995],[11,13,14,14]);
  env(t+12,1,f*.996,[13,12,13,14,14]);
}
function short(t){
  attack(t,[510,4],[792,4],[1511,6],[5,3]);
  env(t,0,[470,397,343,310,266,211,175,149,130],[4,5,5,6,7,8,8,11,13]);
  env(t,1,[932,790,643,528,404,375],[6,6,7,9,12,14]);
  env(t,3,6,[5,7,9,11,13]);
}
function slide(t){
  // Tone three clocks the noise shift register. Keep it inaudible.
  env(t,2,[2880,2190,1840,1640,1580,1490,1530,1630,1590,1710,1830,1890,1610,1700,1500,1390,1450,1580,1460,1320,1190,1070,980,940,900,850,795,755],Array(28).fill(-1));
  env(t,3,7,[5,3,3,2,3,3,4,3,4,5,5,5,6,6,6,7,8,8,8,9,10,10,11,12,12,13,14,14]);
  env(t,0,[612,742,875,891,791,823,868,842,805,786,817,762,729],[10,9,8,10,10,9,8,9,10,11,10,12,12,13,13,14]);
  env(t,1,[151,130,117,123,128,124,119],[9,10,11,11,12,13,14]);
}
// Staccato brass-like scoops over a syncopated bass and a short snare.
function flourish(){
  for(const [t,f,h,n] of [[0,392,294,7],[9,494,392,6],[16,587,440,11],
      [31,554,392,5],[37,587,494,6],[47,784,587,12],[64,659,523,6],[72,784,587,22]]){
    const bend=Array.from({length:n},(_,i)=>1-.09*Math.exp(-i*1.3)+.008*Math.sin(i*.81));
    const amp=bend.map((_,i)=>Math.min(14,3+Math.floor(10*(i/n)**2)));
    env(t,0,bend.map(b=>f*b),amp);
    env(t,1,bend.map(b=>h*(2-b)),amp.map(a=>a+2));
    env(t,3,5,[7,9,12,14]);
  }
  for(const [t,f] of [[0,131],[9,196],[16,165],[26,175],[37,147],[47,196],[57,247],[64,196],[72,131],[81,262]]){
    env(t,2,[f*1.32,f*1.06,f,f*.992,f],[2,2,2,3,4,5,7,10,13]);
  }
  for(const t of [16,47,72])env(t,3,6,[3,4,5,7,9,11,12,14]);
}
function shatter(){
  attack(0,[515,1],[1190,3],[2885,5],[5,1]);
  env(0,0,[350,233,177,145,126,119,115,112,110],[2,1,1,1,2,2,3,4,5,6,7,8,10,11,12,13,14]);
  env(0,1,[883,615,523,420,356,272,189,144],[5,4,4,5,5,6,8,10,12,14]);
  env(0,2,[4050,3140,2600,1820,1600,1450,1310,1170,1040,920,870,810,760,690,620,550],Array(28).fill(-1));
  env(0,3,7,[1,1,1,2,1,2,3,4,3,4,5,5,6,7,8,8,9,9,10,11,12,12,13,13,14,14]);
  for(const [t,f] of [[13,440],[22,311],[31,196]]){
    env(t,0,[f*1.08,f,f,f*.99,f*.96,f*.91,f*.85,f*.8],[5,5,6,6,7,8,9,11,12,14]);
    env(t+4,1,f*.51+12,[9,9,11,12,13,14]);
  }
  env(39,2,[154,131,119,110],[6,6,7,8,9,10,11,12,13,14]);
}
function lift(){
  for(const c of [0,1,2]){
    env(c*3,c,Array.from({length:16},(_,i)=>220*2**(c*.25+i/8)),[8,6,5,5,6,6,7,7,8,9,10,10,11,12,13,14]);
  }
}
const fs=require('node:fs'),assert=require('node:assert/strict');
const path=require('node:path');
cue('tap',11);tap(0);
cue('thunk',15);thunk(0);
cue('block',22);piston(0);
cue('mirror',54);prism(0);
cue('stone',19);jewel(0);
cue('miss',12);short(0);
cue('gate',31);slide(0);
cue('clear',97);flourish();
cue('pair',54);prism(0,294);
cue('azure',19);jewel(0,1595);
cue('violet',19);jewel(0,1330);
cue('shatter',52);shatter();
cue('lift',24);lift();
cue('rim',17);rim(0);
const mute=[159,191,223,255];
const score=[];
for(const s of scenes){
  s.addr=score.length;
  const last=[-1,-1,-1,-1],att=[15,15,15,15];
  function packet(channels){
    const out=[];
    for(let ch=0;ch<4;ch++){
      let [hz,a]=channels[ch]||[0,15];
      if(hz){
        const v=ch===3?hz:Math.round(clock/(32*hz));
        assert(v>0&&v<=(ch===3?7:1023));
        if(v!==last[ch]){
          if(ch===3)out.push(224+v);else out.push(128+32*ch+(v&15),v>>4);
          last[ch]=v;
        }
      }
      if(a<0)a=15;
      assert(Number.isInteger(a)&&a>=0&&a<=15);
      if(a!==att[ch]){out.push(144+32*ch+a);att[ch]=a}
    }
    return out;
  }
  for(const [i,{attack,main}] of s.steps.entries()){
    const early=attack.length?packet(attack):[];
    const body=packet(main);
    if(!i)(early.length?early:body).unshift(...mute);
    if(early.length)score.push(253,early.length,...early);
    score.push(body.length,...body);
  }
  assert.deepEqual(att,[15,15,15,15]);
  score.push(255);
}
const table=Buffer.alloc(scenes.length*2);
scenes.forEach((s,i)=>table.writeUInt16BE(s.addr+table.length,i*2));
fs.writeFileSync(process.argv[2]||path.join(__dirname,'../../output/kinetic-140/sound.bin'),Buffer.concat([table,Buffer.from(score)]));
