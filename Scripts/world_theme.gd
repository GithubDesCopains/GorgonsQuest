extends RefCounted

## Look of each world: one dictionary per world with the floor, walls, water, ice and object colours, the side-border
## palette (b_*), the clear colour (bg), the motif each surface is drawn with (read by tile_art_layer.gd), the emblem of
## the side borders and the ambient effect that floats over the board (ambient_fx.gd).
## The worlds follow the music: 1 Aegean isles, 2 Hades, 3 Olympus, 4 the labyrinth.

const WORLD_1 := {
	"name": "Monde 1 : les îles de l'Égée",
	"bg": Color("233448"), "fx": "glints",
	"ground_motif": "sand", "wall_motif": "brick", "water_motif": "waves", "emblem": "eye",
	"ground": Color("F3E6C0"), "ground_dark": Color("DCC896"), "ground_light": Color("FFF3D6"), "accent": Color("C9A56A"),
	"wall": Color("EBA878"), "wall_light": Color("F7C79A"), "wall_dark": Color("B8714A"), "wall_accent": Color("C99A4A"),
	"water": Color("8CC8E8"), "water_light": Color("E3F6F7"), "water_dark": Color("5FA8CC"),
	"block": Color("BDBDB4"), "block_light": Color("E6E6DC"), "block_dark": Color("7A7A72"),
	"ice": Color("D2E9EF"), "ice_light": Color("FFFFFF"), "ice_dark": Color("A9CFDA"),
	"violet": Color("C3ADE8"), "violet_dark": Color("8A6CC0"), "violet_light": Color("E6D8FA"),
	"one_way": Color("DDBC7E"), "conveyor": Color("BBAA8C"), "bridge": Color("A5B8CC"), "arena": Color("C493B4"),
	"grid": Color(0.30, 0.20, 0.08, 0.14),
	"b_deep": Color("233448"), "b_sea": Color("29475A"), "b_frame": Color("9C8461"), "b_column": Color("D8C5A1"),
	"b_light": Color("F0E3C5"), "b_trim": Color("C99A4A"), "b_panel": Color("344B5A"),
}

const WORLD_2 := {
	"name": "Monde 2 : les Enfers",
	"bg": Color("0E0A14"), "fx": "embers",
	"ground_motif": "cracks", "wall_motif": "brick", "water_motif": "styx", "emblem": "skull",
	"ground": Color("5B5568"), "ground_dark": Color("484255"), "ground_light": Color("6F6983"), "accent": Color("E2763A"),
	"wall": Color("2E2A3A"), "wall_light": Color("4F4A66"), "wall_dark": Color("1A1722"), "wall_accent": Color("5FD0A0"),
	"water": Color("1F4A47"), "water_light": Color("7FE0B0"), "water_dark": Color("143532"),
	"block": Color("8C8A94"), "block_light": Color("B9B7C0"), "block_dark": Color("4F4C58"),
	"ice": Color("A9C4DA"), "ice_light": Color("E8F4FF"), "ice_dark": Color("6F8FAE"),
	"violet": Color("A77BE0"), "violet_dark": Color("6C4AA8"), "violet_light": Color("E0D0FF"),
	"one_way": Color("8A6A4A"), "conveyor": Color("6A5A6F"), "bridge": Color("6F8F8A"), "arena": Color("8A3A4A"),
	"grid": Color(1.0, 1.0, 1.0, 0.07),
	"b_deep": Color("0E0A14"), "b_sea": Color("1E1A2C"), "b_frame": Color("4A4560"), "b_column": Color("8C8A94"),
	"b_light": Color("B9B7C0"), "b_trim": Color("5FD0A0"), "b_panel": Color("2A2438"),
}

const WORLD_3 := {
	"name": "Monde 3 : l'Olympe",
	"bg": Color("7FB6E6"), "fx": "clouds",
	"ground_motif": "marble", "wall_motif": "columns", "water_motif": "sky", "emblem": "sun",
	"ground": Color("F4F0E8"), "ground_dark": Color("DAD4C6"), "ground_light": Color("FFFFFF"), "accent": Color("E8C65A"),
	"wall": Color("D8E2F0"), "wall_light": Color("FFFFFF"), "wall_dark": Color("9FB2CC"), "wall_accent": Color("E8C65A"),
	"water": Color("A9D4F5"), "water_light": Color("FFFFFF"), "water_dark": Color("78B4E6"),
	"block": Color("E8E4DC"), "block_light": Color("FFFFFF"), "block_dark": Color("A8A294"),
	"ice": Color("DDF1FB"), "ice_light": Color("FFFFFF"), "ice_dark": Color("A9D4EA"),
	"violet": Color("D8B8F0"), "violet_dark": Color("A07CC8"), "violet_light": Color("F5E8FF"),
	"one_way": Color("F0DCA0"), "conveyor": Color("CFC3A8"), "bridge": Color("C8DCF0"), "arena": Color("E8A0B8"),
	"grid": Color(0.45, 0.55, 0.70, 0.16),
	"b_deep": Color("4A7FB5"), "b_sea": Color("7FB6E6"), "b_frame": Color("E8C65A"), "b_column": Color("FFFFFF"),
	"b_light": Color("F4F8FF"), "b_trim": Color("E8C65A"), "b_panel": Color("A9D4F5"),
}

const WORLD_4 := {
	"name": "Monde 4 : le Labyrinthe",
	"bg": Color("14110D"), "fx": "dust",
	"ground_motif": "flags", "wall_motif": "hedge", "water_motif": "pit", "emblem": "labyrinth",
	"ground": Color("B9A27A"), "ground_dark": Color("9C8460"), "ground_light": Color("D4BE96"), "accent": Color("7A5A38"),
	"wall": Color("4A3F33"), "wall_light": Color("7A6A55"), "wall_dark": Color("2A231C"), "wall_accent": Color("C8A24A"),
	"water": Color("3A2E28"), "water_light": Color("6F5A4A"), "water_dark": Color("221A16"),
	"block": Color("8A7A68"), "block_light": Color("B5A48E"), "block_dark": Color("54483C"),
	"ice": Color("BCD0D8"), "ice_light": Color("F0F8FA"), "ice_dark": Color("8AA4B0"),
	"violet": Color("9C7CC0"), "violet_dark": Color("64487F"), "violet_light": Color("D8C4F0"),
	"one_way": Color("A8844A"), "conveyor": Color("8A7A60"), "bridge": Color("8A9488"), "arena": Color("A0485A"),
	"grid": Color(0.0, 0.0, 0.0, 0.16),
	"b_deep": Color("14110D"), "b_sea": Color("2A231C"), "b_frame": Color("7A6A55"), "b_column": Color("A89678"),
	"b_light": Color("D4BE96"), "b_trim": Color("C8A24A"), "b_panel": Color("3A3128"),
}

const THEMES := {1: WORLD_1, 2: WORLD_2, 3: WORLD_3, 4: WORLD_4}

static func for_world(world: int) -> Dictionary:
	"""The theme of a world; any number outside 1..4 (custom levels, tests) gets the world 1 look."""
	return THEMES.get(world, WORLD_1)

static func color(world: int, key: String) -> Color:
	return for_world(world)[key]

