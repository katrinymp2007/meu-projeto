extends Node

var f_atual = 0
func avanca_fase() -> void:
	if (f_atual < 10):
		f_atual = f_atual + 1
		print("fase atual", f_atual)
func vida_max() -> int:
	if (f_atual <= 5):
		return 40
	elif (f_atual <= 9):
		return 65
	else:
		return 140
