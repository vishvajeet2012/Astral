class_name MapData
extends RefCounted
var id:String
var title:String
var next:String
var rows=[]
var legend={}
var items=[]
var solids=[]
var start:Vector2
var finish:Vector2
var width:int
func _init(key):
	id=key
	var parts=SceneRouter.map_text(key).split("---")
	var head=parts[0].strip_edges().split("\n")
	title=head[1].trim_prefix("name: ")
	next=head[2].trim_prefix("next: ")
	rows=Array(parts[1].strip_edges().split("\n"))
	width=rows[0].length()*64
	for line in parts[2].strip_edges().split("\n",false):
		var pair=line.split(" = ")
		legend[pair[0]]=pair[1]
	for y in rows.size():
		var line=rows[y]
		var x=0
		while x<line.length():
			var c=line[x]
			var pos=Vector2(x*64+32,y*64+64)
			if c in ["#","="]:
				var end=x+1
				while end<line.length() and line[end]==c: end+=1
				var box=Rect2(x*64,y*64,(end-x)*64,64 if c=="#" else 16)
				if solids and solids[-1].box.end.y==box.position.y and solids[-1].box.size.x==box.size.x and solids[-1].box.position.x==box.position.x and c=="#" and not solids[-1].thin:
					solids[-1].box.size.y+=64
				else: solids.append({"box":box,"thin":c=="="})
				x=end
				continue
			if c=="P": start=pos
			elif c==">": finish=pos
			elif c!=".":
				var data=legend.get(c,c).split(", ")
				items.append({"key":id+"_"+str(x)+"_"+str(y),"p":pos,"kind":data[0],"args":data,"off":false,"t":0.0})
			x+=1
