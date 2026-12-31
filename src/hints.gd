extends RefCounted
# 2026-12-31　创建人：**ScarfQian**
# 仅管理屏幕下缘的一行。每个逻辑步记一次，绘制、重画和暂停都不推进提示。
const WIDE=true
var place=""
var since=0
var still=0
var asked=0
var misses=0
var hurt=-1000

static func applies(g):
	if g.practice: return false
	if g.detour: return g.detour.id=="dawn" or WIDE
	if g.west.active: return WIDE
	if g.onward(): return WIDE or g.room in ["G03","I03"]
	return WIDE or g.d.scene in range(9,16) or g.d.age==10

static func area(g):
	if g.detour: return "trail/"+g.detour.id
	if g.west.active: return "west/"+g.west.id+"/"+str(g.west.index)
	if g.onward(): return g.room+"/"+g.voyage.fight
	if g.boss: return "station/intro" if g.boss.mode=="intro" else "station/clock"
	return g.room+"/"+str(g.d.scene)

func enter(g):
	var next=area(g)
	if place==next: return
	place=next
	since=g.t
	asked=0
	still=0
	misses=0
	hurt=-1000

func error(g):
	if not applies(g): return
	enter(g)
	misses=mini(2,misses+1)
	hurt=g.t

func observe(g,just):
	if not applies(g): return
	enter(g)
	if g.talks or g.cut or g.cast or g.died or g.boss and g.boss.mode=="intro" or g.west.menu or (g.onward() and not g.detour and (g.voyage.film or g.voyage.shifting>0)):
		still=0
		asked=0
		return
	if "c" in just: asked=g.t+161
	if g.t-hurt>540: misses=0
	var calm=not (g.freeze or g.blade or g.stun or g.guard or g.dash or g.medicine or g.hold or g.performance)
	if calm and not just and absf(g.vx)<.35 and g.grounded: still+=1
	else: still=0

func active(g):
	return asked>g.t

func full(g):
	return active(g) or g.opts.get("guide",true) and (g.opts.get("fullhelp",false) or misses>=2 or still>=154)

func nearby(g):
	return full(g) or g.opts.get("guide",true) and still>=49

func arrow(g):
	return full(g) or g.opts.get("guide",true) and still>=87

func voice(g):
	# 玩家按 C 要完整解法时，按键和伙伴回答可同时看。其余时候让对白说完。
	return g.line_t and not active(g)

func battle(g,words):
	if full(g): return words
	if not g.opts.get("guide",true): return ""
	if g.t-since<15 and not misses: return ""
	if voice(g): return ""
	if g.stun: return ""
	if not misses and still<49: return ""
	var key=g.Mind.Watch.topic(g)
	if key and key not in ["street","station"]:
		var tip=g.Mind.Watch.words(g,key,1 if misses else 0)
		if tip: return tip
	return words if misses or still>=96 else ""

func station(g,at,words,show,first):
	if not applies(g): return words if show else ""
	if g.spare_t or g.line_t and g.line_name=="伞下的人" and not g.ask: return ""
	if not words: return ""
	if g.ask or g.parry or g.near_miss or g.hold or g.hook_open: return words
	if g.boss:
		var b=g.boss
		if b.mode in ["wrong","repeat","jaw","core"] or b.mode=="echo" and "F " in words: return words
		return battle(g,words)
	if active(g): return words
	if first and voice(g) and not (at and not g.Mind.speaking(g)): return ""
	if g.note_t and words==g.note: return words
	if at or g.carry: return words
	if full(g): return words
	if g.enemies or g.hunt:
		if g.hunt.get("event","") in ["bite","reflect","switch","withdrawn","slit","needle","return"]: return words
		return battle(g,words)
	if not g.opts.get("guide",true): return ""
	if g.d.age<18 and still>36: return words
	return words if nearby(g) else ""

func journey(g,at,words):
	var t=g.voyage
	if not applies(g):
		if not g.opts.guide and not (g.note_t or t.fight or g.guard): return ""
		if t.fight and not g.opts.guide and g.guides<=0: return ""
		return words
	if active(g) or g.practice: return words
	if t.duration: return ""
	if t.fight:
		var f=g.enemies[0] if g.enemies else {}
		# 上门的回马、接人及收声假答都短于静候提示。动作窗内先给第一步，精简模式保留主动问。
		if g.opts.guide and t.fight=="shell" and f and f.get("stage",0)>0:
			if f.get("outer13",false) and f.mode in ["high","pickup","low","escort","pad","flank","spur_wave","vault","glint","cover","shelter","thread"]: return words
			if not f.gold and f.mode in ["reel","signal","gather","haul"]: return words
		if g.parry or g.near_miss or t.can_withdraw() or g.d.fuel<=0: return words
		if f and (f.get("tell",0)>0 or f.mode in ["bite","lash","drop","claw","rush","pounce","break","slam","hook","bite2"]): return words
		return battle(g,words)
	if g.note_t and not g.line_t: return words
	if at and not at.why:
		if at.edge and (not nearby(g) or voice(g)): return ""
		return words
	if t.v.zone=="G06" and t.v.route=="gold" and t.v.burn>0 and not t.has("freeclaw"): return words
	if g.line_t: return ""
	if g.guard or g.parry or g.near_miss: return words
	if g.enemies: return battle(g,words)
	if at and at.why and g.opts.guide: return words
	return words if nearby(g) else ""

func west(g,w,close_to,words):
	if not applies(g): return words if g.opts.guide or close_to or w.combat else ""
	if full(g): return words
	if w.combat:
		var c=w.combat
		# 演出中的交剑、救人和反击有时限，留下动作本身的输入。
		if not c.has("clock") or c.phase in ["hit","exposed"]: return words
		if c.phase=="windup" and c.clock[0]-c.age<=24: return words
		if c.phase in ["die","hurt"] or g.line_t or not g.opts.guide: return ""
		if misses or nearby(g): return words
		return ""
	if g.line_t or g.note_t: return ""
	return words if close_to or nearby(g) or w.no==6 else ""
