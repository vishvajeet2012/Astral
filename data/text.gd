class_name Words
extends RefCounted
const TIPS={
	"sign":["A / D    Move","◀   ▶    Move"],"leap":["Hold Space to jump higher","Hold ↑ to jump higher"],
	"train":["Hold J for a three-hit combo","Hold the sword to chain strikes"],
	"bolt":["K    Cast a magic bolt","Tap the crystal to cast"],
	"shell":["Its shell stops blades. Use light, or get behind it."],
	"puzzle":["Hit both crystals with magic."],"veilhint":["Dash through the violet veils."],
	"dashhint":["Jump, then press L to dash","Jump, then tap » to dash"],
	"hexhint":["Break the floating lantern first."],
	"oak":["A warm light shines in the branches."]
}
static func tip(k,touch):
	return TIPS[k][int(touch and TIPS[k].size()>1)]

const LINES=[
 "The Beacon's Ember is gone. If the light fades, the night will reach the valley.",
 "Then I'll bring it back.",
 "The trail leads through Whisperwood and the old mine. Be careful.",
 "It's one delivery. How hard can it be?",
 "Find the Ember and relight the Beacon.",
 "When the first storm came, Mossjaw carried the Ember through the dark. He has slept beside it ever since.",
 "It wasn't guarding this place. It was trapped in it.",
 "The shadow hollows out whatever guards the light.",
 "These claw marks are on the inside. He was keeping something out.",
 "You didn't steal it. You've been protecting it.",
 "Break the shadow thorns.",
 "Rest. I'll take it from here.",
 "Reach the Beacon.",
 "You carried the light home.",
 "Delivered.",
 "Listen for the leaves. You're close to Whisperwood.",
 "Emberstep",
 "Light the Beacon",
 "Jump over the dust. Keep running!"
]
const SPEAKERS=["Sera","Rivan","Sera","Rivan","","Mural","Rivan","Sera","Rivan","Rivan","","Rivan","","Sera","Rivan","Sera"]
const NAMES={"warden":"Drowned Warden","brute":"Cinder Brute","moss":"Corruption"}
const LEVELS=["Easy","Normal","Hard","Nightmare"]
const SUBS=["Enjoy the story","The intended adventure","For quick hands","Best after Hard"]
const HEAD={"title":"The Last Ember","difficulty":"Choose your path","controls":"Controls","options":"Options","touch":"Touch controls","pause":"Paused","restart":"Restart the demo?","demo_complete":"Demo Complete","blessing":"Sera’s Blessing","layout":"Drag the buttons"}
const MENU={
	"title":["New Game","Controls","Options","Quit"],
	"difficulty":["Easy","Normal","Hard","Nightmare","Back"],
	"controls":["Back"],"options":["Music","Mute music","SFX","Mute SFX","Ambience","Mute ambience","Screen shake","Frame rate","Touch controls","Back"],
	"touch":["Button size","Visibility","Swap hands","Show on PC","Vibration","Auto-attack","Edit layout","Back"],
	"pause":["Resume","Restart from lantern","Restart demo","Difficulty","Controls","Options","Return to Title"],
	"restart":["Cancel","Restart"],"demo_complete":["Restart","Return to Title"],
	"blessing":["Accept","Decline"],"layout":["Reset","Done"]
}
const CONTROLS=[
	["Move","A / D   or   ← / →","Stick / D-pad"],
	["Jump","Space","Bottom"],
	["Sword combo","Hold J","Left"],
	["Magic bolt","K","Top"],
	["Emberstep","L   or   Shift","Right"],
	["Interact","E","Right shoulder"],
	["Pause / Skip","Esc","Start"],
	["Next line","Enter / Space","Bottom"]]
const AREAS=["","Village Path","Whisperwood","Sunken Shrine","Ash Mine","Gloomhollow","Ember Chamber","Beacon Summit"]
const REWARDS=["Emberstep   •   Dash unlocked","Take the Ember","Magic bolt","Moonsteel Edge","Secret found"]
