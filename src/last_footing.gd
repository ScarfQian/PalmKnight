extends RefCounted

# 2026-12-31　创建人：**ScarfQian**
# 桥面都是世界坐标。右腿先接重，另一只脚留在外沿，前臂撑稳才翻栏。
# 敌人只追湿印。若跟随脚的位置，片桐这一照就不可能救人。
const PRINT=Vector2(2040.,-104.)
const RAIL=Vector2(2062.,-125.)
const STRIKE=160

static func sample(frame):
	var f=float(frame)
	var sight=smoothstep(106.,117.,f)
	var press=smoothstep(113.,122.,f)
	var heel=smoothstep(118.,125.,f)
	var spring=smoothstep(122.,136.,f)
	var land=smoothstep(133.,144.,f)
	var lift=sin(PI*smoothstep(118.,138.,f))
	var turn=smoothstep(88.,98.,f)
	var pull=sin(PI*smoothstep(160.,186.,f))
	var stumble=sin(PI*smoothstep(181.,208.,f))
	var lead=Vector2(2073.+11.*spring,-104.-3.*sin(PI*spring))
	var toe=PRINT+Vector2(2.*heel+57.*smoothstep(122.,138.,f),-38.*lift)
	var hip=Vector2(2058.+39.*spring-4.*sight-6.*pull,
		-140.+8.*press-10.*lift+10.*land+3.*stumble)
	var palm=Vector2(2078.-14.*spring,-153.)
	var slide=smoothstep(138.,152.,f)
	palm=palm.lerp(hip+Vector2(-24.,-4.),slide)
	palm+=Vector2(-9.*pull,6.*pull+9.*stumble)
	return {"toe":toe,"lead":lead,"hip":hip,"palm":palm,"heel":heel,"sight":sight,
		"turn":turn,"tilt":-.14*turn-.20*sight-.16*press+.31*spring-.32*pull+.21*stumble,
		"gaze":.08+.68*sight-.81*land-.2*pull,"pull":pull,"land":land,"stumble":stumble}

static func echo_tip(frame):
	# 左端的舌先趴在鞋下，咬空后沿持灯人的倒影回弹，抬头才刺向胸前。
	var f=float(frame)
	var rush=smoothstep(138.,153.,f)
	var rise=smoothstep(151.,160.,f)
	return PRINT.lerp(Vector2(1655.,-110.),rush).lerp(Vector2(1696.,-159.),rise)+Vector2(0.,-6.*sin(rush*PI))

static func mouth(frame):
	var f=float(frame)
	return smoothstep(105.,121.,f)*(1.-smoothstep(129.,135.,f))

static func light_target(frame):
	return lerpf(1756.,PRINT.x,smoothstep(103.,118.,float(frame)))
