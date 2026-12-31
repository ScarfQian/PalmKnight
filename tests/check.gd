extends SceneTree
# 2026-12-31 · ScarfQian
# 直接调用游戏里的机制，使用最小局部状态。无需运行主场景或读取存档。
const Buttons = preload("res://src/buttons.gd")
const Gate = preload("res://src/gate_chase.gd")
const Iron = preload("res://src/iron_gate.gd")
const Hints = preload("res://src/hints.gd")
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
	print("PalmKnight | checks=", count, " failed=", failed)
	quit(1 if failed else 0)
