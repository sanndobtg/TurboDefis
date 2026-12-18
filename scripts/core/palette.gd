class_name Palette
extends RefCounted
## Couleurs officielles de TurboDéfis, reprises de la maquette Figma.

const BLUE := Color("#1689f5")
const BLUE_DARK := Color("#0d65bc")
const BLUE_SOFT := Color("#e1f5ff")
const CORAL := Color("#f24c69")
const CORAL_DARK := Color("#c92f51")
const GREEN := Color("#55c93d")
const GREEN_DARK := Color("#279b2b")
const ORANGE := Color("#ff9e18")
const ORANGE_DARK := Color("#de7f16")
const PURPLE := Color("#8c63e8")
const PURPLE_DARK := Color("#6843bc")
const YELLOW := Color("#ffe343")
const YELLOW_DARK := Color("#e0b81f")
const YELLOW_SOFT := Color("#fff9cf")
const NAVY := Color("#223a69")
const NAVY_DEEP := Color("#273f6e")
const INK := Color("#263d69")
const MUTED := Color("#74819b")
const MUTED_LIGHT := Color("#9aa8be")
const BG := Color("#f8fbff")
const BG_ALT := Color("#eef7ff")
const LINE := Color("#dfe9f2")
const PILL_BG := Color("#e9f1f9")
const WHITE := Color(1, 1, 1, 1)
const SHADOW := Color(0.12, 0.25, 0.47, 0.22)
const SHADOW_STRONG := Color(0.12, 0.25, 0.47, 0.32)

## Une couleur par joueur (10 maximum).
const PLAYER_COLORS := [
	Color("#1689f5"), Color("#f24c69"), Color("#55c93d"), Color("#8c63e8"), Color("#ffb625"),
	Color("#ff7a29"), Color("#1fc7c7"), Color("#e94bc9"), Color("#3f5bdc"), Color("#93cc2e"),
]

const PLAYER_NAMES := [
	"NOVA", "KAEL", "MIRA", "SOREN", "LUNA", "AXEL", "JADE", "RIO", "ZÉLIE", "OSKAR",
	"TIKA", "MILO", "ISKA", "BAZ", "NOÉ", "YUMA",
]

## Couleurs des équipes (mode Par équipes).
const TEAM_COLORS := [Color("#1689f5"), Color("#f24c69"), Color("#55c93d"), Color("#ffb625"), Color("#8c63e8")]
const TEAM_NAMES := ["BLEUS", "ROUGES", "VERTS", "JAUNES", "VIOLETS"]


static func player_color(index: int) -> Color:
	return PLAYER_COLORS[posmod(index, PLAYER_COLORS.size())]
