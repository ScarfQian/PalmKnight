extends RefCounted
# 2026-12-31　创建人：**ScarfQian**
# 只求当步姿态。髋、持剑肩与腕各走一段行程，攻击的起止、位移、命中、耗时均取原逻辑。
# 轻装换肩快，普通钢沉膝，守钢靠后脚抵住再推，黄金先开肩后以长弧带回。
const LIGHT=0
const MAIL=1
const HOME=2
const SUN=3

static func plain(p,n,style):
	# 点按 J：第一到第二步坐胯，第三步先送肩，剑尖在第五步入判定线。
	# 动作由本次出招时长给定，收势沿玩家已有姿态交回移动。
	var coil=sin(PI*smoothstep(0.,4.7,n))
	var through=sin(PI*smoothstep(4.,11.5,n))
	var end=1.-smoothstep(8.,12.,n)
	var start=smoothstep(0.,2.,n)*end
	var a=smoothstep(.9,5.2,n)
	var b=smoothstep(1.25,5.65,n)
	var c=smoothstep(1.15,6.,n)
	var deep=[1.6,3.,4.7,2.1][style]
	var turn=[.23,.18,.12,.38][style]
	var draw=[-4.6,-6.7,-8.6,-4.9][style]
	var lead=[3.6,2.4,1.8,5.3][style]
	var lift=[-1.,.8,2.5,-3.3][style]
	var sink=[-31.8,-30.8,-29.4,-32.7][style]
	var balance=lerpf(draw,lead,a)+[2.6,2.3,4.1,3.][style]*through
	# 守钢后脚蹬地，先把整个肩带送出去。远近目标在出剑前共用这一步。
	var advance=smoothstep(.8,5.,n)*(1.-smoothstep(5.,9.,n)) if style==HOME else 0.
	balance+=4.1*advance
	p.hips=p.hips.lerp(Vector2(balance,sink+deep*coil-lift*.37*through),start)
	p.spine=lerpf(p.spine,lerpf(-.21-turn*.26,.28+turn*.36,b)+.11*through,start)
	p.gaze=lerpf(p.gaze,-.14*coil+(.11+turn*.16)*through,start)
	p.shoulder=lerpf(p.shoulder,lerpf(-1.4,13.8+turn*7.,b)+1.7*through,start)
	p.shoulder+=1.6*advance
	var wrist=Vector2(1.3,9.5).lerp(Vector2(25.7,2.+lift),c)
	wrist.y-=4.*advance
	wrist+=Vector2(.7,6.)*smoothstep(6.,10.,n)
	p.grip=p.grip.lerp(wrist,start)
	var assist=Vector2(-12.,17.+3.*through)
	if style==HOME:
		# 守钢用左手托一下剑首，再把左手让开。
		var elbow=Vector2(-7.+p.shoulder,-17.6).rotated(p.spine)
		var left=Vector2(9.,-18.).rotated(p.spine)
		assist=(elbow+p.grip-Vector2(5.,-3.)-left).lerp(assist,smoothstep(4.,9.,n))
	elif style==SUN: assist=Vector2(-22.,5.-9.*through)
	p.offhand=p.offhand.lerp(assist,start)
	var edge=[-.4,-.48,-.34,-.59][style]
	var arc=lerpf(-3.66,edge,smoothstep(-.7,5.35,n))
	arc+=smoothstep(4.84,9.7,n)*(.51-edge)
	p.blade=lerpf(p.blade,arc,end)
	p.swing+=turn*through*end
	if not p.g.opts.low: p.hem_lag+=.17*sin(PI*smoothstep(4.,14.,n))

static func shell_catch(r,tick):
	if not r or r.surface!="plate": return 0.
	var age=float(tick-r.time)
	return minf(maxf(age,0.),1.)*(1.-smoothstep(1.,5.,age))
