extends RefCounted

# 2026-12-31　创建人：**ScarfQian**
# 北井铁骸的台面、铭牌和受力点。在每个物理步与绘制步共用这一份坐标。
const LIP = Vector2(-277.,-54.)
const BADGE = Vector2(52.,-174.)
const PALM = Vector2(-58.,-24.)
const SCAR = Vector2(36.,-40.)
const BRAKE = Vector2(89.,-50.)
const CLAW = 83.
const REACH = 62.
const BREAK_FREE = 97.

static func home(f):
	return Vector2(f.home,f.floor)

static func platform(f):
	return home(f)+LIP

static func step_on(f):
	var p=platform(f)
	return [p.x-54.,p.x+48.,p.y,"thin"]

static func peg(f,index):
	var contact=home(f)+Vector2(-172.+index*116.,-56.-index*52.)
	var arc=f.age*.043+index*1.91
	var tip=contact+Vector2(sin(arc)*12.,cos(arc)*5.)
	# 两臂原先叠在左边。下臂断开后，上臂绕过断锤，才亮出右上方的第二道纹。
	# 青漆踏板是翻下来的腕挡，留在原处供落地的人重新起跳。
	if f.stage in [1,2]:
		var u=exchange(f)
		if index==1: tip+=Vector2(-198.*(1.-u),-41.*(1.-u)-58.*sin(PI*u))
		elif f.stage==2: tip+=Vector2(-39.*u,44.*u)
	return tip

static func exchange(f):
	if f.stage<2: return 0.
	if f.stage>2 or not f.has("struck_at"): return 1.
	return smoothstep(1.,19.,f.age-f.struck_at)

static func latch(f):
	return home(f)+BRAKE

static func braced(g,f):
	return g.grounded and absf(g.y-f.floor)<3. and absf(g.x-latch(f).x)<=REACH

static func loose(g):
	return not (g.blade or g.stun or g.dash or g.medicine or g.guard)

static func calling(f):
	return f.mode=="mud" and f.get("caller",false) and f.t>=f.time*.47

static func glimmer(g,f):
	var dx=f.mark.x-g.x
	return absf(dx)<=121. and (absf(dx)<24. or dx*g.face>0.) and g.grounded and absf(g.y-f.floor)<3.

static func tether(f):
	return Vector2(f.get("tear_x",f.home+PALM.x-BREAK_FREE),f.floor+PALM.y)

static func rake_tip(f):
	var u=smoothstep(.69,1.,float(f.t)/f.time)
	return Vector2(lerpf(f.home-114.,f.left+8.,u),f.floor-24.-56.*(1.-smoothstep(0.,.64,float(f.t)/f.time)))

static func reach_pin(f):
	return Vector2(clampf(f.target+39.,f.left+32.,f.right-28.),f.floor-53.)

static func aim(f):
	if f.stage in [1,2]: return peg(f,f.stage-1)
	return home(f)+(SCAR if f.stage>=4 else PALM)

static func impact(g):
	# 标记剑锋的火花仍在原处。缩小辉光，露出青漆、手腕和靴跟。
	for z in g.fx:
		if z.age: continue
		if z.kind=="spark": z.weight=minf(z.weight,.48)
		elif z.kind=="echo": z.weight=minf(z.weight,.54)

static func swing(f):
	var lift=home(f)+Vector2(-172,-299.)
	var rest=peg(f,0)
	if f.mode=="hoist": return (platform(f)+Vector2(39,8)).lerp(lift,smoothstep(0.,f.time,f.t))
	if f.mode=="drop": return lift.lerp(rest,pow(float(f.t)/f.time,2.))
	return rest

static func advice(g,f):
	match f.mode:
		"loom","lift","slam","reset": return "锤影内向右架 K，或 Shift 闪开后回剑"
		"grapple": return "腕挡咬住了。松开 K，留意腕下的链"
		"rake": return "腕下横扫！按 K 架住，或空格跳过低链"
		"feint":
			if f.time-f.t>35: return "锤头松开了。看清它张开的五指"
			return "近抓破架！按住空格跳起，或 Shift 闪开"
		"quake": return "远处落锤震地，空格跳起或按 K 架住"
		"jam","counter":
			var dx=f.mark.x-g.x
			if absf(dx)>135.: return "向右追上卡住的腕销" if dx>0. else "向左追上卡住的腕销"
			if g.y<f.floor-77.: return "落到腕销旁，再朝它按 J 回斩"
			if g.blade or "j" in g.keys: return "收剑，朝腕销重新按 J"
			return "腕销卡在右边，向右按 J 回斩" if dx>=0. else "腕销在身后，向左按 J 回斩"
		"turn","arm":
			var dx=platform(f).x-g.x
			if absf(dx)>47: return "沿地上的青漆向右走" if dx>0 else "沿地上的青漆向左走"
			return "长按空格，跳到青漆臂骨上"
		"hoist","drop": return "守在青漆上。第二锤落稳再起跳"
		"anvil":
			if f.stage==2 and exchange(f)<1.: return "下臂在塌，借力向右追上另一只手"
			if absf(g.x-f.mark.x)>58.: return "向右，到发亮的斜锤上方" if g.x<f.mark.x else "向左，回到发亮的斜锤上方"
			if g.grounded: return "长按空格跳上斜纹，再按 S＋J 下刺"
			return "空中按 S＋J，踏第一道斜纹" if f.stage==1 else "接着按 S＋J，踏右上方的斜纹"
		"winch":
			if not braced(g,f):
				return "笼索被吞进去了！向右落到绞盘旁" if g.x<latch(f).x else "往左，落回绞盘旁护住洋"
			return "按 F 扣上棘爪，或朝左按 K 接住回索"
		"snare": return "铁口扑向脚下！跳出红齿，或 Shift 闪开"
		"peel":
			if g.x<=tether(f).x: return "落地绷断黑筋，留住通向笼子的索"
			return "黑筋缠上了甲，向左退过青漆线拉断它"
		"recoil": return "铜牌里是空的。看掌下的泥"
		"mud":
			if f.get("caller",false):
				if not calling(f): return "洋在右边换气。看铜牌何时跟着张嘴"
				if not glimmer(g,f):
					return "向左对准泥里张开的口" if g.x>f.mark.x else "向右对准泥里张开的口"
				if "l" in g.keys: return "松开 L，等牙张开再按 S＋L"
				return "它在学洋求救！按 S＋L 照泥里的牙"
			if absf(g.x-f.mark.x)>171: return "向右，靠近黑掌下的水光" if g.x<f.mark.x else "向左，靠近黑掌下的水光"
			return "低头看泥里跳动的影子，L 照下视镜"
		"core": return "对准泥下的心。空中 S＋J 向下刺"
		"seam":
			if g.x>=f.mark.x: return "退到旧剑痕左边，再向右斩"
			if f.mark.x-g.x>135: return "向右，靠近锈壳上的旧剑痕"
			return "沿旧剑痕，向右按 J 斩开锈壳"
	return ""
