shader_type spatial;

// THE SPEEDO DESIGNS (core/speedos.gd): the house cel body, with the suit's own faces read from the design sheet.
// Skin and piping on the same mesh keep the atlas, so nothing but the cloth differs.
// rev 3 -- bump after editing the include (THE CACHE TRAP, see cel-shader-base.gdshader).

#define SUIT_SHEET
#include "res://shaders/cel/includes/house-cel-body.gdshaderinc"
