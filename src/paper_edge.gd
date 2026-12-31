# 2026-12-31 · ScarfQian
# S15 纸页机关的独立判定。只保留无素材的阶段、脚印方向与放手窗口。
class_name PaperEdge

const PULL=0
const LIGHT=1
const CROSS=2
const BRACE=3
const FOLD=4

static func phase(age:int)->int:
	if age < 12: return PULL
	if age < 30: return LIGHT
	if age < 54: return CROSS
	if age < 72: return BRACE
	return FOLD

static func footprint_side(turn:int)->String:
	return "left" if posmod(turn,2)==0 else "right"

static func tension(age:int)->float:
	return clampf((float(age)-12.)/42.,0.,1.)

static func can_release(age:int, side:String, turn:int)->bool:
	return side==footprint_side(turn) and age>=54 and age<80
