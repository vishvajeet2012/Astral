class_name Monsters
extends RefCounted
# HP by difficulty, warning, trigger distance, speed, opening, heavy
const STATS={
	"thorn":[[2,3,3,4],0.55,124,145,0.82,false],
	"bat":[[1,2,2,2],0.6,310,90,0.84,false],
	"pod":[[2,3,4,4],0.7,384,0,1.6,false],
	"rock":[[4,5,6,6],0.7,115,54,1.1,true],
	"wisp":[[2,2,3,3],0.7,384,60,1.4,false],
	"sentinel":[[5,6,7,8],0.6,168,88,1.1,true],
	"burrow":[[3,4,4,5],0.7,48,240,1.2,false],
	"soot":[[1,1,1,1],0.45,115,130,0.65,false],
	"cap":[[1,2,2,2],1.0,128,116,0.0,true],
	"hound":[[4,5,6,7],0.65,384,120,1.5,true],
	"shade":[[4,5,6,6],0.60,147,115,1.2,true],
	"hex":[[2,3,3,4],0,0,0,0,false]
}
const SOUND={"bat":"sporebat_screech","burrow":"burrower_rumble","cap":"blastcap_beep","hound":"hound_growl","shade":"shade_form"}
const INTERRUPT=["thorn","bat","pod","wisp","burrow","soot"]
