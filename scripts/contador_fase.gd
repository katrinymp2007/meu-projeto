extends Node

var f_atual = 0
func avanca_fase() -> void:
	if (f_atual < 10):
		f_atual = f_atual + 1
		print("fase atual", f_atual)
