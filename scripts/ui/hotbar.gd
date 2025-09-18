class_name Hotbar
extends HBoxContainer

var slot_nodes: Array[Control] = []
var selected_index: int = 0

const SELECTED_COLOR := Color(1, 1, 1, 1)
const UNSELECTED_COLOR := Color(0.6, 0.6, 0.6, 1)

func set_weapons(weapon_names: Array[String]) -> void:
    for child in get_children():
        child.queue_free()
    slot_nodes.clear()
    for index in range(weapon_names.size()):
        var panel := PanelContainer.new()
        panel.custom_minimum_size = Vector2(100, 32)
        panel.modulate = UNSELECTED_COLOR
        var label := Label.new()
        label.text = "%d: %s" % [index + 1, weapon_names[index]]
        label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
        panel.add_child(label)
        add_child(panel)
        slot_nodes.append(panel)
    update_selection(0)

func update_selection(index: int) -> void:
    if slot_nodes.is_empty():
        return
    selected_index = clamp(index, 0, slot_nodes.size() - 1)
    for i in range(slot_nodes.size()):
        var node := slot_nodes[i]
        if node:
            node.modulate = SELECTED_COLOR if i == selected_index else UNSELECTED_COLOR