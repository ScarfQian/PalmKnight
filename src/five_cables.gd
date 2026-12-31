extends RefCounted
# 2026-12-31　创建人：**ScarfQian**
# 第 64 场。脚下的木铁停住一件才移交一股力。次序和探街、末窗答话各自独立。
const CREW=["nao","maka","kozu","hiro","kiyo"]
const STOPS=[28,60,92,124,156]
const CUT=187
const RETURNED=199
const FULL=210

# 每户先接触、后行程到底。画面和受力判定共用这一套位置。
static func movement(i,clock):
	var r=clock-32*i
	var start=[11.,12.,15.,9.,14.][i]
	return smoothstep(start,28.,r)

static func clamp_at(i,clock):
	var u=movement(i,clock)
	match i:
		0: return Vector2(21.-12.*u,-5.)           # 脚尖把索拨进右角
		1: return Vector2(4,-43.)+Vector2(29.,0).rotated(3.94-1.11*u)
		2: return Vector2(7.,-32.+12.*u)          # 楔尖抵轮沿
		3: return Vector2(19,-29)+Vector2(0,-14).rotated(1.72*u-.85)
		_: return Vector2(0.,-45.+13.*u)         # 两边同时压下

static func side(trip,index):
	var hook="H1"+str(index+1)+"_pick"
	var selected=trip.val("first_window",trip.val(hook,"left")) if index==0 else trip.val(hook,"right")
	return -1. if selected=="right" else 1.

static func base(f,i):
	return Vector2(f.home-577.+217.*i,f.floor+48.+10.*abs(i-2))

static func point(trip,f,i):
	return base(f,i)+clamp_at(i,f.get("five_tick",0))*Vector2(side(trip,i),1.)

static func pressure(f,i):
	if i<f.get("borne",0): return 1.
	return movement(i,f.get("five_tick",0))*.78

static func kept(f):
	return f.get("borne",0)==5 and f.get("freed",false) and f.get("five_tick",0)>=FULL

static func restore(g,f):
	# 旧册 stage 4 仅代表得过真回应。按零户接重，不替它填完新增加的动作。
	var state=g.d.v.dread.get("five",{}) if f.stage==4 else {}
	var before=clampi(int(state.get("tick",0)),0,FULL)
	var count=clampi(int(state.get("held",0)),0,5)
	var caught=0
	for frame in STOPS:
		if frame<=before and caught<count: caught+=1
	if caught<5: before=mini(before,STOPS[caught]-1)
	f.borne=caught
	f.freed=caught==5 and before>=CUT and bool(state.get("free",false))
	if not f.freed: before=mini(before,CUT-1)
	f.five_tick=before
	f.tension=caught*.2
	f.blocked_at=-100
	f.serial=-1
	f.cuts=0
	f.raised=false
	f.has_ring=true
