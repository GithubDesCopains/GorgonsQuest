extends RefCounted
class_name LevelHints

## Short on-screen reminders of the controls a level needs, built from what the level contains. The game never explained
## turning a mirror (E), pushing a hammer head or how long a statue holds a plate, so the first level that needed one of them
## looked impossible.

static func for_level(data: LevelData) -> Array[String]:
	var lines: Array[String] = []
	if data == null or data.is_boss_level:
		return lines
	if not data.mirrors.is_empty():
		lines.append("Miroir : le regard (Espace) rebondit dessus. Face à lui, appuyez sur E pour le tourner.")
	if not data.hammers.is_empty():
		lines.append("Marteau : un bloc qui heurte le côté de sa tête est lancé dans la direction de la tête. Poussez la tête de côté pour la tourner.")
	if not data.switches.is_empty():
		lines.append("Plaque : un bloc la tient pour toujours, une statue 20 s (tirez-la encore pour prolonger).")
	if not data.push_blocks.is_empty() and data.hammers.is_empty() and data.mirrors.is_empty() and data.switches.is_empty():
		lines.append("Bloc bleu : poussez-le, il glisse jusqu'à un obstacle ou coule dans l'eau et fait un pont.")
	return lines
