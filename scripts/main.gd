extends Node2D

const UI = preload("res://scripts/ui.gd")
var ui: Control

func _ready() -> void:
    ui = UI.new()
    add_child(ui)
