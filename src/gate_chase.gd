extends RefCounted

# 2026-12-31　｜　创建人：**ScarfQian**
# 上门的两管学会了骑士的声音。第一次钉住脚印，第二次借回音横掠。
# 脚印锁定后不再追人。开口时沿湿地缩回，伤害判定、刀尖、画面共享铰点。
const MODES=["scent","clamp","whistle","wash","stuck","retract"]

static func phase(f,mode,time):
	f.mode=mode
	f.t=0
	f.time=time
	f.impact=false
	f.tell=0

static func window(g,n):
	return ceili(n*1.48) if g.opts.assist else n

static func reset(g,f):
	f.catch_count=f.get("catch_count",0)
	f.hunting=true
	f.jaw_bad=f.get("jaw_bad",0)
	f.hold_mark=-1
	f.jaw_hit=""
	f.scar=Vector2(f.home-89.,f.floor-54.)
	f.sight=clampf(g.x,f.left+38.,f.right-38.)
	f.contact_x=f.sight
	f.high=f.gold
	f.last_open=-1
	prepare(g,f)

static func prepare(g,f):
	f.jaw_hit=""
	f.hold_mark=-1
	f.sight=clampf(g.x,f.left+38.,f.right-38.)
	if f.catch_count==0:
		phase(f,"scent",window(g,54))
		g.sound("strain",f.home)
	else:
		phase(f,"whistle",window(g,52))
		g.sound("phony",f.home)

static func focus(f):
	return f.mode=="scent" or f.mode=="whistle"

static func origin(f):
	return Vector2(f.home-67.,f.floor-(145. if not f.catch_count else 178.))

static func target(f):
	return Vector2(f.sight,f.floor-(45. if not f.catch_count else (81. if f.high else 19.)))

static func tip(f):
	var at=origin(f)
	var z=target(f)
	var u=f.t/float(maxi(1,f.time))
	match f.mode:
		"scent","whistle":
			var raised=smoothstep(.04,.71,u)
			return at+Vector2(-25.-43.*raised,26.-62.*raised+6.*sin(f.age*.14))
		"clamp": return at.lerp(z,smoothstep(.02,.96,u))
		"wash":
			var start=Vector2(f.sight+239.,z.y-63.)
			return at.lerp(start,smoothstep(.0,.39,u)).lerp(z,smoothstep(.4,.98,u))
		"stuck":
			return f.scar.lerp(Vector2(f.home-38.,f.floor-53.),.49*smoothstep(.24,1.,u))+Vector2(0.,3.*sin(f.age*.23))
		"retract": return f.scar.lerp(at,smoothstep(.0,.96,u))
	return at

static func retreat(g,f,why):
	f.jaw_bad+=1
	f.scar=tip(f)
	phase(f,"retract",window(g,30))
	g.remember("jaw_lost",[f.catch_count,why])
	g.sound("pulley",f.scar.x,.75)

static func expose(g,f,how):
	f.jaw_hit=how
	f.scar=Vector2(f.sight+(46. if how=="parry" else 0.),f.floor-49.)
	f.last_open=g.uid
	phase(f,"stuck",window(g,107 if how=="parry" else 94))
	g.burst("shoe",f.sight,f.floor,g.TIDE,21,.88)
	g.sound("iron",f.sight)
	g.remember("jaw_open",[f.catch_count,how,roundi(f.sight),roundi(g.x)])

static func swing(g,f):
	var level=f.catch_count
	var safe="clear"
	if level==0:
		if absf(g.x-f.sight)<77. and g.y>=f.floor-101.:
			safe=g.damage(1,f.home+314.,"shell")
	else:
		# 白浪掠过头顶，红链贴地。看清两端之后才结算。已离开横扫范围也可以回身追。
		if absf(g.x-f.sight)<165.:
			if f.high:
				if g.grounded and "s" in g.keys and not (g.stun or g.blade or g.dash or g.medicine or g.guard):
					safe="duck"
				elif g.y<=f.floor-118.: safe="over"
				else: safe=g.damage(1,f.home+314.,"shell",false)
			elif g.y<=f.floor-46.: safe="over"
			else: safe=g.damage(1,f.home+314.,"shell",false)
	g.sound("whoosh",f.sight,.92)
	g.burst("shoe",f.sight,f.floor,g.HURT,18,1.05)
	g.remember("jaw_swing",[level,safe,roundi(f.sight),roundi(g.x)])
	if safe=="hit": retreat(g,f,"hit")
	else: expose(g,f,safe)

# 返回接触类型，统一走原有的刀身碰撞、闭甲弹刀和命中反馈。
static func step(g,f):
	var p=tip(f)
	if f.mode=="stuck":
		var open_hit=g.active() and f.id not in g.blade.done and g.touches(p.x,p.y+37.,32.,79.)
		if open_hit and g.blade.id>f.last_open:
			g.blade.done.append(f.id)
			g.contact(p.x,p.y,g.blade.kind,false,{"target":"shell","surface":"split"})
			g.burst("spark",p.x,p.y,g.GOLD,24,1.12)
			f.recoil=.79
			g.freeze=maxi(5,g.freeze)
			g.shake=4
			f.flash=7
			g.sound("break",p.x,.8)
			f.catch_count+=1
			g.remember("jaw_break",[f.catch_count,g.blade.id,g.blade.kind,f.jaw_hit])
			if f.catch_count==2:
				f.hunting=false
				g.resonate("只剩自己的脚步",g.GOLD,36)
				return "free"
			g.resonate("还有一声",g.TIDE,30)
			prepare(g,f)
			return ""
		if f.t>=f.time: retreat(g,f,"late")
		return "clang" if open_hit else ""
	if focus(f):
		var lock_at=f.time-window(g,17)
		if f.t<=lock_at: f.sight=clampf(g.x,f.left+38.,f.right-38.)
		if f.t==lock_at:
			g.sound("warn",f.sight,.77)
			f.hold_mark=f.age
			g.remember("jaw_lock",[f.catch_count,roundi(f.sight)])
		if f.t>=f.time: phase(f,"clamp" if f.catch_count==0 else "wash",window(g,21 if f.catch_count==0 else 29))
	elif f.mode=="retract":
		if f.t>=f.time: prepare(g,f)
		return ""
	elif f.t>=f.time:
		swing(g,f)
		return ""
	if g.active() and f.id not in g.blade.done and (g.touches(f.home-82.,f.floor,58.,172.) or g.touches(p.x,p.y+40.,33.,81.)):
		f.contact_x=p.x if g.touches(p.x,p.y+40.,33.,81.) else f.home-82.
		return "clang"
	return ""

static func advice(g,f):
	match f.mode:
		"scent","clamp":
			if f.hold_mark<0: return "脚边的牙印在跟你。亮起后让开，或面向右架剑"
			return "向右按住 K 接牙，或闪出牙印"
		"whistle","wash":
			if f.high: return "白浪过肩，松开 K，落地按住 S 伏低"
			return "红索贴地，等牙尖落下再跳" if f.mode=="whistle" or f.time-f.t>window(g,19) else "现在按住空格跳过红索"
		"stuck":
			var delta=tip(f).x-g.x
			if absf(delta)>109.: return ("向右" if delta>0 else "向左")+"追上缩回的声管，再按 J"
			if g.guard: return "松开 K，朝亮铰按 J 回剑"
			if g.blade and g.blade.id<=f.last_open: return "先收剑，重新按 J 切断声管"
			return ("向右" if delta>0 else "向左")+"按 J，赶在声管缩回前斩开"
		"retract": return "它会再探头，已经断的声管不会长回去"
	return ""
