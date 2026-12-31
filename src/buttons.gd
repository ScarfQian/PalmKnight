extends RefCounted
const KEYS = {
	KEY_UP:"w", KEY_DOWN:"s", KEY_LEFT:"a", KEY_RIGHT:"d", KEY_W:"w", KEY_S:"s", KEY_A:"a", KEY_D:"d",
	KEY_SPACE:"space", KEY_SHIFT:"shift", KEY_J:"j", KEY_K:"k", KEY_Q:"q", KEY_F:"f", KEY_L:"l", KEY_H:"h",
	KEY_E:"e", KEY_M:"m", KEY_R:"r", KEY_C:"c", KEY_X:"x", KEY_V:"v", KEY_Y:"y", KEY_TAB:"tab", KEY_F11:"f11",
	KEY_0:"0", KEY_1:"1", KEY_2:"2", KEY_3:"3", KEY_BRACKETLEFT:"[", KEY_BRACKETRIGHT:"]",
	KEY_EQUAL:"+", KEY_MINUS:"-", KEY_ESCAPE:"escape", KEY_ENTER:"enter", KEY_KP_ENTER:"enter", KEY_BACKSPACE:"back"
}
const PAD = {
	JOY_BUTTON_A:"space",JOY_BUTTON_B:"shift",JOY_BUTTON_X:"j",JOY_BUTTON_Y:"k",
	JOY_BUTTON_LEFT_SHOULDER:"f",JOY_BUTTON_RIGHT_SHOULDER:"q",JOY_BUTTON_LEFT_STICK:"e",
	JOY_BUTTON_RIGHT_STICK:"c",JOY_BUTTON_BACK:"m",JOY_BUTTON_START:"escape",
	JOY_BUTTON_DPAD_LEFT:"a",JOY_BUTTON_DPAD_RIGHT:"d",JOY_BUTTON_DPAD_UP:"w",JOY_BUTTON_DPAD_DOWN:"s"
}
const AXES = {JOY_AXIS_LEFT_X:["a","d"],JOY_AXIS_LEFT_Y:["w","s"],JOY_AXIS_TRIGGER_LEFT:["","l"],JOY_AXIS_TRIGGER_RIGHT:["","h"]}
const SUBS = [
	["Shift","B"],["空格","A"],["A   D","左摇杆"],["A / D","左右"],["A、D","左右"],["Esc","菜单"],["R 复位","按左杆复位"],["A","左"],["D","右"],
	["Q","RB"],["J","X"],["K","Y"],["L","LT"],["H","RT"],["W","上"],["S","下"],["F","LB"],["M","视图"],["E","按左杆"],["C","按右杆"],["V","下＋按右杆"]
]
var pad = false
var last_device = -1
var states = {}

func key(event):
	var code = event.physical_keycode
	if not code or not KEYS.has(code): code = event.keycode
	return KEYS.get(code,"")

func keyboard(event):
	var k = key(event)
	if not k or event.echo or (event.pressed and (event.meta_pressed or event.alt_pressed or event.ctrl_pressed)): return []
	if event.pressed: pad = false
	return [[k,event.pressed]]

func translate(event):
	if event is InputEventKey: return keyboard(event)
	if event is InputEventJoypadButton:
		if event.pressed:
			pad = true
			last_device = event.device
		return [[PAD.get(event.button_index,""),event.pressed]]
	if event is InputEventJoypadMotion and AXES.has(event.axis):
		var out = []
		var keys = AXES[event.axis]
		for i in 2:
			var k = keys[i]
			if not k: continue
			var active = states.get(k,false)
			var v = event.axis_value*(1.0 if i else -1.0)
			if v >= (0.32 if active else 0.52):
				if not active:
					states[k] = true
					out.append([k,true])
					pad = true
					last_device = event.device
			elif active:
				states[k] = false
				out.append([k,false])
		return out
	return []

func prompts(s):
	if not pad: return s
	# 用一遍替换以免把 LB 改成 LTB。
	var result = s
	for n in SUBS.size():
		result = result.replace(SUBS[n][0],String.chr(0xE100+n))
	for n in SUBS.size():
		result = result.replace(String.chr(0xE100+n),SUBS[n][1])
	return result
