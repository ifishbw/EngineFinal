extends Node
class_name PlayerAttachmentBus

# Simple attachment-to-attachment delegate hub.
# Attach this as a child of the Player node (name: "PlayerAttachmentBus").

#TODO move modifier into own script so attachments can encapsulate data easier

# TODO figure out a system to store state meta data about state 
# example I need a way to define interuptable states so an input can know if it can 

class Modifier:
	var mod_owner: Object
	var fn: Callable
	var priority: int
	func _init(p_owner: Object, p_fn: Callable, p_priority: int) -> void:
		mod_owner = p_owner
		fn = p_fn
		priority = p_priority

var _mods: Dictionary = {} # StringName -> Array[Modifier]

func clear() -> void:
	# The loadout system is the single source of truth for active attachments.
	# Clearing before re-equipping avoids stale modifier delegates.
	_mods.clear()

func add_modifier(key: StringName, mod_owner: Object, fn: Callable, priority: int = 0) -> void:
	if mod_owner == null:
		push_error("add_modifier: owner is null for key=%s" % [key])
		return
	if not fn.is_valid():
		push_error("add_modifier: fn is invalid for key=%s" % [key])
		return
	if not _mods.has(key):
		_mods[key] = []
	(_mods[key] as Array).append(Modifier.new(mod_owner, fn, priority))
	(_mods[key] as Array).sort_custom(func(a: Modifier, b: Modifier) -> bool: return a.priority > b.priority)

func remove_modifiers_by_owner(mod_owner: Object) -> void:
	if mod_owner == null:
		return
	for key in _mods.keys():
		var arr: Array = _mods[key]
		arr = arr.filter(func(m: Modifier) -> bool: return m.mod_owner != mod_owner)
		if arr.is_empty():
			_mods.erase(key)
		else:
			_mods[key] = arr

# Apply a chain of modifiers. The modifier and modified side must agree on the value type.
# A modifier should return the new value; returning null leaves the current value unchanged.
func apply(key: StringName, value, context: Dictionary = {}):
	if not _mods.has(key):
		return value
	var current_value = value
	for modifier: Modifier in (_mods[key] as Array):
		if modifier.mod_owner == null:
			continue
		if not modifier.fn.is_valid():
			continue
		var result = modifier.fn.call(current_value, context)
		if result != null:
			current_value = result
	return current_value
