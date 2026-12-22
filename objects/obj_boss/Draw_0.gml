/// The boss: white for a moment when hit (all of it, or only the part that takes hits, see
/// flash_part); its safe time after that doesn't show. The letter it holds isn't shown: it only
/// appears once the boss is beaten.
var _flash = flash_white();
var _part = flash_part();
var _whole = _flash && is_undefined(_part);
if (_whole) gpu_set_fog(true, c_white, 0, 0);
draw_sprite_ext(sprite_index, image_index, x, y, facing, 1, draw_angle(), c_white, 1);
if (_whole) gpu_set_fog(false, c_white, 0, 0);
if (_flash && !is_undefined(_part)) draw_flash_part(sprite_index, image_index, x, y, facing, 1, _part);
