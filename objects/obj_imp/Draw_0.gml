/// The imp's art faces right. Shy (frame 3) it's a faint ghost.
var _shy = floor(image_index) == 3;
draw_sprite_ext(sprite_index, image_index, x, y, facing, 1, 0, c_white, _shy ? 0.22 : 1);
