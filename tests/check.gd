extends SceneTree
# 2026-12-31 · ScarfQian
# 直接调用游戏里的机制，使用最小局部状态。无需运行主场景或读取存档。
const Buttons = preload("res://src/buttons.gd")
const Gate = preload("res://src/gate_chase.gd")
const Iron = preload("res://src/iron_gate.gd")
const Hints = preload("res://src/hints.gd")
const Foot = preload("res://src/last_footing.gd")
const Five = preload("res://src/five_cables.gd")
const Blade = preload("res://src/blade_weight.gd")
const Paper = preload("res://src/paper_edge.gd")
var count = 0
var failed = 0

func verify(ok, label):
	count += 1
	if not ok:
		printerr(label)
		failed += 1

func _initialize():
	var input = Buttons.new()
	var axis = InputEventJoypadMotion.new()
	axis.axis = JOY_AXIS_LEFT_X
	for pair in [[0.48, []], [0.54, [["d", true]]], [0.4, []], [0.30, [["d", false]]]]:
		axis.axis_value = pair[0]
		verify(input.translate(axis) == pair[1], "摇杆按下与释放 " + str(pair[0]))
	verify(input.prompts("F L Q") == "LB LT RB", "按键图标不能发生二次替换")
	var key = InputEventKey.new()
	key.keycode = KEY_F
	key.pressed = true
	verify(input.translate(key) == [["f", true]], "键盘 F")
	verify(input.prompts("F") == "F", "切回键盘")
	var g = {"opts": {"assist": false, "guide": true}, "t": 0}
	var hints = Hints.new()
	hints.still = 48
	verify(not hints.nearby(g), "先给玩家观察时间")
	hints.still = 49
	verify(hints.nearby(g) and not hints.full(g), "观察线索")
	hints.still = 154
	verify(hints.full(g), "完整引导")
	g.opts.guide = false
	verify(not hints.full(g), "关闭被动提示")
	hints.asked = 1
	verify(hints.full(g), "手动求助")
	var iron = {"home": 520.0, "floor": 12.0, "stage": 2, "age": 101, "struck_at": 100}
	verify(Iron.exchange(iron) == 0.0, "第一臂尚未移开")
	iron.age = 119
	verify(Iron.exchange(iron) == 1.0, "第二臂已就位")
	var hero = {"x": Iron.latch(iron).x + Iron.REACH, "y": 12.0, "grounded": true}
	verify(Iron.braced(hero, iron), "接索最远位置")
	hero.x += 0.1
	verify(not Iron.braced(hero, iron), "越过受力边界")
	hero.x -= 1.0
	hero.grounded = false
	verify(not Iron.braced(hero, iron), "空中不能冒充落地")
	var jaw = {"home": 420., "floor": 24., "catch_count": 0, "sight": 45.}
	Gate.phase(jaw, "clamp", Gate.window(g, 54))
	verify(jaw.time == 54 and Gate.tip(jaw) == Gate.origin(jaw), "锁定起点")
	jaw.t = jaw.time
	verify(Gate.tip(jaw).is_equal_approx(Gate.target(jaw)), "锁定终点")
	g.opts.assist = true
	verify(Gate.window(g, 54) == 80, "辅助窗口")
	verify(Foot.sample(110).toe == Foot.PRINT, "湿印仍压在鞋底")
	verify(Foot.light_target(118) == Foot.PRINT.x, "先照到鞋")
	verify(Foot.sample(126).toe.y < -130. and Foot.mouth(126) == 1., "张口时已经收脚")
	verify(Foot.echo_tip(135) == Foot.PRINT and Foot.mouth(135) == 0., "咬在原处")
	verify(Foot.sample(144).land == 1., "回刺前落稳")
	verify(Foot.echo_tip(Foot.STRIKE).is_equal_approx(Vector2(1696., -159.)), "回刺位置")
	for i in range(5):
		verify(Five.movement(i, Five.STOPS[i] - 1) < 1. and Five.movement(i, Five.STOPS[i]) == 1., "接住之前还有行程")
		verify(Five.pressure({"borne": i + 1}, i) == 1., "交接后承力")
	for sample in [[4, 210, true, 4, 155, false], [5, 187, false, 5, 186, false], [5, 209, true, 5, 209, false], [5, 210, true, 5, 210, true]]:
		var f = {"stage": 4}
		Five.restore({"d": {"v": {"dread": {"five": {"held": sample[0], "tick": sample[1], "free": sample[2]}}}}}, f)
		verify(f.borne == sample[3] and f.five_tick == sample[4] and Five.kept(f) == sample[5], "不跳过交接、解脱与归位")
	var hard = {"surface": "plate", "time": 12}
	for point in [[11, 0.], [12, 0.], [13, 1.], [15, .5], [17, 0.]]:
		verify(is_equal_approx(Blade.shell_catch(hard, point[0]), point[1]), "未裂的壳先抵住剑，随后离开")
	for surface in ["clang", "flesh", "air"]:
		verify(Blade.shell_catch({"surface": surface, "time": 12}, 13) == 0., "撞刃、肉身与空挥没有压壳")
	verify(Paper.phase(0)==Paper.PULL and Paper.phase(29)==Paper.LIGHT and Paper.phase(53)==Paper.CROSS, "纸页先拉紧再显脚印")
	verify(Paper.phase(71)==Paper.BRACE and Paper.phase(80)==Paper.FOLD, "纸页最后留下可读折痕")
	verify(Paper.footprint_side(0)=="left" and Paper.footprint_side(1)=="right", "真实脚印方向随回合交替")
	verify(is_equal_approx(Paper.tension(12),0.) and is_equal_approx(Paper.tension(54),1.), "纸页张力窗口")
	verify(Paper.can_release(54,"left",0) and not Paper.can_release(53,"left",0) and not Paper.can_release(54,"right",0), "放手必须等到正确脚印")
	for style in [Blade.LIGHT, Blade.MAIL, Blade.HOME, Blade.SUN]:
		for step in [2, 5, 8, 12]:
			var pose = {"hips": Vector2.ZERO, "grip": Vector2.ZERO, "spine": 0., "gaze": 0., "shoulder": 0., "offhand": Vector2.ZERO, "blade": 0., "swing": 0., "hem_lag": 0., "g": {"opts": {"low": false}}}
			var low = pose.duplicate(true)
			low.g.opts.low = true
			Blade.plain(pose, step, style)
			Blade.plain(low, step, style)
			verify(pose.blade == low.blade and pose.grip == low.grip and pose.hips == low.hips, "低动效保持剑锋、手腕与重心")
			if step == 5: verify(pose.grip.x > 20. and pose.shoulder > 10., "剑锋生效时已送肩伸手")
			if step == 12: verify(pose.grip == Vector2.ZERO and pose.hips == Vector2.ZERO, "收势归还上一步动作")
	print("PalmKnight | checks=", count, " failed=", failed)
	quit(1 if failed else 0)
