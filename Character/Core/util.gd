class_name util
extends RefCounted

enum attachment_types{
	BUTTON,
	AXIS,
	NOINPUT
}

## interpolates 
static func interpf(target:float, current:float, rate:float , delta:float) -> float:
	# make sure that it doesn't overshoot the target
	var expected = current + rate * delta * sign(target - current)
	if target > current:
		if expected > target:
			return target
	else:
		if expected < target:
			return target
	return expected

static func interp_anglef(target: float, current: float, rate: float, delta: float) -> float:
	var diff = wrapf(target - current, -PI, PI)
	var step = rate * delta * sign(diff)
	if absf(step) >= absf(diff):
		return target
	return wrapf(current + step, -PI, PI)


static func interp_anglef_cw(target: float, current: float, rate: float, delta: float) -> float:
	# Force clockwise (increasing angle direction)
	var diff = wrapf(target - current, 0.0, TAU)
	var step = rate * delta
	if step >= diff:
		return target
	return wrapf(current + step, -PI, PI)


static func interp_anglef_ccw(target: float, current: float, rate: float, delta: float) -> float:
	# Force counter-clockwise (decreasing angle direction)
	var diff = wrapf(current - target, 0.0, TAU)
	var step = rate * delta
	if step >= diff:
		return target
	return wrapf(current - step, -PI, PI)

## returns the element in the array optimized based on comparator
static func optimize(arr: Array, comparator: Callable):
	if arr.size() == 0:
		return null
	if arr.size() == 1:
		return arr[0]
	var best = arr[0]
	for i in range(1, arr.size()):
		if comparator.call(arr[i], best):
			best = arr[i]
	return best
