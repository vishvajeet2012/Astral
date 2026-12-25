extends Node
var d=1
var lowest=1
var hp=6
var magic=false
var dash=false
var edge=false
var ember=false
var collected=[]
var secrets=[]
var beaten=[]
var flags=[]
var point="1.1"
var lantern=""
var deaths=0
var time=0.0
var retries=0
var blessing=0
var snapshot={}
var options={"Music":0.80,"SFX":0.85,"Ambience":0.65,"muteMusic":false,"muteSFX":false,"muteAmbience":false,"auto":false,"vibration":true,"shake":0.8,"touch":false,"size":1.0,"opacity":0.55,"flip":false,"fps":1,"layout":{},"scarf":-1}
const FIELDS=["d","lowest","magic","dash","edge","ember","collected","secrets","beaten","flags","point","lantern","deaths","time","retries","blessing"]

func maximum():
	return B.HP[d]+floori(collected.size()/20.0)+blessing

func capture():
	var result={}
	for field in FIELDS: result[field]=get(field)
	return result.duplicate(true)

func restore(data):
	data=data.duplicate(true)
	for field in FIELDS: set(field,data[field])
	hp=maximum()

func start(level):
	d=level
	lowest=d
	for flag in ["magic","dash","edge","ember"]: set(flag,false)
	for field in ["collected","secrets","beaten","flags"]: set(field,[])
	point="1.1"
	lantern=""
	deaths=0
	time=0.0
	retries=0
	blessing=0
	hp=maximum()
	snapshot=capture()

func save_at(id,key=""):
	point=id
	lantern=key
	if key!="":
		retries=0
		blessing=0
		hp=maximum()
	snapshot=capture()
	SaveGame.write_run()

func reload():
	for field in ["deaths","time","retries","lowest","d","blessing"]: snapshot[field]=get(field)
	restore(snapshot)
